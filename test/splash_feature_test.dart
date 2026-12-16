import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/routes/routes.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';
import 'package:islamic_app/features/splash/splash_route_resolver.dart';
import 'package:islamic_app/features/splash/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async => di.sl.reset());

  test('SplashRouteResolver resolves fallback route by onboarding status', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ds = SettingsLocalDataSourceImpl(prefs);
    final resolver = SplashRouteResolver(
      notifications: LocalNotificationsService(
        gateway: const MobileAlarmChannelGateway(platformSupportedOverride: false),
        prefs: prefs,
      ),
      settingsDs: ds,
    );

    expect(await resolver.resolveImmediateRoute(), isNull);
    expect(resolver.resolveFallbackRoute(), Routes.onboarding);

    await ds.setOnboardingCompleted();
    expect(resolver.resolveFallbackRoute(), Routes.home);
  });

  testWidgets('SplashScreen honors disableAnimations and navigates cleanly after delay', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final ds = SettingsLocalDataSourceImpl(prefs);
    await ds.setOnboardingCompleted();

    await di.sl.reset();
    di.sl.registerFactory(() => SplashRouteResolver(settingsDs: ds));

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
                Routes.home: (_) => const Scaffold(body: Text('SPLASH_TO_HOME')),
                Routes.onboarding: (_) => const Scaffold(body: Text('ONBOARDING')),
              },
              home: const SplashScreen(),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('SPLASH_TO_HOME'), findsOneWidget);
  });
}
