import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import 'package:islamic_app/features/notifications/data/sync/native_sync_coordinator.dart';
import 'package:islamic_app/features/notifications/domain/entities/alarm_coverage_status.dart';
import 'package:islamic_app/features/notifications/domain/entities/native_sync_records.dart';
import 'package:islamic_app/features/notifications/domain/entities/notification_reliability.dart';
import 'package:islamic_app/features/notifications/domain/repositories/alarm_platform_gateway.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/settings/domain/entities/audio_reminder_prefs.dart';
import 'package:islamic_app/features/settings/presentation/models/muadhin_option.dart';

import 'helpers/home_layout_fakes.dart';

/// In-memory [AlarmPlatformGateway] verifying the OS-agnostic contract (ready for Windows Phase 1).
class _FakeAlarmPlatformGateway implements AlarmPlatformGateway {
  final List<String> calls = [];
  Map<String, dynamic>? lastPrayerPayload;
  Map<String, dynamic>? lastAzkarPayload;
  Map<String, dynamic>? lastSalawatPayload;
  Map<String, dynamic>? lastSeasonalPayload;
  NotificationReliability reliability = const NotificationReliability.allGranted();
  AlarmCoverageStatus coverage = const AlarmCoverageStatus(
    scheduledDaysAhead: 14,
    cachedDaysRemaining: 14,
    autoRenewActive: true,
    infiniteCalculation: true,
  );
  List<NativeDhikrUpdate> dhikrUpdates = const [];
  int pendingSalawat = 0;
  List<NativePrayerCheckin> prayerCheckins = const [];
  NativeLaunchRoute? pendingLaunch;

  @override
  bool get isSupportedPlatform => true;

  @override
  void setNativeRouteListener(
    Future<void> Function(String route, Map<String, dynamic>? args) onRoute, {
    void Function()? onAdhanStarted,
  }) =>
      calls.add('setNativeRouteListener');

  @override
  Future<bool> syncPrayerSchedule(Map<String, dynamic> payload) async {
    calls.add('syncPrayerSchedule');
    lastPrayerPayload = payload;
    return true;
  }

  @override
  Future<void> cancelAllPrayerAlarms() async => calls.add('cancelAllPrayerAlarms');

  @override
  Future<bool> syncAzkarSchedule(Map<String, dynamic> payload) async {
    calls.add('syncAzkarSchedule');
    lastAzkarPayload = payload;
    return true;
  }

  @override
  Future<void> cancelAllAzkarAlarms() async => calls.add('cancelAllAzkarAlarms');

  @override
  Future<bool> syncSalawatSchedule(Map<String, dynamic> payload) async {
    calls.add('syncSalawatSchedule');
    lastSalawatPayload = payload;
    return true;
  }

  @override
  Future<bool> syncSeasonalAudioSchedule(Map<String, dynamic> payload) async {
    calls.add('syncSeasonalAudioSchedule');
    lastSeasonalPayload = payload;
    return true;
  }

  @override
  Future<void> setPostPrayerSuppressed({
    required String dateKey,
    required String prayerKey,
    required bool suppressed,
  }) async =>
      calls.add('setPostPrayerSuppressed:$dateKey:$prayerKey:$suppressed');

  @override
  Future<void> previewNativeAdhan(Map<String, dynamic> payload) async =>
      calls.add('previewNativeAdhan');

  @override
  Future<void> previewNativeAzkar(Map<String, dynamic> payload) async =>
      calls.add('previewNativeAzkar');

  @override
  Future<NotificationReliability> checkReliability() async => reliability;

  @override
  Future<AlarmCoverageStatus> getAlarmCoverage() async => coverage;

  @override
  Future<bool> requestNotificationPermission() async => true;

  @override
  Future<bool> requestIosPermissions() async => true;

  @override
  Future<void> openNotificationSettings() async => calls.add('openNotificationSettings');

  @override
  Future<void> openExactAlarmSettings() async => calls.add('openExactAlarmSettings');

  @override
  Future<void> openFullScreenIntentSettings() async =>
      calls.add('openFullScreenIntentSettings');

  @override
  Future<void> openBatterySettings() async => calls.add('openBatterySettings');

  @override
  Future<List<NativeDhikrUpdate>> consumeNativeDhikrUpdates() async {
    final res = List<NativeDhikrUpdate>.from(dhikrUpdates);
    dhikrUpdates = const [];
    return res;
  }

  @override
  Future<int> consumeSalawatCount() async {
    final c = pendingSalawat;
    pendingSalawat = 0;
    return c;
  }

  @override
  Future<List<NativePrayerCheckin>> consumePrayerCheckins() async {
    final res = List<NativePrayerCheckin>.from(prayerCheckins);
    prayerCheckins = const [];
    return res;
  }

