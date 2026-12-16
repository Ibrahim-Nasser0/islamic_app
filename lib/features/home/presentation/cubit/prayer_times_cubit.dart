import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/services/location_preference_service.dart';
import '../../../notifications/domain/repositories/notification_scheduler_repository.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../data/datasources/location_service.dart';
import '../../domain/repositories/prayer_repository.dart';
import 'prayer_alarm_sync_helper.dart';
import 'prayer_times_state.dart';

/// Cubit managing prayer times calculation, instant cached startup, and GPS refresh.
class PrayerTimesCubit extends Cubit<PrayerTimesState> {
  final PrayerRepository _repository;
  final NotificationSchedulerRepository? alarmScheduler;
  final SettingsLocalDataSource? settingsDs;
  final PrayerAlarmSyncHelper _alarmSync = PrayerAlarmSyncHelper();
  Timer? _timer;
  double? _currentLat;
  double? _currentLng;
  String? _currentNameAr;
  String? _currentNameEn;
  bool _isManual = false;
  bool _hasAttemptedBgLocation = false;

  PrayerTimesCubit(
    this._repository, {
    this.alarmScheduler,
    this.settingsDs,
  }) : super(PrayerTimesInitial());

  Future<void> loadPrayerTimes() async {
    if (state is! PrayerTimesLoaded) emit(PrayerTimesLoading());
    try {
      _isManual = await LocationPreferenceService.isManual();
      final result = await _repository.getDailyPrayerSchedule(
        latitude: _currentLat,
        longitude: _currentLng,
        nameAr: _currentNameAr,
        nameEn: _currentNameEn,
        hijriDayOffset: settingsDs?.getHijriDayOffset() ?? 0,
      );
      if (isClosed) return;

      result.fold(
        (failure) {
          debugPrint('[PrayerTimesCubit] loadPrayerTimes failed: ${failure.message}');
          emit(PrayerTimesError(failure.message));
        },
        (schedule) {
          _currentLat = schedule.latitude;
          _currentLng = schedule.longitude;
          _currentNameAr = schedule.locationNameAr;
          _currentNameEn = schedule.locationNameEn;

          final remaining = schedule.timeToNextPrayer;
          emit(PrayerTimesLoaded(
            schedule: schedule,
            remainingDuration: remaining,
            formattedRemainingTime: formatCountdown(remaining),
            tick: 0,
            isManualLocation: _isManual,
          ));

          _startTimer();
          _alarmSync.syncIfChanged(
            scheduler: alarmScheduler,
            settingsDs: settingsDs,
            lat: schedule.latitude,
            lng: schedule.longitude,
            cityAr: _currentNameAr,
            cityEn: _currentNameEn,
          );

          if (!_hasAttemptedBgLocation && !_isManual) {
            _hasAttemptedBgLocation = true;
            _fetchRealLocationInBackground();
          }
        },
      );
    } catch (e, stackTrace) {
      debugPrint('[PrayerTimesCubit] loadPrayerTimes error: $e\n$stackTrace');
      if (!isClosed) emit(PrayerTimesError(e.toString()));
    }
  }

  bool _hasLocationChanged(LocationAcquireResult loc) =>
      loc.latitude != _currentLat ||
      loc.longitude != _currentLng ||
      loc.nameAr != _currentNameAr;

  void _applyLocationCoords(LocationAcquireResult loc) {
    _currentLat = loc.latitude;
    _currentLng = loc.longitude;
    _currentNameAr = loc.nameAr;
    _currentNameEn = loc.nameEn;
  }

  /// Explicitly refreshes GPS (prompts if needed) and returns outcome status.
  Future<LocationAcquireStatus> refreshLocation() async {
    final current = state;
    if (current is PrayerTimesLoaded) {
      emit(current.copyWith(isRefreshingLocation: true));
    }
    try {
      _isManual = await LocationPreferenceService.isManual();
      if (_isManual) {
        await loadPrayerTimes();
        return LocationAcquireStatus.cachedFallback;
      }
      final result = await _repository.detectCurrentLocation(requestPermission: true);
      if (isClosed) return LocationAcquireStatus.cachedFallback;

      return await result.fold(
        (failure) async {
          debugPrint('[PrayerTimesCubit] refreshLocation failed: ${failure.message}');
          _clearRefreshingFlag();
          return LocationAcquireStatus.timeout;
        },
        (loc) async {
          final changed = _hasLocationChanged(loc);
          _applyLocationCoords(loc);
          if (changed) {
            await loadPrayerTimes();
          } else if (state is PrayerTimesLoaded) {
            emit((state as PrayerTimesLoaded).copyWith(
              isRefreshingLocation: false,
              lastLocationStatus: loc.status,
            ));
          }
          return loc.status;
        },
      );
    } catch (e, stackTrace) {
      debugPrint('[PrayerTimesCubit] refreshLocation error: $e\n$stackTrace');
      _clearRefreshingFlag();
      return LocationAcquireStatus.timeout;
    }
  }

  void _clearRefreshingFlag() {
    if (!isClosed && state is PrayerTimesLoaded) {
      emit((state as PrayerTimesLoaded).copyWith(isRefreshingLocation: false));
    }
  }

  void _fetchRealLocationInBackground() {
    _repository.detectCurrentLocation(requestPermission: false).then((result) {
      if (isClosed) return;
      result.fold(
        (f) => debugPrint('[PrayerTimesCubit] bg location failed: ${f.message}'),
        (loc) {
          if (_hasLocationChanged(loc) &&
              (loc.status == LocationAcquireStatus.gpsSuccess ||
                  loc.status == LocationAcquireStatus.lastKnownFallback)) {
            _applyLocationCoords(loc);
            loadPrayerTimes();
          }
        },
      );
    }).catchError((Object e) => debugPrint('[PrayerTimesCubit] bg location error: $e'));
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isClosed) {
        timer.cancel();
        return;
      }
      final currentState = state;
      if (currentState is! PrayerTimesLoaded) return;
      final newDuration = currentState.remainingDuration - const Duration(seconds: 1);
      if (newDuration.inSeconds <= 0) {
        loadPrayerTimes();
      } else {
        emit(currentState.copyWith(
          remainingDuration: newDuration,
          formattedRemainingTime: formatCountdown(newDuration),
          tick: currentState.tick + 1,
        ));
      }
    });
  }

  static String formatCountdown(Duration duration) {
    if (duration.isNegative) return '00:00:00';
    final hours = duration.inHours.toString().padLeft(2, '0');
    final minutes = (duration.inMinutes % 60).toString().padLeft(2, '0');
    final seconds = (duration.inSeconds % 60).toString().padLeft(2, '0');
    return '$hours:$minutes:$seconds';
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
