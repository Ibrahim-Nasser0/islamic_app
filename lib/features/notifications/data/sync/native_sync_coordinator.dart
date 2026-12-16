import 'package:flutter/widgets.dart';

import '../../../../core/database/daos/tasbeeh_dao.dart';
import '../../../../core/database/daos/worship_stats_dao.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/routes/routes.dart';
import '../../../azkar/data/datasources/azkar_local_data_source.dart';
import '../../../worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../domain/entities/native_sync_records.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';
import '../../domain/services/post_prayer_schedule_calculator.dart';

/// Synchronizes native lockscreen/overlay Azkar, Salawat, & Post-Prayer check-ins with Flutter.
class NativeSyncCoordinator {
  final AlarmPlatformGateway _gateway;
  final AzkarLocalDataSource _azkarLocalDataSource;
  final TasbeehDao? _tasbeehDao;
  final DailySalawatCubit? _dailySalawatCubit;
  final WorshipStatsDao? _worshipStatsDao;
  final WorshipCheckinCubit? _worshipCheckinCubit;
  VoidCallback? _onAdhanStarted;

  NativeSyncCoordinator({
    required AlarmPlatformGateway gateway,
    required AzkarLocalDataSource azkarLocalDataSource,
    TasbeehDao? tasbeehDao,
    DailySalawatCubit? dailySalawatCubit,
    WorshipStatsDao? worshipStatsDao,
    WorshipCheckinCubit? worshipCheckinCubit,
  })  : _gateway = gateway,
        _azkarLocalDataSource = azkarLocalDataSource,
        _tasbeehDao = tasbeehDao,
        _dailySalawatCubit = dailySalawatCubit,
        _worshipStatsDao = worshipStatsDao,
        _worshipCheckinCubit = worshipCheckinCubit;

  void setAdhanStartedHandler(VoidCallback? callback) =>
      _onAdhanStarted = callback;

  void bindForegroundRouteHandler() {
    _gateway.setNativeRouteListener(
      (route, args) async {
        await syncPendingDhikrUpdates();
        navigateToNativeRoute(route, args);
      },
      onAdhanStarted: () => _onAdhanStarted?.call(),
    );
  }

  Future<void> syncPendingDhikrUpdates() async {
    final updates = await _gateway.consumeNativeDhikrUpdates();
    for (final entry in updates) {
      await _azkarLocalDataSource.updateDhikrCount(
        entry.categoryId,
        entry.dhikrId,
        entry.remaining,
      );
    }

    final salawatDelta = await _gateway.consumeSalawatCount();
    if (salawatDelta > 0) {
      final key = PostPrayerScheduleCalculator.formatDateKey(DateTime.now());
      await _tasbeehDao?.recordDailyLog(
        dateKey: key,
        tasbeehDelta: salawatDelta,
      );
      await _dailySalawatCubit?.increment(
        delta: salawatDelta,
        recordToTasbeehLog: false,
      );
    }

    final checkins = await _gateway.consumePrayerCheckins();
    if (checkins.isNotEmpty) {
      for (final item in checkins) {
        final type = PostPrayerScheduleCalculator.parsePrayerKey(item.prayerKey);
        if (type != null) {
          await _worshipStatsDao?.setPrayerDone(item.dateKey, type, true);
        }
      }
      await _worshipCheckinCubit?.loadToday();
    }
  }

  Future<NativeLaunchRoute?> consumeInitialLaunchRoute() async {
    await syncPendingDhikrUpdates();
    return _gateway.consumePendingLaunchRoute();
  }

  void navigateToNativeRoute(String route, Map<String, dynamic>? args) {
    final nav = AppRouter.navigatorKey.currentState;
    if (nav == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route == Routes.home) {
        nav.popUntil((r) => r.isFirst);
      } else {
        nav.pushNamed(route, arguments: args);
      }
    });
  }
}
