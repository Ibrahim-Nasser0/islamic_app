import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:islamic_app/core/database/app_database.dart';
import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/duas/data/datasources/duas_local_data_source.dart';
import 'package:islamic_app/features/duas/data/repositories/duas_repository_impl.dart';
import 'package:islamic_app/features/duas/domain/entities/dua_item.dart';
import 'package:islamic_app/features/duas/domain/repositories/duas_repository.dart';
import 'package:islamic_app/features/duas/presentation/cubit/duas_cubit.dart';
import 'package:islamic_app/features/duas/views/duas_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/home_layout_fakes.dart';

class _TestFileAssetBundle extends CachingAssetBundle {
  final Uint8List _duasBytes =
      File('assets/duas/duas_catalog.json').readAsBytesSync();

  @override
  Future<ByteData> load(String key) async {
    if (key == 'assets/duas/duas_catalog.json') {
      return ByteData.view(_duasBytes.buffer);
    }
    final bytes = File(key).readAsBytesSync();
    return ByteData.view(bytes.buffer);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  tearDown(() async {
    await di.sl.reset();
  });

  test('assets/duas/duas_catalog.json loads 40 authentic Duas across 4 categories', () async {
    final raw = await File('assets/duas/duas_catalog.json').readAsString();
    final items = (jsonDecode(raw) as List)
        .cast<Map<String, dynamic>>()
        .map(DuaItem.fromJson)
        .toList();

    expect(items.length, 40);
    expect(items.map((d) => d.categoryId).toSet(), {
      'quranic',
      'prophetic',
      'situational',
      'family_ruqyah',
    });
    for (final d in items) {
      expect(d.arabicText, isNotEmpty);
      expect(d.referenceAr, isNotEmpty);
      expect(d.referenceEn, isNotEmpty);
    }
  });

  test('Drift schema v2 FavoriteDuas persists toggles and DuasCubit search ignores diacritics', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    final ds = DuasLocalDataSourceImpl(
      duasDao: db.duasDao,
      assetBundle: _TestFileAssetBundle(),
    );
    final repo = DuasRepositoryImpl(localDataSource: ds);
    final cubit = DuasCubit(repository: repo);

    await cubit.loadDuas();
    expect(cubit.state.allDuas.length, 40);

    // Search ignoring harakat & alif hamza forms
    cubit.updateSearchQuery('ربنا اتنا');
    expect(cubit.state.filteredDuas.any((d) => d.id == 'qur_01'), true);

    cubit.updateSearchQuery('');
    await cubit.toggleFavorite('qur_01');
    expect(cubit.state.favoriteIds, contains('qur_01'));
    expect(await db.duasDao.getFavoriteIds(), contains('qur_01'));

    cubit.setTab(1);
    expect(cubit.state.filteredDuas.length, 1);
    expect(cubit.state.filteredDuas.first.id, 'qur_01');

    final item = cubit.state.filteredDuas.first;
    expect(cubit.state.remainingFor(item), 3);
    cubit.tapCounter(item);
    expect(cubit.state.remainingFor(item), 2);

    await cubit.close();
    await db.close();
  });

  testWidgets('DuasScreen renders sacred Arabic script in English mode without overflow', (tester) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await di.sl.reset();
    di.sl.registerLazySingleton<DuasLocalDataSource>(
      () => DuasLocalDataSourceImpl(
        duasDao: null,
        assetBundle: _TestFileAssetBundle(),
      ),
    );
    di.sl.registerLazySingleton<DuasRepository>(
      () => DuasRepositoryImpl(localDataSource: di.sl()),
    );
    di.sl.registerFactory(() => DuasCubit(repository: di.sl()));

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
              theme: AppTheme.darkTheme,
              locale: const Locale('en'),
              supportedLocales: context.supportedLocales,
              localizationsDelegates: [
                EasyLocalization.of(context)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              home: const DuasScreen(),
            ),
          ),
        ),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Comprehensive Duas'), findsOneWidget);
    expect(
      find.textContaining('رَبَّنَا آتِنَا', findRichText: true),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
