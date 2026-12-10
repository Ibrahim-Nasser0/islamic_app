import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/routes/routes.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/custom_app_bar.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/home/views/widgets/home_quick_actions_bar.dart';
import 'package:islamic_app/features/home/views/widgets/prayer_time_card.dart';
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

  testWidgets('HomeQuickActionsBar renders Prayer Log with solidSajadah in ar & en and routes to worshipStats', (tester) async {
    String? pushedRoute;

    for (final cfg in [
      (locale: const Locale('ar'), expectedLabel: 'سجل الصلاة', oldLabel: 'الأدعية'),
      (locale: const Locale('en'), expectedLabel: 'Prayer Log', oldLabel: 'Duas'),
    ]) {
      pushedRoute = null;
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;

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
                onGenerateRoute: (settings) {
                  pushedRoute = settings.name;
                  return MaterialPageRoute<void>(
                    builder: (_) => const Scaffold(body: SizedBox.shrink()),
                  );
                },
                home: const Scaffold(
                  appBar: CustomAppBar(),
                  body: Padding(
                    padding: EdgeInsets.all(12),
                    child: HomeQuickActionsBar(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text(cfg.expectedLabel), findsOneWidget);
      expect(find.text(cfg.oldLabel), findsNothing);
      expect(find.byIcon(FlutterIslamicIcons.solidSajadah), findsOneWidget);
      expect(find.byIcon(FlutterIslamicIcons.prayer), findsNothing);
      expect(find.byIcon(Icons.insights_rounded), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text(cfg.expectedLabel));
      await tester.pump();
      expect(pushedRoute, Routes.worshipStats);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });

  testWidgets('PrayerTimeCard distinguishes 4 states and keeps Sunrise non-tappable', (tester) async {
    bool sunriseTapped = false;
    bool pastTapped = false;
    final now = DateTime(2026, 6, 1, 13, 0);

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
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      const HomeQuickActionsBar(),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          PrayerTimeCard(
                            prayer: PrayerTimeEntry(type: PrayerType.fajr, nameAr: 'الفجر', nameEn: 'Fajr', time: now, icon: Icons.wb_twilight, status: PrayerEntryStatus.past),
                            isLogged: true,
                          ),
                          PrayerTimeCard(
                            prayer: PrayerTimeEntry(type: PrayerType.sunrise, nameAr: 'الشروق', nameEn: 'Sunrise', time: now, icon: Icons.wb_sunny, status: PrayerEntryStatus.past),
                            onTap: () => sunriseTapped = true,
                          ),
                          PrayerTimeCard(
                            prayer: PrayerTimeEntry(type: PrayerType.dhuhr, nameAr: 'الظهر', nameEn: 'Dhuhr', time: now, icon: Icons.sunny, status: PrayerEntryStatus.past),
                            isLogged: false,
                            onTap: () => pastTapped = true,
                          ),
                          PrayerTimeCard(
                            prayer: PrayerTimeEntry(type: PrayerType.asr, nameAr: 'العصر', nameEn: 'Asr', time: now, icon: Icons.wb_sunny_outlined, status: PrayerEntryStatus.next),
                          ),
                        ],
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
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('صلّيت'), findsOneWidget);
    expect(find.text('شروق'), findsOneWidget);
    expect(find.text('سجّلها'), findsOneWidget);
    expect(find.text('القادمة'), findsOneWidget);

    await tester.tap(find.text('الشروق'));
    await tester.tap(find.text('الظهر'));
    await tester.pump();
    expect(sunriseTapped, isFalse);
    expect(pastTapped, isTrue);
    expect(tester.takeException(), isNull);
  });
}
