import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../domain/entities/alarm_coverage_status.dart';
import '../../domain/entities/native_sync_records.dart';
import '../../domain/entities/notification_reliability.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';

/// Android Kotlin & iOS Swift MethodChannel implementation of [AlarmPlatformGateway].
class MobileAlarmChannelGateway implements AlarmPlatformGateway {
  static const MethodChannel channel =
      MethodChannel('com.example.islamic_app/native_alarms');

  final bool? _platformSupportedOverride;

  const MobileAlarmChannelGateway({bool? platformSupportedOverride})
      : _platformSupportedOverride = platformSupportedOverride;

  @override
  bool get isSupportedPlatform =>
      _platformSupportedOverride ?? (Platform.isAndroid || Platform.isIOS);

  @override
  void setNativeRouteListener(
    Future<void> Function(String route, Map<String, dynamic>? args) onRoute, {
    void Function()? onAdhanStarted,
  }) {
    channel.setMethodCallHandler((call) async {
      if (call.method == 'adhanStarted') {
        onAdhanStarted?.call();
        return;
      }
      if (call.method != 'openRoute' || call.arguments is! Map) return;
      final parsed = NativeLaunchRoute.tryFromMap(call.arguments as Map);
      if (parsed != null) await onRoute(parsed.route, parsed.args);
    });
  }

  @override
  Future<bool> syncPrayerSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncPrayerSchedule', payload);

  @override
  Future<bool> syncAzkarSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncAzkarSchedule', payload);

  @override
  Future<bool> syncSalawatSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncSalawatSchedule', payload);

  @override
  Future<bool> syncSeasonalAudioSchedule(Map<String, dynamic> payload) =>
      _invokeBool('syncSeasonalAudioSchedule', payload);

  @override
  Future<void> cancelAllPrayerAlarms() => _invokeVoid('cancelPrayerAlarms');

  @override
  Future<void> cancelAllAzkarAlarms() => _invokeVoid('cancelAzkarAlarms');

  @override
  Future<int> consumeSalawatCount() async {
    if (!isSupportedPlatform) return 0;
    try {
      return await channel.invokeMethod<int>('consumeSalawatCount') ?? 0;
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] consumeSalawatCount error: $e');
      return 0;
    }
  }

  @override
  Future<List<NativePrayerCheckin>> consumePrayerCheckins() =>
      _invokeMappedList('consumePrayerCheckins', NativePrayerCheckin.tryFromMap);

  @override
  Future<List<NativeDhikrUpdate>> consumeNativeDhikrUpdates() =>
      _invokeMappedList('consumeDhikrUpdates', NativeDhikrUpdate.tryFromMap);

  @override
  Future<NativeLaunchRoute?> consumePendingLaunchRoute() async {
    if (!isSupportedPlatform) return null;
    try {
      final raw = await channel.invokeMethod<dynamic>('consumePendingLaunchRoute');
      if (raw is Map) return NativeLaunchRoute.tryFromMap(raw);
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] consumePendingLaunchRoute error: $e');
    }
    return null;
  }

  @override
  Future<void> setPostPrayerSuppressed({
    required String dateKey,
    required String prayerKey,
    required bool suppressed,
  }) =>
      _invokeVoid('setPostPrayerSuppressed', {
        'dateKey': dateKey,
        'prayerKey': prayerKey,
        'suppressed': suppressed,
      });

  @override
  Future<NotificationReliability> checkReliability() async {
    if (!isSupportedPlatform) return const NotificationReliability.allGranted();
    final raw = await _invokeMap('checkReliability');
    return raw != null ? NotificationReliability.fromMap(raw) : const NotificationReliability();
  }

  @override
  Future<AlarmCoverageStatus> getAlarmCoverage() async {
    if (!isSupportedPlatform) {
      return const AlarmCoverageStatus(
        scheduledDaysAhead: 14,
        cachedDaysRemaining: 14,
        autoRenewActive: true,
        infiniteCalculation: true,
      );
    }
    final raw = await _invokeMap('getAlarmCoverage');
    return raw != null ? AlarmCoverageStatus.fromMap(raw) : const AlarmCoverageStatus();
  }

  @override
  Future<void> openNotificationSettings() => _invokeVoid('openNotificationSettings');
  @override
  Future<void> openBatterySettings() => _invokeVoid('openBatterySettings');
  @override
  Future<void> openExactAlarmSettings() => _invokeVoid('openExactAlarmSettings');
  @override
  Future<void> openFullScreenIntentSettings() => _invokeVoid('openFullScreenIntentSettings');

  @override
  Future<bool> requestNotificationPermission() async => !isSupportedPlatform
      ? true
      : _invokeBool(Platform.isIOS ? 'requestPermissions' : 'requestNotificationPermission');

  @override
  Future<bool> requestIosPermissions() async =>
      !Platform.isIOS ? true : _invokeBool('requestPermissions');

  @override
  Future<void> previewNativeAdhan(Map<String, dynamic> payload) =>
      _invokeVoid('previewNativeAdhan', payload);

  @override
  Future<void> previewNativeAzkar(Map<String, dynamic> payload) =>
      _invokeVoid('previewNativeAzkar', payload);

  Future<Map<dynamic, dynamic>?> _invokeMap(String method) async {
    try {
      final raw = await channel.invokeMethod<dynamic>(method);
      return raw is Map ? raw : null;
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] $method error: $e');
      return null;
    }
  }

  Future<List<T>> _invokeMappedList<T>(
    String method,
    T? Function(Map<dynamic, dynamic>) parser,
  ) async {
    if (!isSupportedPlatform) return const [];
    try {
      final raw = await channel.invokeMethod<dynamic>(method);
      if (raw is List) return raw.whereType<Map>().map(parser).whereType<T>().toList();
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] $method error: $e');
    }
    return const [];
  }

  Future<bool> _invokeBool(String method, [Object? args]) async {
    if (!isSupportedPlatform) return false;
    try {
      return await channel.invokeMethod<bool>(method, args) ?? false;
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] $method error: $e');
      return false;
    }
  }

  Future<void> _invokeVoid(String method, [Object? args]) async {
    if (!isSupportedPlatform) return;
    try {
      await channel.invokeMethod<void>(method, args);
    } catch (e) {
      debugPrint('[MobileAlarmChannelGateway] $method error: $e');
    }
  }
}
