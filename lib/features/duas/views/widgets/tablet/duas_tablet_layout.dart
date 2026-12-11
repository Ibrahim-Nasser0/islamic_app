import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../duas_category_strip.dart';
import '../duas_shared_feed.dart';

/// Tablet (600 – 1023 dp) Duas layout with 2-column grid for comfortable browsing.
class DuasTabletLayout extends StatelessWidget {
  final TextEditingController searchController;
  final ResponsiveSpec spec;

  const DuasTabletLayout({
    super.key,
    required this.searchController,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final cols = spec.tier.index >= ResponsiveSizeTier.md.index ? 2 : 1;

    return ResponsiveContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Gap(14.h),
          DuasSearchAndTabs(searchController: searchController),
          Gap(12.h),
          const DuasCategoryStrip(),
          Gap(14.h),
          Expanded(child: DuasCardsFeed(columns: cols)),
        ],
      ),
    );
  }
}
