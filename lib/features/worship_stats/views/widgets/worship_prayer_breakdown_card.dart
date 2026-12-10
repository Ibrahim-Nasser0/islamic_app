import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_consistency_rhythm.dart';
import 'worship_prayer_bars.dart';

/// Symmetric 5-column prayer check-in strip, consistency rhythm map, and animated prayer bars.
class WorshipPrayerBreakdownCard extends StatelessWidget {
  final WorshipDashboardSummary summary;
  final ValueChanged<PrayerType> onTogglePrayer;
  final VoidCallback onToggleFasting;

  const WorshipPrayerBreakdownCard({
    super.key,
    required this.summary,
    required this.onTogglePrayer,
    required this.onToggleFasting,
  });

  static const List<(PrayerType, String, IconData)> _fardList = [
    (PrayerType.fajr, 'fajr', Icons.wb_twilight_rounded),
    (PrayerType.dhuhr, 'dhuhr', Icons.wb_sunny_rounded),
    (PrayerType.asr, 'asr', Icons.light_mode_outlined),
    (PrayerType.maghrib, 'maghrib', Icons.nights_stay_outlined),
    (PrayerType.isha, 'isha', Icons.dark_mode_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final expected = summary.windowDays.clamp(1, 30);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Container(
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: appColors.cardBorder, width: 0.9),
        boxShadow: appColors.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'worship_today_checkin_title'.tr(),
                  style: TextStyle(fontSize: 14.5.sp.clamp(13.0, 18.0), fontWeight: FontWeight.bold, color: appColors.textPrimary),
                ),
              ),
              Gap(8.w),
              _FastingTogglePill(done: summary.todayFastingDone, onTap: onToggleFasting),
            ],
          ),
          Gap(12.h),
          Row(
            children: _fardList.map((entry) {
              final done = summary.todayCompletedPrayers.contains(entry.$1);
              return Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.5.w),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () { AppHaptics.selection(); onTogglePrayer(entry.$1); },
                      borderRadius: BorderRadius.circular(14.r),
                      child: AnimatedContainer(
                        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        constraints: BoxConstraints(minHeight: 62.h),
                        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
                        decoration: BoxDecoration(
                          color: done ? theme.colorScheme.primary : appColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(color: done ? appColors.accentGold : appColors.cardBorder, width: done ? 1.1 : 0.8),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(done ? Icons.check_circle_rounded : entry.$3, size: 16.sp, color: done ? appColors.accentGold : appColors.textSecondary),
                            Gap(5.h),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                entry.$2.tr(),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w700,
                                  color: done ? theme.colorScheme.onPrimary : appColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          if (summary.dailyActivity.isNotEmpty) ...[
            Gap(14.h),
            Divider(color: appColors.cardBorder, height: 1),
            Gap(12.h),
            WorshipConsistencyRhythm(days: summary.dailyActivity, windowDays: summary.windowDays),
          ],
          Gap(14.h),
          Divider(color: appColors.cardBorder, height: 1),
          Gap(12.h),
          Text(
            'worship_prayers_breakdown_title'.tr(namedArgs: {'days': '${summary.windowDays}'}),
            style: TextStyle(fontSize: 13.5.sp, fontWeight: FontWeight.bold, color: appColors.textPrimary),
          ),
          Gap(10.h),
          WorshipPrayerBars(fardList: _fardList, perPrayerCounts: summary.perPrayerCounts, expectedDays: expected),
        ],
      ),
    );
  }
}

class _FastingTogglePill extends StatelessWidget {
  final bool done;
  final VoidCallback onTap;
  const _FastingTogglePill({required this.done, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return InkWell(
      onTap: () { AppHaptics.selection(); onTap(); },
      borderRadius: BorderRadius.circular(999.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: done ? appColors.accentGold.withValues(alpha: 0.16) : appColors.surfaceSubtle,
          borderRadius: BorderRadius.circular(999.r),
          border: Border.all(color: done ? appColors.accentGold : appColors.cardBorder, width: 0.85),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(done ? Icons.check_circle_rounded : Icons.nights_stay_outlined, size: 13.5.sp, color: done ? appColors.accentGold : appColors.textSecondary),
            Gap(4.w),
            Text(
              'worship_fasting_chip'.tr(),
              style: TextStyle(fontSize: 11.sp, fontWeight: FontWeight.w700, color: done ? appColors.accentGold : appColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
