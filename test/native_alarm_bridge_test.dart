import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:islamic_app/features/azkar/data/datasources/azkar_local_data_source.dart';
import 'package:islamic_app/features/azkar/domain/entities/azkar_category.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/notifications/data/builders/azkar_schedule_payload_builder.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import 'package:islamic_app/features/notifications/data/sync/native_sync_coordinator.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/settings/presentation/models/muadhin_option.dart';

class _FakeAzkarLocalDataSource implements AzkarLocalDataSource {
  final Map<String, int> saved = {};

  @override
  Future<List<AzkarCategory>> getCategories() async => const [];

  @override
  Future<AzkarCategory> getCategoryById(String id) async =>
      throw UnimplementedError();

  @override
  Future<void> resetCategory(String categoryId) async {}

  @override
  Future<void> updateDhikrCount(
    String categoryId,
    String dhikrId,
    int remaining,
  ) async {
    saved['$categoryId:$dhikrId'] = remaining;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('com.example.islamic_app/native_alarms');
  const legacyNotifChannel =
      MethodChannel('dexterous.com/flutter/local_notifications');
  final List<MethodCall> calls = [];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(legacyNotifChannel, (call) async => null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'consumeDhikrUpdates':
          return [
            {'categoryId': 'morning', 'dhikrId': 'm_1', 'remaining': 0},
            {'categoryId': 'evening', 'dhikrId': 'e_4', 'remaining': 2},
          ];
        case 'consumeSalawatCount':
          return 0;
        case 'consumePrayerCheckins':
          return const <Map<String, String>>[];
        case 'consumePendingLaunchRoute':
          return {
            'route': '/azkar-category',
            'args': {'categoryId': 'morning'},
          };
        case 'syncPrayerSchedule':
        case 'syncAzkarSchedule':
        case 'requestNotificationPermission':
          return true;
        case 'checkReliability':
          return {
            'notifications': true,
            'exactAlarms': true,
            'batteryUnrestricted': false,
            'fullScreenIntent': true,
          };
        case 'getAlarmCoverage':
          return {
            'scheduledDaysAhead': 14,
            'cachedDaysRemaining': 14,
            'autoRenewActive': true,
            'infiniteCalculation': true,
          };
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(legacyNotifChannel, null);
  });

  test('NativeSyncCoordinator merges native lockscreen dhikr updates', () async {
    const gateway = MobileAlarmChannelGateway(platformSupportedOverride: true);
    final ds = _FakeAzkarLocalDataSource();
    final coordinator = NativeSyncCoordinator(
      gateway: gateway,
      azkarLocalDataSource: ds,
    );

    final launch = await coordinator.consumeInitialLaunchRoute();

    expect(ds.saved['morning:m_1'], 0);
    expect(ds.saved['evening:e_4'], 2);
    expect(launch?.route, '/azkar-category');
    expect(launch?.args?['categoryId'], 'morning');
    expect(calls.map((c) => c.method), [
      'consumeDhikrUpdates',
      'consumeSalawatCount',
      'consumePrayerCheckins',
      'consumePendingLaunchRoute',
    ]);
  });

