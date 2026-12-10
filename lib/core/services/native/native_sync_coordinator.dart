import 'package:flutter/widgets.dart';
import '../../database/daos/tasbeeh_dao.dart';
import '../../routes/app_router.dart';
import '../../routes/routes.dart';
import '../../../features/azkar/data/datasources/azkar_local_data_source.dart';
import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import 'native_alarm_bridge_service.dart';

/// Synchronizes native lockscreen Azkar/Salawat updates and deep-link navigation with Flutter.
class NativeSyncCoordinator {
  final NativeAlarmBridgeService _bridge;
  final AzkarLocalDataSource _azkarLocalDataSource;
  final TasbeehDao? _tasbeehDao;
  final DailySalawatCubit? _dailySalawatCubit;
  VoidCallback? _onAdhanStarted;

  NativeSyncCoordinator({
    required NativeAlarmBridgeService bridge,
    required AzkarLocalDataSource azkarLocalDataSource,
    TasbeehDao? tasbeehDao,
    DailySalawatCubit? dailySalawatCubit,
  })  : _bridge = bridge,
        _azkarLocalDataSource = azkarLocalDataSource,
        _tasbeehDao = tasbeehDao,
        _dailySalawatCubit = dailySalawatCubit;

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
        await _azkarLocalDataSource.updateDhikrCount(
          categoryId,
          dhikrId,
          remaining,
        );
      }
    }
    final salawatDelta = await _bridge.consumeSalawatCount();
    if (salawatDelta > 0) {
      final now = DateTime.now();
      final key =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
      await _tasbeehDao?.recordDailyLog(
        dateKey: key,
        tasbeehDelta: salawatDelta,
      );
      await _dailySalawatCubit?.increment(
        delta: salawatDelta,
        recordToTasbeehLog: false,
      );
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
