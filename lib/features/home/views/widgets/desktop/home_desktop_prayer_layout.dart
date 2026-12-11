import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../daily_hadith_highlight_card.dart';
import '../home_daily_wird_card.dart';
import '../home_hero_card_slot.dart';
import '../home_prayers_list_slot.dart';
import '../home_quick_actions_bar.dart';
import '../home_staggered_entry.dart';
import '../home_timed_azkar_card.dart';

/// Desktop (>= 1024 dp) 2-Column Sanctuary Dashboard tuned across `sm..xxl`.
///
/// Primary column: Live Prayer Hero + 6-Prayer Strip + Quick Actions.
/// Companion column: Current Time Azkar + Daily Quran Wird + Daily Prophetic Hadith.
class HomeDesktopPrayerLayout extends StatelessWidget {
  final GlobalKey heroKey;
  final ResponsiveSpec spec;
  final VoidCallback? onOpenAzkarTab;

  const HomeDesktopPrayerLayout({
    super.key,
    required this.heroKey,
    required this.spec,
    this.onOpenAzkarTab,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.sectionGap;
    final colGap = spec.tierValue<double>(sm: 20, md: 24, lg: 28, xl: 32);
    final primaryFlex = spec.tierValue<int>(sm: 6, md: 6, lg: 7, xl: 7);

    return ResponsiveContentFrame(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: primaryFlex,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeStaggeredEntry(
                  index: 0,
                  child: KeyedSubtree(key: heroKey, child: const HomeHeroCardSlot()),
                ),
                Gap(gap),
                const HomeStaggeredEntry(index: 1, child: HomePrayersListSlot()),
                Gap(gap),
                const HomeStaggeredEntry(index: 2, child: HomeQuickActionsBar()),
              ],
            ),
          ),
          Gap(colGap),
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomeStaggeredEntry(
                  index: 3,
                  child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
                ),
                Gap(gap),
                const HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
                Gap(gap),
                const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
