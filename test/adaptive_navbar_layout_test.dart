import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/responsive/responsive.dart';
import 'package:islamic_app/core/routes/routes.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/navbar/adaptive_nav_scaffold.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_bismillah_strip.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_nav_pill_group.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/desktop_top_actions.dart';
import 'package:islamic_app/core/widgets/navbar/desktop/sanctuary_top_nav_bar.dart';
import 'package:islamic_app/core/widgets/navbar/mobile/morphing_nav_bar.dart';
import 'package:islamic_app/core/widgets/navbar/tablet/sanctuary_nav_rail.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Per-Device Responsive Specs (Mobile, Tablet, Desktop × sm..xxl)', () {
    test('resolves all 15 Device × Tier buckets accurately', () {
      // Mobile (< 600)
      expect(ResponsiveSpec.fromWidth(320).tier, ResponsiveSizeTier.sm);
      expect(ResponsiveSpec.fromWidth(375).tier, ResponsiveSizeTier.md);
      expect(ResponsiveSpec.fromWidth(412).tier, ResponsiveSizeTier.lg);
      expect(ResponsiveSpec.fromWidth(480).tier, ResponsiveSizeTier.xl);
      expect(ResponsiveSpec.fromWidth(560).tier, ResponsiveSizeTier.xxl);
      expect(ResponsiveSpec.fromWidth(560).isMobile, isTrue);

      // Tablet (600 – 1023)
      expect(ResponsiveSpec.fromWidth(640).tier, ResponsiveSizeTier.sm);
      expect(ResponsiveSpec.fromWidth(768).tier, ResponsiveSizeTier.md);
      expect(ResponsiveSpec.fromWidth(820).tier, ResponsiveSizeTier.lg);
      expect(ResponsiveSpec.fromWidth(900).tier, ResponsiveSizeTier.xl);
      expect(ResponsiveSpec.fromWidth(1000).tier, ResponsiveSizeTier.xxl);
      expect(ResponsiveSpec.fromWidth(768).extendNavRail, isFalse);
      expect(ResponsiveSpec.fromWidth(820).extendNavRail, isTrue);

      // Desktop (>= 1024)
      expect(ResponsiveSpec.fromWidth(1080).tier, ResponsiveSizeTier.sm);
      expect(ResponsiveSpec.fromWidth(1280).tier, ResponsiveSizeTier.md);
      expect(ResponsiveSpec.fromWidth(1440).tier, ResponsiveSizeTier.lg);
      expect(ResponsiveSpec.fromWidth(1720).tier, ResponsiveSizeTier.xl);
      expect(ResponsiveSpec.fromWidth(2560).tier, ResponsiveSizeTier.xxl);
      expect(ResponsiveSpec.fromWidth(1440).gridColumns, 4);
      expect(ResponsiveSpec.fromWidth(2560).contentMaxWidth, 1480);

      // AdaptiveNavMode alignment
      expect(AdaptiveNavMode.fromWidth(390), AdaptiveNavMode.bottomBar);
      expect(AdaptiveNavMode.fromWidth(768), AdaptiveNavMode.sideRail);
      expect(AdaptiveNavMode.fromWidth(1280), AdaptiveNavMode.topBar);
    });

    test('ResponsiveSizeTier.select cascades cleanly when intermediate tiers are omitted', () {
      final tabletMd = ResponsiveSpec.fromWidth(768);
      final tabletXl = ResponsiveSpec.fromWidth(920);
      expect(tabletMd.tierValue(sm: 1, lg: 3), 1);
      expect(tabletXl.tierValue(sm: 1, lg: 3), 3);
    });
  });

  group('AdaptiveLayoutBuilder (simple, tiered sm..xxl, and spec modes)', () {
    testWidgets('selects mobile, tablet, and desktop builders from parent constraints',
        (tester) async {
      tester.view.physicalSize = const Size(1400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<void> pumpWidth(double w) => tester.pumpWidget(
            MaterialApp(
              home: Center(
                child: SizedBox(
                  width: w,
                  height: 400,
                  child: AdaptiveLayoutBuilder(
                    mobile: (_, _) => const Text('MOBILE_SLOT'),
                    tablet: (_, _) => const Text('TABLET_SLOT'),
                    desktop: (_, _) => const Text('DESKTOP_SLOT'),
                  ),
                ),
              ),
            ),
          );

      await pumpWidth(400);
      expect(find.text('MOBILE_SLOT'), findsOneWidget);

      await pumpWidth(768);
      expect(find.text('TABLET_SLOT'), findsOneWidget);

      await pumpWidth(1180);
      expect(find.text('DESKTOP_SLOT'), findsOneWidget);
    });

    testWidgets('AdaptiveLayoutBuilder.tiered supports sm..xxl and sparse tablet fallback',
        (tester) async {
      tester.view.physicalSize = const Size(2100, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      Future<void> pumpWidth(double w) => tester.pumpWidget(
            MaterialApp(
              home: Center(
                child: SizedBox(
                  width: w,
                  height: 400,
                  child: AdaptiveLayoutBuilder.tiered(
                    mobile: AdaptiveTierSlot(
                      sm: (_, _, s) => Text('M_SM_${s.horizontalGutter.toInt()}'),
                      md: (_, _, s) => Text('M_MD_${s.horizontalGutter.toInt()}'),
                      xl: (_, _, s) => Text('M_XL_${s.gridColumns}'),
                    ),
                    // Sparse Tablet slot: defines ONLY sm & lg — md cascades to sm, xl/xxl cascade to lg!
                    tablet: AdaptiveTierSlot(
                      sm: (_, _, s) => Text('T_COMPACT_${s.tier.name}'),
                      lg: (_, _, s) => Text('T_WIDE_${s.tier.name}'),
                    ),
                    desktop: AdaptiveTierSlot(
                      sm: (_, _, _) => const Text('D_SM'),
                      lg: (_, _, _) => const Text('D_LG'),
                      xxl: (_, _, s) => Text('D_XXL_${s.contentMaxWidth.toInt()}'),
                    ),
                  ),
                ),
              ),
            ),
          );

      await pumpWidth(340);
      expect(find.text('M_SM_12'), findsOneWidget);

      await pumpWidth(420); // mobile lg -> cascades to md builder with live lg spec!
      expect(find.text('M_MD_18'), findsOneWidget);

      await pumpWidth(540); // mobile xxl -> cascades to xl!
      expect(find.text('M_XL_3'), findsOneWidget);

      await pumpWidth(750); // tablet md -> cascades to tablet sm!
      expect(find.text('T_COMPACT_md'), findsOneWidget);

      await pumpWidth(980); // tablet xxl -> cascades to tablet lg!
      expect(find.text('T_WIDE_xxl'), findsOneWidget);

      await pumpWidth(1280); // desktop md -> cascades to desktop sm!
      expect(find.text('D_SM'), findsOneWidget);

      await pumpWidth(1600); // desktop lg
      expect(find.text('D_LG'), findsOneWidget);

      await pumpWidth(1980); // desktop xxl
      expect(find.text('D_XXL_1480'), findsOneWidget);
    });

    testWidgets('AdaptiveLayoutBuilder.spec passes live ResponsiveSpec cleanly',
        (tester) async {
      tester.view.physicalSize = const Size(1500, 700);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        MaterialApp(
          home: AdaptiveLayoutBuilder.spec(
            builder: (_, _, spec) =>
                Text('${spec.deviceClass.name}:${spec.tier.name}:${spec.gridColumns}'),
          ),
        ),
      );
      expect(find.text('expanded:lg:4'), findsOneWidget);
    });
  });

  group('AdaptiveNavScaffold', () {
    testWidgets('switches live across Bottom Bar -> Side Rail -> Top Bar while preserving active tab',
        (tester) async {
      int activeTab = 1;

      Widget buildHost(Size size) => EasyLocalization(
            supportedLocales: const [Locale('ar'), Locale('en')],
            path: 'assets/lang',
            startLocale: const Locale('ar'),
            fallbackLocale: const Locale('ar'),
            saveLocale: false,
            assetLoader: const FileJsonAssetLoader(),
            child: Builder(
              builder: (context) => ScreenUtilInit(
                designSize: size,
                builder: (_, _) => MaterialApp(
                  theme: AppTheme.darkTheme,
                  locale: const Locale('ar'),
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    EasyLocalization.of(context)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  home: StatefulBuilder(
                    builder: (_, setState) => AdaptiveNavScaffold(
                      currentIndex: activeTab,
                      showDesktopWindowControls: false,
                      onTap: (i) => setState(() => activeTab = i),
                      items: const [
                        NavItem(icon: FlutterIslamicIcons.mosque, label: 'الرئيسية'),
                        NavItem(icon: FlutterIslamicIcons.quran2, label: 'المصحف'),
                        NavItem(icon: FlutterIslamicIcons.prayer, label: 'الأذكار'),
                      ],
                      tabs: const [
                        Center(child: Text('TAB_0')),
                        Center(child: Text('TAB_1_ACTIVE')),
                        Center(child: Text('TAB_2')),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );

      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      await tester.pumpWidget(buildHost(const Size(390, 844)));
      await tester.pumpAndSettle();
      expect(find.byType(MorphingNavBar), findsOneWidget);
      expect(find.text('TAB_1_ACTIVE'), findsOneWidget);

      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpWidget(buildHost(const Size(768, 1024)));
      await tester.pumpAndSettle();
      expect(find.byType(SanctuaryNavRail), findsOneWidget);
      expect(find.text('TAB_1_ACTIVE'), findsOneWidget);

      tester.view.physicalSize = const Size(1180, 760);
      await tester.pumpWidget(buildHost(const Size(1180, 760)));
      await tester.pumpAndSettle();
      expect(find.byType(SanctuaryTopNavBar), findsOneWidget);
      expect(find.text('TAB_1_ACTIVE'), findsOneWidget);
    });

    testWidgets('Web-style SanctuaryTopNavBar shows Bismillah, 5 capsule pills (incl. Worship Stats), lang toggle, and Settings CTA',
        (tester) async {
      int activeTab = 0;
      String? pushedRoute;

      Future<void> pumpAtWidth(double width, Locale locale) async {
        tester.view.physicalSize = Size(width, 820);
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          EasyLocalization(
            key: ValueKey('${width}_$locale'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            path: 'assets/lang',
            startLocale: locale,
            fallbackLocale: const Locale('ar'),
            saveLocale: false,
            assetLoader: const FileJsonAssetLoader(),
            child: Builder(
              builder: (context) => ScreenUtilInit(
                designSize: Size(width, 820),
                builder: (_, _) => MaterialApp(
                  theme: AppTheme.darkTheme,
                  locale: locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    EasyLocalization.of(context)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  onGenerateRoute: (settings) {
                    pushedRoute = settings.name;
                    return MaterialPageRoute(
                      builder: (_) => const SizedBox.shrink(),
                    );
                  },
                  home: StatefulBuilder(
                    builder: (_, setState) => AdaptiveNavScaffold(
                      currentIndex: activeTab,
                      showDesktopWindowControls: false,
                      onTap: (i) => setState(() => activeTab = i),
                      items: [
                        NavItem(icon: FlutterIslamicIcons.mosque, label: 'home'.tr()),
                        NavItem(icon: FlutterIslamicIcons.quran2, label: 'quran'.tr()),
                        NavItem(icon: FlutterIslamicIcons.prayer, label: 'azkar'.tr()),
                        NavItem(icon: FlutterIslamicIcons.mohammad, label: 'ahadeth'.tr()),
                        NavItem(icon: FlutterIslamicIcons.solidSajadah, label: 'nav_worship_stats'.tr()),
                      ],
                      tabs: List.generate(5, (i) => Center(child: Text('TAB_$i'))),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      addTearDown(tester.view.reset);

      await pumpAtWidth(1024, const Locale('ar'));
      expect(find.byType(DesktopBismillahStrip), findsOneWidget);
      expect(find.byType(DesktopNavPillGroup), findsOneWidget);
      expect(find.byType(DesktopTopActions), findsOneWidget);
      expect(find.text('إحصاءات العبادة'), findsOneWidget);
      expect(find.text('EN'), findsOneWidget);
      expect(find.text('الإعدادات'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('إحصاءات العبادة'));
      await tester.pumpAndSettle();
      expect(find.text('TAB_4'), findsOneWidget);

      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();
      expect(pushedRoute, Routes.settings);

      await pumpAtWidth(1440, const Locale('en'));
      expect(find.text('Worship Stats'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
