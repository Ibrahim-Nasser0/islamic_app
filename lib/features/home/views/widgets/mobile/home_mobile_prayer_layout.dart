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

/// Mobile (< 600 dp) single-column vertical flow for Home tab tuned across `sm..xxl`.
class HomeMobilePrayerLayout extends StatelessWidget {
  final GlobalKey heroKey;
  final ResponsiveSpec spec;
  final VoidCallback? onOpenAzkarTab;

  const HomeMobilePrayerLayout({
    super.key,
    required this.heroKey,
    required this.spec,
    this.onOpenAzkarTab,
  });

  @override
  Widget build(BuildContext context) {
    final primaryGap = spec.tierValue<double>(sm: 14, md: 18, lg: 20, xl: 22);
    final sectionGap = spec.tierValue<double>(sm: 18, md: 22, lg: 24, xl: 24);

    return ResponsiveContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeStaggeredEntry(
            index: 0,
            child: KeyedSubtree(key: heroKey, child: const HomeHeroCardSlot()),
          ),
          Gap(primaryGap),
          const HomeStaggeredEntry(index: 1, child: HomePrayersListSlot()),
          Gap(sectionGap),
          const HomeStaggeredEntry(index: 2, child: HomeQuickActionsBar()),
          Gap(sectionGap),
          HomeStaggeredEntry(
            index: 3,
            child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
          ),
          Gap(sectionGap),
          const HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
          Gap(sectionGap),
          const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
        ],
      ),
    );
  }
}
