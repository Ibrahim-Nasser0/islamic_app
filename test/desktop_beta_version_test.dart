import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/config/app_config.dart';
import 'package:islamic_app/core/services/windows/windows_desktop_cubit.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/islamic/desktop_beta_badge.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_island_bridge.dart';
import 'package:islamic_app/features/settings/data/datasources/windows_desktop_store.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_about_card.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_desktop_card.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Desktop Beta Versioning', () {
    test('separates Mobile appVersion (1.1.0) from first Desktop Beta release (0.1.0-beta.1)', () {
      expect(AppConfig.appVersion, '1.1.0');
      expect(AppConfig.desktopVersion, '0.1.0-beta.1');
      expect(AppConfig.desktopBuildNumber, '1');
      expect(AppConfig.displayVersion(desktopOverride: false), '1.1.0');
      expect(AppConfig.displayVersion(desktopOverride: true), '0.1.0-beta.1');
    });

    testWidgets('SettingsDesktopCard & SettingsAboutCard display Desktop Beta badge and version cleanly', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cubit = WindowsDesktopCubit(
        store: WindowsDesktopStore(prefs),
        island: WindowsIslandBridge(windowsOverride: false),
        windowsOverride: false,
      );
      addTearDown(cubit.close);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('ar'),
          fallbackLocale: const Locale('ar'),
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: ScreenUtilInit(
            designSize: const Size(1280, 820),
            builder: (_, _) => Builder(
              builder: (ctx) => BlocProvider.value(
                value: cubit,
                child: MaterialApp(
                  localizationsDelegates: [
                    EasyLocalization.of(ctx)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  supportedLocales: ctx.supportedLocales,
                  locale: ctx.locale,
                  theme: AppTheme.darkTheme,
                  home: const Scaffold(
                    body: SingleChildScrollView(
                      child: Column(
                        children: [
                          SettingsDesktopCard(),
                          SettingsAboutCard(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DesktopBetaBadge), findsNWidgets(2));
      expect(find.textContaining(AppConfig.desktopVersion), findsWidgets);
      expect(find.text('win_desktop_beta_note'.tr()), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
