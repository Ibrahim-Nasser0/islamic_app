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

/// Tablet (600 – 1023 dp) adaptive Home layout:
/// - `sm / md` (600–799 dp): Wide Hero + Prayers + paired lower cards.
/// - `lg / xl / xxl` (800–1023 dp): Balanced 2-column (6:5) Tablet dashboard.
class HomeTabletPrayerLayout extends StatelessWidget {
  final GlobalKey heroKey;
  final ResponsiveSpec spec;
  final VoidCallback? onOpenAzkarTab;

  const HomeTabletPrayerLayout({
    super.key,
    required this.heroKey,
    required this.spec,
    this.onOpenAzkarTab,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.sectionGap;
    final splitTwoCols = spec.tier.index >= ResponsiveSizeTier.lg.index;

    if (splitTwoCols) {
      return ResponsiveContentFrame(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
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
                  const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
                ],
              ),
            ),
            Gap(gap),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const HomeStaggeredEntry(index: 2, child: HomeQuickActionsBar()),
                  Gap(gap),
                  HomeStaggeredEntry(
                    index: 3,
                    child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
                  ),
                  Gap(gap),
                  const HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return ResponsiveContentFrame(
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
          Gap(gap),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: HomeStaggeredEntry(
                  index: 3,
                  child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
                ),
              ),
              Gap(16),
              const Expanded(
                child: HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
              ),
            ],
          ),
          Gap(gap),
          const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
        ],
      ),
    );
  }
}
