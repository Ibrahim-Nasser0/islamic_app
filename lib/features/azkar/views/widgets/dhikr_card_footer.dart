import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/dhikr_item.dart';

/// Footer section with virtuous benefit note and interactive counter pill for [DhikrInteractiveCard].
class DhikrCardFooter extends StatelessWidget {
  final DhikrItem item;
  final bool isDone;

  const DhikrCardFooter({
    super.key,
    required this.item,
    required this.isDone,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.fadl != null && item.fadl!.isNotEmpty) ...[
          _FadlNote(fadl: item.fadl!, appColors: appColors),
          Gap(10.h),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isDone ? 'azkar_done_badge'.tr() : 'azkar_tap_hint'.tr(),
              style: TextStyle(
                fontSize: 12.sp,
                color: isDone ? theme.colorScheme.primary : appColors.textMuted,
                fontWeight: isDone ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isDone
                    ? theme.colorScheme.primary
                    : theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(25.r),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDone) ...[
                    Icon(Icons.check_rounded, color: Colors.white, size: 16.sp),
                    Gap(4.w),
                  ],
                  Text(
                    isDone ? 'completed_status'.tr() : '${item.remainingCount}',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: isDone ? Colors.white : theme.colorScheme.primary,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FadlNote extends StatelessWidget {
  final String fadl;
  final AppThemeColors appColors;

  const _FadlNote({required this.fadl, required this.appColors});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.lightbulb_outline_rounded,
            size: 15.sp,
            color: appColors.accentGold,
          ),
          Gap(8.w),
          Expanded(
            child: Text(
              fadl,
              style: TextStyle(
                fontSize: 12.sp,
                height: 1.4,
                color: appColors.textMuted,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
