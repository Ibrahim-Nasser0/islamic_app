import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';

/// Animated horizontal progress bars breaking down 5 Fard prayer commitment + insight pills.
class WorshipPrayerBars extends StatelessWidget {
  final List<(PrayerType, String, IconData)> fardList;
  final Map<PrayerType, int> perPrayerCounts;
  final int expectedDays;

  const WorshipPrayerBars({
    super.key,
    required this.fardList,
    required this.perPrayerCounts,
    required this.expectedDays,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    (PrayerType, String, int)? strongest;
    (PrayerType, String, int)? weakest;
    for (final entry in fardList) {
      final c = perPrayerCounts[entry.$1] ?? 0;
      if (strongest == null || c > strongest.$3) strongest = (entry.$1, entry.$2, c);
      if (weakest == null || c < weakest.$3) weakest = (entry.$1, entry.$2, c);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...fardList.map((entry) {
          final count = perPrayerCounts[entry.$1] ?? 0;
          final ratio = (count / expectedDays).clamp(0.0, 1.0);
          final pct = (ratio * 100).round();
          final highCommit = ratio >= 0.7;

          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: Row(
              children: [
                Icon(entry.$3, size: 14.sp, color: highCommit ? theme.colorScheme.primary : appColors.accentGold),
                Gap(6.w),
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: 50.w, maxWidth: 78.w),
                  child: Text(
                    entry.$2.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600, color: appColors.textPrimary),
                  ),
                ),
                Gap(8.w),
                Expanded(
                  child: LayoutBuilder(
                    builder: (_, box) => TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: ratio),
                      duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 450),
                      curve: Curves.easeOutCubic,
                      builder: (_, val, _) => Container(
                        height: 8.5.h,
                        decoration: BoxDecoration(color: appColors.surfaceSubtle, borderRadius: BorderRadius.circular(999.r)),
                        alignment: AlignmentDirectional.centerStart,
                        child: Container(
                          width: (box.maxWidth * val).clamp(0.0, box.maxWidth),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999.r),
                            gradient: LinearGradient(
                              colors: highCommit
                                  ? [theme.colorScheme.primary, appColors.accentGold]
                                  : [appColors.accentGold.withValues(alpha: 0.72), appColors.accentGold],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Gap(8.w),
                Text(
                  '$count/$expectedDays',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontWeight: FontWeight.w600,
                    color: appColors.textMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                Gap(6.w),
                ConstrainedBox(
                  constraints: BoxConstraints(minWidth: 34.w),
                  child: Text(
                    '$pct%',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontWeight: FontWeight.w800,
                      color: highCommit ? theme.colorScheme.primary : appColors.accentGold,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
        if (strongest != null && strongest.$3 > 0) ...[
          Gap(4.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 6.h,
            children: [
              _InsightPill(
                icon: Icons.star_rounded,
                text: 'worship_insight_strongest'.tr(namedArgs: {'prayer': strongest.$2.tr()}),
                color: theme.colorScheme.primary,
              ),
              if (weakest != null && weakest.$3 < strongest.$3)
                _InsightPill(
                  icon: Icons.trending_up_rounded,
                  text: 'worship_insight_focus'.tr(namedArgs: {'prayer': weakest.$2.tr()}),
                  color: appColors.accentGold,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _InsightPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _InsightPill({required this.icon, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 4.5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(999.r),
        border: Border.all(color: color.withValues(alpha: 0.25), width: 0.7),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13.sp, color: color),
          Gap(4.w),
          Text(text, style: TextStyle(fontSize: 10.5.sp, fontWeight: FontWeight.w700, color: color)),
        ],
      ),
    );
  }
}
