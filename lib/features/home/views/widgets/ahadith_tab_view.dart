import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../hadith/data/datasources/hadith_local_data_source.dart';
import '../../../hadith/data/repositories/hadith_repository_impl.dart';
import '../../../hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../hadith/views/widgets/desktop/hadith_desktop_tab_layout.dart';
import '../../../hadith/views/widgets/mobile/hadith_mobile_tab_layout.dart';
import '../../../hadith/views/widgets/tablet/hadith_tablet_tab_layout.dart';

/// Tab 3: Prophetic Ahadith Collection delegating to Mobile / Tablet / Desktop layouts.
class AhadithTabView extends StatelessWidget {
  const AhadithTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final books = <HadithBookRecord>[
      ('nawawi_forty', 'nawawi_forty'.tr(), 'nawawi_forty_subtitle'.tr(), '42'),
      ('sahih_bukhari', 'sahih_bukhari'.tr(), 'sahih_bukhari_subtitle'.tr(), '7,277'),
      ('sahih_muslim', 'sahih_muslim'.tr(), 'sahih_muslim_subtitle'.tr(), '7,459'),
      ('riyad_assalihin', 'riyad_assalihin'.tr(), 'riyad_assalihin_subtitle'.tr(), '1,896'),
    ];

    final body = AdaptiveLayoutBuilder.tiered(
      mobile: AdaptiveTierSlot.all(
        (_, _, spec) => HadithMobileTabLayout(books: books, spec: spec),
      ),
      tablet: AdaptiveTierSlot.all(
        (_, _, spec) => HadithTabletTabLayout(books: books, spec: spec),
      ),
      desktop: AdaptiveTierSlot.all(
        (_, _, spec) => HadithDesktopTabLayout(books: books, spec: spec),
      ),
    );

    if (sl.isRegistered<DailyHadithCubit>()) {
      return BlocProvider.value(
        value: sl<DailyHadithCubit>()..loadDailyHadith(),
        child: body,
      );
    }

    return BlocProvider(
      create: (_) => DailyHadithCubit(
        repository: HadithRepositoryImpl(
          localDataSource: HadithLocalDataSourceImpl(),
        ),
      )..loadDailyHadith(),
      child: body,
    );
  }
}
