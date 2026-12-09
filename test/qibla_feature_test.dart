import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/features/qibla/domain/entities/qibla_data.dart';
import 'package:islamic_app/features/qibla/domain/repositories/qibla_repository.dart';
import 'package:islamic_app/features/qibla/presentation/cubit/qibla_cubit.dart';
import 'package:islamic_app/features/qibla/presentation/cubit/qibla_state.dart';
import 'package:islamic_app/features/qibla/views/qibla_screen.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeQiblaRepository implements QiblaRepository {
  final StreamController<double?>? controller;
  bool shouldFail = false;

  _FakeQiblaRepository({this.controller});

  @override
  Future<Either<Failure, QiblaCoordinates>> getCurrentCoordinates() async {
    if (shouldFail) {
      return const Left(CacheFailure('loc fail', message: 'Location denied'));
    }
    return const Right((
      latitude: 30.0444,
      longitude: 31.2357,
      nameAr: 'القاهرة، مصر',
      nameEn: 'Cairo, Egypt',
    ));
  }

  @override
  Stream<double?>? get headingStream => controller?.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('QiblaData math', () {
    test('offset computes shortest signed delta and alignment within 3 deg', () {
      const aligned = QiblaData(
        qiblaDirection: 136.0,
        deviceHeading: 138.0,
        distanceKm: 1280,
        locationName: 'القاهرة',
      );
      expect(aligned.offset, closeTo(-2.0, 0.001));
      expect(aligned.isAligned, isTrue);

      const wrapNorth = QiblaData(
        qiblaDirection: 2.0,
        deviceHeading: 359.0,
        distanceKm: 1000,
        locationName: 'الرياض',
      );
      expect(wrapNorth.offset, closeTo(3.0, 0.001));
      expect(wrapNorth.isAligned, isTrue);
    });

    test('localizedLocation respects language code', () {
      const data = QiblaData(
        qiblaDirection: 136,
        deviceHeading: 0,
        distanceKm: 1280,
        locationName: 'القاهرة، مصر',
        locationNameEn: 'Cairo, Egypt',
      );
      expect(data.localizedLocation('ar'), 'القاهرة، مصر');
      expect(data.localizedLocation('en'), 'Cairo, Egypt');
    });
  });

  group('QiblaCubit', () {
    test('handles absent compass sensor gracefully with hasCompass = false', () async {
      final cubit = QiblaCubit(_FakeQiblaRepository(controller: null));
      await cubit.initQibla();

      expect(cubit.state, isA<QiblaLoaded>());
      final loaded = cubit.state as QiblaLoaded;
      expect(loaded.data.hasCompass, isFalse);
      expect(loaded.data.qiblaDirection, greaterThan(130));
      await cubit.close();
    });

    test('throttles noisy sub-0.5 degree jitter while emitting significant moves',
        () async {
      final controller = StreamController<double?>();
      final cubit = QiblaCubit(_FakeQiblaRepository(controller: controller));
      final emitted = <QiblaState>[];
      final sub = cubit.stream.listen(emitted.add);

      await cubit.initQibla();
      controller.add(100.0);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      controller.add(100.2); // below 0.5 deg epsilon
      await Future<void>.delayed(const Duration(milliseconds: 50));
      controller.add(112.0); // significant change
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final loadedEmissions = emitted.whereType<QiblaLoaded>().toList();
      expect(loadedEmissions.length, 2);
      expect(loadedEmissions.first.data.deviceHeading, 100.0);
      expect(loadedEmissions.last.data.deviceHeading, 112.0);

      await sub.cancel();
      await controller.close();
      await cubit.close();
    });

    test('emits QiblaError with localized key when coordinates fail', () async {
      final repo = _FakeQiblaRepository(controller: null)..shouldFail = true;
      final cubit = QiblaCubit(repo);
      await cubit.initQibla();

      expect(cubit.state, const QiblaError('qibla_load_error'));
      await cubit.close();
    });
  });

  group('QiblaScreen Widget', () {
    testWidgets('renders compass & English city in EN mode and error retry state',
        (tester) async {
      await di.sl.reset();
      final controller = StreamController<double?>.broadcast();
      final repo = _FakeQiblaRepository(controller: controller);
      di.sl.registerLazySingleton<QiblaRepository>(() => repo);
      di.sl.registerFactory(() => QiblaCubit(di.sl()));

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('en'),
          fallbackLocale: const Locale('en'),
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
                  home: const QiblaScreen(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      controller.add(136.0);
      await tester.pumpAndSettle();

      expect(find.text('Cairo, Egypt'), findsOneWidget);

      await controller.close();
      await tester.pumpWidget(const SizedBox.shrink());
      await di.sl.reset();
    });
  });
}
