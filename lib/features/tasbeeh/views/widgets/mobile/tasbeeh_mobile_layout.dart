import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../../core/responsive/responsive.dart';
import '../tasbeeh_stage_body.dart';

/// Mobile (< 600 dp) single-column Tasbeeh flow tuned across `sm..xxl`.
class TasbeehMobileLayout extends StatelessWidget {
  final ResponsiveSpec spec;
  final VoidCallback onCustomizeWird;

  const TasbeehMobileLayout({
    super.key,
    required this.spec,
    required this.onCustomizeWird,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.symmetric(
        horizontal: spec.horizontalGutter,
        vertical: 12.h,
      ),
      child: TasbeehStageBody(
        twoColumns: false,
        onCustomizeWird: onCustomizeWird,
      ),
    );
  }
}
