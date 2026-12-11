import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/responsive/responsive.dart';
import '../worship_window_toggle.dart';

/// Desktop (>= 1024 dp) 2-Column Analytics Dashboard tuned across `sm..xxl`.
class WorshipDesktopLayout extends StatelessWidget {
  final Widget balanceCard;
  final Widget breakdownCard;
  final Widget khatmaCard;
  final ResponsiveSpec spec;

  const WorshipDesktopLayout({
    super.key,
    required this.balanceCard,
    required this.breakdownCard,
    required this.khatmaCard,
    required this.spec,
  });

  @override
  Widget build(BuildContext context) {
    final gap = spec.sectionGap;
    final colGap = spec.tierValue<double>(sm: 18, md: 22, lg: 26);

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: ResponsiveContentFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: const WorshipWindowToggle(),
              ),
            ),
            Gap(gap),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 6,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      balanceCard,
                      Gap(gap),
                      khatmaCard,
                    ],
                  ),
                ),
                Gap(colGap),
                Expanded(
                  flex: 5,
                  child: breakdownCard,
                ),
              ],
            ),
            const Gap(24),
          ],
        ),
      ),
    );
  }
}
