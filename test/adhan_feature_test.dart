import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/features/notifications/data/datasources/local_notifications_service.dart';
import 'package:islamic_app/features/adhan/data/datasources/adhan_audio_service.dart';
import 'package:islamic_app/features/adhan/data/repositories/adhan_repository_impl.dart';
import 'package:islamic_app/features/adhan/domain/repositories/adhan_repository.dart';
import 'package:islamic_app/features/adhan/presentation/cubit/adhan_cubit.dart';
import 'package:islamic_app/features/adhan/presentation/models/adhan_args.dart';
import 'package:islamic_app/features/adhan/views/adhan_screen.dart';
import 'package:islamic_app/features/settings/data/datasources/settings_local_data_source.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeAdhanAudioService implements AdhanAudioService {
  final StreamController<void> _completeCtrl = StreamController<void>.broadcast();
  final List<String> playedAssets = [];
  bool stopped = false;
  bool disposed = false;
  bool shouldThrowOnPlay = false;

  @override
  Stream<void> get onComplete => _completeCtrl.stream;

  @override
  Future<void> playAsset(String assetPath) async {
    if (shouldThrowOnPlay) {
      throw Exception('Audio asset unavailable');
    }
    playedAssets.add(assetPath);
  }

  @override
  Future<void> stop() async {
    stopped = true;
  }

  void triggerCompletion() => _completeCtrl.add(null);

  @override
  Future<void> dispose() async {
    disposed = true;
    await _completeCtrl.close();
  }
}

class _FakeNotificationService implements LocalNotificationsService {
  final List<int> cancelledIds = [];

  @override
  Future<void> cancel(int id) async {
    cancelledIds.add(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('AdhanArgs', () {
    test('fromPayload parses key, name, notificationId and ISO timestamp', () {
      final args = AdhanArgs.fromPayload(
        'adhan:maghrib:المغرب:104:2026-12-09T17:15:00.000',
      );
      expect(args.prayerKey, 'maghrib');
      expect(args.prayerName, 'المغرب');
      expect(args.notificationId, 104);
      expect(args.prayerTime, DateTime(2026, 12, 9, 17, 15));
    });

    test('fromMap omits hardcoded Arabic defaults cleanly', () {
      final args = AdhanArgs.fromMap({'prayerKey': 'dhuhr'});
      expect(args.prayerKey, 'dhuhr');
      expect(args.prayerName, '');
    });
  });

  group('AdhanCubit', () {
    late SettingsLocalDataSource settingsDs;
    late _FakeAdhanAudioService audioService;
    late _FakeNotificationService notificationService;
    late AdhanRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({'muadhin_voice': 'makkah'});
      final prefs = await SharedPreferences.getInstance();
      settingsDs = SettingsLocalDataSourceImpl(prefs);
      audioService = _FakeAdhanAudioService();
      notificationService = _FakeNotificationService();
      repository = AdhanRepositoryImpl(
        settingsDataSource: settingsDs,
        audioService: audioService,
        notificationService: notificationService,
      );
    });

    test('initialize resolves muadhin voice, plays fajr path, cancels notif', () async {
      final cubit = AdhanCubit(repository: repository);
      await cubit.initialize(
        AdhanArgs(
          prayerKey: 'fajr',
          prayerName: 'الفجر',
          prayerTime: DateTime(2026, 12, 9, 5, 10),
          notificationId: 77,
        ),
      );

      expect(cubit.state.muadhin.id, 'makkah');
      expect(cubit.state.isPlaying, isTrue);
      expect(cubit.state.audioFailed, isFalse);
      expect(audioService.playedAssets, ['audio/harram/al-harram-fajr.mp3']);
      expect(notificationService.cancelledIds, [77]);

      audioService.triggerCompletion();
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.isPlaying, isFalse);

      await cubit.close();
      expect(audioService.disposed, isTrue);
    });

    test('playback failure falls back cleanly with audioFailed flag', () async {
      audioService.shouldThrowOnPlay = true;
      final cubit = AdhanCubit(repository: repository);
      await cubit.initialize(
        AdhanArgs(
          prayerKey: 'isha',
          prayerName: 'العشاء',
          prayerTime: DateTime(2026, 12, 9, 18, 45),
        ),
      );

      expect(cubit.state.isPlaying, isFalse);
      expect(cubit.state.audioFailed, isTrue);
      await cubit.close();
    });
  });

  group('AdhanScreen Widget', () {
    testWidgets('renders prayer UI, stops Adhan on tap, and respects reduced motion',
        (tester) async {
      await di.sl.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final audioService = _FakeAdhanAudioService();
      final notifService = _FakeNotificationService();
      di.sl.registerLazySingleton<SettingsLocalDataSource>(
        () => SettingsLocalDataSourceImpl(prefs),
      );
      di.sl.registerFactory<AdhanAudioService>(() => audioService);
      di.sl.registerFactory<AdhanRepository>(
        () => AdhanRepositoryImpl(
          settingsDataSource: di.sl(),
          audioService: audioService,
          notificationService: notifService,
        ),
      );
      di.sl.registerFactory(() => AdhanCubit(repository: di.sl()));

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('ar'),
          fallbackLocale: const Locale('ar'),
          assetLoader: const FileJsonAssetLoader(),
          child: Builder(
            builder: (ctx) => ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MediaQuery(
                data: const MediaQueryData(disableAnimations: true),
                child: MaterialApp(
                  localizationsDelegates: ctx.localizationDelegates,
                  supportedLocales: ctx.supportedLocales,
                  locale: ctx.locale,
                  home: AdhanScreen(
                    args: AdhanArgs(
                      prayerKey: 'dhuhr',
                      prayerName: 'الظهر',
                      prayerTime: DateTime(2026, 12, 9, 12, 5),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('الظهر'), findsOneWidget);
      expect(find.text('إيقاف الأذان'), findsOneWidget);

      await tester.tap(find.text('إيقاف الأذان'));
      await tester.pumpAndSettle();

      expect(audioService.stopped, isTrue);
      expect(find.text('تمت الصلاة'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await di.sl.reset();
    });
  });
}
