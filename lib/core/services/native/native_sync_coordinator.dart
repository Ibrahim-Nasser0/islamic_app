import 'package:flutter/widgets.dart';

import '../../../features/azkar/data/datasources/azkar_local_data_source.dart';
import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../database/daos/tasbeeh_dao.dart';
import '../../database/daos/worship_stats_dao.dart';
import '../../routes/app_router.dart';
import '../../routes/routes.dart';
import '../notification/post_prayer_schedule_calculator.dart';
import 'native_alarm_bridge_service.dart';

/// Synchronizes native lockscreen Azkar, Salawat, & Post-Prayer check-in updates with Flutter.
class NativeSyncCoordinator {
  final NativeAlarmBridgeService _bridge;
  final AzkarLocalDataSource _azkarLocalDataSource;
  final TasbeehDao? _tasbeehDao;
  final DailySalawatCubit? _dailySalawatCubit;
  final WorshipStatsDao? _worshipStatsDao;
  final WorshipCheckinCubit? _worshipCheckinCubit;
  VoidCallback? _onAdhanStarted;

  NativeSyncCoordinator({
    required NativeAlarmBridgeService bridge,
    required AzkarLocalDataSource azkarLocalDataSource,
    TasbeehDao? tasbeehDao,
    DailySalawatCubit? dailySalawatCubit,
    WorshipStatsDao? worshipStatsDao,
    WorshipCheckinCubit? worshipCheckinCubit,
  })  : _bridge = bridge,
        _azkarLocalDataSource = azkarLocalDataSource,
        _tasbeehDao = tasbeehDao,
        _dailySalawatCubit = dailySalawatCubit,
        _worshipStatsDao = worshipStatsDao,
        _worshipCheckinCubit = worshipCheckinCubit;

  void setAdhanStartedHandler(VoidCallback? callback) => _onAdhanStarted = callback;

  void bindForegroundRouteHandler() {
    _bridge.setNativeRouteListener(
      (route, args) async {
        await syncPendingDhikrUpdates();
        navigateToNativeRoute(route, args);
      },
      onAdhanStarted: () => _onAdhanStarted?.call(),
    );
  }

  Future<void> syncPendingDhikrUpdates() async {
    final updates = await _bridge.consumeNativeDhikrUpdates();
    for (final entry in updates) {
      final categoryId = entry['categoryId'] as String?;
      final dhikrId = entry['dhikrId'] as String?;
      final remaining = entry['remaining'] as int?;
      if (categoryId != null && dhikrId != null && remaining != null) {
        await _azkarLocalDataSource.updateDhikrCount(categoryId, dhikrId, remaining);
      }
    }
    final salawatDelta = await _bridge.consumeSalawatCount();
    if (salawatDelta > 0) {
      final key = PostPrayerScheduleCalculator.formatDateKey(DateTime.now());
      await _tasbeehDao?.recordDailyLog(dateKey: key, tasbeehDelta: salawatDelta);
      await _dailySalawatCubit?.increment(delta: salawatDelta, recordToTasbeehLog: false);
    }
    final checkins = await _bridge.consumePrayerCheckins();
    if (checkins.isNotEmpty) {
      for (final item in checkins) {
        final dateKey = item['dateKey'];
        final type = PostPrayerScheduleCalculator.parsePrayerKey(item['prayerKey']);
        if (dateKey != null && dateKey.isNotEmpty && type != null) {
          await _worshipStatsDao?.setPrayerDone(dateKey, type, true);
        }
      }
      await _worshipCheckinCubit?.loadToday();
    }
  }

  Future<Map<String, dynamic>?> consumeInitialLaunchRoute() async {
    await syncPendingDhikrUpdates();
    return _bridge.consumePendingLaunchRoute();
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
