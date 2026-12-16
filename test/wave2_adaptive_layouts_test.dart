import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/theme/theme_cubit.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/duas/data/datasources/duas_local_data_source.dart';
import 'package:islamic_app/features/duas/data/repositories/duas_repository_impl.dart';
import 'package:islamic_app/features/duas/domain/repositories/duas_repository.dart';
import 'package:islamic_app/features/duas/presentation/cubit/duas_cubit.dart';
import 'package:islamic_app/features/duas/views/duas_screen.dart';
import 'package:islamic_app/features/duas/views/widgets/desktop/duas_desktop_layout.dart';
import 'package:islamic_app/features/duas/views/widgets/mobile/duas_mobile_layout.dart';
import 'package:islamic_app/features/duas/views/widgets/tablet/duas_tablet_layout.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import 'package:islamic_app/features/quran/presentation/cubit/daily_wird_cubit.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/desktop/settings_desktop_layout.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/mobile/settings_mobile_layout.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/tablet/settings_tablet_layout.dart';
import 'package:islamic_app/features/settings/views/settings_screen.dart';
import 'package:islamic_app/features/tasbeeh/data/datasources/tasbeeh_local_data_source.dart';
import 'package:islamic_app/features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import 'package:islamic_app/features/tasbeeh/views/tasbeeh_screen.dart';
import 'package:islamic_app/features/tasbeeh/views/widgets/desktop/tasbeeh_desktop_layout.dart';
import 'package:islamic_app/features/tasbeeh/views/widgets/mobile/tasbeeh_mobile_layout.dart';
import 'package:islamic_app/features/tasbeeh/views/widgets/tablet/tasbeeh_tablet_layout.dart';
import 'package:islamic_app/features/worship_stats/domain/entities/worship_dashboard_summary.dart';
import 'package:islamic_app/features/worship_stats/domain/repositories/worship_stats_repository.dart';
import 'package:islamic_app/features/worship_stats/presentation/cubit/worship_stats_cubit.dart';
import 'package:islamic_app/features/worship_stats/views/widgets/desktop/worship_desktop_layout.dart';
import 'package:islamic_app/features/worship_stats/views/widgets/mobile/worship_mobile_layout.dart';
import 'package:islamic_app/features/worship_stats/views/widgets/tablet/worship_tablet_layout.dart';
import 'package:islamic_app/features/worship_stats/views/worship_dashboard_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'helpers/home_layout_fakes.dart';

class _StubWorshipRepo implements WorshipStatsRepository {
  @override
  Future<Either<Failure, WorshipDashboardSummary>> getSummary({
    int windowDays = 30,
    DateTime? now,
  }) async =>
      const Right(WorshipDashboardSummary(todayDateKey: '2026-12-11'));

  @override
  Future<Either<Failure, Set<PrayerType>>> getCompletedPrayersForDate(String dateKey) =>
      throw UnimplementedError();

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _AssetBundleStub extends CachingAssetBundle {
  final Uint8List _duas = File('assets/duas/duas_catalog.json').readAsBytesSync();
  @override
  Future<ByteData> load(String key) async => key == 'assets/duas/duas_catalog.json'
      ? ByteData.view(_duas.buffer)
      : ByteData.view(File(key).readAsBytesSync().buffer);
  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode((await load(key)).buffer.asUint8List());
}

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
    final ds = SettingsLocalDataSourceImpl(prefs);
    const gateway = MobileAlarmChannelGateway(platformSupportedOverride: false);
    final localNotifs = LocalNotificationsService(gateway: gateway, prefs: prefs);

