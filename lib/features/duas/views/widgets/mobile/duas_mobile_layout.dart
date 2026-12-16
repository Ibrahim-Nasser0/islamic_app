import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../duas_category_strip.dart';
import '../duas_shared_feed.dart';

/// Mobile (< 600 dp) vertical Duas browsing layout tuned across `sm..xxl`.
class DuasMobileLayout extends StatelessWidget {
  final TextEditingController searchController;
  final ResponsiveSpec spec;

  const DuasMobileLayout({
    super.key,
    required this.searchController,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveContentFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Gap(12.h),
          DuasSearchAndTabs(searchController: searchController),
          Gap(10.h),
          const DuasCategoryStrip(),
          Gap(12.h),
          const Expanded(child: DuasCardsFeed(columns: 1)),
        ],
      ),
    );
  }
}