  test('NotificationSchedulerRepository sends 7-day native schedule excluding sunrise', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const gateway = MobileAlarmChannelGateway(platformSupportedOverride: true);
    final scheduler = NotificationSchedulerRepositoryImpl(
      gateway: gateway,
      localNotifications: LocalNotificationsService(gateway: gateway, prefs: prefs),
      settingsDs: SettingsLocalDataSourceImpl(prefs),
      audioStore: SettingsAudioStore(prefs),
      calculationService: PrayerCalculationService(),
    );

    await scheduler.schedulePrayerAlarms(
      latitude: 30.0444,
      longitude: 31.2357,
      adhanEnabled: true,
      preAlertEnabled: true,
      lockscreenEnabled: true,
      languageCode: 'ar',
      muadhin: MuadhinOption.defaultList.first,
      cityAr: 'القاهرة',
      cityEn: 'Cairo',
    );

    final syncCall = calls.singleWhere((c) => c.method == 'syncPrayerSchedule');
    final args = syncCall.arguments as Map;
    final entries = args['entries'] as List;
    expect(args['adhanEnabled'], true);
    expect(args['preAlertEnabled'], true);
    expect(args['lockscreenEnabled'], true);
    expect(args['cityAr'], 'القاهرة');
    expect(args['cityEn'], 'Cairo');
    expect(args['latitude'], 30.0444);
    expect(args['longitude'], 31.2357);
    expect(args['calculationMethod'], 'egyptian');
    expect(args['madhab'], 'shafi');
    expect(args.containsKey('calendarDays'), false);
    expect(entries.length, 35);
    expect((entries.first as Map)['hijriDateAr'], isA<String>().having((s) => s.isNotEmpty, 'non-empty', true));
    expect(entries.any((e) => (e as Map)['prayerKey'] == 'sunrise'), false);
    expect(args['regularRawSound'], isNotEmpty);
    expect(args['fajrRawSound'], isNotEmpty);

    await scheduler.triggerPreviewAdhan(
      muadhin: MuadhinOption.defaultList.first,
      languageCode: 'ar',
      cityAr: 'مكة',
      cityEn: 'Makkah',
    );
    final previewCall = calls.singleWhere((c) => c.method == 'previewNativeAdhan');
    final previewArgs = previewCall.arguments as Map;
    expect(previewArgs['cityAr'], 'مكة');
    expect(previewArgs['cityEn'], 'Makkah');
    expect(previewArgs['hijriDateAr'], isNotEmpty);
    expect(previewArgs['hijriDateEn'], isNotEmpty);
  });

  test('NotificationSchedulerRepository sends morning and evening azkar cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    const gateway = MobileAlarmChannelGateway(platformSupportedOverride: true);
    final scheduler = NotificationSchedulerRepositoryImpl(
      gateway: gateway,
      localNotifications: LocalNotificationsService(gateway: gateway, prefs: prefs),
      settingsDs: SettingsLocalDataSourceImpl(prefs),
      audioStore: SettingsAudioStore(prefs),
      calculationService: PrayerCalculationService(),
    );

    await scheduler.scheduleDailyAzkar(enabled: true, languageCode: 'ar');

    final syncCall = calls.singleWhere((c) => c.method == 'syncAzkarSchedule');
    final args = syncCall.arguments as Map;
    expect(args['enabled'], true);
    expect(args['morningHour'], AzkarSchedulePayloadBuilder.morningHour);
    expect(args['eveningHour'], AzkarSchedulePayloadBuilder.eveningHour);
    expect((args['morningItems'] as List), isNotEmpty);
    expect((args['eveningItems'] as List), isNotEmpty);
    expect((args['triggers'] as List), isNotEmpty);
  });

  test('MobileAlarmChannelGateway dispatches openNotificationSettings cleanly', () async {
    const gateway = MobileAlarmChannelGateway(platformSupportedOverride: true);
    await gateway.openNotificationSettings();
    await gateway.openExactAlarmSettings();
    await gateway.openFullScreenIntentSettings();
    await gateway.openBatterySettings();
    final granted = await gateway.requestNotificationPermission();
    final coverage = await gateway.getAlarmCoverage();

    expect(granted, true);
    expect(coverage.scheduledDaysAhead, 14);
    expect(coverage.cachedDaysRemaining, 14);
    expect(coverage.autoRenewActive, true);
    expect(coverage.infiniteCalculation, true);
    expect(calls.map((c) => c.method), [
      'openNotificationSettings',
      'openExactAlarmSettings',
      'openFullScreenIntentSettings',
      'openBatterySettings',
      'requestNotificationPermission',
      'getAlarmCoverage',
    ]);
  });
}
