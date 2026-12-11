import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/database/app_database.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/notifications/data/sync/native_sync_coordinator.dart';
import 'package:islamic_app/features/notifications/domain/entities/native_sync_records.dart';
import 'package:islamic_app/features/notifications/domain/services/post_prayer_schedule_calculator.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/domain/entities/audio_reminder_prefs.dart';
import 'package:islamic_app/features/settings/presentation/models/muadhin_option.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/post_prayer_checkin_sheet.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_notification_card.dart';
import 'package:islamic_app/features/worship_stats/data/repositories/worship_stats_repository_impl.dart';
import 'package:islamic_app/features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeGatewayWithCheckins extends MobileAlarmChannelGateway {
  final List<NativePrayerCheckin> pendingCheckins;
  final List<Map<String, dynamic>> suppressedCalls = [];

  _FakeGatewayWithCheckins(this.pendingCheckins)
      : super(platformSupportedOverride: true);

  @override
  Future<List<NativeDhikrUpdate>> consumeNativeDhikrUpdates() async => const [];

  @override
  Future<int> consumeSalawatCount() async => 0;

  @override
  Future<List<NativePrayerCheckin>> consumePrayerCheckins() async {
    final copy = List<NativePrayerCheckin>.from(pendingCheckins);
    pendingCheckins.clear();
    return copy;
  }

  @override
  Future<void> setPostPrayerSuppressed({
    required String dateKey,
    required String prayerKey,
    required bool suppressed,
  }) async {
    suppressedCalls.add({
      'dateKey': dateKey,
      'prayerKey': prayerKey,
      'suppressed': suppressed,
    });
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('PostPrayerScheduleCalculator', () {
    test('adds delay normally and clamps safely before next prayer - 5m', () {
      final asr = DateTime(2026, 6, 1, 15, 30);
      final maghrib = DateTime(2026, 6, 1, 18, 45);
      final normal = PostPrayerScheduleCalculator.computeCheckinTime(
        adhanTime: asr,
        delayMinutes: 30,
        nextPrayerTime: maghrib,
      );
      expect(normal, DateTime(2026, 6, 1, 16, 0));

      final maghribTime = DateTime(2026, 6, 1, 18, 45);
      final ishaTime = DateTime(2026, 6, 1, 20, 0);
      final clamped = PostPrayerScheduleCalculator.computeCheckinTime(
        adhanTime: maghribTime,
        delayMinutes: 90,
        nextPrayerTime: ishaTime,
      );
      expect(clamped, DateTime(2026, 6, 1, 19, 55));
    });
  });

  group('SettingsAudioStore & Idempotent Native Check-In Sync', () {
    test('persists post-prayer check-in toggle, delay, snooze, and silent flag', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsAudioStore(prefs);
      expect(store.load().postPrayerCheckinEnabled, isFalse);
      expect(store.load().postPrayerDelayMinutes, 30);

      await store.save(
        const AudioReminderPrefs(
          postPrayerCheckinEnabled: true,
          postPrayerDelayMinutes: 45,
          postPrayerSnoozeMinutes: 10,
          postPrayerSilent: true,
        ),
      );
      final loaded = store.load();
      expect(loaded.postPrayerCheckinEnabled, isTrue);
      expect(loaded.postPrayerDelayMinutes, 45);
      expect(loaded.postPrayerSnoozeMinutes, 10);
      expect(loaded.postPrayerSilent, isTrue);
    });

    test('setPrayerDone is idempotent and NativeSyncCoordinator drains native check-ins', () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      final todayKey = PostPrayerScheduleCalculator.formatDateKey(DateTime.now());

      await db.worshipStatsDao.setPrayerDone(todayKey, PrayerType.dhuhr, true);
      await db.worshipStatsDao.setPrayerDone(todayKey, PrayerType.dhuhr, true);
      final afterDouble = await db.worshipStatsDao.getPrayerLogForDate(todayKey);
      expect(afterDouble?.dhuhrDone, isTrue);

      final gateway = _FakeGatewayWithCheckins([
        NativePrayerCheckin(dateKey: todayKey, prayerKey: 'asr'),
      ]);
      final repo = WorshipStatsRepositoryImpl(dao: db.worshipStatsDao, gateway: gateway);
      final checkinCubit = WorshipCheckinCubit(repository: repo, gateway: gateway);
      addTearDown(checkinCubit.close);

      final sync = NativeSyncCoordinator(
        gateway: gateway,
        azkarLocalDataSource: FakeAzkarLocalDataSource(),
        worshipStatsDao: db.worshipStatsDao,
        worshipCheckinCubit: checkinCubit,
      );
      await sync.syncPendingDhikrUpdates();

      expect(checkinCubit.state, containsAll([PrayerType.dhuhr, PrayerType.asr]));

      await checkinCubit.togglePrayer(PrayerType.maghrib);
      expect(
        gateway.suppressedCalls.any((c) => c['prayerKey'] == 'maghrib' && c['suppressed'] == true),
        isTrue,
      );
    });
  });

  testWidgets('SettingsNotificationCard & PostPrayerCheckinSheet toggle and customize in ar & en', (tester) async {
    AudioReminderPrefs current = const AudioReminderPrefs(
      postPrayerCheckinEnabled: true,
      postPrayerDelayMinutes: 30,
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('ar'),
        fallbackLocale: const Locale('ar'),
        saveLocale: false,
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.lightTheme,
              locale: const Locale('ar'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: StatefulBuilder(
                builder: (ctx, setState) => Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: SettingsNotificationCard(
                      prayerNotification: true,
                      prePrayerNotification: true,
                      azkarNotification: true,
                      athanSound: true,
                      selectedMuadhin: MuadhinOption.defaultList.first,
                      audioPrefs: current,
                      onPrayerChanged: (_) {},
                      onPrePrayerChanged: (_) {},
                      onAzkarChanged: (_) {},
                      onAthanChanged: (_) {},
                      onMuadhinChanged: (_) {},
                      onPrePrayerOffsetChanged: (_) {},
                      onPrePrayerToneChanged: (_) {},
                      onPostPrayerChanged: (next) => setState(() => current = next),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('متابعة الصلاة بعد الأذان'), findsOneWidget);
    expect(find.textContaining('30'), findsOneWidget);

    await tester.tap(find.text('تخصيص').at(1));
    await tester.pumpAndSettle();
    expect(find.byType(PostPrayerCheckinSheet), findsOneWidget);

    await tester.tap(find.text('45 د'));
    await tester.pumpAndSettle();
    expect(current.postPrayerDelayMinutes, 45);
    expect(tester.takeException(), isNull);
  });
}
