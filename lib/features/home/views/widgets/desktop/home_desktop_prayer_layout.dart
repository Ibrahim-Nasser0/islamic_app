import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../daily_hadith_highlight_card.dart';
import '../home_daily_wird_card.dart';
import '../home_hero_card_slot.dart';
import '../home_prayers_list_slot.dart';
import '../home_staggered_entry.dart';
import '../home_timed_azkar_card.dart';
import 'home_desktop_quick_bar.dart';

/// Desktop (>= 1024 dp) Widescreen Architectural Sanctuary Home tuned across `sm..xxl`.
///
/// Band 1: Full-width Widescreen Hero Cockpit (chronometer + live daily worship dock).
/// Band 2: All 6 daily prayers in ONE horizontal eye-sweep timeline.
/// Band 3: Sleek horizontal Sanctuary Utility Pill Bar with hover tactility.
/// Band 4: Spiritual Desk Bento (2-col on `sm` 1024–1199 dp, 3-col gallery on `md..xxl` >= 1200 dp).
class HomeDesktopPrayerLayout extends StatelessWidget {
  final GlobalKey heroKey;
  final ResponsiveSpec spec;
  final VoidCallback? onOpenAzkarTab;
  final VoidCallback? onOpenWorshipTab;

  const HomeDesktopPrayerLayout({
    super.key,
    required this.heroKey,
    required this.spec,
    this.onOpenAzkarTab,
    this.onOpenWorshipTab,
  });

  @override
  Widget build(BuildContext context) {
    final bandGap = spec.tierValue<double>(sm: 18, md: 20, lg: 22, xl: 24);
    final colGap = spec.tierValue<double>(sm: 16, md: 18, lg: 20, xl: 24);
    final useThreeColumnBento = spec.tier.index >= ResponsiveSizeTier.md.index;

    return ResponsiveContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HomeStaggeredEntry(
            index: 0,
            child: KeyedSubtree(
              key: heroKey,
              child: HomeHeroCardSlot(
                widescreenDesktop: true,
                onOpenAzkarTab: onOpenAzkarTab,
                onOpenWorshipTab: onOpenWorshipTab,
              ),
            ),
          ),
          Gap(bandGap),
          const HomeStaggeredEntry(
            index: 1,
            child: HomePrayersListSlot(),
          ),
          Gap(bandGap),
          HomeStaggeredEntry(
            index: 2,
            child: HomeDesktopQuickBar(spec: spec),
          ),
          Gap(bandGap),
          if (useThreeColumnBento)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: HomeStaggeredEntry(
                    index: 3,
                    child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
                  ),
                ),
                Gap(colGap),
                const Expanded(
                  child: HomeStaggeredEntry(
                    index: 4,
                    child: HomeDailyWirdCard(),
                  ),
                ),
                Gap(colGap),
                const Expanded(
                  child: HomeStaggeredEntry(
                    index: 5,
                    child: DailyHadithHighlightCard(),
                  ),
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      HomeStaggeredEntry(
                        index: 3,
                        child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab),
                      ),
                      Gap(colGap),
                      const HomeStaggeredEntry(
                        index: 4,
                        child: HomeDailyWirdCard(),
                      ),
                    ],
                  ),
                ),
                Gap(colGap),
                const Expanded(
                  flex: 5,
                  child: HomeStaggeredEntry(
                    index: 5,
                    child: DailyHadithHighlightCard(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
