import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../features/hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../features/notifications/data/datasources/local_notifications_service.dart';
import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../../features/quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../features/worship_stats/domain/repositories/worship_stats_repository.dart';
import '../../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'windows_desktop_cubit.dart';
import 'windows_island_content_provider.dart';
import 'windows_pro_island_binder.dart';
import 'windows_shell_service.dart';

/// Bootstraps Windows desktop window chrome, System Tray, Island bridge, and alarm callbacks.
class WindowsAppBootstrap {
  const WindowsAppBootstrap._();

  static final ValueNotifier<bool> mainWindowVisible = ValueNotifier<bool>(true);
  static StreamSubscription<dynamic>? _azkarSub;
  static bool? _lastSyncedDark;
  static bool? _lastSyncedRtl;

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
      azkarSnapshotProvider: ({required bool isAr}) =>
          WindowsIslandContentProvider.buildAzkarSnapshot(sl, isAr: isAr),
      spiritualCardProvider: ({required bool preferHadith, required bool isAr}) =>
          WindowsIslandContentProvider.buildSpiritualCard(
        sl,
        preferHadith: preferHadith,
        isAr: isAr,
      ),
      onDhikrCountStepAction: () async {
        if (sl.isRegistered<TimedAzkarCubit>()) {
          await sl<TimedAzkarCubit>().decrementActiveDhikr();
        }
      },
      onWirdMarkDoneAction: () async {
        if (sl.isRegistered<DailyWirdCubit>()) {
          await sl<DailyWirdCubit>().markCompleted();
        }
      },
      onHadithNextAction: () async {
        if (sl.isRegistered<DailyHadithCubit>()) {
          await sl<DailyHadithCubit>().shuffleHadith();
        }
      },
      onToggleMiniAction: (minimized) async {
        if (sl.isRegistered<WindowsDesktopCubit>()) {
          await sl<WindowsDesktopCubit>().setIslandMinimized(
            minimized,
            pushConfig: false,
          );
        }
      },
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

    if (sl.isRegistered<TimedAzkarCubit>()) {
      unawaited(_azkarSub?.cancel());
      _azkarSub = sl<TimedAzkarCubit>().stream.listen((_) {
        runtime.refreshCompactStatus();
      });
    }
    WindowsProIslandBinder.bind(
      sl: sl,
      runtime: runtime,
      island: island,
      shell: shell,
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
    if (_lastSyncedDark == isDark && _lastSyncedRtl == isRtl) return;
    _lastSyncedDark = isDark;
    _lastSyncedRtl = isRtl;
    unawaited(
      sl<WindowsDesktopCubit>().syncVisualContext(
        isDarkTheme: isDark,
        isRtl: isRtl,
      ),
    );
  }

  /// Suspends Flutter tickers when the main Windows shell window is hidden to Tray or minimized.
  static Widget wrapDesktopTickerGate(Widget child) {
    if (!Platform.isWindows) return child;
    return ValueListenableBuilder<bool>(
      valueListenable: mainWindowVisible,
      builder: (_, visible, inner) => TickerMode(enabled: visible, child: inner!),
      child: child,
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
