import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/presentation/models/desktop_hero_telemetry_model.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/home_desktop_hero_content.dart';
import 'package:islamic_app/features/home/views/widgets/kaaba_atmospheric_hero_card.dart';
import 'package:islamic_app/features/worship_stats/domain/entities/worship_dashboard_summary.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('DesktopHeroTelemetry', () {
    test('formats khatma percentages cleanly', () {
      expect(const DesktopHeroTelemetry().khatmaPercentCompact, '0%');
      expect(
        const DesktopHeroTelemetry(khatmaProgress: 0.043).khatmaPercentCompact,
        '4.3%',
      );
      expect(
        const DesktopHeroTelemetry(khatmaProgress: 0.1924).khatmaPercentCompact,
        '19%',
      );
    });
  });

  group('HomeDesktopHeroContent telemetry rendering', () {
    DesktopHeroTelemetry sampleTelemetry() {
      final now = DateTime(2026, 12, 12);
      final days = List.generate(
        7,
        (i) => WorshipDailyActivity(
          date: now.subtract(Duration(days: 6 - i)),
          prayersDone: i == 6 ? 4 : 5,
        ),
      );
      return DesktopHeroTelemetry(
        azkarCompletedCount: 14,
        azkarTotalCount: 24,
        morningAzkarDone: true,
        eveningAzkarDone: false,
        todayTasbeeh: 66,
        weeklyDays: days,
        weeklyPrayersDone: 29,
        weeklyExpectedPrayers: 35,
        currentStreak: 6,
        khatmaProgress: 1200 / 6236,
        completedAyahs: 1200,
        currentSurahNumber: 4,
        currentAyahInSurah: 12,
        currentSurahNameAr: 'النساء',
        currentSurahNameEn: 'An-Nisa',
        currentJuz: 5,
        wirdDoneToday: true,
        sunriseTime: '06:35 ص',
        lastThirdTime: '01:52 ص',
      );
    }

    Future<void> pumpDesktopHero(
      WidgetTester tester, {
      required Size size,
      required Locale locale,
      VoidCallback? onAzkarTap,
      VoidCallback? onWorshipTap,
      VoidCallback? onQuranTap,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        EasyLocalization(
          key: ValueKey(locale),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          fallbackLocale: const Locale('ar'),
          startLocale: locale,
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: ScreenUtilInit(
            designSize: size,
            builder: (_, _) => Builder(
              builder: (ctx) => MaterialApp(
                localizationsDelegates: [
                  EasyLocalization.of(ctx)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                supportedLocales: ctx.supportedLocales,
                locale: ctx.locale,
                theme: AppTheme.darkTheme,
                home: Scaffold(
                  body: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: KaabaAtmosphericHeroCard(
                      widescreenDesktop: true,
                      completedPrayersCount: 4,
                      salawatCount: 18,
                      desktopTelemetry: sampleTelemetry(),
                      onAzkarTap: onAzkarTap,
                      onWorshipTap: onWorshipTap,
                      onQuranTap: onQuranTap,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('displays Azkar, Weekly Prayer Log, Khatma %, and handles taps cleanly in AR', (tester) async {
      var azkarTapped = false;
      var worshipTapped = false;
      var quranTapped = false;

      await pumpDesktopHero(
        tester,
        size: const Size(1440, 820),
        locale: const Locale('ar'),
        onAzkarTap: () => azkarTapped = true,
        onWorshipTap: () => worshipTapped = true,
        onQuranTap: () => quranTapped = true,
      );

      expect(find.byType(HomeDesktopHeroContent), findsOneWidget);
      expect(find.text('14 / 24'), findsOneWidget);
      expect(find.text('29/35'), findsOneWidget);
      expect(find.text('19%'), findsOneWidget);
      expect(find.text('06:35 ص'), findsOneWidget);
      expect(find.text('01:52 ص'), findsOneWidget);
      expect(find.textContaining('النساء'), findsOneWidget);

      await tester.tap(find.text('14 / 24'));
      await tester.tap(find.text('29/35'));
      await tester.tap(find.text('19%'));
      expect(azkarTapped, isTrue);
      expect(worshipTapped, isTrue);
      expect(quranTapped, isTrue);
    });

    testWidgets('renders compact sm desktop 1040px in EN without overflow', (tester) async {
      await pumpDesktopHero(
        tester,
        size: const Size(1040, 820),
        locale: const Locale('en'),
      );

      expect(find.text('14 / 24'), findsOneWidget);
      expect(find.text('29/35'), findsOneWidget);
      expect(find.text('19%'), findsOneWidget);
      expect(find.text('Juz 5'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