    di.sl.registerLazySingleton<SharedPreferences>(() => prefs);
    di.sl.registerLazySingleton<SettingsLocalDataSource>(() => ds);
    di.sl.registerFactory(() => SettingsCubit(ds, audioStore: SettingsAudioStore(prefs)));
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
    di.sl.registerFactory(() => WorshipStatsCubit(repository: _StubWorshipRepo()));
    di.sl.registerLazySingleton<TasbeehLocalDataSource>(
      () => TasbeehLocalDataSourceImpl(prefs),
    );
    di.sl.registerFactory(() => TasbeehCubit(localDs: di.sl()));
    di.sl.registerLazySingleton<DuasLocalDataSource>(
      () => DuasLocalDataSourceImpl(assetBundle: _AssetBundleStub()),
    );
    di.sl.registerLazySingleton<DuasRepository>(
      () => DuasRepositoryImpl(localDataSource: di.sl()),
    );
    di.sl.registerFactory(() => DuasCubit(repository: di.sl()));
  });

  tearDown(() async => di.sl.reset());

  Future<void> pumpScreen(
    WidgetTester tester, {
    required Widget screen,
    required Size size,
    Locale locale = const Locale('ar'),
  }) async {
    final prefs = di.sl<SharedPreferences>();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      EasyLocalization(
        key: ValueKey('${screen.runtimeType}_${size.width}_${locale.languageCode}'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: locale,
        fallbackLocale: const Locale('ar'),
        saveLocale: false,
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: size.width >= 600 ? size : const Size(375, 812),
            builder: (_, _) => BlocProvider(
              create: (_) => ThemeCubit(sharedPreferences: prefs),
              child: MaterialApp(
                theme: AppTheme.darkTheme,
                locale: locale,
                supportedLocales: context.supportedLocales,
                localizationsDelegates: [
                  EasyLocalization.of(context)!.delegate,
                  ...GlobalMaterialLocalizations.delegates,
                ],
                home: screen,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(tester.takeException(), isNull);
  }

  testWidgets('SettingsScreen swaps Mobile -> Tablet -> Desktop Studio cleanly', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await pumpScreen(tester, screen: const SettingsScreen(), size: const Size(375, 812));
    expect(find.byType(SettingsMobileLayout), findsOneWidget);

    await pumpScreen(tester, screen: const SettingsScreen(), size: const Size(768, 1024));
    expect(find.byType(SettingsTabletLayout), findsOneWidget);

    await pumpScreen(
      tester,
      screen: const SettingsScreen(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(SettingsDesktopLayout), findsOneWidget);
  });

  testWidgets('WorshipDashboardScreen swaps Mobile -> Tablet -> Desktop shells cleanly', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await pumpScreen(tester, screen: const WorshipDashboardScreen(), size: const Size(375, 812));
    expect(find.byType(WorshipMobileLayout), findsOneWidget);

    await pumpScreen(tester, screen: const WorshipDashboardScreen(), size: const Size(820, 1024));
    expect(find.byType(WorshipTabletLayout), findsOneWidget);

    await pumpScreen(
      tester,
      screen: const WorshipDashboardScreen(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(WorshipDesktopLayout), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 800));
  });

  testWidgets('TasbeehScreen swaps Mobile -> Tablet -> Desktop split & increments via Spacebar', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await pumpScreen(tester, screen: const TasbeehScreen(), size: const Size(375, 812));
    expect(find.byType(TasbeehMobileLayout), findsOneWidget);

    await pumpScreen(tester, screen: const TasbeehScreen(), size: const Size(768, 1024));
    expect(find.byType(TasbeehTabletLayout), findsOneWidget);

    await pumpScreen(
      tester,
      screen: const TasbeehScreen(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(TasbeehDesktopLayout), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.text('1 / 33'), findsOneWidget);
  });

  testWidgets('DuasScreen swaps Mobile -> Tablet -> Desktop Master-Detail cleanly', (tester) async {
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
    await pumpScreen(tester, screen: const DuasScreen(), size: const Size(375, 812));
    expect(find.byType(DuasMobileLayout), findsOneWidget);

    await pumpScreen(tester, screen: const DuasScreen(), size: const Size(768, 1024));
    expect(find.byType(DuasTabletLayout), findsOneWidget);

    await pumpScreen(
      tester,
      screen: const DuasScreen(),
      size: const Size(1280, 800),
      locale: const Locale('en'),
    );
    expect(find.byType(DuasDesktopLayout), findsOneWidget);
  });
}
