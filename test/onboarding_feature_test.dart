import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/routes/routes.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/data/datasources/prayer_calculation_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import 'package:islamic_app/features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import 'package:islamic_app/features/onboarding/data/repositories/onboarding_repository_impl.dart';
import 'package:islamic_app/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:islamic_app/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:islamic_app/features/onboarding/presentation/views/on_boarding_view.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_audio_store.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async => di.sl.reset());

  test('OnboardingCubit tracks page index and persists completion via OnboardingRepository', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ds = SettingsLocalDataSourceImpl(prefs);
    final repo = OnboardingRepositoryImpl(settingsDs: ds);
    final cubit = OnboardingCubit(repository: repo);

    expect(cubit.state.currentPage, 0);
    expect(cubit.state.isCompleted, isFalse);

    cubit.setPage(2);
    expect(cubit.state.currentPage, 2);

    await cubit.completeOnboarding();
    expect(cubit.state.isCompleted, isTrue);
    expect(ds.hasCompletedOnboarding(), isTrue);
    await cubit.close();
  });

  testWidgets('OnBoardingView renders cleanly in EN with disableAnimations and skips to home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ds = SettingsLocalDataSourceImpl(prefs);

    await di.sl.reset();
    di.sl.registerLazySingleton<OnboardingRepository>(() => OnboardingRepositoryImpl(settingsDs: ds));
    di.sl.registerFactory(() => OnboardingCubit(repository: di.sl()));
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

    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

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
              locale: const Locale('en'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              builder: (ctx, child) => MediaQuery(
                data: MediaQuery.of(ctx).copyWith(disableAnimations: true),
                child: child!,
              ),
              routes: {
                Routes.home: (_) => const Scaffold(body: Text('HOME_ROUTE')),
              },
              home: const OnBoardingView(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel(RegExp(r'Next \(1 of')), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(ds.hasCompletedOnboarding(), isTrue);
    expect(find.text('HOME_ROUTE'), findsOneWidget);
  });
}
