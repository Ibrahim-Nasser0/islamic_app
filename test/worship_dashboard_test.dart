import 'package:dartz/dartz.dart';
import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/database/app_database.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/worship_stats/data/repositories/worship_stats_repository_impl.dart';
import 'package:islamic_app/features/worship_stats/data/repositories/worship_summary_calculator.dart';
import 'package:islamic_app/features/worship_stats/domain/entities/worship_dashboard_summary.dart';
import 'package:islamic_app/features/worship_stats/domain/repositories/worship_stats_repository.dart';
import 'package:islamic_app/features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'package:islamic_app/features/worship_stats/presentation/cubit/worship_stats_cubit.dart';
import 'package:islamic_app/features/worship_stats/views/widgets/worship_consistency_rhythm.dart';
import 'package:islamic_app/features/worship_stats/views/worship_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeWorshipStatsRepo implements WorshipStatsRepository {
  WorshipDashboardSummary summary = const WorshipDashboardSummary(
    todayDateKey: '2026-12-08',
    todayCompletedPrayers: {PrayerType.fajr, PrayerType.dhuhr},
    morningAzkarDone: true,
    wirdDoneToday: true,
    todayTasbeeh: 66,
    todayQuranAyahs: 10,
    windowDays: 30,
    windowPrayersDone: 100,
    windowExpectedPrayers: 150,
    perPrayerCounts: {
      PrayerType.fajr: 18,
      PrayerType.dhuhr: 22,
      PrayerType.asr: 20,
      PrayerType.maghrib: 25,
      PrayerType.isha: 15,
    },
    windowTasbeehTotal: 900,
    windowQuranAyahsTotal: 150,
    windowAzkarSessions: 30,
    currentStreak: 5,
    bestStreak: 12,
    khatma: KhatmaProgressSnapshot(
      completedAyahs: 1200,
      currentSurahNumber: 4,
      currentSurahNameAr: 'النساء',
      currentSurahNameEn: 'An-Nisa',
      currentJuz: 5,
      dailyTargetAyahs: 10,
      estimatedDaysRemaining: 504,
    ),
  );

  @override
  Future<Either<Failure, WorshipDashboardSummary>> getSummary({int windowDays = 30, DateTime? now}) async {
    final ref = now ?? DateTime(2026, 12, 8);
    return Right(WorshipDashboardSummary(
      todayDateKey: summary.todayDateKey, todayCompletedPrayers: summary.todayCompletedPrayers,
      morningAzkarDone: summary.morningAzkarDone, wirdDoneToday: summary.wirdDoneToday,
      todayTasbeeh: summary.todayTasbeeh, todayQuranAyahs: summary.todayQuranAyahs,
      windowDays: windowDays, windowPrayersDone: summary.windowPrayersDone,
      windowExpectedPrayers: windowDays * 5, perPrayerCounts: summary.perPrayerCounts,
      dailyActivity: List.generate(windowDays, (i) => WorshipDailyActivity(date: DateTime(ref.year, ref.month, ref.day - (windowDays - 1 - i)), prayersDone: i % 6, hasExtraActivity: i.isEven)),
      windowTasbeehTotal: summary.windowTasbeehTotal, windowQuranAyahsTotal: summary.windowQuranAyahsTotal,
      windowAzkarSessions: summary.windowAzkarSessions, windowFastingDays: 4,
      currentStreak: summary.currentStreak, bestStreak: summary.bestStreak, khatma: summary.khatma,
    ));
  }

  @override
  Future<Either<Failure, Set<PrayerType>>> getCompletedPrayersForDate(String dateKey) async => Right(summary.todayCompletedPrayers);
  @override
  Future<Either<Failure, bool>> togglePrayer(String dateKey, PrayerType type) async => const Right(true);
  @override
  Future<Either<Failure, void>> setPrayerDone(String dateKey, PrayerType type, bool done) async => const Right(null);
  @override
  Future<Either<Failure, bool>> toggleFasting(String dateKey) async => const Right(true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  test('Drift v3 WorshipStatsDao logs prayers, azkar, fasting, streaks & Khatma progress', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final settingsDs = SettingsLocalDataSourceImpl(prefs, quranDao: db.quranDao, tasbeehDao: db.tasbeehDao);
    final ref = DateTime(2026, 12, 8, 12);
    final todayKey = WorshipSummaryCalculator.formatDateKey(ref);
    final yestKey = WorshipSummaryCalculator.formatDateKey(DateTime(2026, 12, 7, 12));

    await db.worshipStatsDao.togglePrayer(todayKey, PrayerType.fajr);
    await db.worshipStatsDao.togglePrayer(todayKey, PrayerType.dhuhr);
    await db.worshipStatsDao.togglePrayer(yestKey, PrayerType.fajr);
    await db.worshipStatsDao.markAzkarDone(todayKey, categoryId: 'morning');
    await db.worshipStatsDao.toggleFasting(todayKey);
    await db.tasbeehDao.recordDailyLog(dateKey: todayKey, tasbeehDelta: 99, quranAyahsDelta: 10);
    await settingsDs.setDailyWirdCount(10);
    await settingsDs.setDailyWirdCursor(300);

    final repo = WorshipStatsRepositoryImpl(dao: db.worshipStatsDao, settingsDs: settingsDs);
    final summary = (await repo.getSummary(windowDays: 30, now: ref)).getOrElse(() => throw AssertionError('expected summary'));

    expect(summary.todayCompletedPrayers, {PrayerType.fajr, PrayerType.dhuhr});
    expect(summary.morningAzkarDone, true);
    expect(summary.todayFastingDone, true);
    expect(summary.windowTasbeehTotal, 99);
    expect(summary.currentStreak, 2);
    expect(summary.khatma.completedAyahs, 299);
    expect(summary.khatma.dailyTargetAyahs, 10);
    expect(summary.khatma.currentAyahInSurah, greaterThan(0));
    expect(summary.dailyActivity.length, 30);

    final checkinCubit = WorshipCheckinCubit(repository: repo);
    await checkinCubit.loadToday(now: ref);
    expect(checkinCubit.state, {PrayerType.fajr, PrayerType.dhuhr});
    await checkinCubit.togglePrayer(PrayerType.asr, now: ref);
    expect(checkinCubit.state, contains(PrayerType.asr));

    await checkinCubit.close();
    await db.close();
  });

  testWidgets('WorshipDashboardScreen renders cleanly on mobile & wide viewports in ar & en', (tester) async {
    for (final cfg in [
      (size: const Size(375, 812), locale: const Locale('ar')),
      (size: const Size(768, 1024), locale: const Locale('en')),
    ]) {
      tester.view.physicalSize = cfg.size;
      tester.view.devicePixelRatio = 1.0;

      await di.sl.reset();
      di.sl.registerFactory(() => WorshipStatsCubit(repository: _FakeWorshipStatsRepo()));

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
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                locale: cfg.locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  EasyLocalization.of(context)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: const WorshipDashboardScreen(),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(WorshipDashboardScreen), findsOneWidget);
      expect(find.byType(WorshipConsistencyRhythm), findsOneWidget);
      if (cfg.locale.languageCode == 'en') {
        expect(find.text('Fajr'), findsAtLeastNWidgets(1));
        expect(find.bySemanticsLabel(RegExp(r"Today's worship balance")), findsOneWidget);
        await tester.tap(find.text('Weekly (7d)'));
        await tester.pumpAndSettle();
        expect(find.text('Weekly Rhythm (Last 7 Days)'), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    }
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
