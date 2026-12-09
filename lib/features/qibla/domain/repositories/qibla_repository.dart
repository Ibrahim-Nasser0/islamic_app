import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

/// Resolved geographic coordinates and localized city names for Qibla calculation.
typedef QiblaCoordinates = ({
  double latitude,
  double longitude,
  String nameAr,
  String nameEn,
});

/// Contract providing device coordinates and magnetometer heading stream for Qibla.
abstract class QiblaRepository {
  /// Returns the current device coordinates or a localized [Failure].
  Future<Either<Failure, QiblaCoordinates>> getCurrentCoordinates();

  /// Returns real-time compass heading in degrees, or null if sensor is absent.
  Stream<double?>? get headingStream;
}
