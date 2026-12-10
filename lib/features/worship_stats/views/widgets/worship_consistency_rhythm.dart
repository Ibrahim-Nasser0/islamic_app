import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../domain/entities/worship_dashboard_summary.dart';

/// Displays either a 7-day weekday rhythm strip (weekly) or a 30-day intensity heatmap (monthly).
class WorshipConsistencyRhythm extends StatelessWidget {
  final List<WorshipDailyActivity> days;
  final int windowDays;

  const WorshipConsistencyRhythm({
    super.key,
    required this.days,
    required this.windowDays,
  });

  Color _cellColor(int level, ThemeData theme, AppThemeColors appColors) {
    final p = theme.colorScheme.primary;
    return switch (level) {
      0 => appColors.surfaceSubtle,
      1 => p.withValues(alpha: 0.22),
      2 => p.withValues(alpha: 0.42),
      3 => p.withValues(alpha: 0.64),
      4 => p.withValues(alpha: 0.84),
      _ => p,
    };
  }

  @override
  Widget build(BuildContext context) {
    if (days.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final isWeekly = windowDays <= 7;
    Color colorFor(int l) => _cellColor(l, theme, appColors);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              isWeekly ? Icons.calendar_view_week_rounded : Icons.grid_view_rounded,
              size: 15.sp,
              color: appColors.accentGold,
            ),
            Gap(6.w),
            Expanded(
              child: Text(
                isWeekly ? 'worship_rhythm_title_weekly'.tr() : 'worship_rhythm_title_monthly'.tr(),
                style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.bold, color: appColors.textPrimary),
              ),
            ),
            _IntensityLegend(cellColor: colorFor),
          ],
        ),
        Gap(10.h),
        if (isWeekly) _WeeklyStrip(days: days, cellColor: colorFor)
        else _MonthlyHeatmap(days: days, cellColor: colorFor),
      ],
    );
  }
}

class _WeeklyStrip extends StatelessWidget {
  final List<WorshipDailyActivity> days;
  final Color Function(int level) cellColor;
  const _WeeklyStrip({required this.days, required this.cellColor});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final lang = context.locale.languageCode;
    final slice = days.length > 7 ? days.sublist(days.length - 7) : days;

    return Row(
      children: List.generate(slice.length, (i) {
        final item = slice[i];
        final isToday = i == slice.length - 1;
        final level = item.intensityLevel;
        final isFull = item.prayersDone >= 5;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.5.w),
            child: Column(
              children: [
                Container(
                  height: 36.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cellColor(level),
                    borderRadius: BorderRadius.circular(11.r),
                    border: Border.all(
                      color: isFull || isToday ? appColors.accentGold : appColors.cardBorder,
                      width: isToday ? 1.2 : 0.75,
                    ),
                  ),
                  child: isFull
                      ? Icon(Icons.check_rounded, size: 15.sp, color: Colors.white)
                      : Text(
                          '${item.prayersDone}',
                          style: TextStyle(
                            fontSize: 11.5.sp,
                            fontWeight: FontWeight.w800,
                            color: level >= 3 ? Colors.white : appColors.textPrimary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                ),
                Gap(4.h),
                Text(
                  DateFormat.E(lang).format(item.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                    color: isToday ? appColors.accentGold : appColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class _MonthlyHeatmap extends StatelessWidget {
  final List<WorshipDailyActivity> days;
  final Color Function(int level) cellColor;
  const _MonthlyHeatmap({required this.days, required this.cellColor});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: days.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 10,
        mainAxisSpacing: 5.h,
        crossAxisSpacing: 5.w,
      ),
      itemBuilder: (_, idx) {
        final item = days[idx];
        final isToday = idx == days.length - 1;
        final isFull = item.prayersDone >= 5;
        return Container(
          decoration: BoxDecoration(
            color: cellColor(item.intensityLevel),
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: isToday
                  ? appColors.accentGold
                  : (isFull ? appColors.accentGold.withValues(alpha: 0.6) : appColors.cardBorder.withValues(alpha: 0.55)),
              width: isToday ? 1.25 : 0.65,
            ),
          ),
        );
      },
    );
  }
}

class _IntensityLegend extends StatelessWidget {
  final Color Function(int level) cellColor;
  const _IntensityLegend({required this.cellColor});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('worship_rhythm_less'.tr(), style: TextStyle(fontSize: 9.5.sp, color: appColors.textMuted)),
        Gap(4.w),
        for (final l in const [0, 1, 3, 5])
          Container(
            width: 9.r,
            height: 9.r,
            margin: EdgeInsets.symmetric(horizontal: 1.2.w),
            decoration: BoxDecoration(
              color: cellColor(l),
              borderRadius: BorderRadius.circular(2.5.r),
              border: Border.all(color: appColors.cardBorder, width: 0.4),
            ),
          ),
        Gap(4.w),
        Text('worship_rhythm_more'.tr(), style: TextStyle(fontSize: 9.5.sp, color: appColors.textMuted)),
      ],
    );
  }
}
