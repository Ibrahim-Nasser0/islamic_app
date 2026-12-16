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

/// Tablet (600 – 1023 dp) Hadith tab layout with 2-column book showcase.
class HadithTabletTabLayout extends StatelessWidget {
  final List<HadithBookRecord> books;
  final ResponsiveSpec spec;

  const HadithTabletTabLayout({
    super.key,
    required this.books,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 16.h, bottom: context.bottomNavClearance()),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DailyHadithHighlightCard(),
            Gap(spec.sectionGap),
            SanctuarySectionHeader(title: 'hadith_books_title'.tr()),
            Gap(14.h),
            ResponsiveCardGrid(
              columns: 2,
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
    );
  }
}
