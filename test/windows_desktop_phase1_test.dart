import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/services/windows/windows_desktop_cubit.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/core/widgets/navbar/morphing_nav_bar_item.dart';
import 'package:islamic_app/core/widgets/navbar/sanctuary_top_nav_bar.dart';
import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_alarm_gateway.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_alarm_runtime.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_audio_player.dart';
import 'package:islamic_app/features/notifications/data/datasources/windows_island_bridge.dart';
import 'package:islamic_app/features/settings/data/datasources/windows_desktop_store.dart';
import 'package:islamic_app/features/settings/domain/entities/windows_desktop_prefs.dart';
import 'package:islamic_app/features/settings/presentation/views/widgets/settings_desktop_card.dart';

import 'helpers/home_layout_fakes.dart';

class _RecordingIslandBridge extends WindowsIslandBridge {
  final List<String> calls = [];
  Map<String, dynamic>? lastAlert;
  WindowsDesktopPrefs? lastConfiguredPrefs;

  _RecordingIslandBridge() : super(windowsOverride: false);

  @override
  Future<void> configure({
    required WindowsDesktopPrefs prefs,
    required bool isDarkTheme,
    required bool isRtl,
  }) async {
    calls.add('configure:${prefs.islandMode.key}:${prefs.islandPosition.key}');
    lastConfiguredPrefs = prefs;
  }

  @override
  Future<void> updateCompact({
    required String prayerName,
    required String countdownText,
    required String timeText,
    required double progress,
    required String openAppLabel,
    required String salawatLabel,
  }) async {
    calls.add('updateCompact:$prayerName:$countdownText');
  }

  @override
  Future<void> showAlert({
    required String alertType,
    required String title,
    required String subtitle,
    String primaryActionId = '',
    String primaryLabel = '',
    String secondaryActionId = '',
    String secondaryLabel = '',
    int autoDismissMs = 10000,
    Map<String, String> meta = const {},
  }) async {
    calls.add('showAlert:$alertType');
    lastAlert = {'type': alertType, 'title': title, 'primary': primaryActionId};
  }

  @override
  Future<void> dismissAlert() async => calls.add('dismissAlert');
}

class _FakeWindowsAudioPlayer implements WindowsAlarmAudioPlayer {
  final List<String> played = [];
  double lastVolume = 0.85;
  bool _playing = false;

  @override
  bool get isPlaying => _playing;

  @override
  Future<void> playAsset(String assetPath, {double volume = 0.85}) async {
    played.add(assetPath);
    lastVolume = volume;
    _playing = true;
  }

  @override
  Future<void> stop() async => _playing = false;

  @override
  Future<void> setVolume(double volume) async => lastVolume = volume;

