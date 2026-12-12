import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../settings/domain/entities/windows_desktop_prefs.dart';
import 'windows_island_compact_payload.dart';

/// Callback triggered when the user clicks an action button on the native Windows Island.
typedef IslandActionCallback = Future<void> Function(
  String actionId,
  Map<String, dynamic> payload,
);

/// MethodChannel bridge to the native Win32/Direct2D `NoorakIslandWindow`.
class WindowsIslandBridge {
  static const MethodChannel channel =
      MethodChannel('com.ibrahimnasser.noorak/windows_island');

  final bool? _windowsOverride;
  IslandActionCallback? _onAction;
  VoidCallback? _onSystemResume;

  WindowsIslandBridge({bool? windowsOverride})
      : _windowsOverride = windowsOverride;

  bool get isWindows => _windowsOverride ?? Platform.isWindows;

  /// Registers listener for Island button clicks and `WM_POWERBROADCAST` system resume events.
  void bindCallbacks({
    required IslandActionCallback onAction,
    VoidCallback? onSystemResume,
  }) {
    _onAction = onAction;
    _onSystemResume = onSystemResume;
    if (!isWindows) return;
    channel.setMethodCallHandler((call) async {
      try {
        if (call.method == 'onIslandAction' && call.arguments is Map) {
          final map = Map<String, dynamic>.from(call.arguments as Map);
          final actionId = map['action']?.toString() ?? '';
          await _onAction?.call(actionId, map);
        } else if (call.method == 'onSystemResume') {
          _onSystemResume?.call();
        }
      } catch (e) {
        debugPrint('[WindowsIslandBridge] callback error (${call.method}): $e');
      }
    });
  }

  Future<void> configure({
    required WindowsDesktopPrefs prefs,
    required bool isDarkTheme,
    required bool isRtl,
  }) async {
    await _invoke('configure', {
      'mode': prefs.islandMode.key,
      'position': prefs.islandPosition.key,
      'customXRatio': prefs.islandCustomXRatio,
      'hideInFullscreen': prefs.hideIslandInFullscreen,
      'idleDimEnabled': prefs.islandIdleDimEnabled,
      'hotkeysEnabled': prefs.islandHotkeysEnabled,
      'isDark': isDarkTheme,
      'isRtl': isRtl,
      'isMinimized': prefs.islandMinimized,
      'isExpanded': prefs.islandExpanded,
      'autoOpenAzkar': prefs.islandAutoOpenAzkar,
    });
  }

  Future<void> updateCompact({
    required String prayerName,
    required String countdownText,
    required String timeText,
    required double progress,
    required String openAppLabel,
    required String salawatLabel,
    bool azkarActive = false,
    String azkarHeader = '',
    String azkarText = '',
    String compactAzkarSnippet = '',
    String azkarActionLabel = '',
    double azkarProgress = 0.0,
    WindowsIslandCompactExtras extras = const WindowsIslandCompactExtras(),
  }) async {
    await _invoke('updateCompact', {
      'prayerName': prayerName,
      'countdown': countdownText,
      'timeText': timeText,
      'progress': progress.clamp(0.0, 1.0),
      'openAppLabel': openAppLabel,
      'salawatLabel': salawatLabel,
      'azkarActive': azkarActive,
      'azkarHeader': azkarHeader,
      'azkarText': azkarText,
      'compactAzkarSnippet': compactAzkarSnippet,
      'azkarActionLabel': azkarActionLabel,
      'azkarProgress': azkarProgress.clamp(0.0, 1.0),
      ...extras.toChannelMap(),
    });
  }

  Future<void> showAlert({
    required String alertType,
    required String title,
    required String subtitle,
    String primaryActionId = '',
    String primaryLabel = '',
    String secondaryActionId = '',
    String secondaryLabel = '',
    int autoDismissMs = 10000,
    Map<String, String> meta = const {},
  }) async {
    await _invoke('showAlert', {
      'alertType': alertType,
      'title': title,
      'subtitle': subtitle,
      'primaryAction': primaryActionId,
      'primaryLabel': primaryLabel,
      'secondaryAction': secondaryActionId,
      'secondaryLabel': secondaryLabel,
      'autoDismissMs': autoDismissMs,
      ...meta,
    });
  }

  Future<void> dismissAlert() => _invoke('dismissAlert');

  Future<void> hide() => _invoke('hide');

  Future<void> _invoke(String method, [Map<String, dynamic>? args]) async {
    if (!isWindows) return;
    try {
      await channel.invokeMethod<void>(method, args);
    } catch (e) {
      // Non-critical: native runner may not be attached during headless tests
      debugPrint('[WindowsIslandBridge] $method skipped: $e');
    }
  }
}
