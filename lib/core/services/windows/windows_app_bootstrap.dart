import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../features/notifications/data/datasources/local_notifications_service.dart';
import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../../features/worship_stats/domain/repositories/worship_stats_repository.dart';
import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'windows_desktop_cubit.dart';
import 'windows_shell_service.dart';

/// Bootstraps Windows desktop window chrome, System Tray, Island bridge, and alarm callbacks.
class WindowsAppBootstrap {
  const WindowsAppBootstrap._();

  static Future<void> initializeBeforeRunApp(GetIt sl) async {
    if (!Platform.isWindows) return;
    try {
      await sl<WindowsShellService>().initWindow();
      _bindRuntimeAndIsland(sl);
    } catch (e) {
      debugPrint('[WindowsAppBootstrap] initializeBeforeRunApp error: $e');
    }
  }

  static void _bindRuntimeAndIsland(GetIt sl) {
    final runtime = sl<WindowsAlarmRuntime>();
    final island = sl<WindowsIslandBridge>();
    final shell = sl<WindowsShellService>();
    final localNotifs = sl<LocalNotificationsService>();

    runtime.configureCallbacks(
      toastInvoker: ({
        required int id,
        required String title,
        required String body,
        String? payload,
        actions = const [],
        scenario,
      }) =>
          localNotifs.showWindowsToast(
        id: id,
        title: title,
        body: body,
        payload: payload,
        actions: actions,
        scenario: scenario,
      ),
      onAdhanStarted: () => unawaited(shell.rebuildTrayMenu()),
      onTrayTooltipChanged: (tip) => unawaited(shell.updateTooltip(tip)),
      onOpenApp: () => unawaited(shell.showAndFocusWindow()),
      onSalawatAction: () async {
        if (sl.isRegistered<DailySalawatCubit>()) {
          await sl<DailySalawatCubit>().increment();
        }
      },
      onPrayerCheckinAction: (dateKey, type) async {
        if (sl.isRegistered<WorshipStatsRepository>()) {
          await sl<WorshipStatsRepository>().setPrayerDone(dateKey, type, true);
        }
        if (sl.isRegistered<WorshipCheckinCubit>()) {
          await sl<WorshipCheckinCubit>().loadToday();
        }
      },
    );

    island.bindCallbacks(
      onAction: runtime.handleIslandAction,
      onSystemResume: () => unawaited(runtime.resyncAfterSystemWake()),
    );
  }

  /// Syncs the native Direct2D Island theme & reading direction with Flutter's active context.
  static void syncThemeAndLocale(
    GetIt sl, {
    required ThemeMode themeMode,
    required Locale locale,
    required Brightness platformBrightness,
  }) {
    if (!Platform.isWindows || !sl.isRegistered<WindowsDesktopCubit>()) return;
    final isDark = themeMode == ThemeMode.dark ||
        (themeMode == ThemeMode.system && platformBrightness == Brightness.dark);
    final isRtl = locale.languageCode == 'ar';
    unawaited(
      sl<WindowsDesktopCubit>().syncVisualContext(
        isDarkTheme: isDark,
        isRtl: isRtl,
      ),
    );
  }

  /// Computes a crisp, un-inflated ScreenUtil design size for Windows desktop viewports.
  static Size designSizeFor(Size viewport) {
    if (Platform.isWindows && viewport.width >= 760) {
      return Size(viewport.width, viewport.height);
    }
    if (viewport.width > 450) {
      return Size(viewport.width / 1.15, viewport.height / 1.15);
    }
    return const Size(375, 812);
  }
}
