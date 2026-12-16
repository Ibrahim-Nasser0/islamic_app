import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:launch_at_startup/launch_at_startup.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../../features/settings/domain/entities/windows_desktop_prefs.dart';
import 'windows_app_bootstrap.dart';
import 'windows_desktop_cubit.dart';

/// Coordinates Windows desktop window chrome, System Tray icon/menu, and clean shutdown.
class WindowsShellService with WindowListener, TrayListener {
  final WindowsDesktopCubit _desktopCubit;
  final WindowsAlarmRuntime _runtime;
  final WindowsIslandBridge _island;
  bool _initialized = false;
  String _currentTooltip = 'Noorak Beta — نُورَك';

  WindowsShellService({
    required WindowsDesktopCubit desktopCubit,
    required WindowsAlarmRuntime runtime,
    required WindowsIslandBridge island,
  })  : _desktopCubit = desktopCubit,
        _runtime = runtime,
        _island = island;

  Future<void> initWindow() async {
    if (!Platform.isWindows || _initialized) return;
    _initialized = true;
    try {
      await windowManager.ensureInitialized();
      const options = WindowOptions(
        size: Size(1180, 760),
        minimumSize: Size(900, 640),
        center: true,
        backgroundColor: Color(0xFF0A1D18),
        titleBarStyle: TitleBarStyle.hidden,
        title: 'Noorak Beta',
      );
      await windowManager.waitUntilReadyToShow(options, () async {
        await windowManager.setPreventClose(true);
        await windowManager.show();
        await windowManager.focus();
      });
      windowManager.addListener(this);

      launchAtStartup.setup(
        appName: 'Noorak',
        appPath: Platform.resolvedExecutable,
      );
      await _initTray();
    } catch (e) {
      debugPrint('[WindowsShellService] initWindow failed: $e');
    }
  }

  Future<void> _initTray() async {
    try {
      trayManager.addListener(this);
      await trayManager.setIcon('assets/images/app_icon.ico');
      await trayManager.setToolTip(_currentTooltip);
      await rebuildTrayMenu();
    } catch (e) {
      debugPrint('[WindowsShellService] _initTray failed: $e');
    }
  }

  Future<void> updateTooltip(String tooltip) async {
    if (_currentTooltip == tooltip) return;
    _currentTooltip = tooltip;
    if (!Platform.isWindows) return;
    try {
      await trayManager.setToolTip(tooltip);
    } catch (e) {
      debugPrint('[WindowsShellService] updateTooltip failed: $e');
    }
  }

  Future<void> rebuildTrayMenu() async {
    if (!Platform.isWindows) return;
    try {
      final isIslandOn = _desktopCubit.state.islandMode != WindowsIslandMode.off;
      final isQuiet = _desktopCubit.state.islandQuietUntilEpochMs >
          DateTime.now().millisecondsSinceEpoch;
      final items = <MenuItem>[
        MenuItem(key: 'header', label: _currentTooltip, disabled: true),
        MenuItem.separator(),
        if (_runtime.isAudioPlaying)
          MenuItem(key: 'stop_adhan', label: 'إيقاف الأذان / Stop Adhan'),
        MenuItem(key: 'show_hide', label: 'إظهار / إخفاء نُورَك'),
        MenuItem(
          key: 'toggle_quiet',
          label: isQuiet
              ? 'إلغاء وضع الاجتماع / Resume Alerts'
              : 'وضع هدوء ساعة (اجتماع) / Quiet 1h',
        ),
        MenuItem(
          key: 'toggle_island',
          label: isIslandOn
              ? 'إخفاء الجزيرة العلوية / Hide Island'
              : 'إظهار الجزيرة العلوية / Show Island',
        ),
        if (_desktopCubit.state.islandCustomXRatio >= 0)
          MenuItem(key: 'recenter_island', label: 'توسيط الجزيرة / Center Island'),
        MenuItem.separator(),
        MenuItem(key: 'exit', label: 'خروج نهائي / Exit'),
      ];
      await trayManager.setContextMenu(Menu(items: items));
    } catch (e) {
      debugPrint('[WindowsShellService] rebuildTrayMenu failed: $e');
    }
  }

  Future<void> showAndFocusWindow() async {
    if (!Platform.isWindows) return;
    try {
      WindowsAppBootstrap.mainWindowVisible.value = true;
      if (await windowManager.isMinimized()) await windowManager.restore();
      await windowManager.show();
      await windowManager.focus();
    } catch (e) {
      debugPrint('[WindowsShellService] showAndFocusWindow failed: $e');
    }
  }

  Future<void> exitApplication() async {
    if (!Platform.isWindows) return;
    try {
      await _runtime.dispose();
      await _island.hide();
      await trayManager.destroy();
      windowManager.removeListener(this);
      trayManager.removeListener(this);
      await windowManager.setPreventClose(false);
      await windowManager.close();
    } catch (e) {
      debugPrint('[WindowsShellService] exitApplication failed: $e');
    }
  }

  @override
  void onWindowMinimize() => WindowsAppBootstrap.mainWindowVisible.value = false;

  @override
  void onWindowRestore() => WindowsAppBootstrap.mainWindowVisible.value = true;

  @override
  void onWindowClose() async {
    if (_desktopCubit.state.minimizeToTrayOnClose) {
      WindowsAppBootstrap.mainWindowVisible.value = false;
      await windowManager.hide();
    } else {
      await exitApplication();
    }
  }

  @override
  void onTrayIconMouseDown() => unawaited(showAndFocusWindow());

  @override
  void onTrayIconRightMouseDown() => unawaited(trayManager.popUpContextMenu());

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case 'stop_adhan':
        unawaited(_runtime.stopAudio().then((_) => rebuildTrayMenu()));
      case 'show_hide':
        unawaited(_toggleWindowVisible());
      case 'toggle_quiet':
        unawaited(_runtime.handleIslandAction('dnd_toggle', const {}).then((_) => rebuildTrayMenu()));
      case 'recenter_island':
        unawaited(_desktopCubit.resetCustomPosition().then((_) => rebuildTrayMenu()));
      case 'toggle_island':
        unawaited(_desktopCubit.toggleIslandVisibility().then((_) => rebuildTrayMenu()));
      case 'exit':
        unawaited(exitApplication());
    }
  }

  Future<void> _toggleWindowVisible() async {
    try {
      if (await windowManager.isVisible()) {
        WindowsAppBootstrap.mainWindowVisible.value = false;
        await windowManager.hide();
      } else {
        await showAndFocusWindow();
      }
    } catch (e) {
      debugPrint('[WindowsShellService] _toggleWindowVisible failed: $e');
    }
  }
}
