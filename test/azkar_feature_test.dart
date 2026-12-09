import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:islamic_app/core/di/injection_container.dart' as di;
import 'package:islamic_app/core/theme/app_theme.dart';
import 'package:islamic_app/features/azkar/data/datasources/azkar_local_data_source.dart';
import 'package:islamic_app/features/azkar/data/repositories/azkar_repository_impl.dart';
import 'package:islamic_app/features/azkar/domain/repositories/azkar_repository.dart';
import 'package:islamic_app/features/azkar/presentation/cubit/azkar_cubit.dart';
import 'package:islamic_app/features/azkar/views/azkar_category_screen.dart';

import 'helpers/home_layout_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  group('AzkarCubit & AzkarCategoryScreen', () {
    testWidgets(
        'renders localized EN chrome, keeps sacred Arabic dhikr text, and decrements',
        (tester) async {
      await di.sl.reset();
      di.sl.registerLazySingleton<AzkarLocalDataSource>(
        () => FakeAzkarLocalDataSource(),
      );
      di.sl.registerLazySingleton<AzkarRepository>(
        () => AzkarRepositoryImpl(localDataSource: di.sl()),
      );
      di.sl.registerFactory(() => AzkarCubit(repository: di.sl()));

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
                home: const AzkarCategoryScreen(categoryId: 'morning'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Tap card to count'), findsOneWidget);
      expect(find.text('0 / 1 done (0%)'), findsOneWidget);
      expect(
        find.textContaining('أصبحنا وأصبح الملك لله'),
        findsOneWidget,
      );

      await tester.tap(find.text('Tap card to count'));
      await tester.pumpAndSettle();
      expect(find.text('2'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
      await di.sl.reset();
    });
  });
}
