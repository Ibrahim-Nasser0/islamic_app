import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/database/daos/worship_stats_dao.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/services/native/native_alarm_bridge_service.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import '../../domain/repositories/worship_stats_repository.dart';
import 'worship_summary_calculator.dart';

class WorshipStatsRepositoryImpl implements WorshipStatsRepository {
  final WorshipStatsDao? _dao;
  final SettingsLocalDataSource? _settingsDs;
  final NativeAlarmBridgeService? _nativeBridge;
  final WorshipSummaryCalculator _calculator;

  WorshipStatsRepositoryImpl({
    WorshipStatsDao? dao,
    SettingsLocalDataSource? settingsDs,
    NativeAlarmBridgeService? nativeBridge,
    WorshipSummaryCalculator calculator = const WorshipSummaryCalculator(),
  })  : _dao = dao,
        _settingsDs = settingsDs,
        _nativeBridge = nativeBridge,
        _calculator = calculator;

  @override
  Future<Either<Failure, WorshipDashboardSummary>> getSummary({
    int windowDays = 30,
    DateTime? now,
  }) async {
    try {
      final ref = now ?? DateTime.now();
      final dao = _dao;
      if (dao == null) {
        return Right(
          _calculator.compute(
            now: ref,
            windowDays: windowDays,
            prayerLogs: const [],
            tasbeehLogs: const [],
            settingsDs: _settingsDs,
          ),
        );
      }
      final prayerLogs = await dao.getRecentPrayerLogs(limit: 90);
      final tasbeehLogs = await dao.getRecentTasbeehLogs(limit: 90);
      final readingState = await dao.getReadingState();
      return Right(
        _calculator.compute(
          now: ref,
          windowDays: windowDays,
          prayerLogs: prayerLogs,
          tasbeehLogs: tasbeehLogs,
          readingState: readingState,
          settingsDs: _settingsDs,
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('[WorshipStatsRepository] getSummary error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to load worship statistics'));
    }
  }

  @override
  Future<Either<Failure, Set<PrayerType>>> getCompletedPrayersForDate(
    String dateKey,
  ) async {
    try {
      final dao = _dao;
      if (dao == null) return const Right({});
      final row = await dao.getPrayerLogForDate(dateKey);
      return Right(WorshipSummaryCalculator.extractPrayers(row));
    } catch (e, stackTrace) {
      debugPrint('[WorshipStatsRepository] getCompletedPrayers error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to read prayer log'));
    }
  }

  @override
  Future<Either<Failure, bool>> togglePrayer(
    String dateKey,
    PrayerType type,
  ) async {
    try {
      final dao = _dao;
      if (dao == null) return const Right(false);
      final next = await dao.togglePrayer(dateKey, type);
      await _nativeBridge?.setPostPrayerSuppressed(
        dateKey: dateKey,
        prayerKey: type.name,
        suppressed: next,
      );
      return Right(next);
    } catch (e, stackTrace) {
      debugPrint('[WorshipStatsRepository] togglePrayer error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to update prayer log'));
    }
  }

  @override
  Future<Either<Failure, void>> setPrayerDone(
    String dateKey,
    PrayerType type,
    bool done,
  ) async {
    try {
      final dao = _dao;
      if (dao == null) return const Right(null);
      await dao.setPrayerDone(dateKey, type, done);
      await _nativeBridge?.setPostPrayerSuppressed(
        dateKey: dateKey,
        prayerKey: type.name,
        suppressed: done,
      );
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[WorshipStatsRepository] setPrayerDone error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to set prayer check-in'));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleFasting(String dateKey) async {
    try {
      final dao = _dao;
      if (dao == null) return const Right(false);
      return Right(await dao.toggleFasting(dateKey));
    } catch (e, stackTrace) {
      debugPrint('[WorshipStatsRepository] toggleFasting error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to update fasting log'));
    }
  }
}
