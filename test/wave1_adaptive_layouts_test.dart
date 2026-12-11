import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/azkar/data/datasources/azkar_local_data_source.dart';
import 'package:islamic_app/features/azkar/data/repositories/azkar_repository_impl.dart';
import 'package:islamic_app/features/azkar/domain/repositories/azkar_repository.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import 'package:islamic_app/features/azkar/views/widgets/desktop/azkar_desktop_tab_layout.dart';
import 'package:islamic_app/features/azkar/views/widgets/mobile/azkar_mobile_tab_layout.dart';
import 'package:islamic_app/features/azkar/views/widgets/tablet/azkar_tablet_tab_layout.dart';
import 'package:islamic_app/features/hadith/views/widgets/desktop/hadith_desktop_tab_layout.dart';
import 'package:islamic_app/features/hadith/views/widgets/mobile/hadith_mobile_tab_layout.dart';
import 'package:islamic_app/features/hadith/views/widgets/tablet/hadith_tablet_tab_layout.dart';
import 'package:islamic_app/features/home/views/widgets/ahadith_tab_view.dart';
import 'package:islamic_app/features/home/views/widgets/azkar_tab_view.dart';
import 'package:islamic_app/features/home/views/widgets/quran_tab_view.dart';
import 'package:islamic_app/features/quran/data/datasources/quran_local_data_source.dart';
import 'package:islamic_app/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_app/features/quran/presentation/cubit/quran_cubit.dart';
import 'package:islamic_app/features/quran/views/widgets/desktop/quran_desktop_tab_layout.dart';
import 'package:islamic_app/features/quran/views/widgets/mobile/quran_mobile_tab_layout.dart';
import 'package:islamic_app/features/quran/views/widgets/tablet/quran_tablet_tab_layout.dart';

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
    di.sl.registerLazySingleton<AzkarLocalDataSource>(
      () => FakeAzkarLocalDataSource(),
    );
    di.sl.registerLazySingleton<AzkarRepository>(
      () => AzkarRepositoryImpl(localDataSource: di.sl()),
    );
    di.sl.registerFactory(() => AzkarCubit(repository: di.sl()));
    di.sl.registerLazySingleton(() => TimedAzkarCubit(di.sl()));
    di.sl.registerLazySingleton<QuranLocalDataSource>(
      () => QuranLocalDataSourceImpl(),
    );
    di.sl.registerLazySingleton<QuranRepository>(
      () => QuranRepositoryImpl(localDataSource: di.sl()),
    );
    di.sl.registerFactory(() => QuranCubit(repository: di.sl()));
  });

  tearDown(() async => di.sl.reset());

  Future<void> pumpTab(
    WidgetTester tester, {
    required Widget tab,
    required Size size,
    Locale locale = const Locale('ar'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      EasyLocalization(
        key: ValueKey('${tab.runtimeType}_${size.width}_${locale.languageCode}'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: locale,
        fallbackLocale: const Locale('ar'),
        saveLocale: false,
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: size.width >= 600 ? size : const Size(375, 812),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.darkTheme,
              locale: locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: Scaffold(body: tab),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(tester.takeException(), isNull);
  }

  testWidgets('QuranTabView swaps Mobile -> Tablet -> Desktop shells cleanly',
      (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await pumpTab(tester, tab: const QuranTabView(), size: const Size(375, 812));
    expect(find.byType(QuranMobileTabLayout), findsOneWidget);

    await pumpTab(tester, tab: const QuranTabView(), size: const Size(768, 1024));
    expect(find.byType(QuranTabletTabLayout), findsOneWidget);

    await pumpTab(
      tester,
      tab: const QuranTabView(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(QuranDesktopTabLayout), findsOneWidget);
  });

  testWidgets('AzkarTabView swaps Mobile -> Tablet -> Desktop Master-Detail cleanly',
      (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await pumpTab(tester, tab: const AzkarTabView(), size: const Size(375, 812));
    expect(find.byType(AzkarMobileTabLayout), findsOneWidget);

    await pumpTab(tester, tab: const AzkarTabView(), size: const Size(768, 1024));
    expect(find.byType(AzkarTabletTabLayout), findsOneWidget);

    await pumpTab(
      tester,
      tab: const AzkarTabView(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(AzkarDesktopTabLayout), findsOneWidget);
  });

  testWidgets('AhadithTabView swaps Mobile -> Tablet -> Desktop shells cleanly',
      (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await pumpTab(tester, tab: const AhadithTabView(), size: const Size(375, 812));
    expect(find.byType(HadithMobileTabLayout), findsOneWidget);

    await pumpTab(tester, tab: const AhadithTabView(), size: const Size(768, 1024));
    expect(find.byType(HadithTabletTabLayout), findsOneWidget);

    await pumpTab(
      tester,
      tab: const AhadithTabView(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(HadithDesktopTabLayout), findsOneWidget);
  });
}
