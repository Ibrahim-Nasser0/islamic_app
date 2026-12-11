import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../home/views/widgets/azkar_tab_category_tile.dart';
import '../../../../home/views/widgets/home_timed_azkar_card.dart';
import '../../../presentation/cubit/timed_azkar_cubit.dart';
import '../azkar_duas_entry_card.dart';

/// Tablet (600 – 1023 dp) Azkar layout with 2–3 column category grid.
class AzkarTabletTabLayout extends StatelessWidget {
  final List<AzkarTabCategoryItem> categories;
  final ResponsiveSpec spec;

  const AzkarTabletTabLayout({
    super.key,
    required this.categories,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final recId = context.select<TimedAzkarCubit, String>(
      (c) => c.state.recommendedPeriod.categoryId,
    );
    final cols = spec.tierValue<int>(sm: 2, md: 2, lg: 2, xl: 3, xxl: 3);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 16.h, bottom: context.bottomNavClearance()),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const HomeTimedAzkarCard(),
            Gap(16.h),
            const AzkarDuasEntryCard(),
            Gap(22.h),
            SanctuarySectionHeader(title: 'azkar_sections_title'.tr()),
            Gap(14.h),
            ResponsiveCardGrid(
              columns: cols,
              children: categories
                  .map(
                    (cat) => AzkarTabCategoryTile(
                      item: cat,
                      isRecommendedNow: cat.id == recId,
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