  @override
  Future<void> dispose() async => _playing = false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('WindowsDesktopStore & WindowsDesktopCubit', () {
    test('persists navStyle, islandMode, position, and volume cleanly', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = WindowsDesktopStore(prefs);
      final island = _RecordingIslandBridge();
      final audio = _FakeWindowsAudioPlayer();
      final runtime = WindowsAlarmRuntime(
        island: island,
        audio: audio,
        desktopStore: store,
      );
      addTearDown(runtime.dispose);

      final cubit = WindowsDesktopCubit(
        store: store,
        island: island,
        runtime: runtime,
        windowsOverride: false,
      );
      addTearDown(cubit.close);

      expect(cubit.state.navStyle, WindowsNavStyle.topBar);
      expect(cubit.state.islandMode, WindowsIslandMode.alwaysCompact);
      expect(cubit.state.islandPosition, WindowsIslandPosition.topCenter);

      await cubit.setNavStyle(WindowsNavStyle.sideRail);
      await cubit.setIslandMode(WindowsIslandMode.alertsOnly);
      await cubit.setIslandPosition(WindowsIslandPosition.topRight);
      await cubit.setAdhanVolume(0.6);

      final reloaded = store.load();
      expect(reloaded.navStyle, WindowsNavStyle.sideRail);
      expect(reloaded.islandMode, WindowsIslandMode.alertsOnly);
      expect(reloaded.islandPosition, WindowsIslandPosition.topRight);
      expect(reloaded.adhanVolume, closeTo(0.6, 0.001));
      expect(audio.lastVolume, closeTo(0.6, 0.001));
      expect(island.lastConfiguredPrefs?.islandPosition, WindowsIslandPosition.topRight);

      await cubit.previewIsland(isAr: true);
      expect(island.calls, contains('showAlert:salawat'));
    });
  });

  group('WindowsAlarmRuntime & WindowsAlarmGateway', () {
    test('schedules prayer timers, plays Adhan preview, and handles Island actions', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final store = WindowsDesktopStore(prefs);
      final island = _RecordingIslandBridge();
      final audio = _FakeWindowsAudioPlayer();
      final now = DateTime(2026, 12, 11, 14, 0);
      final runtime = WindowsAlarmRuntime(
        island: island,
        audio: audio,
        desktopStore: store,
        clock: () => now,
      );
      addTearDown(runtime.dispose);

      int salawatCount = 0;
      PrayerType? checkedPrayer;
      String? lastTooltip;
      runtime.configureCallbacks(
        onTrayTooltipChanged: (t) => lastTooltip = t,
        onSalawatAction: () async => salawatCount++,
        onPrayerCheckinAction: (_, p) async => checkedPrayer = p,
      );

      final gateway = WindowsAlarmGateway(
        runtime: runtime,
        platformSupportedOverride: true,
      );

      await gateway.syncPrayerSchedule({
        'adhanEnabled': true,
        'preAlertEnabled': true,
        'postPrayerCheckinEnabled': true,
        'prePrayerOffsetMinutes': 10,
        'languageCode': 'ar',
        'regularRawSound': 'harram_regular',
        'fajrRawSound': 'harram_fajr',
        'entries': [
          {
            'prayerKey': 'asr',
            'nameAr': 'العصر',
            'nameEn': 'Asr',
            'dateKey': '2026-12-11',
            'epochMillis': now.add(const Duration(hours: 1)).millisecondsSinceEpoch,
            'postCheckinEpochMillis':
                now.add(const Duration(hours: 1, minutes: 30)).millisecondsSinceEpoch,
          },
        ],
      });

      expect(runtime.activePrayerTimerCount, 3);
      expect(lastTooltip, contains('العصر'));
      expect(island.calls.any((c) => c.startsWith('updateCompact:العصر')), isTrue);

      await gateway.previewNativeAdhan({
        'prayerKey': 'dhuhr',
        'nameAr': 'الظهر',
        'languageCode': 'ar',
        'regularRawSound': 'harram_regular',
      });
      expect(audio.played, ['audio/harram/al-harram-regular.mp3']);
      expect(audio.isPlaying, isTrue);
      expect(island.lastAlert?['type'], 'adhan');

      await runtime.handleIslandAction('stop_adhan', const {});
      expect(audio.isPlaying, isFalse);

      await runtime.handleIslandAction('salawat_plus_one', const {});
      expect(salawatCount, 1);

      await runtime.handleIslandAction(
        'post_prayer_done',
        const {'dateKey': '2026-12-11', 'prayerKey': 'asr'},
      );
      expect(checkedPrayer, PrayerType.asr);
    });
  });

  testWidgets('SanctuaryTopNavBar & SettingsDesktopCard render cleanly in AR & EN', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = WindowsDesktopStore(prefs);
    final island = _RecordingIslandBridge();

    for (final locale in const [Locale('ar'), Locale('en')]) {
      final cubit = WindowsDesktopCubit(
        store: store,
        island: island,
        windowsOverride: false,
      );
      addTearDown(cubit.close);

      tester.view.physicalSize = const Size(1180, 760);
      tester.view.devicePixelRatio = 1.0;

      int activeTab = 0;
      await tester.pumpWidget(
        EasyLocalization(
          key: ValueKey(locale),
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: locale,
          fallbackLocale: const Locale('ar'),
          saveLocale: false,
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (context) => ScreenUtilInit(
              designSize: const Size(1180, 760),
              builder: (_, _) => BlocProvider.value(
                value: cubit,
                child: MaterialApp(
                  theme: AppTheme.darkTheme,
                  locale: locale,
                  supportedLocales: context.supportedLocales,
                  localizationsDelegates: [
                    EasyLocalization.of(context)!.delegate,
                    ...GlobalMaterialLocalizations.delegates,
                  ],
                  home: Scaffold(
                    appBar: SanctuaryTopNavBar(
                      currentIndex: activeTab,
                      showWindowControls: false,
                      onTap: (i) => activeTab = i,
                      items: [
                        NavItem(icon: FlutterIslamicIcons.mosque, label: 'home'.tr()),
                        NavItem(icon: FlutterIslamicIcons.quran2, label: 'quran'.tr()),
                        NavItem(icon: FlutterIslamicIcons.prayer, label: 'azkar'.tr()),
                        NavItem(icon: FlutterIslamicIcons.mohammad, label: 'ahadeth'.tr()),
                      ],
                    ),
                    body: const SingleChildScrollView(
                      padding: EdgeInsets.all(16),
                      child: SettingsDesktopCard(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(SanctuaryTopNavBar), findsOneWidget);
      expect(find.byType(SettingsDesktopCard), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('win_nav_side_rail'.tr()));
      await tester.pumpAndSettle();
      expect(cubit.state.navStyle, WindowsNavStyle.sideRail);
    }

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}
