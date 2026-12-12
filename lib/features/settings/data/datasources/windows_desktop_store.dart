import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/windows_desktop_prefs.dart';

/// SharedPreferences store for [WindowsDesktopPrefs].
class WindowsDesktopStore {
  static const _kV3Migrated = 'win_island_v3_open_migrated';
  static const _kNavStyle = 'win_nav_style';
  static const _kIslandMode = 'win_island_mode';
  static const _kIslandPos = 'win_island_position';
  static const _kHideFullscreen = 'win_island_hide_fullscreen';
  static const _kIslandMinimized = 'win_island_minimized';
  static const _kIslandExpanded = 'win_island_expanded';
  static const _kIslandAutoOpenAzkar = 'win_island_auto_open_azkar';
  static const _kIslandShowAzkar = 'win_island_show_azkar';
  static const _kIslandShowSpotlight = 'win_island_show_spotlight';
  static const _kIslandSpotlightInterval = 'win_island_spotlight_interval';
  static const _kIslandCustomX = 'win_island_custom_x';
  static const _kIslandIdleDim = 'win_island_idle_dim';
  static const _kIslandHotkeys = 'win_island_hotkeys';
  static const _kIslandQuietUntil = 'win_island_quiet_until';
  static const _kLaunchStartup = 'win_launch_at_startup';
  static const _kMinToTray = 'win_minimize_to_tray';
  static const _kAdhanVolume = 'win_adhan_volume';

  final SharedPreferences _prefs;

  const WindowsDesktopStore(this._prefs);

  WindowsDesktopPrefs load() {
    try {
      final migrated = _prefs.getBool(_kV3Migrated) ?? false;
      final mode = migrated
          ? WindowsIslandMode.fromKey(_prefs.getString(_kIslandMode))
          : WindowsIslandMode.alwaysOpen;
      final minimized =
          migrated ? (_prefs.getBool(_kIslandMinimized) ?? false) : false;
      final expanded = migrated
          ? (_prefs.getBool(_kIslandExpanded) ??
              (mode == WindowsIslandMode.alwaysOpen))
          : true;
      if (!migrated && _prefs.containsKey(_kIslandMode)) {
        unawaited(_prefs.setBool(_kV3Migrated, true));
        unawaited(_prefs.setString(_kIslandMode, mode.key));
        unawaited(_prefs.setBool(_kIslandMinimized, false));
        unawaited(_prefs.setBool(_kIslandExpanded, true));
      }
      return WindowsDesktopPrefs(
        navStyle: WindowsNavStyle.fromKey(_prefs.getString(_kNavStyle)),
        islandMode: mode,
        islandPosition:
            WindowsIslandPosition.fromKey(_prefs.getString(_kIslandPos)),
        hideIslandInFullscreen: _prefs.getBool(_kHideFullscreen) ?? true,
        islandMinimized: minimized,
        islandExpanded: expanded,
        islandAutoOpenAzkar: _prefs.getBool(_kIslandAutoOpenAzkar) ?? true,
        islandShowAzkar: _prefs.getBool(_kIslandShowAzkar) ?? true,
        islandShowSpiritualSpotlight:
            _prefs.getBool(_kIslandShowSpotlight) ?? true,
        islandSpotlightIntervalMinutes:
            (_prefs.getInt(_kIslandSpotlightInterval) ?? 30).clamp(5, 240),
        islandCustomXRatio: _prefs.getDouble(_kIslandCustomX) ?? -1.0,
        islandIdleDimEnabled: _prefs.getBool(_kIslandIdleDim) ?? true,
        islandHotkeysEnabled: _prefs.getBool(_kIslandHotkeys) ?? true,
        islandQuietUntilEpochMs: _prefs.getInt(_kIslandQuietUntil) ?? 0,
        launchAtStartup: _prefs.getBool(_kLaunchStartup) ?? false,
        minimizeToTrayOnClose: _prefs.getBool(_kMinToTray) ?? true,
        adhanVolume: (_prefs.getDouble(_kAdhanVolume) ?? 0.85).clamp(0.1, 1.0),
      );
    } catch (e) {
      debugPrint('[WindowsDesktopStore] load failed: $e');
      return const WindowsDesktopPrefs();
    }
  }

  Future<void> save(WindowsDesktopPrefs value) async {
    try {
      await Future.wait([
        _prefs.setBool(_kV3Migrated, true),
        _prefs.setString(_kNavStyle, value.navStyle.key),
        _prefs.setString(_kIslandMode, value.islandMode.key),
        _prefs.setString(_kIslandPos, value.islandPosition.key),
        _prefs.setBool(_kHideFullscreen, value.hideIslandInFullscreen),
        _prefs.setBool(_kIslandMinimized, value.islandMinimized),
        _prefs.setBool(_kIslandExpanded, value.islandExpanded),
        _prefs.setBool(_kIslandAutoOpenAzkar, value.islandAutoOpenAzkar),
        _prefs.setBool(_kIslandShowAzkar, value.islandShowAzkar),
        _prefs.setBool(
          _kIslandShowSpotlight,
          value.islandShowSpiritualSpotlight,
        ),
        _prefs.setInt(
          _kIslandSpotlightInterval,
          value.islandSpotlightIntervalMinutes.clamp(5, 240),
        ),
        _prefs.setDouble(_kIslandCustomX, value.islandCustomXRatio),
        _prefs.setBool(_kIslandIdleDim, value.islandIdleDimEnabled),
        _prefs.setBool(_kIslandHotkeys, value.islandHotkeysEnabled),
        _prefs.setInt(_kIslandQuietUntil, value.islandQuietUntilEpochMs),
        _prefs.setBool(_kLaunchStartup, value.launchAtStartup),
        _prefs.setBool(_kMinToTray, value.minimizeToTrayOnClose),
        _prefs.setDouble(_kAdhanVolume, value.adhanVolume.clamp(0.1, 1.0)),
      ]);
    } catch (e) {
      debugPrint('[WindowsDesktopStore] save failed: $e');
    }
  }
}
