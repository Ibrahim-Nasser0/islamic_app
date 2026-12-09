import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/location_preference_service.dart';
import '../../domain/entities/daily_prayer_schedule.dart';
import '../../domain/repositories/prayer_repository.dart';
import '../datasources/location_service.dart';
import '../datasources/prayer_calculation_service.dart';

/// Concrete implementation of [PrayerRepository] mapping exceptions to [Failure].
class PrayerRepositoryImpl implements PrayerRepository {
  final PrayerCalculationService calculationService;
  final LocationService locationService;

  PrayerRepositoryImpl({
    required this.calculationService,
    required this.locationService,
  });

  Future<Either<Failure, T>> _guard<T>(
    String op,
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
    } on AppException catch (e, stackTrace) {
      debugPrint('[PrayerRepository] $op failed: ${e.message}\n$stackTrace');
      return Left(CacheFailure(e.message, message: e.message));
    } catch (e, stackTrace) {
      debugPrint('[PrayerRepository] $op unexpected error: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, LocationAcquireResult>> detectCurrentLocation({
    bool requestPermission = true,
  }) =>
      _guard('detectCurrentLocation(requestPermission: $requestPermission)',
          () async {
        final isManual = await LocationPreferenceService.isManual();
        if (isManual) {
          final saved =
              await LocationPreferenceService.getFastCachedActiveLocation();
          return (
            latitude: saved.latitude,
            longitude: saved.longitude,
            nameAr: saved.nameAr,
            nameEn: saved.nameEn,
            status: LocationAcquireStatus.cachedFallback,
          );
        }
        return locationService.acquireLocation(
          requestPermission: requestPermission,
        );
      });

  @override
  Future<Either<Failure, DailyPrayerSchedule>> getDailyPrayerSchedule({
    double? latitude,
    double? longitude,
    String? nameAr,
    String? nameEn,
    DateTime? date,
    int hijriDayOffset = 0,
  }) =>
      _guard('getDailyPrayerSchedule', () async {
        double lat;
        double lng;
        String locAr;
        String locEn;

        if (latitude != null && longitude != null) {
          lat = latitude;
          lng = longitude;
          locAr = nameAr ?? LocationService.defaultCairoAr;
          locEn = nameEn ?? LocationService.defaultCairoEn;
        } else {
          final cached =
              await LocationPreferenceService.getFastCachedActiveLocation();
          lat = cached.latitude;
          lng = cached.longitude;
          locAr = cached.nameAr;
          locEn = cached.nameEn;
        }

        return calculationService.calculateSchedule(
          latitude: lat,
          longitude: lng,
          locationNameAr: locAr,
          locationNameEn: locEn,
          targetDate: date,
          hijriDayOffset: hijriDayOffset,
        );
      });
}
