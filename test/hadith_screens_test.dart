import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/errors/failure.dart';
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/hadith/domain/entities/daily_hadith_entry.dart';
import 'package:islamic_app/features/hadith/domain/entities/hadith_item.dart';
import 'package:islamic_app/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:islamic_app/features/hadith/presentation/cubit/hadith_cubit.dart';
import 'package:islamic_app/features/hadith/views/hadith_detail_screen.dart';
import 'package:islamic_app/features/hadith/views/hadith_list_screen.dart';

import 'helpers/home_layout_fakes.dart';

class _FakeHadithRepository implements HadithRepository {
  static const _sample = HadithItem(
    number: 1,
    title: 'الأعمال بالنيات',
    arabicText: 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ وَإِنَّمَا لِكُلِّ امْرِئٍ مَا نَوَى',
    narrator: 'عمر بن الخطاب',
    reference: 'متفق عليه',
    gradeTier: 'muttafaq',
    gradeLabelAr: 'متفق عليه',
    benefit: 'أهمية الإخلاص في سائر العبادات',
  );

  @override
  Future<Either<Failure, List<HadithItem>>> getHadithsPage(
    String bookId, {
    required int limit,
    required int offset,
    String? gradeTier,
    String? searchQuery,
  }) async =>
      Right(offset == 0 ? [_sample] : []);

  @override
  Future<Either<Failure, int>> countHadiths(
    String bookId, {
    String? gradeTier,
    String? searchQuery,
  }) async =>
      const Right(1);

  @override
  Future<Either<Failure, HadithItem>> getHadithByNumber(
    String bookId,
    int number,
  ) async =>
      const Right(_sample);

  @override
  Future<Either<Failure, DailyHadithEntry>> pickDailySahihHadith({
    int? seedOffset,
    String? excludeBook,
    int? excludeNumber,
  }) async =>
      const Right(DailyHadithEntry(bookId: 'nawawi', hadith: _sample));

  @override
  Future<Either<Failure, Map<String, int>>> getBookCounts() async =>
      const Right({'nawawi': 1});
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  testWidgets('HadithListScreen renders localized EN chrome & search hint cleanly',
      (tester) async {
    await di.sl.reset();
    di.sl.registerLazySingleton<HadithRepository>(() => _FakeHadithRepository());
    di.sl.registerFactory(() => HadithCubit(repository: di.sl()));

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
              localizationsDelegates: [
                EasyLocalization.of(ctx)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: ctx.supportedLocales,
              locale: ctx.locale,
              home: const HadithListScreen(bookId: 'nawawi'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("The Forty Nawawi"), findsOneWidget);
    expect(find.text('Search by Hadith number or keyword...'), findsOneWidget);
    expect(find.textContaining('إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await di.sl.reset();
  });

  testWidgets('HadithDetailScreen localizes title, tooltip, and benefit heading in EN',
      (tester) async {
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
              localizationsDelegates: [
                EasyLocalization.of(ctx)!.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              supportedLocales: ctx.supportedLocales,
              locale: ctx.locale,
              home: const HadithDetailScreen(hadith: _FakeHadithRepository._sample),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Hadith #1'), findsOneWidget);
    expect(find.byTooltip('Copy Hadith'), findsOneWidget);
    expect(find.text('Key Benefits & Practice'), findsOneWidget);

    await tester.tap(find.byTooltip('Copy Hadith'));
    await tester.pump();
    expect(find.text('Hadith copied to clipboard'), findsOneWidget);
  });
}
