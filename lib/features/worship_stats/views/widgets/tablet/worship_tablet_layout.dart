import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../worship_window_toggle.dart';

/// Tablet (600 – 1023 dp) adaptive Worship Dashboard:
/// - `sm / md` (600–799 dp): Top balance hero + side-by-side breakdown & Khatma.
/// - `lg..xxl` (800–1023 dp): Balanced 2-column split.
class WorshipTabletLayout extends StatelessWidget {
  final Widget balanceCard;
  final Widget breakdownCard;
  final Widget khatmaCard;
  final ResponsiveSpec spec;

  const WorshipTabletLayout({
    super.key,
    required this.balanceCard,
    required this.breakdownCard,
    required this.khatmaCard,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.sectionGap;
    final splitFromTop = spec.tier.index >= ResponsiveSizeTier.lg.index;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const WorshipWindowToggle(),
            Gap(gap),
            if (splitFromTop)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        balanceCard,
                        Gap(gap),
                        khatmaCard,
                      ],
                    ),
                  ),
                  const Gap(18),
                  Expanded(child: breakdownCard),
                ],
              )
            else ...[
              balanceCard,
              Gap(gap),
              breakdownCard,
              Gap(gap),
              khatmaCard,
            ],
            Gap(20.h),
          ],
        ),
      ),
    );
  }
}
