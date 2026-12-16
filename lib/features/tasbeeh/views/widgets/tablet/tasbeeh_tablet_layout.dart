import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/responsive/responsive.dart';
import '../tasbeeh_stage_body.dart';

/// Tablet (600 – 1023 dp) adaptive Tasbeeh layout (`sm`: stacked, `md..xxl`: 2-column split).
class TasbeehTabletLayout extends StatelessWidget {
  final ResponsiveSpec spec;
  final VoidCallback onCustomizeWird;

  const TasbeehTabletLayout({
    super.key,
    required this.spec,
    required this.onCustomizeWird,
  });

  @override
  Widget build(BuildContext context) {
    final twoCols = spec.tier.index >= ResponsiveSizeTier.md.index;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(vertical: 16.h),
      child: ResponsiveContentFrame(
        child: TasbeehStageBody(
          twoColumns: twoCols,
          onCustomizeWird: onCustomizeWird,
        ),
      ),
    );
  }
}
