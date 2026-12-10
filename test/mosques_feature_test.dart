import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/exceptions.dart';
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/services/location_preference_service.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/mosques/data/datasources/mosques_remote_data_source.dart';
import 'package:islamic_app/features/mosques/data/models/mosque_model.dart';
import 'package:islamic_app/features/mosques/data/repositories/mosques_repository_impl.dart';
import 'package:islamic_app/features/mosques/domain/repositories/mosques_repository.dart';
import 'package:islamic_app/features/mosques/presentation/cubit/mosques_cubit.dart';
import 'package:islamic_app/features/mosques/presentation/cubit/mosques_state.dart';
import 'package:islamic_app/features/mosques/presentation/views/mosques_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeMosquesRemoteDs implements MosquesRemoteDataSource {
  final bool shouldThrow;
  _FakeMosquesRemoteDs({this.shouldThrow = false});

  @override
  Future<List<MosqueModel>> fetchNearbyMosques({
    required double latitude,
    required double longitude,
    required double radiusInMeters,
  }) async {
    if (shouldThrow) throw ServerException(message: 'Network timeout');
    return const [
      MosqueModel(id: '2', name: 'مسجد النور', latitude: 30.05, longitude: 31.24, distanceInMeters: 1500),
      MosqueModel(id: '1', name: '', latitude: 30.04, longitude: 31.23, distanceInMeters: 450),
    ];
  }
}

SavedLocationRecord _fakeLoc() => (
      latitude: 30.0444,
      longitude: 31.2357,
      nameAr: 'القاهرة',
      nameEn: 'Cairo',
      isManual: true,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('MosquesRepositoryImpl & MosquesCubit', () {
    test('sorts mosques nearest-first and maps ServerException to Left', () async {
      final okRepo = MosquesRepositoryImpl(remoteDataSource: _FakeMosquesRemoteDs());
      final ok = await okRepo.getNearbyMosques(latitude: 30, longitude: 31, radiusInMeters: 2000);
      expect(ok.isRight(), isTrue);
      final list = ok.getOrElse(() => const []);
      expect(list.map((m) => m.id), ['1', '2']);

      final errRepo = MosquesRepositoryImpl(remoteDataSource: _FakeMosquesRemoteDs(shouldThrow: true));
      final err = await errRepo.getNearbyMosques(latitude: 30, longitude: 31, radiusInMeters: 2000);
      expect(err.isLeft(), isTrue);
      err.fold((f) => expect(f, isA<ServerFailure>()), (_) => fail('Expected ServerFailure'));
    });

    test('MosquesCubit loads, switches radius/view mode, and updates selection', () async {
      final repo = MosquesRepositoryImpl(remoteDataSource: _FakeMosquesRemoteDs());
      final cubit = MosquesCubit(repository: repo, loadLocation: () async => _fakeLoc());

      await cubit.loadNearbyMosques();
      expect(cubit.state.status, MosquesStatus.loaded);
      expect(cubit.state.mosques.length, 2);
      expect(cubit.state.selectedMosque?.id, '1');

      cubit.toggleViewMode();
      expect(cubit.state.isMapView, isFalse);

      cubit.updateSearchQuery('النور');
      expect(cubit.state.filteredMosques.length, 1);
      expect(cubit.state.filteredMosques.first.id, '2');

      cubit.clearSelectedMosque();
      expect(cubit.state.selectedMosque, isNull);

      cubit.selectMosqueOnMap(cubit.state.mosques.last);
      expect(cubit.state.isMapView, isTrue);
      expect(cubit.state.selectedMosque?.id, '2');

      await cubit.loadNearbyMosques(radius: 5000);
      expect(cubit.state.radiusInMeters, 5000);
      await cubit.close();
    });
  });

  group('MosquesScreen Localized & Responsive UI', () {
    setUp(() async {
      await di.sl.reset();
      final repo = MosquesRepositoryImpl(remoteDataSource: _FakeMosquesRemoteDs());
      di.sl.registerLazySingleton<MosquesRepository>(() => repo);
      di.sl.registerFactory(() => MosquesCubit(repository: di.sl(), loadLocation: () async => _fakeLoc()));
    });

    tearDown(() async => di.sl.reset());

    testWidgets('renders localized EN list distances & default mosque name cleanly', (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        EasyLocalization(
          supportedLocales: const [Locale('ar'), Locale('en')],
          path: 'assets/lang',
          startLocale: const Locale('en'),
          fallbackLocale: const Locale('en'),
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
                home: const MosquesScreen(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Nearby Mosques'), findsOneWidget);
      await tester.tap(find.byTooltip('List'));
      await tester.pumpAndSettle();

      expect(find.text('Mosque'), findsOneWidget);
      expect(find.text('450 m'), findsOneWidget);
      expect(find.text('1.5 km'), findsOneWidget);
      expect(find.text('Cairo, Egypt'), findsNothing);
      expect(find.text('Near your location'), findsWidgets);
    });
  });
}
