import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/haptics.dart';

/// Accessible interactive repetition counter pill for [DuaCard].
class DuaCounterPill extends StatelessWidget {
  final int remainingCount;
  final int recommendedCount;
  final VoidCallback onTap;

  const DuaCounterPill({
    super.key,
    required this.remainingCount,
    required this.recommendedCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'duas_counter_semantics'.tr(
        namedArgs: {
          'remaining': '$remainingCount',
          'total': '$recommendedCount',
        },
      ),
      child: Material(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999.r),
        child: InkWell(
          onTap: () {
            AppHaptics.selection();
            onTap();
          },
          borderRadius: BorderRadius.circular(999.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999.r),
              border: Border.all(
                color: theme.colorScheme.primary.withValues(alpha: 0.28),
                width: 0.8,
              ),
            ),
            child: Text(
              '$remainingCount / $recommendedCount',
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
