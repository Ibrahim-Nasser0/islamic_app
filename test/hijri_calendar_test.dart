import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/hijri_calendar/data/repositories/hijri_calendar_repository_impl.dart';
import 'package:islamic_app/features/hijri_calendar/domain/repositories/hijri_calendar_repository.dart';
import 'package:islamic_app/features/hijri_calendar/domain/usecases/build_hijri_month_use_case.dart';
import 'package:islamic_app/features/hijri_calendar/presentation/cubit/hijri_calendar_cubit.dart';
import 'package:islamic_app/features/hijri_calendar/views/hijri_calendar_screen.dart';
import 'package:islamic_app/features/home/data/datasources/hijri_date_helper.dart';
import 'package:islamic_app/features/home/data/datasources/hijri_occasions_catalog.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  test('HijriDateHelper round-trips 36 consecutive Hijri months accurately', () {
    for (final offset in [-4, -1, 0, 1, 4]) {
      for (int hYear = 1446; hYear <= 1448; hYear++) {
        for (int hMonth = 1; hMonth <= 12; hMonth++) {
          final len = HijriDateHelper.getHijriMonthLength(
            hYear,
            hMonth,
            dayOffset: offset,
          );
          expect(len == 29 || len == 30, true);
          for (int hDay = 1; hDay <= len; hDay++) {
            final g = HijriDateHelper.hijriToGregorian(
              hYear,
              hMonth,
              hDay,
              dayOffset: offset,
            );
            final back = HijriDateHelper.getHijriDate(g, dayOffset: offset);
            expect(back.year, hYear);
            expect(back.month, hMonth);
            expect(back.day, hDay);
          }
        }
      }
    }
  });

  test('HijriOccasionsCatalog marks sacred dates & excludes Tashreeq from fasting', () {
    final arafah = HijriOccasionsCatalog.getOccasions(
      hMonth: 12,
      hDay: 9,
      weekday: DateTime.wednesday,
    );
    expect(arafah.any((o) => o.id == 'arafah'), true);

    final tashreeq13 = HijriOccasionsCatalog.getOccasions(
      hMonth: 12,
      hDay: 13,
      weekday: DateTime.monday,
    );
    expect(tashreeq13.any((o) => o.id == 'tashreeq'), true);
    expect(tashreeq13.any((o) => o.id == 'white_days'), false);
    expect(tashreeq13.any((o) => o.id == 'sunnah_mon'), false);

    final whiteMon = HijriOccasionsCatalog.getOccasions(
      hMonth: 7,
      hDay: 14,
      weekday: DateTime.monday,
    );
    expect(whiteMon.any((o) => o.id == 'white_days'), true);
    expect(whiteMon.any((o) => o.id == 'sunnah_mon'), true);
  });

  test('HijriCalendarCubit navigates months, updates moon offset & calculates daily prayers', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settingsDs = SettingsLocalDataSourceImpl(prefs);
    final repo = HijriCalendarRepositoryImpl(settingsDs: settingsDs);
    final cubit = HijriCalendarCubit(
      buildMonthUseCase: BuildHijriMonthUseCase(
        calculationService: PrayerCalculationService(),
      ),
      repository: repo,
    );

    await cubit.loadInitial(nowOverride: DateTime(2026, 12, 7, 10, 0));
    expect(cubit.state.isLoading, false);
    expect(cubit.state.displayedYear, 1448);
    expect(cubit.state.displayedMonth, 6);
    expect(cubit.state.selectedSchedule?.prayers, hasLength(6));

    await cubit.goToNextMonth();
    expect(cubit.state.displayedMonth, 7);
    expect(cubit.state.isViewingToday, false);

    await cubit.updateDayOffset(4);
    expect(settingsDs.getHijriDayOffset(), 4);
    expect(cubit.state.hijriDayOffset, 4);

    await cubit.updateDayOffset(-4);
    expect(settingsDs.getHijriDayOffset(), -4);
    expect(cubit.state.hijriDayOffset, -4);

    await cubit.close();
  });

  testWidgets('HijriCalendarScreen renders cleanly in Arabic and English without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    for (final locale in [const Locale('ar'), const Locale('en')]) {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final settingsDs = SettingsLocalDataSourceImpl(prefs);
      await di.sl.reset();
      di.sl.registerLazySingleton<SettingsLocalDataSource>(() => settingsDs);
      di.sl.registerLazySingleton(
        () => BuildHijriMonthUseCase(
          calculationService: PrayerCalculationService(),
        ),
      );
      di.sl.registerLazySingleton<HijriCalendarRepository>(
        () => HijriCalendarRepositoryImpl(settingsDs: di.sl()),
      );
      di.sl.registerFactory(
        () => HijriCalendarCubit(
          buildMonthUseCase: di.sl(),
          repository: di.sl(),
        ),
      );

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: locale,
          fallbackLocale: const Locale('ar'),
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(375, 812),
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                locale: locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  EasyLocalization.of(context)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    textScaler: const TextScaler.linear(1.25),
                  ),
                  child: const HijriCalendarScreen(),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(HijriCalendarScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
