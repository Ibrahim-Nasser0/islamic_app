import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/theme/theme_cubit.dart';
import 'package:islamic_app/core/widgets/custom_skeleton.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import 'package:islamic_app/features/quran/presentation/cubit/daily_wird_cubit.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/settings/domain/entities/audio_reminder_prefs.dart';
import 'package:islamic_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:islamic_app/features/settings/presentation/models/muadhin_option.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/location_gps_tile.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/pre_adhan_tone_sheet.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/pre_prayer_config_row.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/salawat_interval_sound_row.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/salawat_settings_sheet.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_hero_header.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_salawat_card.dart';
import 'package:islamic_app/features/settings/views/settings_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async => di.sl.reset());

  test('SettingsCubit updates and persists notification, sound, and muadhin preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ds = SettingsLocalDataSourceImpl(prefs);
    final cubit = SettingsCubit(ds, audioStore: SettingsAudioStore(prefs));

    await cubit.setAthanSound(false);
    expect(cubit.state.athanSound, isFalse);
    expect(ds.getAthanSound(), isFalse);

    final makkah = MuadhinOption.defaultList.firstWhere((m) => m.id == 'makkah');
    await cubit.setMuadhinVoice(makkah);
    expect(cubit.state.selectedMuadhin.id, 'makkah');
    expect(ds.getMuadhinVoice(), 'makkah');

    await cubit.setPrayerNotification(false);
    expect(cubit.state.prayerNotification, isFalse);

    await cubit.patchAudioPrefs((p) => p.copyWith(prePrayerOffsetMinutes: 10));
    await cubit.patchAudioPrefs((p) => p.copyWith(prePrayerTone: PreAdhanTone.silent));
    expect(cubit.state.audioPrefs.prePrayerOffsetMinutes, 10);
    expect(cubit.state.audioPrefs.prePrayerTone, PreAdhanTone.silent);
    expect(SettingsAudioStore(prefs).load().prePrayerOffsetMinutes, 10);
    await cubit.close();
  });

  testWidgets('SettingsScreen renders in AR & EN with localized Muadhin location', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    for (final cfg in [
      (size: const Size(375, 812), scale: 1.25, locale: const Locale('ar')),
      (size: const Size(768, 1024), scale: 1.0, locale: const Locale('en')),
    ]) {
      tester.view.physicalSize = cfg.size;
      tester.view.devicePixelRatio = 1.0;

      final ds = SettingsLocalDataSourceImpl(prefs);
      await ds.setMuadhinVoice('makkah');
      await di.sl.reset();
      di.sl.registerLazySingleton<SettingsLocalDataSource>(() => ds);
      di.sl.registerFactory(() => SettingsCubit(ds, audioStore: SettingsAudioStore(prefs)));
      const gateway = MobileAlarmChannelGateway(platformSupportedOverride: false);
      final localNotifs = LocalNotificationsService(gateway: gateway, prefs: prefs);
      di.sl.registerFactory(() => PermissionReadinessCubit(
            gateway: gateway,
            localNotifications: localNotifs,
            scheduler: NotificationSchedulerRepositoryImpl(
              gateway: gateway,
              localNotifications: localNotifs,
              settingsDs: ds,
              audioStore: SettingsAudioStore(prefs),
              calculationService: PrayerCalculationService(),
            ),
            settingsDs: ds,
          ));
      di.sl.registerLazySingleton(() => DailyWirdCubit(settingsDs: ds));

      await tester.pumpWidget(
        EasyLocalization(
          key: ValueKey(cfg.locale),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: cfg.locale,
          fallbackLocale: const Locale('ar'),
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(375, 812),
              builder: (_, _) => BlocProvider(
                create: (_) => ThemeCubit(sharedPreferences: prefs),
                child: MaterialApp(
                  theme: AppTheme.lightTheme,
                  locale: cfg.locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    EasyLocalization.of(context)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  builder: (ctx, child) => MediaQuery(
                    data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(cfg.scale)),
                    child: child!,
                  ),
                  home: const SettingsScreen(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(find.byType(SettingsHeroHeader), findsOneWidget);
      expect(find.byType(PrePrayerConfigRow), findsNothing);
      expect(find.byType(SalawatIntervalSoundRow), findsNothing);
      if (cfg.locale.languageCode == 'en') {
        expect(find.textContaining('Makkah'), findsAtLeastNWidgets(1));
        expect(find.text('All systems ready'), findsOneWidget);
        expect(find.text('3/4 active'), findsOneWidget);
        final prePrayerFinder = find.text('Pre-Prayer Alert');
        await tester.scrollUntilVisible(
          prePrayerFinder,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(prePrayerFinder);
        await tester.pumpAndSettle();
        expect(find.byType(PreAdhanToneSheet), findsOneWidget);
        await tester.tap(find.text('10m'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Vibrate Only'));
        await tester.tap(find.text('Vibrate Only'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Confirm Selection'));
        await tester.tap(find.text('Confirm Selection'));
        await tester.pumpAndSettle();
        expect(find.text('10m before • Vibrate Only'), findsOneWidget);

        final salawatFinder = find.text('Reminder: Salli ala Muhammad ﷺ');
        await tester.scrollUntilVisible(
          salawatFinder,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        // Salawat starts OFF: 1st tap toggles it ON, revealing aligned Customize bar.
        await tester.tap(salawatFinder);
        await tester.pumpAndSettle();
        final salawatCustomize = find.descendant(
          of: find.byType(SettingsSalawatCard),
          matching: find.text('Customize'),
        );
        await tester.ensureVisible(salawatCustomize);
        await tester.tap(salawatCustomize);
        await tester.pumpAndSettle();
        expect(find.byType(SalawatSettingsSheet), findsOneWidget);
        await tester.ensureVisible(find.text('OK'));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
      }
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('LocationGpsTile shows CustomSkeleton instead of CircularProgressIndicator while loading', (tester) async {
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          home: Scaffold(
            body: LocationGpsTile(isManual: true, isLoading: true, onTap: () {}),
          ),
        ),
      ),
    );
    expect(find.byType(CustomSkeleton), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
