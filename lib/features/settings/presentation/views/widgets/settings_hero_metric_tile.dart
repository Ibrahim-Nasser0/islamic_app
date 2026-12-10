import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '/../../../../core/utils/extensions.dart';
import '/../../../../core/utils/haptics.dart';

/// Translucent frosted glass metric cell rendered over the emerald Sanctuary hero canvas.
class SettingsHeroMetricTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? accentColor;
  final bool isWarning;
  final VoidCallback? onTap;

  const SettingsHeroMetricTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.accentColor,
    this.isWarning = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final tint = accentColor ?? context.appColors.accentGold;
    final surfaceBg = isWarning
        ? tint.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.09);
    final borderColor = isWarning
        ? tint.withValues(alpha: 0.45)
        : Colors.white.withValues(alpha: 0.16);

    final content = Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 9.h),
      decoration: BoxDecoration(
        color: surfaceBg,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: borderColor, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28.r,
            height: 28.r,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.22),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 14.sp, color: isWarning ? Colors.white : tint),
          ),
          Gap(8.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                Gap(2.h),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) ...[
            Gap(2.w),
            Padding(
              padding: EdgeInsets.only(top: 2.h),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 10.sp,
                color: Colors.white.withValues(alpha: 0.55),
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap!();
        },
        borderRadius: BorderRadius.circular(14.r),
        child: content,
      ),
    );
  }
}
