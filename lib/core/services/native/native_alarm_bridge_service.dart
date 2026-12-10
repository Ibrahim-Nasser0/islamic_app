// ignore_for_file: prefer_initializing_formals

import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'alarm_coverage_status.dart';

/// Stateless platform-channel bridge communicating with Android/iOS native alarm engines.
class NativeAlarmBridgeService {
  static const MethodChannel _channel =
      MethodChannel('com.example.islamic_app/native_alarms');

  final bool? _platformSupportedOverride;

  const NativeAlarmBridgeService({bool? platformSupportedOverride})
      : _platformSupportedOverride = platformSupportedOverride;

  bool get isSupportedPlatform =>
      _platformSupportedOverride ?? (Platform.isAndroid || Platform.isIOS);

  void setNativeRouteListener(
    Future<void> Function(String route, Map<String, dynamic>? args) onRoute, {
    VoidCallback? onAdhanStarted,
  }) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'adhanStarted') {
        onAdhanStarted?.call();
        return;
      }
      if (call.method != 'openRoute' || call.arguments is! Map) return;
      final raw = call.arguments as Map;
      final route = raw['route'] as String?;
      final argsRaw = raw['args'];
      if (route != null && route.isNotEmpty) {
        await onRoute(route, argsRaw is Map ? Map<String, dynamic>.from(argsRaw) : null);
      }
    });
  }

  Future<bool> syncPrayerSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncPrayerSchedule', payload);

  Future<bool> syncAzkarSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncAzkarSchedule', payload);

  Future<bool> syncSalawatSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncSalawatSchedule', payload);

  Future<bool> syncSeasonalAudioSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncSeasonalAudioSchedule', payload);

  Future<void> cancelAllPrayerAlarms() => _invokeVoid('cancelPrayerAlarms');

  Future<void> cancelAllAzkarAlarms() => _invokeVoid('cancelAzkarAlarms');

  Future<int> consumeSalawatCount() async {
    if (!isSupportedPlatform) return 0;
    try {
      return await _channel.invokeMethod<int>('consumeSalawatCount') ?? 0;
    } catch (e) {
      debugPrint('NativeAlarmBridgeService consumeSalawatCount error: $e');
      return 0;
    }
  }

  Future<List<Map<String, String>>> consumePrayerCheckins() async {
    if (!isSupportedPlatform) return const [];
    try {
      final raw = await _channel.invokeMethod<dynamic>('consumePrayerCheckins');
      if (raw is List) {
        return raw.whereType<Map>().map((e) => e.map((k, v) => MapEntry(k.toString(), v.toString()))).toList();
      }
    } catch (e) {
      debugPrint('NativeAlarmBridgeService consumePrayerCheckins error: $e');
    }
    return const [];
  }

  Future<void> setPostPrayerSuppressed({required String dateKey, required String prayerKey, required bool suppressed}) =>
      _invokeVoid('setPostPrayerSuppressed', {'dateKey': dateKey, 'prayerKey': prayerKey, 'suppressed': suppressed});

  Future<Map<String, dynamic>?> consumePendingLaunchRoute() async {
    if (!isSupportedPlatform) return null;
    try {
      final raw = await _channel.invokeMethod<dynamic>('consumePendingLaunchRoute');
      if (raw is Map && raw['route'] is String) {
        final argsRaw = raw['args'];
        return {
          'route': raw['route'] as String,
          'args': argsRaw is Map ? Map<String, dynamic>.from(argsRaw) : null,
        };
      }
    } catch (e) {
      debugPrint('NativeAlarmBridgeService consumePendingLaunchRoute error: $e');
    }
    return null;
  }

  Future<List<Map<String, dynamic>>> consumeNativeDhikrUpdates() async {
    if (!isSupportedPlatform) return const [];
    try {
      final raw = await _channel.invokeMethod<dynamic>('consumeDhikrUpdates');
      if (raw is List) {
        return raw.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList();
      }
    } catch (e) {
      debugPrint('NativeAlarmBridgeService consumeNativeDhikrUpdates error: $e');
    }
    return const [];
  }

  Future<Map<String, bool>> checkReliability() async {
    if (!isSupportedPlatform) {
      return const {
        'notifications': true,
        'exactAlarms': true,
        'batteryUnrestricted': true,
        'fullScreenIntent': true,
      };
    }
    try {
      final raw = await _channel.invokeMethod<dynamic>('checkReliability');
      if (raw is Map) return raw.map((k, v) => MapEntry(k.toString(), v == true));
    } catch (e) {
      debugPrint('NativeAlarmBridgeService checkReliability error: $e');
    }
    return const {
      'notifications': false,
      'exactAlarms': false,
      'batteryUnrestricted': false,
      'fullScreenIntent': false,
    };
  }

  Future<AlarmCoverageStatus> getAlarmCoverage() async {
    if (!isSupportedPlatform) {
      return const AlarmCoverageStatus(
        scheduledDaysAhead: 14,
        cachedDaysRemaining: 14,
        autoRenewActive: true,
        infiniteCalculation: true,
      );
    }
    try {
      final raw = await _channel.invokeMethod<dynamic>('getAlarmCoverage');
      if (raw is Map) return AlarmCoverageStatus.fromMap(raw);
    } catch (e) {
      debugPrint('NativeAlarmBridgeService getAlarmCoverage error: $e');
    }
    return const AlarmCoverageStatus();
  }

  Future<void> openNotificationSettings() => _invokeVoid('openNotificationSettings');
  Future<void> openBatterySettings() => _invokeVoid('openBatterySettings');
  Future<void> openExactAlarmSettings() => _invokeVoid('openExactAlarmSettings');
  Future<void> openFullScreenIntentSettings() => _invokeVoid('openFullScreenIntentSettings');

  Future<bool> requestNotificationPermission() async {
    if (!isSupportedPlatform) return true;
    final method = Platform.isIOS ? 'requestPermissions' : 'requestNotificationPermission';
    return _invokeBool(method);
  }

  Future<bool> requestIosPermissions() async {
    if (!Platform.isIOS) return true;
    return _invokeBool('requestPermissions');
  }

  Future<void> previewNativeAdhan(Map<String, dynamic> payload) =>
      _invokeVoid('previewNativeAdhan', payload);

  Future<void> previewNativeAzkar(Map<String, dynamic> payload) =>
      _invokeVoid('previewNativeAzkar', payload);

  Future<bool> _invokeBool(String method, [Object? args]) async {
    if (!isSupportedPlatform) return false;
    try {
      return await _channel.invokeMethod<bool>(method, args) ?? false;
    } catch (e) {
      debugPrint('NativeAlarmBridgeService $method error: $e');
      return false;
    }
  }

  Future<void> _invokeVoid(String method, [Object? args]) async {
    if (!isSupportedPlatform) return;
    try {
      await _channel.invokeMethod<void>(method, args);
    } catch (e) {
      debugPrint('NativeAlarmBridgeService $method error: $e');
    }
  }
}
