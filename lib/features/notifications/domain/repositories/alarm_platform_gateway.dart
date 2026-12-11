import '../entities/alarm_coverage_status.dart';
import '../entities/native_sync_records.dart';
import '../entities/notification_reliability.dart';

/// Platform-agnostic alarm & notification gateway contract (DIP).
///
/// Implemented by `MobileAlarmChannelGateway` (Android Kotlin / iOS Swift)
/// and pluggable for desktop targets (`WindowsAlarmGateway`, etc.).
abstract class AlarmPlatformGateway {
  bool get isSupportedPlatform;

  void setNativeRouteListener(
    Future<void> Function(String route, Map<String, dynamic>? args) onRoute, {
    void Function()? onAdhanStarted,
  });

  Future<bool> syncPrayerSchedule(Map<String, dynamic> payload);
  Future<bool> syncAzkarSchedule(Map<String, dynamic> payload);
  Future<bool> syncSalawatSchedule(Map<String, dynamic> payload);
  Future<bool> syncSeasonalAudioSchedule(Map<String, dynamic> payload);

  Future<void> cancelAllPrayerAlarms();
  Future<void> cancelAllAzkarAlarms();

  Future<int> consumeSalawatCount();
  Future<List<NativePrayerCheckin>> consumePrayerCheckins();
  Future<List<NativeDhikrUpdate>> consumeNativeDhikrUpdates();
  Future<NativeLaunchRoute?> consumePendingLaunchRoute();

  Future<void> setPostPrayerSuppressed({
    required String dateKey,
    required String prayerKey,
    required bool suppressed,
  });

  Future<NotificationReliability> checkReliability();
  Future<AlarmCoverageStatus> getAlarmCoverage();

  Future<void> openNotificationSettings();
  Future<void> openBatterySettings();
  Future<void> openExactAlarmSettings();
  Future<void> openFullScreenIntentSettings();

  Future<bool> requestNotificationPermission();
  Future<bool> requestIosPermissions();

  Future<void> previewNativeAdhan(Map<String, dynamic> payload);
  Future<void> previewNativeAzkar(Map<String, dynamic> payload);
}
