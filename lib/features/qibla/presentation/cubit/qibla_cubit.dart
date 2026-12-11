import 'dart:async';
import 'dart:math' as math;

import 'package:adhan/adhan.dart' as adhan;
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/utils/haptics.dart';
import '../../domain/entities/qibla_data.dart';
import '../../domain/repositories/qibla_repository.dart';
import 'qibla_state.dart';

/// Cubit managing GPS coordinates, Qibla calculation, and throttled device heading.
class QiblaCubit extends Cubit<QiblaState> {
  final QiblaRepository _repository;
  StreamSubscription<double?>? _compassSubscription;
  bool _lastAligned = false;
  double? _lastEmittedHeading;
  DateTime? _lastEmissionAt;
  double _qiblaBearing = 0;
  double _distanceKm = 0;
  double _latitude = 30.0444;
  double _longitude = 31.2357;
  String _cityNameAr = '';
  String _cityNameEn = '';

  static const double _headingEpsilonDeg = 0.5;
  static const Duration _minEmitInterval = Duration(milliseconds: 40);

  QiblaCubit(this._repository) : super(QiblaInitial());

  Future<void> initQibla() async {
    emit(QiblaLoading());
    _lastEmittedHeading = null;
    _lastEmissionAt = null;
    _lastAligned = false;

    final coordResult = await _repository.getCurrentCoordinates();
    if (isClosed) return;

    coordResult.fold(
      (failure) {
        debugPrint('[QiblaCubit] Coordinates failed: ${failure.message}');
        emit(const QiblaError('qibla_load_error'));
      },
      (loc) {
        final coordinates = adhan.Coordinates(loc.latitude, loc.longitude);
        _qiblaBearing = adhan.Qibla(coordinates).direction;
        _distanceKm = calculateDistanceKm(loc.latitude, loc.longitude);
        _latitude = loc.latitude;
        _longitude = loc.longitude;
        _cityNameAr = loc.nameAr;
        _cityNameEn = loc.nameEn;

        final stream = _repository.headingStream;
        if (stream == null) {
          emit(
            QiblaLoaded(
              data: QiblaData(
                qiblaDirection: _qiblaBearing,
                deviceHeading: 0,
                distanceKm: _distanceKm,
                latitude: _latitude,
                longitude: _longitude,
                locationName: _cityNameAr,
                locationNameEn: _cityNameEn,
                hasCompass: false,
              ),
            ),
          );
          return;
        }

        _compassSubscription?.cancel();
        _compassSubscription = stream.listen(
          _onHeadingEvent,
          onError: (Object error, StackTrace stackTrace) {
            debugPrint('[QiblaCubit] Compass stream error: $error\n$stackTrace');
            if (!isClosed) {
              emit(const QiblaError('qibla_load_error'));
            }
          },
        );
      },
    );
  }

  void _onHeadingEvent(double? rawHeading) {
    if (isClosed) return;
    final normalizedHeading = ((rawHeading ?? 0.0) % 360 + 360) % 360;

    final data = QiblaData(
      qiblaDirection: _qiblaBearing,
      deviceHeading: normalizedHeading,
      distanceKm: _distanceKm,
      latitude: _latitude,
      longitude: _longitude,
      locationName: _cityNameAr,
      locationNameEn: _cityNameEn,
      hasCompass: true,
    );

    final alignedChanged = data.isAligned != _lastAligned;
    final now = DateTime.now();
    final elapsedOk = _lastEmissionAt == null ||
        now.difference(_lastEmissionAt!) >= _minEmitInterval;
    final movedEnough = _lastEmittedHeading == null ||
        shortestAngleDelta(normalizedHeading, _lastEmittedHeading!).abs() >=
            _headingEpsilonDeg;

    if (!alignedChanged && !(movedEnough && elapsedOk)) {
      return;
    }

    if (data.isAligned && !_lastAligned) {
      AppHaptics.heavy();
    }
    _lastAligned = data.isAligned;
    _lastEmittedHeading = normalizedHeading;
    _lastEmissionAt = now;

    emit(QiblaLoaded(data: data));
  }

  /// Shortest signed angular delta in degrees within [-180, 180].
  static double shortestAngleDelta(double a, double b) {
    return ((a - b + 540) % 360) - 180;
  }

  /// Great-circle Haversine distance in kilometers to Holy Kaaba in Makkah.
  static double calculateDistanceKm(double lat, double lng) {
    const double earthRadiusKm = 6371.0;
    final makkahLat = adhan.Qibla.MAKKAH.latitude;
    final makkahLng = adhan.Qibla.MAKKAH.longitude;
    final dLat = (makkahLat - lat) * (math.pi / 180.0);
    final dLng = (makkahLng - lng) * (math.pi / 180.0);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat * (math.pi / 180.0)) *
            math.cos(makkahLat * (math.pi / 180.0)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  @override
  Future<void> close() async {
    await _compassSubscription?.cancel();
    return super.close();
  }
}
