import 'package:equatable/equatable.dart';

/// Desktop navigation placement preference on Windows.
enum WindowsNavStyle {
  /// Automatically adapts by viewport width (<600 bottom, 600–1023 rail, >=1024 top bar).
  auto('auto'),
  topBar('top_bar'),
  sideRail('side_rail');

  final String key;
  const WindowsNavStyle(this.key);

  static WindowsNavStyle fromKey(String? raw) =>
      values.firstWhere((e) => e.key == raw, orElse: () => auto);
}

/// Display policy for the native Win32/Direct2D Dynamic Island overlay.
enum WindowsIslandMode {
  alwaysOpen('always_open'),
  alwaysCompact('always_compact'),
  alertsOnly('alerts_only'),
  off('off');

  final String key;
  const WindowsIslandMode(this.key);

  static WindowsIslandMode fromKey(String? raw) =>
      values.firstWhere((e) => e.key == raw, orElse: () => alwaysOpen);
}

/// Horizontal anchor for the Dynamic Island capsule on the primary monitor.
enum WindowsIslandPosition {
  topCenter('top_center'),
  topRight('top_right'),
  topLeft('top_left');

  final String key;
  const WindowsIslandPosition(this.key);

  static WindowsIslandPosition fromKey(String? raw) =>
      values.firstWhere((e) => e.key == raw, orElse: () => topCenter);
}

/// Immutable preferences for Noorak Windows desktop experience.
class WindowsDesktopPrefs extends Equatable {
  final WindowsNavStyle navStyle;
  final WindowsIslandMode islandMode;
  final WindowsIslandPosition islandPosition;
  final bool hideIslandInFullscreen;
  final bool islandMinimized;
  final bool islandExpanded;
  final bool islandAutoOpenAzkar;
  final bool islandShowAzkar;
  final bool islandShowSpiritualSpotlight;
  final int islandSpotlightIntervalMinutes;
  final double islandCustomXRatio;
  final bool islandIdleDimEnabled;
  final bool islandHotkeysEnabled;
  final int islandQuietUntilEpochMs;
  final bool launchAtStartup;
  final bool minimizeToTrayOnClose;
  final double adhanVolume;

  const WindowsDesktopPrefs({
    this.navStyle = WindowsNavStyle.auto,
    this.islandMode = WindowsIslandMode.alwaysOpen,
    this.islandPosition = WindowsIslandPosition.topCenter,
    this.hideIslandInFullscreen = true,
    this.islandMinimized = false,
    this.islandExpanded = true,
    this.islandAutoOpenAzkar = true,
    this.islandShowAzkar = true,
    this.islandShowSpiritualSpotlight = true,
    this.islandSpotlightIntervalMinutes = 30,
    this.islandCustomXRatio = -1.0,
    this.islandIdleDimEnabled = true,
    this.islandHotkeysEnabled = true,
    this.islandQuietUntilEpochMs = 0,
    this.launchAtStartup = false,
    this.minimizeToTrayOnClose = true,
    this.adhanVolume = 0.85,
  });

  WindowsDesktopPrefs copyWith({
    WindowsNavStyle? navStyle,
    WindowsIslandMode? islandMode,
    WindowsIslandPosition? islandPosition,
    bool? hideIslandInFullscreen,
    bool? islandMinimized,
    bool? islandExpanded,
    bool? islandAutoOpenAzkar,
    bool? islandShowAzkar,
    bool? islandShowSpiritualSpotlight,
    int? islandSpotlightIntervalMinutes,
    double? islandCustomXRatio,
    bool? islandIdleDimEnabled,
    bool? islandHotkeysEnabled,
    int? islandQuietUntilEpochMs,
    bool? launchAtStartup,
    bool? minimizeToTrayOnClose,
    double? adhanVolume,
  }) {
    return WindowsDesktopPrefs(
      navStyle: navStyle ?? this.navStyle,
      islandMode: islandMode ?? this.islandMode,
      islandPosition: islandPosition ?? this.islandPosition,
      hideIslandInFullscreen:
          hideIslandInFullscreen ?? this.hideIslandInFullscreen,
      islandMinimized: islandMinimized ?? this.islandMinimized,
      islandExpanded: islandExpanded ?? this.islandExpanded,
      islandAutoOpenAzkar: islandAutoOpenAzkar ?? this.islandAutoOpenAzkar,
      islandShowAzkar: islandShowAzkar ?? this.islandShowAzkar,
      islandShowSpiritualSpotlight:
          islandShowSpiritualSpotlight ?? this.islandShowSpiritualSpotlight,
      islandSpotlightIntervalMinutes: (islandSpotlightIntervalMinutes ??
              this.islandSpotlightIntervalMinutes)
          .clamp(5, 240),
      islandCustomXRatio: (islandCustomXRatio ?? this.islandCustomXRatio) < 0
          ? -1.0
          : (islandCustomXRatio ?? this.islandCustomXRatio).clamp(0.0, 1.0),
      islandIdleDimEnabled: islandIdleDimEnabled ?? this.islandIdleDimEnabled,
      islandHotkeysEnabled: islandHotkeysEnabled ?? this.islandHotkeysEnabled,
      islandQuietUntilEpochMs:
          islandQuietUntilEpochMs ?? this.islandQuietUntilEpochMs,
      launchAtStartup: launchAtStartup ?? this.launchAtStartup,
      minimizeToTrayOnClose:
          minimizeToTrayOnClose ?? this.minimizeToTrayOnClose,
      adhanVolume: (adhanVolume ?? this.adhanVolume).clamp(0.1, 1.0),
    );
  }

  @override
  List<Object?> get props => [
        navStyle,
        islandMode,
        islandPosition,
        hideIslandInFullscreen,
        islandMinimized,
        islandExpanded,
        islandAutoOpenAzkar,
        islandShowAzkar,
        islandShowSpiritualSpotlight,
        islandSpotlightIntervalMinutes,
        islandCustomXRatio,
        islandIdleDimEnabled,
        islandHotkeysEnabled,
        islandQuietUntilEpochMs,
        launchAtStartup,
        minimizeToTrayOnClose,
        adhanVolume,
      ];
}
