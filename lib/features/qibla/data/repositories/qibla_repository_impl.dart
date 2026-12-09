import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../../../../core/errors/failure.dart';
import '../../../home/data/datasources/location_service.dart';
import '../../domain/repositories/qibla_repository.dart';

/// Concrete [QiblaRepository] backed by [LocationService] and device compass sensor.
class QiblaRepositoryImpl implements QiblaRepository {
  final LocationService _locationService;
  final Stream<double?>? Function()? _headingStreamProvider;

  QiblaRepositoryImpl({
    required LocationService locationService,
    Stream<double?>? Function()? headingStreamProvider,
  })  : _locationService = locationService,
        _headingStreamProvider = headingStreamProvider;

  @override
  Future<Either<Failure, QiblaCoordinates>> getCurrentCoordinates() async {
    try {
      final loc = await _locationService.getCurrentLocation();
      return Right((
        latitude: loc.latitude,
        longitude: loc.longitude,
        nameAr: loc.nameAr,
        nameEn: loc.nameEn,
      ));
    } catch (e, stackTrace) {
      debugPrint('[QiblaRepository] getCurrentCoordinates failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Stream<double?>? get headingStream {
    if (_headingStreamProvider != null) {
      return _headingStreamProvider();
    }
    return FlutterCompass.events?.map((event) => event.heading);
  }
}
