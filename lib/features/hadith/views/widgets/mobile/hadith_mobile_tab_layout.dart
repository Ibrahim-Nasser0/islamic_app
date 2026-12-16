import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/utils/extensions.dart';
import '../../../../../core/widgets/widgets.dart';
import '../../../../home/views/widgets/ahadith_tab_cards.dart';
import '../../../../home/views/widgets/daily_hadith_highlight_card.dart';

typedef HadithBookRecord = (String id, String title, String subtitle, String count);

/// Mobile (< 600 dp) vertical Prophetic Ahadith tab layout tuned across `sm..xxl`.
class HadithMobileTabLayout extends StatelessWidget {
  final List<HadithBookRecord> books;
  final ResponsiveSpec spec;

  const HadithMobileTabLayout({
    super.key,
    required this.books,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final cols = spec.tierValue<int>(sm: 1, md: 1, lg: 1, xl: 2, xxl: 2);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.only(top: 16.h, bottom: context.bottomNavClearance()),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const DailyHadithHighlightCard(),
            Gap(20.h),
            SanctuarySectionHeader(title: 'hadith_books_title'.tr()),
            Gap(12.h),
            ResponsiveCardGrid(
              columns: cols,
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
