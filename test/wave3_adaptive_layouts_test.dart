import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/services/location_preference_service.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/hijri_calendar/data/repositories/hijri_calendar_repository_impl.dart';
import 'package:islamic_app/features/hijri_calendar/domain/repositories/hijri_calendar_repository.dart';
import 'package:islamic_app/features/hijri_calendar/domain/usecases/build_hijri_month_use_case.dart';
import 'package:islamic_app/features/hijri_calendar/presentation/cubit/hijri_calendar_cubit.dart';
import 'package:islamic_app/features/hijri_calendar/views/hijri_calendar_screen.dart';
import 'package:islamic_app/features/hijri_calendar/views/widgets/desktop/hijri_desktop_layout.dart';
import 'package:islamic_app/features/hijri_calendar/views/widgets/mobile/hijri_mobile_layout.dart';
import 'package:islamic_app/features/hijri_calendar/views/widgets/tablet/hijri_tablet_layout.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/mosques/data/datasources/mosques_remote_data_source.dart';
import 'package:islamic_app/features/mosques/data/models/mosque_model.dart';
import 'package:islamic_app/features/mosques/data/repositories/mosques_repository_impl.dart';
import 'package:islamic_app/features/mosques/domain/repositories/mosques_repository.dart';
import 'package:islamic_app/features/mosques/presentation/cubit/mosques_cubit.dart';
import 'package:islamic_app/features/mosques/presentation/views/mosques_screen.dart';
import 'package:islamic_app/features/mosques/presentation/views/widgets/desktop/mosques_desktop_layout.dart';
import 'package:islamic_app/features/mosques/presentation/views/widgets/mobile/mosques_mobile_layout.dart';
import 'package:islamic_app/features/mosques/presentation/views/widgets/mosques_list_view.dart';
import 'package:islamic_app/features/mosques/presentation/views/widgets/mosques_map_view.dart';
import 'package:islamic_app/features/mosques/presentation/views/widgets/tablet/mosques_tablet_layout.dart';
import 'package:islamic_app/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:islamic_app/features/qibla/presentation/cubit/qibla_cubit.dart';
import 'package:islamic_app/features/qibla/views/qibla_screen.dart';
import 'package:islamic_app/features/qibla/views/widgets/desktop/qibla_desktop_layout.dart';
import 'package:islamic_app/features/qibla/views/widgets/mobile/qibla_mobile_layout.dart';
import 'package:islamic_app/features/qibla/views/widgets/qibla_kaaba_map.dart';
import 'package:islamic_app/features/qibla/views/widgets/tablet/qibla_tablet_layout.dart';
import 'package:islamic_app/features/seasonal/data/repositories/seasonal_repository_impl.dart';
import 'package:islamic_app/features/seasonal/presentation/cubit/seasonal_cubit.dart';
import 'package:islamic_app/features/seasonal/views/eid_mode_screen.dart';
import 'package:islamic_app/features/seasonal/views/ramadan_mode_screen.dart';
import 'package:islamic_app/features/seasonal/views/widgets/desktop/eid_desktop_layout.dart';
import 'package:islamic_app/features/seasonal/views/widgets/desktop/ramadan_desktop_layout.dart';
import 'package:islamic_app/features/seasonal/views/widgets/mobile/eid_mobile_layout.dart';
import 'package:islamic_app/features/seasonal/views/widgets/mobile/ramadan_mobile_layout.dart';
import 'package:islamic_app/features/seasonal/views/widgets/ramadan_imsakiyah_table.dart';
import 'package:islamic_app/features/seasonal/views/widgets/ramadan_last_ten_tab.dart';
import 'package:islamic_app/features/seasonal/views/widgets/tablet/eid_tablet_layout.dart';
import 'package:islamic_app/features/seasonal/views/widgets/tablet/ramadan_tablet_layout.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeMosquesRemoteDs implements MosquesRemoteDataSource {
  @override
  Future<List<MosqueModel>> fetchNearbyMosques({
    required double latitude,
    required double longitude,
    required double radiusInMeters,
  }) async =>
      const [
        MosqueModel(
          id: '1',
          name: 'مسجد النور',
          latitude: 30.045,
          longitude: 31.236,
          distanceInMeters: 420,
        ),
        MosqueModel(
          id: '2',
          name: 'مسجد الفتح',
          latitude: 30.055,
          longitude: 31.246,
          distanceInMeters: 1200,
        ),
      ];
}

class _FakeQiblaRepository implements QiblaRepository {
  @override
  Future<Either<Failure, QiblaCoordinates>> getCurrentCoordinates() async =>
      const Right((
        latitude: 30.0444,
        longitude: 31.2357,
        nameAr: 'القاهرة، مصر',
        nameEn: 'Cairo, Egypt',
      ));

  @override
  Stream<double?>? get headingStream => null;
}

