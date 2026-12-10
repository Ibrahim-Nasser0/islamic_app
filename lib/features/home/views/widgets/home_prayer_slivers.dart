import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/responsive/responsive_content_frame.dart';
import '../../../seasonal/views/widgets/home_seasonal_banner.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import 'daily_hadith_highlight_card.dart';
import 'home_daily_wird_card.dart';
import 'home_hero_card_slot.dart';
import 'home_permission_banner.dart';
import 'home_prayers_list_slot.dart';
import 'home_quick_actions_bar.dart';
import 'home_staggered_entry.dart';
import 'home_timed_azkar_card.dart';

/// Builds adaptive Slivers for [HomePrayerView]'s [CustomScrollView].
class HomePrayerSlivers {
  const HomePrayerSlivers._();

  static List<Widget> build(
    BuildContext context, {
    required GlobalKey heroKey,
    required double bottomClearance,
    VoidCallback? onOpenAzkarTab,
  }) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.only(top: 14.h),
          child: ResponsiveContentFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HomePermissionBanner(
                  onPermissionsUpdated: () =>
                      context.read<PrayerTimesCubit>().refreshLocation(),
                ),
                const HomeSeasonalBanner(),
              ],
            ),
          ),
        ),
      ),
      SliverLayoutBuilder(
        builder: (context, sliverConstraints) {
          final twoColumns = sliverConstraints.crossAxisExtent >= 720;
          if (twoColumns) {
            return SliverToBoxAdapter(
              child: ResponsiveContentFrame(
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
                          Gap(20.h),
                          const HomeStaggeredEntry(index: 1, child: HomePrayersListSlot()),
                          Gap(20.h),
                          const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
                        ],
                      ),
                    ),
                    Gap(20.w),
                    Expanded(
                      flex: 5,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const HomeStaggeredEntry(index: 2, child: HomeQuickActionsBar()),
                          Gap(20.h),
                          HomeStaggeredEntry(index: 3, child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab)),
                          Gap(20.h),
                          const HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return SliverList(
            delegate: SliverChildListDelegate.fixed([
              ResponsiveContentFrame(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    HomeStaggeredEntry(
                      index: 0,
                      child: KeyedSubtree(key: heroKey, child: const HomeHeroCardSlot()),
                    ),
                    Gap(20.h),
                    const HomeStaggeredEntry(index: 1, child: HomePrayersListSlot()),
                    Gap(24.h),
                    const HomeStaggeredEntry(index: 2, child: HomeQuickActionsBar()),
                    Gap(24.h),
                    HomeStaggeredEntry(index: 3, child: HomeTimedAzkarCard(onOpenAllAzkar: onOpenAzkarTab)),
                    Gap(24.h),
                    const HomeStaggeredEntry(index: 4, child: HomeDailyWirdCard()),
                    Gap(24.h),
                    const HomeStaggeredEntry(index: 5, child: DailyHadithHighlightCard()),
                  ],
                ),
              ),
            ]),
          );
        },
      ),
      SliverGap(bottomClearance),
    ];
  }
}
