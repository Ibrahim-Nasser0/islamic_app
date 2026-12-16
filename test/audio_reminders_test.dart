import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gap/gap.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/features/notifications/domain/services/salawat_schedule_calculator.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/seasonal/domain/entities/seasonal_entities.dart';
import 'package:islamic_app/features/seasonal/data/repositories/seasonal_repository_impl.dart';
import 'package:islamic_app/features/seasonal/domain/services/ramadan_imsakiyah_service.dart';
import 'package:islamic_app/features/seasonal/domain/services/seasonal_mode_service.dart';
import 'package:islamic_app/features/seasonal/presentation/cubit/eid_audio_cubit.dart';
import 'package:islamic_app/features/seasonal/presentation/cubit/seasonal_cubit.dart';
import 'package:islamic_app/features/seasonal/views/widgets/eid_takbeerat_card.dart';
import 'package:islamic_app/features/seasonal/views/widgets/eid_takbeerat_player_bar.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/settings/domain/entities/audio_reminder_prefs.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/pre_prayer_config_row.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_salawat_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Phase 5 Scheduling Math & Prefs Store', () {
    test('Salawat Quiet Hours wraps midnight cleanly', () {
      final night = DateTime(2026, 12, 8, 22, 45);
      final next = SalawatScheduleCalculator.computeNextSalawatTrigger(
        from: night,
        intervalMinutes: 60,
        quietEnabled: true,
        quietStartMinutes: 23 * 60,
        quietEndMinutes: 5 * 60,
      );
      expect(next, DateTime(2026, 12, 9, 5, 1));

      final day = DateTime(2026, 12, 8, 12, 0);
      final nextDay = SalawatScheduleCalculator.computeNextSalawatTrigger(
        from: day,
        intervalMinutes: 30,
        quietEnabled: true,
        quietStartMinutes: 23 * 60,
        quietEndMinutes: 5 * 60,
      );
      expect(nextDay, DateTime(2026, 12, 8, 12, 30));
    });

    test('Last third of night & iOS 60-slot cap stay exact and bounded', () {
      final lastThird = SalawatScheduleCalculator.computeLastThirdOfNight(
        maghrib: DateTime(2026, 3, 25, 18, 0),
        nextFajr: DateTime(2026, 3, 26, 6, 0),
      );
      expect(lastThird, DateTime(2026, 3, 26, 2, 0));

      final alloc = SalawatScheduleCalculator.allocateIosNotificationBudget(
        azkarCount: 2,
        salawatEnabled: true,
        seasonalCandidates: 6,
      );
      expect(
        alloc.prayerBudget + alloc.salawatBudget + alloc.seasonalBudget + 2,
        lessThanOrEqualTo(60),
      );
    });

    test('PreAdhanTone resolves per-prayer raw resources and store roundtrips', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = SettingsAudioStore(prefs);
      const custom = AudioReminderPrefs(
        prePrayerOffsetMinutes: 15,
        prePrayerTone: PreAdhanTone.zedgeCall,
        salawatEnabled: true,
        salawatIntervalMinutes: 45,
        salawatQuietStartMinutes: 22 * 60,
        salawatQuietEndMinutes: 6 * 60,
        salawatQuickActionEnabled: false,
      );
      await store.save(custom);
      expect(store.load(), custom);
      expect(PreAdhanTone.prayerVoice.rawNameForPrayer('fajr'), 'pre_adhan_fajr');
      expect(PreAdhanTone.prayerVoice.rawNameForPrayer('isha'), 'pre_adhan_isha');
      expect(PreAdhanTone.zedgeCall.rawNameForPrayer('asr'), 'pre_adhan_zedge');
      expect(PreAdhanTone.chime.rawNameForPrayer('dhuhr'), 'pre_adhan_chime');
      expect(PreAdhanTone.silent.rawNameForPrayer('maghrib'), isEmpty);
    });
  });

  testWidgets('Phase 5 Settings cards & Eid Takbeerat player bar render in ar & en without overflow', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    for (final cfg in [
      (size: const Size(375, 812), locale: const Locale('ar')),
      (size: const Size(768, 1024), locale: const Locale('en')),
    ]) {
      tester.view.physicalSize = cfg.size;
      tester.view.devicePixelRatio = 1.0;

      await di.sl.reset();
      final settingsDs = SettingsLocalDataSourceImpl(prefs);
      di.sl.registerLazySingleton<SettingsLocalDataSource>(() => settingsDs);
      di.sl.registerFactory(() => SeasonalCubit(
            repository: SeasonalRepositoryImpl(settingsDs: settingsDs),
            modeService: const SeasonalModeService(),
            imsakiyahService: RamadanImsakiyahService(),
          ));

      final audioCubit = EidAudioCubit();
      addTearDown(audioCubit.close);

      await tester.pumpWidget(
        EasyLocalization(
          key: ValueKey(cfg.locale),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: cfg.locale,
          fallbackLocale: const Locale('ar'),
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(375, 812),
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                locale: cfg.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  EasyLocalization.of(context)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        PrePrayerConfigRow(
                          offsetMinutes: 10,
                          selectedTone: PreAdhanTone.prayerVoice,
                          onOffsetChanged: (_) {},
                          onToneChanged: (_) {},
                        ),
                        const Gap(12),
                        SettingsSalawatCard(
                          prefs: const AudioReminderPrefs(salawatEnabled: true),
                          onChanged: (_) {},
                        ),
                        const Gap(12),
                        BlocProvider.value(
                          value: audioCubit,
                          child: EidTakbeeratCard(
                            count: 7,
                            onIncrement: () {},
                            onReset: () {},
                            playerSlot: const EidTakbeeratPlayerBar(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.byType(PrePrayerConfigRow), findsOneWidget);
      expect(find.byType(SettingsSalawatCard), findsOneWidget);
      expect(find.byType(EidTakbeeratPlayerBar), findsOneWidget);
      expect(tester.takeException(), isNull);
    }

    expect(SeasonalMode.eidAlFitr, isNot(SeasonalMode.standard));
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
