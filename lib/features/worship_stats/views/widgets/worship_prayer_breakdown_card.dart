import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../domain/entities/worship_dashboard_summary.dart';
import 'worship_prayer_bars.dart';

/// Interactive today prayer checklist plus per-prayer window commitment bars.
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

  static const List<(PrayerType, String, String)> _fardList = [
    (PrayerType.fajr, 'الفجر', 'Fajr'),
    (PrayerType.dhuhr, 'الظهر', 'Dhuhr'),
    (PrayerType.asr, 'العصر', 'Asr'),
    (PrayerType.maghrib, 'المغرب', 'Maghrib'),
    (PrayerType.isha, 'العشاء', 'Isha'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isAr = context.locale.languageCode == 'ar';
    final expected = summary.windowDays.clamp(1, 30);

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
          Wrap(
            spacing: 8.w.clamp(6.0, 12.0),
            runSpacing: 6.h,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'worship_today_checkin_title'.tr(),
                style: TextStyle(
                  fontSize: 14.5.sp.clamp(13.0, 18.0),
                  fontWeight: FontWeight.bold,
                  color: appColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: () {
                  AppHaptics.selection();
                  onToggleFasting();
                },
                borderRadius: BorderRadius.circular(999.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w.clamp(8.0, 14.0),
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: summary.todayFastingDone
                        ? appColors.accentGold.withValues(alpha: 0.16)
                        : appColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(999.r),
                    border: Border.all(
                      color: summary.todayFastingDone
                          ? appColors.accentGold
                          : appColors.cardBorder,
                      width: 0.85,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        summary.todayFastingDone
                            ? Icons.check_circle_rounded
                            : Icons.nights_stay_outlined,
                        size: 13.sp.clamp(12.0, 16.0),
                        color: summary.todayFastingDone
                            ? appColors.accentGold
                            : appColors.textSecondary,
                      ),
                      Gap(4.w.clamp(3.0, 6.0)),
                      Text(
                        'worship_fasting_chip'.tr(),
                        style: TextStyle(
                          fontSize: 11.sp.clamp(10.5, 14.0),
                          fontWeight: FontWeight.w700,
                          color: summary.todayFastingDone
                              ? appColors.accentGold
                              : appColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          Gap(10.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: _fardList.map((entry) {
              final type = entry.$1;
              final name = isAr ? entry.$2 : entry.$3;
              final done = summary.todayCompletedPrayers.contains(type);
              return InkWell(
                onTap: () {
                  AppHaptics.selection();
                  onTogglePrayer(type);
                },
                borderRadius: BorderRadius.circular(12.r),
                child: Container(
                  constraints: BoxConstraints(minHeight: 40.h),
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                  decoration: BoxDecoration(
                    color: done
                        ? theme.colorScheme.primary
                        : appColors.surfaceSubtle,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: done ? appColors.accentGold : appColors.cardBorder,
                      width: done ? 1.0 : 0.8,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        done ? Icons.check_rounded : Icons.circle_outlined,
                        size: 14.sp,
                        color: done
                            ? theme.colorScheme.onPrimary
                            : appColors.textMuted,
                      ),
                      Gap(5.w),
                      Text(
                        name,
                        style: TextStyle(
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w700,
                          color: done
                              ? theme.colorScheme.onPrimary
                              : appColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          Gap(16.h),
          Text(
            'worship_prayers_breakdown_title'.tr(
              namedArgs: {'days': '${summary.windowDays}'},
            ),
            style: TextStyle(
              fontSize: 13.5.sp,
              fontWeight: FontWeight.bold,
              color: appColors.textPrimary,
            ),
          ),
          Gap(10.h),
          WorshipPrayerBars(
            fardList: _fardList,
            perPrayerCounts: summary.perPrayerCounts,
            expectedDays: expected,
            isArabic: isAr,
          ),
        ],
      ),
    );
  }
}
