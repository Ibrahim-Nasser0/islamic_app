import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/services/windows/windows_desktop_cubit.dart';
import 'package:islamic_app/core/services/windows/windows_island_focus_service.dart';
import 'package:islamic_app/core/services/windows/windows_island_seasonal_helper.dart';
import 'package:islamic_app/core/services/windows/windows_island_tasbeeh_helper.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_alarm_runtime.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_audio_player.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_compact_hud_snapshot.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_island_bridge.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_island_compact_payload.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_live_hud_snapshot.dart';
import 'package:islamic_app/features/settings/data/datasources/windows_desktop_store.dart';
import 'package:islamic_app/features/settings/domain/entities/windows_desktop_prefs.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_desktop_card.dart';
import 'package:get_it/get_it.dart';

import 'helpers/home_layout_fakes.dart';

class _TestIslandBridge extends WindowsIslandBridge {
  final List<String> alerts = [];
  WindowsIslandCompactExtras? lastExtras;
  _TestIslandBridge() : super(windowsOverride: false);

  @override
  Future<void> configure({required WindowsDesktopPrefs prefs, required bool isDarkTheme, required bool isRtl}) async {}

  @override
  Future<void> updateCompact({
    required String prayerName, required String countdownText, required String timeText,
    required double progress, required String openAppLabel, required String salawatLabel,
    bool azkarActive = false, String azkarHeader = '', String azkarText = '',
    String compactAzkarSnippet = '', String azkarActionLabel = '', double azkarProgress = 0.0,
    WindowsIslandCompactExtras extras = const WindowsIslandCompactExtras(),
  }) async {
    lastExtras = extras;
  }

  @override
  Future<void> showAlert({
    required String alertType, required String title, required String subtitle,
    String primaryActionId = '', String primaryLabel = '', String secondaryActionId = '',
    String secondaryLabel = '', int autoDismissMs = 10000, Map<String, String> meta = const {},
  }) async {
    alerts.add(alertType);
  }
}