SavedLocationRecord _fakeLoc() => (
      latitude: 30.0444,
      longitude: 31.2357,
      nameAr: 'القاهرة',
      nameEn: 'Cairo',
      isManual: true,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  late SettingsLocalDataSourceImpl settingsDs;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    settingsDs = SettingsLocalDataSourceImpl(prefs);
    await di.sl.reset();

    final mosquesRepo = MosquesRepositoryImpl(remoteDataSource: _FakeMosquesRemoteDs());
    di.sl.registerLazySingleton<MosquesRepository>(() => mosquesRepo);
    di.sl.registerFactory(
      () => MosquesCubit(repository: di.sl(), loadLocation: () async => _fakeLoc()),
    );

    di.sl.registerFactory(() => QiblaCubit(_FakeQiblaRepository()));

    final hijriRepo = HijriCalendarRepositoryImpl(settingsDs: settingsDs);
    di.sl.registerLazySingleton<HijriCalendarRepository>(() => hijriRepo);
    di.sl.registerFactory(
      () => HijriCalendarCubit(
        buildMonthUseCase: BuildHijriMonthUseCase(
          calculationService: PrayerCalculationService(),
        ),
        repository: di.sl(),
      ),
    );

    di.sl.registerFactory(
      () => SeasonalCubit(repository: SeasonalRepositoryImpl(settingsDs: settingsDs)),
    );
  });

  tearDown(() async => di.sl.reset());

  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size,
    Widget child, {
    Locale locale = const Locale('ar'),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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
              locale: locale,
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: child,
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> disposeTree(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 800));
  }

  testWidgets('MosquesScreen renders Mobile, Tablet, and 60/40 Split Desktop layouts', (tester) async {
    await pumpAtSize(tester, const Size(375, 812), const MosquesScreen(), locale: const Locale('en'));
    expect(find.byType(MosquesMobileLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(840, 1080), const MosquesScreen(), locale: const Locale('en'));
    expect(find.byType(MosquesTabletLayout), findsOneWidget);
    await tester.tap(find.byTooltip('List'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(MosquesListView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(1280, 800), const MosquesScreen());
    expect(find.byType(MosquesDesktopLayout), findsOneWidget);
    expect(find.byType(MosquesMapView), findsOneWidget);
    expect(find.byType(MosquesListView), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeTree(tester);
  });

  testWidgets('QiblaScreen renders Mobile/Tablet compass and Desktop Geodesic Kaaba Map', (tester) async {
    await pumpAtSize(tester, const Size(375, 812), const QiblaScreen());
    expect(find.byType(QiblaMobileLayout), findsOneWidget);
    expect(find.byType(QiblaKaabaMap), findsNothing);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(840, 1080), const QiblaScreen(), locale: const Locale('en'));
    expect(find.byType(QiblaTabletLayout), findsOneWidget);
    expect(find.byType(QiblaKaabaMap), findsNothing);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(1280, 800), const QiblaScreen());
    expect(find.byType(QiblaDesktopLayout), findsOneWidget);
    expect(find.byType(QiblaKaabaMap), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeTree(tester);
  });

  testWidgets('HijriCalendarScreen renders Mobile, Tablet, and Desktop layouts', (tester) async {
    await pumpAtSize(tester, const Size(375, 812), const HijriCalendarScreen());
    expect(find.byType(HijriMobileLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(840, 1080), const HijriCalendarScreen(), locale: const Locale('en'));
    expect(find.byType(HijriTabletLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(1280, 800), const HijriCalendarScreen());
    expect(find.byType(HijriDesktopLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeTree(tester);
  });

  testWidgets('RamadanModeScreen and EidModeScreen adapt cleanly across all 3 device tiers', (tester) async {
    await settingsDs.setSeasonalModePreference('ramadan');
    await pumpAtSize(tester, const Size(375, 812), const RamadanModeScreen());
    expect(find.byType(RamadanMobileLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(840, 1080), const RamadanModeScreen(), locale: const Locale('en'));
    expect(find.byType(RamadanTabletLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(1280, 800), const RamadanModeScreen());
    expect(find.byType(RamadanDesktopLayout), findsOneWidget);
    expect(find.byType(RamadanImsakiyahTable), findsOneWidget);
    expect(find.byType(RamadanLastTenTab), findsOneWidget);
    expect(tester.takeException(), isNull);

    await settingsDs.setSeasonalModePreference('eid_fitr');
    await pumpAtSize(tester, const Size(375, 812), const EidModeScreen());
    expect(find.byType(EidMobileLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(840, 1080), const EidModeScreen(), locale: const Locale('en'));
    expect(find.byType(EidTabletLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await pumpAtSize(tester, const Size(1280, 800), const EidModeScreen());
    expect(find.byType(EidDesktopLayout), findsOneWidget);
    expect(tester.takeException(), isNull);

    await disposeTree(tester);
  });
}