  @override
  Future<NativeLaunchRoute?> consumePendingLaunchRoute() async {
    final r = pendingLaunch;
    pendingLaunch = null;
    return r;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Notifications Domain Entities', () {
    test('NotificationReliability parses map & computes isOptimal', () {
      final rel = NotificationReliability.fromMap({
        'notifications': true,
        'exactAlarms': false,
        'batteryUnrestricted': true,
        'fullScreenIntent': true,
      });
      expect(rel.isOptimal, isFalse);
      expect(rel.toMap()['exactAlarms'], isFalse);
      expect(const NotificationReliability.allGranted().isOptimal, isTrue);
    });

    test('AlarmCoverageStatus and NativeSyncRecords support equality', () {
      const a = AlarmCoverageStatus(
        scheduledDaysAhead: 14,
        cachedDaysRemaining: 14,
        autoRenewActive: true,
        infiniteCalculation: true,
      );
      final b = AlarmCoverageStatus.fromMap({
        'scheduledDaysAhead': 14,
        'cachedDaysRemaining': 14,
        'autoRenewActive': true,
        'infiniteCalculation': true,
      });
      expect(a, b);
      expect(a.scheduledDaysAhead, 14);

      const route = NativeLaunchRoute(route: '/tasbeeh', args: {'from': 'salawat'});
      expect(route, const NativeLaunchRoute(route: '/tasbeeh', args: {'from': 'salawat'}));
    });
  });

  group('NotificationSchedulerRepositoryImpl', () {
    test('dispatches prayer, azkar, salawat, seasonal & cancellation via AlarmPlatformGateway', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gateway = _FakeAlarmPlatformGateway();
      final localNotifs = LocalNotificationsService(gateway: gateway, prefs: prefs);
      final settingsDs = SettingsLocalDataSourceImpl(prefs);
      final audioStore = SettingsAudioStore(prefs);
      final repo = NotificationSchedulerRepositoryImpl(
        gateway: gateway,
        localNotifications: localNotifs,
        settingsDs: settingsDs,
        audioStore: audioStore,
        calculationService: PrayerCalculationService(),
      );

      await repo.schedulePrayerAlarms(
        latitude: 30.0444,
        longitude: 31.2357,
        adhanEnabled: true,
        preAlertEnabled: true,
        muadhin: MuadhinOption.defaultList.first,
      );
      expect(gateway.calls, contains('syncPrayerSchedule'));
      expect((gateway.lastPrayerPayload!['entries'] as List).length, 35);

      await repo.schedulePrayerAlarms(
        latitude: 30.0444,
        longitude: 31.2357,
        adhanEnabled: false,
        preAlertEnabled: false,
      );
      expect(gateway.calls, contains('cancelAllPrayerAlarms'));

      await repo.scheduleDailyAzkar(enabled: true, languageCode: 'ar');
      expect(gateway.calls, contains('syncAzkarSchedule'));
      await repo.scheduleDailyAzkar(enabled: false);
      expect(gateway.calls, contains('cancelAllAzkarAlarms'));

      await repo.syncSalawat(
        prefs: const AudioReminderPrefs(salawatEnabled: true, salawatIntervalMinutes: 30),
      );
      expect(gateway.calls, contains('syncSalawatSchedule'));
      expect(gateway.lastSalawatPayload!['intervalMinutes'], 30);

      await repo.syncSalawat(prefs: const AudioReminderPrefs(salawatEnabled: false));
      expect(gateway.lastSalawatPayload!['enabled'], isFalse);

      expect(prefs.getBool('legacy_fln_alarms_cleaned_v1'), isTrue);
    });
  });

  group('PermissionReadinessCubit & NativeSyncCoordinator', () {
    test('PermissionReadinessCubit reflects gateway reliability & coverage', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final gateway = _FakeAlarmPlatformGateway()
        ..reliability = const NotificationReliability(
          notifications: true,
          exactAlarms: false,
          batteryUnrestricted: true,
          fullScreenIntent: false,
        );
      final localNotifs = LocalNotificationsService(gateway: gateway, prefs: prefs);
      final settingsDs = SettingsLocalDataSourceImpl(prefs);
      final cubit = PermissionReadinessCubit(
        gateway: gateway,
        localNotifications: localNotifs,
        scheduler: NotificationSchedulerRepositoryImpl(
          gateway: gateway,
          localNotifications: localNotifs,
          settingsDs: settingsDs,
          audioStore: SettingsAudioStore(prefs),
          calculationService: PrayerCalculationService(),
        ),
        settingsDs: settingsDs,
      );
      addTearDown(cubit.close);

      await cubit.refresh();
      expect(cubit.state.notificationsGranted, isTrue);
      expect(cubit.state.exactAlarmsGranted, isFalse);
      expect(cubit.state.fullScreenIntentGranted, isFalse);
      expect(cubit.state.scheduledDaysAhead, 14);
      expect(cubit.state.infiniteCalculation, isTrue);
    });

    test('NativeSyncCoordinator consumes typed launch route cleanly', () async {
      final gateway = _FakeAlarmPlatformGateway()
        ..pendingLaunch = const NativeLaunchRoute(
          route: '/azkar-category',
          args: {'categoryId': 'evening'},
        );
      final coordinator = NativeSyncCoordinator(
        gateway: gateway,
        azkarLocalDataSource: FakeAzkarLocalDataSource(),
      );

      final launch = await coordinator.consumeInitialLaunchRoute();
      expect(launch?.route, '/azkar-category');
      expect(launch?.args?['categoryId'], 'evening');
    });
  });
}