class _SilentAudioPlayer implements WindowsAlarmAudioPlayer {
  final List<String> played = [];
  @override bool get isPlaying => false;
  @override Future<void> playAsset(String assetPath, {double volume = 0.85}) async => played.add(assetPath);
  @override Future<void> stop() async {}
  @override Future<void> setVolume(double volume) async {}
  @override Future<void> dispose() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('Dynamic Island Pro Phase 2', () {
    test('WindowsLiveHudSnapshot detects 10m Pre-Adhan and 20m Prayer Grace windows', () {
      final now = DateTime(2026, 12, 12, 11, 50);
      final entries = [
        {'prayerKey': 'dhuhr', 'nameAr': 'الظهر', 'nameEn': 'Dhuhr', 'epochMillis': DateTime(2026, 12, 12, 11, 56).millisecondsSinceEpoch},
        {'prayerKey': 'asr', 'nameAr': 'العصر', 'nameEn': 'Asr', 'epochMillis': DateTime(2026, 12, 12, 14, 45).millisecondsSinceEpoch},
      ];
      final pre = WindowsLiveHudSnapshot.compute(entries: entries, now: now, isAr: true);
      expect(pre.preAdhanActive, isTrue);
      expect(pre.preAdhanLabel, contains('06:00'));

      final after = DateTime(2026, 12, 12, 12, 5);
      final grace = WindowsLiveHudSnapshot.compute(entries: entries, now: after, isAr: true);
      expect(grace.prayerGraceActive, isTrue);
      expect(grace.gracePrayerKey, 'dhuhr');

      final cleared = WindowsLiveHudSnapshot.compute(entries: entries, now: after, isAr: true, completedToday: {PrayerType.dhuhr});
      expect(cleared.prayerGraceActive, isFalse);
    });

    test('Production PrayerSchedulePayloadBuilder keys (adhanAtMillis, titleAr, postAtMillis) resolve without Null cast error', () {
      final now = DateTime(2026, 12, 12, 12, 10);
      final prodEntries = [
        {'prayerKey': 'dhuhr', 'titleAr': 'الظهر', 'titleEn': 'Dhuhr', 'dateKey': '2026-12-12', 'adhanAtMillis': DateTime(2026, 12, 12, 12, 0).millisecondsSinceEpoch, 'postAtMillis': DateTime(2026, 12, 12, 12, 30).millisecondsSinceEpoch},
        {'prayerKey': 'asr', 'titleAr': 'العصر', 'titleEn': 'Asr', 'dateKey': '2026-12-12', 'adhanAtMillis': DateTime(2026, 12, 12, 14, 45).millisecondsSinceEpoch},
      ];
      final compact = WindowsCompactHudSnapshot.compute(entries: prodEntries, now: now, isAr: true);
      expect(compact?.prayerName, 'العصر');
      expect(compact?.timeText, '02:45 م');
      expect(compact?.countdownText, '02:35:00');
      final compactEn = WindowsCompactHudSnapshot.compute(entries: prodEntries, now: now, isAr: false);
      expect(compactEn?.timeText, '02:45 PM');
      expect(compact?.nextPrayerEpochMs, DateTime(2026, 12, 12, 14, 45).millisecondsSinceEpoch);
      expect(compact?.prevPrayerEpochMs, DateTime(2026, 12, 12, 12, 0).millisecondsSinceEpoch);
      final live = WindowsLiveHudSnapshot.compute(entries: prodEntries, now: now, isAr: true);
      expect(live.prayerGraceActive, isTrue);
      expect(live.prayerGraceTitle, contains('الظهر'));
    });

    test('WindowsIslandFocusService computes prayer-target focus & toggles 1h Quiet mode', () async {
      var clock = DateTime(2026, 12, 12, 14, 0);
      final svc = WindowsIslandFocusService(clock: () => clock);
      addTearDown(svc.dispose);

      svc.toggleFocus(nextPrayerTime: DateTime(2026, 12, 12, 14, 45), nextPrayerName: 'العصر');
      expect(svc.isFocusActive, isTrue);
      final snap = svc.snapshot(isAr: true, nextPrayerName: 'العصر');
      expect(snap.focusLabel, contains('40:00'));

      await svc.toggleQuietOneHour();
      expect(svc.isQuietActive(), isTrue);
      expect(svc.remainingQuietMinutes(), 60);
    });

    test('WindowsIslandTasbeehHelper steps & cycles quick presets', () async {
      final helper = WindowsIslandTasbeehHelper();
      expect(helper.snapshot(isAr: true).formula, 'سبحان الله');
      await helper.step();
      expect(helper.snapshot(isAr: true).countText, '1 / 33');
      helper.switchFormula();
      expect(helper.snapshot(isAr: true).formula, 'الحمد لله');
    });

    test('WindowsIslandSeasonalHelper shows Friday Al-Kahf reminder before Maghrib', () {
      final friday = DateTime(2026, 12, 11, 10, 0);
      final banner = WindowsIslandSeasonalHelper.buildSeasonalBanner(
        GetIt.instance, prayerEntries: const [], now: friday, isAr: true,
      );
      expect(banner, contains('الكهف'));
    });

    test('WindowsAlarmRuntime routes tasbeeh, skip, focus, dnd, and drag position actions', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = WindowsDesktopStore(prefs);
      final bridge = _TestIslandBridge();
      final audio = _SilentAudioPlayer();
      final runtime = WindowsAlarmRuntime(island: bridge, audio: audio, desktopStore: store);
      addTearDown(runtime.dispose);

      var skipped = false;
      var stepped = false;
      var switched = false;
      var focused = false;
      var dndToggled = false;
      bool? expandedState;
      double? savedX;
      runtime.configureProCallbacks(
        onDhikrSkipAction: () async => skipped = true,
        onTasbeehStepAction: ({bool forceSalawat = false}) async => stepped = true,
        onTasbeehSwitchAction: () => switched = true,
        onFocusToggleAction: () => focused = true,
        onDndToggleAction: () async => dndToggled = true,
        onSaveIslandPositionAction: (x) async => savedX = x,
        onToggleExpandAction: (e) async => expandedState = e,
      );

      await runtime.handleIslandAction('azkar_skip', const {});
      await runtime.handleIslandAction('tasbeeh_step', const {});
      await runtime.handleIslandAction('tasbeeh_switch_formula', const {});
      await runtime.handleIslandAction('focus_toggle', const {});
      await runtime.handleIslandAction('dnd_toggle', const {});
      await runtime.handleIslandAction('save_island_x', {'xRatio': '0.35'});
      await runtime.handleIslandAction('toggle_expand_island', {'expanded': 'false'});

      expect(skipped && stepped && switched && focused && dndToggled, isTrue);
      expect(savedX, closeTo(0.35, 0.001));
      expect(expandedState, isFalse);
    });

    testWidgets('SettingsDesktopCard exposes idle dim, hotkeys toggles & recenter button when dragged', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = WindowsDesktopStore(prefs);
      await store.save(const WindowsDesktopPrefs(islandCustomXRatio: 0.28));
      final bridge = _TestIslandBridge();
      final cubit = WindowsDesktopCubit(store: store, island: bridge, windowsOverride: false);
      addTearDown(cubit.close);

      await tester.pumpWidget(
        EasyLocalization(
          key: const ValueKey('ar_pro_test'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          fallbackLocale: const Locale('ar'),
          startLocale: const Locale('ar'),
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: ScreenUtilInit(
            designSize: const Size(1280, 820),
            builder: (_, _) => Builder(
              builder: (ctx) => BlocProvider.value(
                value: cubit,
                child: MaterialApp(
                  localizationsDelegates: [EasyLocalization.of(ctx)!.delegate, ...GlobalMaterialLocalizations.delegates],
                  supportedLocales: ctx.supportedLocales,
                  locale: ctx.locale,
                  theme: AppTheme.darkTheme,
                  home: const Scaffold(body: SingleChildScrollView(child: SettingsDesktopCard())),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('win_island_open'.tr()), findsOneWidget);
      expect(find.text('win_island_compact'.tr()), findsOneWidget);
      expect(find.text('win_island_idle_dim_title'.tr()), findsOneWidget);
      expect(find.text('win_island_hotkeys_title'.tr()), findsOneWidget);
      expect(find.text('win_island_recenter_btn'.tr()), findsOneWidget);

      await tester.tap(find.text('win_island_compact'.tr()));
      await tester.pumpAndSettle();
      expect(cubit.state.islandMode, WindowsIslandMode.alwaysCompact);
      expect(cubit.state.islandExpanded, isFalse);
      expect(find.text('win_island_auto_open_azkar_title'.tr()), findsOneWidget);

      await tester.tap(find.text('win_island_recenter_btn'.tr()));
      await tester.pumpAndSettle();
      expect(cubit.state.islandCustomXRatio, -1.0);
    });
  });
}
