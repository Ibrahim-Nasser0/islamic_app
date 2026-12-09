import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/haptics.dart';

/// Aligned summary and "Customize" trigger bar rendered inside configurable settings cards.
class SettingsCustomizeBar extends StatelessWidget {
  final String summary;
  final Color cueColor;
  final bool isWarning;
  final VoidCallback onTap;

  const SettingsCustomizeBar({
    super.key,
    required this.summary,
    required this.cueColor,
    this.isWarning = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 12.h),
      child: Material(
        color: cueColor.withValues(alpha: isWarning ? 0.08 : 0.05),
        borderRadius: BorderRadius.circular(12.r),
        child: InkWell(
          onTap: () {
            AppHaptics.light();
            onTap();
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 11.w, vertical: 7.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: cueColor.withValues(alpha: isWarning ? 0.28 : 0.16),
                width: 0.8,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isWarning ? Icons.shield_outlined : Icons.tune_rounded,
                  size: 14.sp,
                  color: cueColor,
                ),
                Gap(7.w),
                Expanded(
                  child: Text(
                    summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.82),
                    ),
                  ),
                ),
                Gap(8.w),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.5.h),
                  decoration: BoxDecoration(
                    color: cueColor.withValues(alpha: 0.13),
                    borderRadius: BorderRadius.circular(20.r),
                    border: Border.all(
                      color: cueColor.withValues(alpha: 0.34),
                      width: 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'configure_action'.tr(),
                        style: TextStyle(
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w700,
                          color: cueColor,
                        ),
                      ),
                      Gap(3.w),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 10.sp,
                        color: cueColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
