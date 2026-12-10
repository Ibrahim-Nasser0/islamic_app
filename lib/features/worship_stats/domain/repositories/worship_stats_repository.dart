import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../entities/worship_dashboard_summary.dart';

abstract class WorshipStatsRepository {
  Future<Either<Failure, WorshipDashboardSummary>> getSummary({
    int windowDays = 30,
    DateTime? now,
  });

  Future<Either<Failure, Set<PrayerType>>> getCompletedPrayersForDate(
    String dateKey,
  );

  Future<Either<Failure, bool>> togglePrayer(String dateKey, PrayerType type);

  Future<Either<Failure, void>> setPrayerDone(
    String dateKey,
    PrayerType type,
    bool done,
  );

  Future<Either<Failure, bool>> toggleFasting(String dateKey);
}
