import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/colors.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../core/widgets/widgets.dart';
import '../../domain/entities/prayer_time_entry.dart';

/// Clear 4-state bottom status capsule: Sunrise, Logged, Next, Past-Unlogged, or Upcoming.
class PrayerCardStatusPill extends StatelessWidget {
  final PrayerEntryStatus status;
  final bool isLogged;
  final bool isSunrise;

  const PrayerCardStatusPill({
    super.key,
    required this.status,
    this.isLogged = false,
    this.isSunrise = false,
  });

  /// Localized status text shared with accessibility semantics.
  String resolveLabel() {
    if (isSunrise) return 'prayer_sunrise_pill'.tr();
    if (isLogged) return 'prayer_logged_pill'.tr();
    return switch (status) {
      PrayerEntryStatus.next => 'prayer_next'.tr(),
      PrayerEntryStatus.past => 'prayer_mark_pill'.tr(),
      PrayerEntryStatus.upcoming => 'prayer_upcoming'.tr(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isNext = status == PrayerEntryStatus.next;
    final isPast = status == PrayerEntryStatus.past;

    final Color bgColor;
    final Color borderColor;
    final Color fgColor;
    final Widget? leading;

    if (isSunrise) {
      bgColor = appColors.accentGold.withValues(alpha: 0.11);
      borderColor = appColors.accentGold.withValues(alpha: 0.28);
      fgColor = appColors.accentGold;
      leading = Icon(Icons.wb_twilight_rounded, size: 10.sp.clamp(9.5, 12.5), color: fgColor);
    } else if (isLogged) {
      bgColor = isNext
          ? AppColors.accentLight.withValues(alpha: 0.22)
          : appColors.statusSuccess.withValues(alpha: 0.13);
      borderColor = isNext
          ? AppColors.accentLight.withValues(alpha: 0.50)
          : appColors.statusSuccess.withValues(alpha: 0.34);
      fgColor = isNext ? AppColors.accentLight : appColors.statusSuccess;
      leading = Icon(Icons.check_rounded, size: 10.5.sp.clamp(10.0, 13.0), color: fgColor);
    } else if (isNext) {
      bgColor = AppColors.accentLight.withValues(alpha: 0.18);
      borderColor = AppColors.accentLight.withValues(alpha: 0.46);
      fgColor = AppColors.accentLight;
      leading = RubElHizbMark(size: 7.5.w.clamp(7.0, 10.0), color: fgColor);
    } else if (isPast) {
      bgColor = theme.colorScheme.primary.withValues(alpha: 0.08);
      borderColor = theme.colorScheme.primary.withValues(alpha: 0.24);
      fgColor = theme.colorScheme.primary;
      leading = Icon(Icons.add_circle_outline_rounded, size: 10.sp.clamp(9.5, 12.5), color: fgColor);
    } else {
      bgColor = appColors.surfaceSubtle;
      borderColor = appColors.cardBorder;
      fgColor = appColors.textMuted;
      leading = null;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(9.r),
        border: Border.all(color: borderColor, width: 0.75),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading,
            Gap(3.w),
          ],
          Flexible(
            child: Text(
              resolveLabel(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5.sp.clamp(9.0, 12.0),
                fontWeight: (isNext || isLogged) ? FontWeight.bold : FontWeight.w600,
                color: fgColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
