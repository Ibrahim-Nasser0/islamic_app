import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../worship_window_toggle.dart';

/// Mobile (< 600 dp) stacked Worship Dashboard layout tuned across `sm..xxl`.
class WorshipMobileLayout extends StatelessWidget {
  final Widget balanceCard;
  final Widget breakdownCard;
  final Widget khatmaCard;
  final ResponsiveSpec spec;

  const WorshipMobileLayout({
    super.key,
    required this.balanceCard,
    required this.breakdownCard,
    required this.khatmaCard,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.tierValue<double>(sm: 12, md: 14, lg: 16);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(
        horizontal: spec.horizontalGutter,
        vertical: 14.h,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const WorshipWindowToggle(),
          Gap(gap),
          balanceCard,
          Gap(gap),
          breakdownCard,
          Gap(gap),
          khatmaCard,
          Gap(20.h),
        ],
      ),
    );
  }
}
