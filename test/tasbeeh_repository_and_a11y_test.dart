import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/tasbeeh/data/datasources/tasbeeh_local_data_source.dart';
import 'package:islamic_app/features/tasbeeh/data/repositories/tasbeeh_repository_impl.dart';
import 'package:islamic_app/features/tasbeeh/domain/entities/tasbeeh_defaults.dart';
import 'package:islamic_app/features/tasbeeh/domain/entities/tasbeeh_feedback_mode.dart';
import 'package:islamic_app/features/tasbeeh/domain/repositories/tasbeeh_repository.dart';
import 'package:islamic_app/features/tasbeeh/presentation/cubit/tasbeeh_cubit.dart';
import 'package:islamic_app/features/tasbeeh/views/tasbeeh_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

class _ThrowingTasbeehLocalDataSource implements TasbeehLocalDataSource {
  @override
  TasbeehSnapshot loadSnapshot({DateTime? now}) =>
      throw StateError('load failure');

  @override
  Future<void> saveSnapshot(TasbeehSnapshot snapshot, {DateTime? now}) async =>
      throw StateError('save failure');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('TasbeehRepositoryImpl', () {
    test('returns Right snapshot on success and persists updates', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = TasbeehRepositoryImpl(
        localDataSource: TasbeehLocalDataSourceImpl(prefs),
      );

      final loaded = repo.loadSnapshot();
      expect(loaded.isRight(), isTrue);

      const snapshot = TasbeehSnapshot(
        selectedIndex: 1,
        target: 99,
        lifetimeTotal: 12,
        feedbackMode: TasbeehFeedbackMode.silent,
        items: TasbeehDefaults.defaultAzkar,
        wirdItems: TasbeehDefaults.defaultWird,
        activeWirdIndex: 0,
      );
      final saved = await repo.saveSnapshot(snapshot);
      expect(saved.isRight(), isTrue);

      final reloaded = repo.loadSnapshot().getOrElse(() => snapshot);
      expect(reloaded.selectedIndex, 1);
      expect(reloaded.target, 99);
      expect(reloaded.lifetimeTotal, 12);
    });

    test('maps storage exceptions to Left CacheFailure', () async {
      final repo = TasbeehRepositoryImpl(
        localDataSource: _ThrowingTasbeehLocalDataSource(),
      );

      final loaded = repo.loadSnapshot();
      expect(loaded.isLeft(), isTrue);
      loaded.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (_) => fail('Expected CacheFailure'),
      );

      const snapshot = TasbeehSnapshot(
        selectedIndex: 0,
        target: 33,
        lifetimeTotal: 0,
        feedbackMode: TasbeehFeedbackMode.haptic,
        items: TasbeehDefaults.defaultAzkar,
        wirdItems: TasbeehDefaults.defaultWird,
        activeWirdIndex: 0,
      );
      final saved = await repo.saveSnapshot(snapshot);
      expect(saved.isLeft(), isTrue);
      saved.fold(
        (failure) => expect(failure, isA<CacheFailure>()),
        (_) => fail('Expected CacheFailure'),
      );
    });
  });

  group('TasbeehScreen Accessibility & Reduce Motion', () {
    setUp(() async {
      await di.sl.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final ds = TasbeehLocalDataSourceImpl(prefs);
      di.sl.registerLazySingleton<TasbeehLocalDataSource>(() => ds);
      di.sl.registerLazySingleton<TasbeehRepository>(
        () => TasbeehRepositoryImpl(localDataSource: di.sl()),
      );
      di.sl.registerFactory(() => TasbeehCubit(repository: di.sl()));
    });

    tearDown(() async => di.sl.reset());

    testWidgets(
      'supports disableAnimations: true and exposes localized EN semantics while keeping Arabic dhikr',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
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
                  home: const TasbeehScreen(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Digital Tasbeeh'), findsOneWidget);
        expect(find.text('Free Tasbeeh'), findsOneWidget);
        expect(find.text('سُبْحَانَ اللَّهِ'), findsAtLeastNWidgets(1));

        final initialDialSemantics = find.bySemanticsLabel(
          RegExp(r'Tasbeeh counter: 0'),
        );
        expect(initialDialSemantics, findsOneWidget);

        await tester.tap(initialDialSemantics);
        await tester.pump();
        expect(
          find.bySemanticsLabel(RegExp(r'Tasbeeh counter: 1')),
          findsOneWidget,
        );
      },
    );
  });
}
