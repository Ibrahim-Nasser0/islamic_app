import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/data/datasources/hijri_date_helper.dart';
import 'package:islamic_app/features/seasonal/data/datasources/eid_and_qadr_catalog.dart';
import 'package:islamic_app/features/seasonal/data/repositories/seasonal_repository_impl.dart';
import 'package:islamic_app/features/seasonal/domain/entities/seasonal_entities.dart';
import 'package:islamic_app/features/seasonal/domain/services/ramadan_imsakiyah_service.dart';
import 'package:islamic_app/features/seasonal/domain/services/seasonal_mode_service.dart';
import 'package:islamic_app/features/seasonal/presentation/cubit/seasonal_cubit.dart';
import 'package:islamic_app/features/seasonal/views/eid_mode_screen.dart';
import 'package:islamic_app/features/seasonal/views/ramadan_mode_screen.dart';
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

  test('SeasonalModeService automatically activates Ramadan, Eid al-Fitr, and Eid al-Adha', () {
    const svc = SeasonalModeService();

    final ramadan1 = HijriDateHelper.hijriToGregorian(1448, 9, 5);
    expect(svc.resolve(now: ramadan1).mode, SeasonalMode.ramadan);

    final fitr1 = HijriDateHelper.hijriToGregorian(1448, 10, 1);
    expect(svc.resolve(now: fitr1).mode, SeasonalMode.eidAlFitr);

    final adha10 = HijriDateHelper.hijriToGregorian(1448, 12, 10);
    expect(svc.resolve(now: adha10).mode, SeasonalMode.eidAlAdha);

    final regDay = HijriDateHelper.hijriToGregorian(1448, 6, 15);
    expect(svc.resolve(now: regDay).mode, SeasonalMode.standard);
    expect(
      svc.resolve(now: regDay, preference: SeasonalModePreference.ramadanPreview).mode,
      SeasonalMode.ramadan,
    );
  });

  test('RamadanImsakiyahService builds accurate offline 29/30-day timetable with odd nights', () {
    final imsakiyah = RamadanImsakiyahService().generateMonth(
      hijriYear: 1448,
      latitude: 30.0444,
      longitude: 31.2357,
      locationNameAr: 'القاهرة',
      locationNameEn: 'Cairo',
      imsakOffsetMinutes: 10,
    );

    expect(imsakiyah.length == 29 || imsakiyah.length == 30, true);
    final day27 = imsakiyah.firstWhere((d) => d.ramadanDay == 27);
    expect(day27.isOddNight, true);
    expect(day27.fajr.difference(day27.imsak), const Duration(minutes: 10));
    expect(day27.imsak.isBefore(day27.fajr), true);
    expect(day27.fajr.isBefore(day27.maghrib), true);
    expect(day27.lastThirdStart.isAfter(day27.maghrib), true);
  });

  testWidgets('RamadanModeScreen and EidModeScreen render cleanly keeping Arabic sacred formulas', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settingsDs = SettingsLocalDataSourceImpl(prefs);
    await settingsDs.setSeasonalModePreference('ramadan');

    await di.sl.reset();
    di.sl.registerFactory(
      () => SeasonalCubit(repository: SeasonalRepositoryImpl(settingsDs: settingsDs)),
    );

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('en'),
        fallbackLocale: const Locale('ar'),
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              locale: const Locale('en'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const RamadanModeScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.byType(RamadanModeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);

    await settingsDs.setSeasonalModePreference('eid_fitr');
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('en'),
        fallbackLocale: const Locale('ar'),
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.darkTheme,
              locale: const Locale('en'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const EidModeScreen(),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.textContaining('اللَّهُ أَكْبَرُ'), findsWidgets);
    expect(tester.takeException(), isNull);
    expect(EidAndQadrCatalog.eidSunnahs(isAlFitr: true), isNotEmpty);
  });
}
