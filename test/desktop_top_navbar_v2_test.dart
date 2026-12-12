import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/responsive/window_size_class.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/theme/theme_cubit.dart';
import 'package:islamic_app/core/widgets/custom_app_bar.dart';
import 'package:islamic_app/core/widgets/navbar/adaptive_nav_scaffold.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_bismillah_strip.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_brand_lockup.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_nav_pill_group.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_window_controls.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  List<NavItem> buildItems() => [
        NavItem(icon: FlutterIslamicIcons.mosque, label: 'home'.tr()),
        NavItem(icon: FlutterIslamicIcons.quran2, label: 'quran'.tr()),
        NavItem(icon: FlutterIslamicIcons.prayer, label: 'azkar'.tr()),
        NavItem(icon: FlutterIslamicIcons.mohammad, label: 'ahadeth'.tr()),
        NavItem(
          icon: FlutterIslamicIcons.solidSajadah,
          label: 'nav_worship_stats'.tr(),
        ),
      ];

  testWidgets(
      'SanctuaryTopNavBar v2 keeps nav capsule optically centered across sm..xxl, supports Ctrl+1..5, Brand return-home, Theme toggle, and short-height Bismillah collapse',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final themeCubit = ThemeCubit(sharedPreferences: prefs);
    addTearDown(themeCubit.close);
    addTearDown(tester.view.reset);

    int activeTab = 0;

    Future<void> pumpViewport(
      Size size, {
      Locale locale = const Locale('ar'),
      AdaptiveNavMode? navOverride,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        EasyLocalization(
          key: ValueKey('${size.width}x${size.height}_$locale'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: locale,
          fallbackLocale: const Locale('ar'),
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (ctx) => BlocProvider.value(
              value: themeCubit,
              child: ScreenUtilInit(
                designSize: size,
                builder: (_, _) => MaterialApp(
                  theme: AppTheme.lightTheme,
                  darkTheme: AppTheme.darkTheme,
                  themeMode: ThemeMode.dark,
                  locale: locale,
                  supportedLocales: ctx.supportedLocales,
                  localizationsDelegates: [
                    EasyLocalization.of(ctx)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  home: StatefulBuilder(
                    builder: (_, setState) => AdaptiveNavScaffold(
                      currentIndex: activeTab,
                      showDesktopWindowControls: false,
                      desktopNavOverride: navOverride,
                      onTap: (i) => setState(() => activeTab = i),
                      items: buildItems(),
                      tabs: List.generate(
                        5,
                        (i) => Center(child: Text('VIEW_$i')),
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
    }

    // 1. Exact True Optical Center across sm (1080), lg (1440), and xxl (1920)
    for (final w in [1080.0, 1440.0, 1920.0]) {
      await pumpViewport(Size(w, 820));
      final navCenter = tester.getCenter(find.byType(DesktopNavPillGroup));
      final bismillahCenter = tester.getCenter(find.byType(DesktopBismillahStrip));
      expect((navCenter.dx - bismillahCenter.dx).abs(), lessThanOrEqualTo(1.0));
      expect(tester.takeException(), isNull);
    }

    // 2. Keyboard shortcut Ctrl+3 switches to Tab 2, Brand Lockup returns to Home (Tab 0)
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.digit3);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pumpAndSettle();
    expect(activeTab, 2);
    expect(find.text('VIEW_2'), findsOneWidget);

    await tester.tap(find.byType(DesktopBrandLockup));
    await tester.pumpAndSettle();
    expect(activeTab, 0);
    expect(find.text('VIEW_0'), findsOneWidget);

    // 3. Quick Theme Toggle flips ThemeCubit from Dark -> Light
    expect(themeCubit.state, ThemeMode.dark);
    await tester.tap(find.byIcon(Icons.light_mode_rounded));
    await tester.pumpAndSettle();
    expect(themeCubit.state, ThemeMode.light);

    // 4. Short vertical window (< 640) collapses Bismillah ribbon; pinned 900px topBar has 0 overflow
    await pumpViewport(const Size(1280, 590));
    expect(find.byType(DesktopBismillahStrip), findsNothing);

    await pumpViewport(
      const Size(900, 720),
      locale: const Locale('en'),
      navOverride: AdaptiveNavMode.topBar,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('CustomAppBar integrates DesktopWindowControls cleanly on Windows sub-screens',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 760);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('ar'),
        fallbackLocale: const Locale('ar'),
        saveLocale: false,
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (ctx) => ScreenUtilInit(
            designSize: const Size(1280, 760),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.darkTheme,
              locale: const Locale('ar'),
              supportedLocales: ctx.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(ctx)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const Scaffold(
                appBar: CustomAppBar(
                  title: 'الإعدادات',
                  showBackButton: true,
                  showSettingsButton: false,
                  showWindowsChrome: true,
                ),
                body: SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DesktopWindowControls), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
