import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../home/views/widgets/ahadith_tab_cards.dart';
import '../../../../home/views/widgets/daily_hadith_highlight_card.dart';
import '../mobile/hadith_mobile_tab_layout.dart';

/// Desktop (>= 1024 dp) 2-Column Hadith Library: Daily Hadith highlight beside the 4 collections.
class HadithDesktopTabLayout extends StatelessWidget {
  final List<HadithBookRecord> books;
  final ResponsiveSpec spec;

  const HadithDesktopTabLayout({
    super.key,
    required this.books,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final colGap = spec.tierValue<double>(sm: 20, md: 24, lg: 28);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 20.h, bottom: context.bottomNavClearance()),
      child: ResponsiveContentFrame(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              flex: 5,
              child: DailyHadithHighlightCard(),
            ),
            Gap(colGap),
            Expanded(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SanctuarySectionHeader(title: 'hadith_books_title'.tr()),
                  Gap(14.h),
                  ResponsiveCardGrid(
                    columns: spec.tier.index >= ResponsiveSizeTier.lg.index ? 2 : 1,
                    horizontalSpacing: 14,
                    children: books
                        .map(
                          (book) => HadithBookTile(
                            id: book.$1,
                            title: book.$2,
                            subtitle: book.$3,
                            countLabel: 'hadiths_count'.tr(namedArgs: {'count': book.$4}),
                            theme: theme,
                            appColors: appColors,
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
