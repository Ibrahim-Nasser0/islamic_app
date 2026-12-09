import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../data/datasources/location_service.dart';
import '../entities/daily_prayer_schedule.dart';

/// Contract for Prayer Times repository returning typed [Failure] outcomes.
abstract class PrayerRepository {
  /// Computes and returns the complete prayer schedule for a given date and coordinates.
  Future<Either<Failure, DailyPrayerSchedule>> getDailyPrayerSchedule({
    double? latitude,
    double? longitude,
    String? nameAr,
    String? nameEn,
    DateTime? date,
    int hijriDayOffset = 0,
  });

  /// Detects user's live GPS coordinates with multi-stage caching & status reporting.
  Future<Either<Failure, LocationAcquireResult>> detectCurrentLocation({
    bool requestPermission = true,
  });
}
