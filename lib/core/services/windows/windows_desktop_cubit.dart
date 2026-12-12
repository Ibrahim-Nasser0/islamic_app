import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:launch_at_startup/launch_at_startup.dart';

import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../../features/settings/data/datasources/windows_desktop_store.dart';
import '../../../features/settings/domain/entities/windows_desktop_prefs.dart';

/// MVVM Cubit governing Noorak's Windows desktop preferences, Dynamic Island, & startup state.
class WindowsDesktopCubit extends Cubit<WindowsDesktopPrefs> {
  final WindowsDesktopStore _store;
  final WindowsIslandBridge _island;
  final WindowsAlarmRuntime? _runtime;
  final bool? _windowsOverride;

  bool _lastIsDark = true;
  bool _lastIsRtl = true;

  WindowsDesktopCubit({
    required WindowsDesktopStore store,
    required WindowsIslandBridge island,
    WindowsAlarmRuntime? runtime,
    bool? windowsOverride,
  })  : _store = store,
        _island = island,
        _runtime = runtime,
        _windowsOverride = windowsOverride,
        super(store.load());

  bool get isWindows => _windowsOverride ?? Platform.isWindows;
  bool get isRtl => _lastIsRtl;

  Future<void> syncVisualContext({
    required bool isDarkTheme,
    required bool isRtl,
  }) async {
    _lastIsDark = isDarkTheme;
    _lastIsRtl = isRtl;
    await _pushIslandConfig(state);
  }

  Future<void> setNavStyle(WindowsNavStyle style) =>
      _update(state.copyWith(navStyle: style));

  Future<void> setIslandMode(WindowsIslandMode mode) => _update(
        state.copyWith(
          islandMode: mode,
          islandExpanded: mode == WindowsIslandMode.alwaysOpen
              ? true
              : (mode == WindowsIslandMode.alwaysCompact
                  ? false
                  : state.islandExpanded),
          islandMinimized: (mode == WindowsIslandMode.alwaysOpen ||
                  mode == WindowsIslandMode.alwaysCompact)
              ? false
              : state.islandMinimized,
        ),
        syncIsland: true,
      );

  Future<void> setIslandPosition(WindowsIslandPosition pos) =>
      _update(state.copyWith(islandPosition: pos, islandCustomXRatio: -1.0), syncIsland: true);

  Future<void> setCustomXRatio(double xRatio) =>
      _update(state.copyWith(islandCustomXRatio: xRatio), syncIsland: false);

  Future<void> resetCustomPosition() =>
      _update(state.copyWith(islandCustomXRatio: -1.0), syncIsland: true);

  Future<void> setIdleDimEnabled(bool enabled) =>
      _update(state.copyWith(islandIdleDimEnabled: enabled), syncIsland: true);

  Future<void> setHotkeysEnabled(bool enabled) =>
      _update(state.copyWith(islandHotkeysEnabled: enabled), syncIsland: true);

  Future<void> setQuietUntilEpochMs(int epochMs) async {
    await _update(state.copyWith(islandQuietUntilEpochMs: epochMs));
    _runtime?.resyncSpiritualSpotlight();
    _runtime?.refreshCompactStatus();
  }

  Future<void> setHideInFullscreen(bool hide) =>
      _update(state.copyWith(hideIslandInFullscreen: hide), syncIsland: true);

  Future<void> setIslandMinimized(bool minimized, {bool pushConfig = true}) =>
      _update(state.copyWith(islandMinimized: minimized), syncIsland: pushConfig);

  Future<void> setIslandExpanded(bool expanded, {bool pushConfig = true}) =>
      _update(state.copyWith(islandExpanded: expanded), syncIsland: pushConfig);

  Future<void> setIslandAutoOpenAzkar(bool enabled) =>
      _update(state.copyWith(islandAutoOpenAzkar: enabled), syncIsland: true);

  Future<void> setIslandShowAzkar(bool enabled) async {
    await _update(state.copyWith(islandShowAzkar: enabled));
    _runtime?.refreshCompactStatus();
  }

  Future<void> setIslandShowSpiritualSpotlight(bool enabled) async {
    await _update(state.copyWith(islandShowSpiritualSpotlight: enabled));
    _runtime?.resyncSpiritualSpotlight();
  }

  Future<void> setIslandSpotlightIntervalMinutes(int minutes) async {
    await _update(state.copyWith(islandSpotlightIntervalMinutes: minutes));
    _runtime?.resyncSpiritualSpotlight();
  }

  Future<void> setMinimizeToTray(bool enabled) =>
      _update(state.copyWith(minimizeToTrayOnClose: enabled));

  Future<void> setAdhanVolume(double volume) async {
    final next = state.copyWith(adhanVolume: volume);
    await _update(next);
    await _runtime?.setVolume(next.adhanVolume);
  }

  Future<void> setLaunchAtStartup(bool enabled) async {
    await _update(state.copyWith(launchAtStartup: enabled));
    if (!isWindows) return;
    try {
      if (enabled) {
        await launchAtStartup.enable();
      } else {
        await launchAtStartup.disable();
      }
    } catch (e) {
      debugPrint('[WindowsDesktopCubit] launchAtStartup toggle failed: $e');
    }
  }

  Future<void> toggleIslandVisibility() {
    final next = state.islandMode == WindowsIslandMode.off
        ? WindowsIslandMode.alwaysOpen
        : WindowsIslandMode.off;
    return setIslandMode(next);
  }

  Future<void> previewIsland({required bool isAr}) async {
    if (state.islandMode == WindowsIslandMode.off) {
      await setIslandMode(WindowsIslandMode.alwaysOpen);
    }
    if (state.islandMinimized) {
      await setIslandMinimized(false);
    }
    // Prefer a live Hadith/Wird card; fall back to the Salawat preview when none is available.
    if (await _runtime?.triggerSpiritualSpotlightNow() ?? false) return;
    await _island.showAlert(
      alertType: 'salawat',
      title: isAr ? 'صلِّ على محمد ﷺ' : 'Send blessings upon the Prophet ﷺ',
      subtitle: isAr
          ? 'معاينة الجزيرة التفاعلية — نُورَك'
          : 'Noorak Dynamic Island live preview',
      primaryActionId: 'salawat_plus_one',
      primaryLabel: isAr ? 'صلّيت عليه ﷺ (+1)' : 'Done (+1)',
      secondaryActionId: 'open_app',
      secondaryLabel: isAr ? 'فتح نُورَك' : 'Open Noorak',
      autoDismissMs: 8000,
    );
  }

  Future<void> _update(
    WindowsDesktopPrefs next, {
    bool syncIsland = false,
  }) async {
    if (!isClosed) emit(next);
    await _store.save(next);
    if (syncIsland) await _pushIslandConfig(next);
  }

  Future<void> _pushIslandConfig(WindowsDesktopPrefs prefs) => _island.configure(
        prefs: prefs,
        isDarkTheme: _lastIsDark,
        isRtl: _lastIsRtl,
      );
}
