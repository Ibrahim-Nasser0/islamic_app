import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/home/views/widgets/quran_tab_view.dart';
import 'package:islamic_app/features/quran/data/datasources/quran_local_data_source.dart';
import 'package:islamic_app/features/quran/data/repositories/quran_repository_impl.dart';
import 'package:islamic_app/features/quran/domain/entities/quran_bookmark.dart';
import 'package:islamic_app/features/quran/domain/repositories/quran_repository.dart';
import 'package:islamic_app/features/quran/presentation/cubit/quran_cubit.dart';
import 'package:islamic_app/features/quran/presentation/cubit/quran_reader_cubit.dart';
import 'package:islamic_app/features/quran/views/quran_reader_screen.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('QuranRepositoryImpl & QuranCubit', () {
    late QuranRepository repo;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      repo = QuranRepositoryImpl(
        localDataSource: QuranLocalDataSourceImpl(prefs: prefs),
      );
    });

    test('loads 114 surahs, 30 ajzaa, and filters search cleanly', () async {
      final cubit = QuranCubit(repository: repo, autoLoad: false);
      await cubit.loadQuranData();

      expect(cubit.state.surahs.length, 114);
      expect(cubit.state.ajzaa.length, 30);

      cubit.search('kahf');
      expect(cubit.state.filteredSurahs.any((s) => s.number == 18), isTrue);

      cubit.search('114');
      expect(cubit.state.filteredSurahs.length, 1);
      expect(cubit.state.filteredSurahs.first.number, 114);

      cubit.search('');
      expect(cubit.state.filteredSurahs.length, 114);
      await cubit.close();
    });

    test('clamps font size and toggles bookmark safely', () async {
      final cubit = QuranCubit(repository: repo, autoLoad: false);
      await cubit.loadQuranData();

      await cubit.setFontSize(10.0);
      expect(cubit.state.fontSize, 16.0);

      await cubit.setFontSize(50.0);
      expect(cubit.state.fontSize, 38.0);

      await cubit.toggleBookmark(surahNumber: 1, ayahNumber: 1);
      expect(cubit.isBookmarked(1, 1), isTrue);
      await cubit.close();
    });
  });

  group('QuranReaderCubit', () {
    test('manages surah changes, continuous toggle, and last-read cleanly',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = QuranRepositoryImpl(
        localDataSource: QuranLocalDataSourceImpl(prefs: prefs),
      );
      final cubit = QuranReaderCubit(repository: repo);

      await cubit.initialize(initialSurahNumber: 1);
      expect(cubit.state.currentSurahNumber, 1);
      expect(cubit.state.isContinuousMode, isTrue);

      cubit.toggleReadingMode();
      expect(cubit.state.isContinuousMode, isFalse);

      cubit.changeSurah(112);
      expect(cubit.state.currentSurahNumber, 112);

      final saved = await cubit.saveLastRead(1);
      expect(saved, isTrue);

      await cubit.toggleBookmark(1);
      expect(cubit.state.isBookmarked(112, 1), isTrue);
      await cubit.close();
    });
  });

  group('Quran UI Widgets (Localization + Confirm Delete)', () {
    testWidgets('QuranReaderScreen displays EN tooltips and switches surah cleanly',
        (tester) async {
      await di.sl.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      di.sl.registerLazySingleton<QuranRepository>(
        () => QuranRepositoryImpl(
          localDataSource: QuranLocalDataSourceImpl(prefs: prefs),
        ),
      );
      di.sl.registerFactory(() => QuranReaderCubit(repository: di.sl()));

      tester.view.physicalSize = const Size(390, 844);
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
            builder: (ctx) => ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                localizationsDelegates: ctx.localizationDelegates,
                supportedLocales: ctx.supportedLocales,
                locale: ctx.locale,
                home: const QuranReaderScreen(initialSurahNumber: 1),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byTooltip('Verse-by-verse view'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Next Surah'), 200);
      expect(find.text('Next Surah'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await di.sl.reset();
    });

    testWidgets('QuranTabView shows confirmation dialog before deleting bookmark',
        (tester) async {
      await di.sl.reset();
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = QuranRepositoryImpl(
        localDataSource: QuranLocalDataSourceImpl(prefs: prefs),
      );
      await repo.toggleBookmark(
        QuranBookmark(
          surahNumber: 1,
          surahName: 'الفاتحة',
          ayahNumber: 2,
          timestamp: DateTime(2026, 12, 9),
        ),
      );
      di.sl.registerLazySingleton<QuranRepository>(() => repo);
      di.sl.registerFactory(() => QuranCubit(repository: di.sl()));

      tester.view.physicalSize = const Size(390, 844);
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
            builder: (ctx) => ScreenUtilInit(
              designSize: const Size(390, 844),
              builder: (_, _) => MaterialApp(
                theme: AppTheme.lightTheme,
                localizationsDelegates: ctx.localizationDelegates,
                supportedLocales: ctx.supportedLocales,
                locale: ctx.locale,
                home: const Scaffold(body: QuranTabView()),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));

      await tester.ensureVisible(find.text('Bookmarks (1)'));
      await tester.tap(find.text('Bookmarks (1)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byIcon(Icons.delete_outline_rounded));
      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Remove Bookmark'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      final listAfterCancel = await repo.getBookmarks();
      expect(listAfterCancel.getOrElse(() => []).length, 1);

      await tester.tap(find.byIcon(Icons.delete_outline_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      final listAfterConfirm = await repo.getBookmarks();
      expect(listAfterConfirm.getOrElse(() => []), isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await di.sl.reset();
    });
  });
}
