import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/responsive/window_size_class.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/sanctuary_top_nav_bar.dart';
import 'package:islamic_app/core/widgets/navbar/mobile/morphing_nav_bar.dart';
import 'package:islamic_app/core/widgets/navbar/tablet/sanctuary_nav_rail.dart';
import 'package:islamic_app/features/azkar/data/datasources/azkar_local_data_source.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import 'package:islamic_app/features/home/domain/repositories/prayer_repository.dart';
import 'package:islamic_app/features/home/presentation/cubit/prayer_times_cubit.dart';
import 'package:islamic_app/features/home/views/home_screen.dart';
import 'package:islamic_app/features/home/views/widgets/compact_pinned_hero_card.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/hero_day_arc.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/hero_focus_zone.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/home_desktop_hero_content.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/home_desktop_quick_bar.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import 'package:islamic_app/features/quran/data/datasources/quran_local_data_source.dart';
import 'package:islamic_app/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_app/features/quran/presentation/cubit/daily_wird_cubit.dart';
import 'package:islamic_app/features/quran/presentation/cubit/quran_cubit.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() async {
    await di.sl.reset();
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    di.sl.registerLazySingleton<SharedPreferences>(() => prefs);
    di.sl.registerLazySingleton<SettingsLocalDataSource>(
      () => SettingsLocalDataSourceImpl(prefs),
    );
    di.sl.registerLazySingleton<PrayerRepository>(() => FakePrayerRepository());
    di.sl.registerFactory(() => PrayerTimesCubit(di.sl()));
    di.sl.registerFactory<PermissionReadinessCubit>(
      () => StubPermissionReadinessCubit(),
    );
    di.sl.registerLazySingleton<AzkarLocalDataSource>(
      () => FakeAzkarLocalDataSource(),
    );
    di.sl.registerLazySingleton(() => TimedAzkarCubit(di.sl()));
    di.sl.registerLazySingleton(() => DailyWirdCubit(settingsDs: di.sl()));
    di.sl.registerLazySingleton<QuranLocalDataSource>(
      () => QuranLocalDataSourceImpl(),
    );
    di.sl.registerLazySingleton<QuranRepository>(
      () => QuranRepositoryImpl(localDataSource: di.sl()),
    );
    di.sl.registerFactory(() => QuranCubit(repository: di.sl()));
  });

  tearDown(() async {
    await di.sl.reset();
  });

  Future<void> pumpHomeAtViewport(
    WidgetTester tester, {
    required Size size,
    required Locale locale,
    double textScale = 1.0,
    required AdaptiveNavMode expectedNav,
  }) async {
    final capturedErrors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = capturedErrors.add;

    try {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      final designSize = size.width > 450
          ? Size(size.width / 1.15, size.height / 1.15)
          : const Size(375, 812);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: locale,
          fallbackLocale: const Locale('ar'),
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: designSize,
              minTextAdapt: true,
              splitScreenMode: true,
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                locale: locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  EasyLocalization.of(context)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                builder: (ctx, child) => MediaQuery(
                  data: MediaQuery.of(ctx).copyWith(
                    textScaler: TextScaler.linear(textScale),
                  ),
                  child: child!,
                ),
                home: const HomeScreen(),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(
        capturedErrors,
        isEmpty,
        reason: 'Unexpected FlutterErrors at $size ($locale, x$textScale): '
            '${capturedErrors.map((e) => e.exceptionAsString()).join('\n')}',
      );

      expect(
        find.byType(MorphingNavBar),
        expectedNav == AdaptiveNavMode.bottomBar ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(SanctuaryNavRail),
        expectedNav == AdaptiveNavMode.sideRail ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(SanctuaryTopNavBar),
        expectedNav == AdaptiveNavMode.topBar ? findsOneWidget : findsNothing,
      );
      if (expectedNav == AdaptiveNavMode.topBar) {
        expect(find.byType(HomeDesktopHeroContent), findsOneWidget);
        expect(find.byType(HeroFocusZone), findsOneWidget);
        expect(find.byType(HeroDayArc), findsOneWidget);
        expect(find.byType(HomeDesktopQuickBar), findsOneWidget);
        expect(find.byType(CompactPinnedHeroCard), findsNothing);
        expect(find.text('nav_worship_stats'.tr()), findsOneWidget);
      } else {
        expect(find.byType(CompactPinnedHeroCard), findsOneWidget);
        if (expectedNav == AdaptiveNavMode.bottomBar) {
          expect(find.text('nav_worship_stats'.tr()), findsNothing);
        } else {
          expect(find.text('nav_worship_stats'.tr()), findsOneWidget);
        }
      }

      // Clear widget tree cleanly so timers (e.g. PrayerTimesCubit) dispose.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    } finally {
      FlutterError.onError = previousOnError;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  }

  const viewports = [
    (name: 'compact narrow 320x568', size: Size(320, 568), scale: 1.0, nav: AdaptiveNavMode.bottomBar),
    (name: 'compact 375x812 @ 1.25x', size: Size(375, 812), scale: 1.25, nav: AdaptiveNavMode.bottomBar),
    (name: 'tablet portrait 768x1024', size: Size(768, 1024), scale: 1.0, nav: AdaptiveNavMode.sideRail),
    (name: 'desktop sm 1024x768', size: Size(1024, 768), scale: 1.0, nav: AdaptiveNavMode.topBar),
    (name: 'desktop md 1280x800', size: Size(1280, 800), scale: 1.0, nav: AdaptiveNavMode.topBar),
    (name: 'desktop lg 1440x900', size: Size(1440, 900), scale: 1.0, nav: AdaptiveNavMode.topBar),
    (name: 'desktop xxl 1920x1080', size: Size(1920, 1080), scale: 1.0, nav: AdaptiveNavMode.topBar),
  ];

  for (final vp in viewports) {
    for (final locale in const [Locale('ar'), Locale('en')]) {
      testWidgets(
        'HomeScreen renders without overflow on ${vp.name} (${locale.languageCode})',
        (tester) async {
          await pumpHomeAtViewport(
            tester,
            size: vp.size,
            locale: locale,
            textScale: vp.scale,
            expectedNav: vp.nav,
          );
        },
      );
    }
  }
}
