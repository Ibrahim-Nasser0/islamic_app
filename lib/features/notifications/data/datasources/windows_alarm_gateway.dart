import 'dart:io';

import '../../domain/entities/alarm_coverage_status.dart';
import '../../domain/entities/native_sync_records.dart';
import '../../domain/entities/notification_reliability.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';
import 'windows_alarm_runtime.dart';

/// Windows implementation of [AlarmPlatformGateway] powered by [WindowsAlarmRuntime].
class WindowsAlarmGateway implements AlarmPlatformGateway {
  final WindowsAlarmRuntime _runtime;
  final bool? _platformSupportedOverride;

  WindowsAlarmGateway({
    required WindowsAlarmRuntime runtime,
    bool? platformSupportedOverride,
  })  : _runtime = runtime,
        _platformSupportedOverride = platformSupportedOverride;

  @override
  bool get isSupportedPlatform =>
      _platformSupportedOverride ?? Platform.isWindows;

  @override
  void setNativeRouteListener(
    Future<void> Function(String route, Map<String, dynamic>? args) onRoute, {
    void Function()? onAdhanStarted,
  }) {
    // Windows route actions are handled directly in-process via WindowsShellService.
  }

  @override
  Future<bool> syncPrayerSchedule(Map<String, dynamic> payload) async {
    if (!isSupportedPlatform) return false;
    await _runtime.syncPrayerPayload(payload);
    return true;
  }

  @override
  Future<bool> syncAzkarSchedule(Map<String, dynamic> payload) async =>
      isSupportedPlatform;

  @override
  Future<bool> syncSalawatSchedule(Map<String, dynamic> payload) async {
    if (!isSupportedPlatform) return false;
    await _runtime.syncSalawatPayload(payload);
    return true;
  }

  @override
  Future<bool> syncSeasonalAudioSchedule(Map<String, dynamic> payload) async =>
      isSupportedPlatform;

  @override
  Future<void> cancelAllPrayerAlarms() async => _runtime.cancelAllPrayerAlarms();

  @override
  Future<void> cancelAllAzkarAlarms() async {}

  @override
  Future<int> consumeSalawatCount() async => 0;

  @override
  Future<List<NativePrayerCheckin>> consumePrayerCheckins() async => const [];

  @override
  Future<List<NativeDhikrUpdate>> consumeNativeDhikrUpdates() async => const [];

  @override
  Future<NativeLaunchRoute?> consumePendingLaunchRoute() async => null;

  @override
  Future<void> setPostPrayerSuppressed({
    required String dateKey,
    required String prayerKey,
    required bool suppressed,
  }) async {
    _runtime.setPostPrayerSuppressed(dateKey, prayerKey, suppressed);
  }

  @override
  Future<NotificationReliability> checkReliability() async =>
      const NotificationReliability.allGranted();

  @override
  Future<AlarmCoverageStatus> getAlarmCoverage() async =>
      const AlarmCoverageStatus(
        scheduledDaysAhead: 7,
        cachedDaysRemaining: 7,
        autoRenewActive: true,
        infiniteCalculation: true,
      );

  @override
  Future<void> openNotificationSettings() async {}

  @override
  Future<void> openBatterySettings() async {}

  @override
  Future<void> openExactAlarmSettings() async {}

  @override
  Future<void> openFullScreenIntentSettings() async {}

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> requestIosPermissions() async => true;

  @override
  Future<void> previewNativeAdhan(Map<String, dynamic> payload) =>
      _runtime.previewAdhan(payload);

  @override
  Future<void> previewNativeAzkar(Map<String, dynamic> payload) async {}
}
