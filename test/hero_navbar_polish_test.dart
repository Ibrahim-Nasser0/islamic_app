import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/navbar/mobile/morphing_nav_bar.dart';
import 'package:islamic_app/features/home/views/widgets/kaaba_atmospheric_hero_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('KaabaAtmosphericHeroCard clips inner layers with rounded ClipRRect',
      (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('ar'), Locale('en')],
        path: 'assets/lang',
        startLocale: const Locale('ar'),
        fallbackLocale: const Locale('ar'),
        assetLoader: const FileJsonAssetLoader(),
        child: Builder(
          builder: (context) => ScreenUtilInit(
            designSize: const Size(375, 812),
            builder: (_, _) => MaterialApp(
              theme: AppTheme.darkTheme,
              locale: const Locale('ar'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: KaabaAtmosphericHeroCard(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));

    final heroFinder = find.byType(KaabaAtmosphericHeroCard);
    expect(heroFinder, findsOneWidget);

    final clipFinder = find.descendant(
      of: heroFinder,
      matching: find.byType(ClipRRect),
    );
    expect(clipFinder, findsWidgets);
    final innerClip = tester.widget<ClipRRect>(clipFinder.first);
    expect(innerClip.borderRadius, isNot(BorderRadius.zero));

    final outerContainer = tester.widget<Container>(
      find.descendant(of: heroFinder, matching: find.byType(Container)).first,
    );
    final decoration = outerContainer.decoration as BoxDecoration;
    expect(decoration.boxShadow?.single.blurRadius, lessThanOrEqualTo(12));
  });

  testWidgets('MorphingNavBar triggers haptic feedback on tab change and re-tap',
      (tester) async {
    final List<String?> hapticCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate') {
        hapticCalls.add(call.arguments as String?);
      }
      return null;
    });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    int current = 0;
    final items = const [
      NavItem(icon: FlutterIslamicIcons.mosque, label: 'Home'),
      NavItem(icon: FlutterIslamicIcons.quran2, label: 'Quran'),
      NavItem(icon: FlutterIslamicIcons.prayer, label: 'Azkar'),
    ];

    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          theme: AppTheme.lightTheme,
          home: StatefulBuilder(
            builder: (context, setState) => Scaffold(
              bottomNavigationBar: MorphingNavBar(
                currentIndex: current,
                items: items,
                onTap: (idx) => setState(() => current = idx),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    await tester.tap(find.byIcon(FlutterIslamicIcons.quran2));
    await tester.pump();
    expect(current, 1);
    expect(hapticCalls, ['HapticFeedbackType.selectionClick']);

    await tester.tap(find.byIcon(FlutterIslamicIcons.quran2));
    await tester.pump();
    expect(hapticCalls, [
      'HapticFeedbackType.selectionClick',
      'HapticFeedbackType.lightImpact',
    ]);
  });
}
