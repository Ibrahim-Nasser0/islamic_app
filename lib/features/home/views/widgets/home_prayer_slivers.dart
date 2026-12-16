import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/responsive/responsive.dart';
import '../../../seasonal/views/widgets/home_seasonal_banner.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import 'desktop/home_desktop_prayer_layout.dart';
import 'home_permission_banner.dart';
import 'mobile/home_mobile_prayer_layout.dart';
import 'tablet/home_tablet_prayer_layout.dart';

/// Builds adaptive Slivers for [HomePrayerView] delegating to Mobile / Tablet / Desktop shells.
class HomePrayerSlivers {
  const HomePrayerSlivers._();

  static List<Widget> build(
    BuildContext context, {
    required GlobalKey heroKey,
    required double bottomClearance,
    VoidCallback? onOpenAzkarTab,
    VoidCallback? onOpenWorshipTab,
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
      SliverToBoxAdapter(
        child: AdaptiveLayoutBuilder.tiered(
          mobile: AdaptiveTierSlot.all(
            (_, _, spec) => HomeMobilePrayerLayout(
              heroKey: heroKey,
              spec: spec,
              onOpenAzkarTab: onOpenAzkarTab,
            ),
          ),
          tablet: AdaptiveTierSlot.all(
            (_, _, spec) => HomeTabletPrayerLayout(
              heroKey: heroKey,
              spec: spec,
              onOpenAzkarTab: onOpenAzkarTab,
            ),
          ),
          desktop: AdaptiveTierSlot.all(
            (_, _, spec) => HomeDesktopPrayerLayout(
              heroKey: heroKey,
              spec: spec,
              onOpenAzkarTab: onOpenAzkarTab,
              onOpenWorshipTab: onOpenWorshipTab,
            ),
          ),
        ),
      ),
      SliverGap(bottomClearance),
    ];
  }
}
