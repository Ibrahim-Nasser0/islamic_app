import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';
import '../../../../core/utils/haptics.dart';
import '../../domain/entities/hijri_calendar_day.dart';
import '../../domain/entities/hijri_calendar_month.dart';

/// 7-column Saturday-first Hijri month grid displaying Hijri + Gregorian numbers & occasion markers.
class HijriMonthGrid extends StatelessWidget {
  final HijriCalendarMonth month;
  final HijriCalendarDay? selectedDay;
  final ValueChanged<HijriCalendarDay> onSelectDay;

  const HijriMonthGrid({
    super.key,
    required this.month,
    required this.selectedDay,
    required this.onSelectDay,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final weekdays = [
      'wd_sat_short'.tr(),
      'wd_sun_short'.tr(),
      'wd_mon_short'.tr(),
      'wd_tue_short'.tr(),
      'wd_wed_short'.tr(),
      'wd_thu_short'.tr(),
      'wd_fri_short'.tr(),
    ];

    final totalSlots = month.leadingEmptyCells + month.days.length;
    final rowCount = (totalSlots / 7).ceil();

    return Column(
      children: [
        Row(
          children: List.generate(7, (idx) {
            final isHighlighted = idx == 2 || idx == 5 || idx == 6;
            return Expanded(
              child: Center(
                child: Text(
                  weekdays[idx],
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: isHighlighted
                        ? appColors.accentGold
                        : appColors.textSecondary,
                  ),
                ),
              ),
            );
          }),
        ),
        Gap(10.h),
        Column(
          children: List.generate(rowCount, (rowIndex) {
            return Padding(
              padding: EdgeInsets.only(bottom: rowIndex < rowCount - 1 ? 6.h : 0),
              child: Row(
                children: List.generate(7, (colIndex) {
                  final slotIndex = rowIndex * 7 + colIndex;
                  final dayIndex = slotIndex - month.leadingEmptyCells;
                  if (dayIndex < 0 || dayIndex >= month.days.length) {
                    return const Expanded(child: SizedBox.shrink());
                  }
                  final day = month.days[dayIndex];
                  final isSelected = selectedDay?.hijriDay == day.hijriDay &&
                      selectedDay?.hijriMonth == day.hijriMonth &&
                      selectedDay?.hijriYear == day.hijriYear;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: _HijriDayCell(
                        day: day,
                        isSelected: isSelected,
                        onTap: () {
                          AppHaptics.selection();
                          onSelectDay(day);
                        },
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _HijriDayCell extends StatelessWidget {
  final HijriCalendarDay day;
  final bool isSelected;
  final VoidCallback onTap;

  const _HijriDayCell({
    required this.day,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    final Color bgColor;
    final Color borderColor;
    final Color primaryTextColor;
    final Color secondaryTextColor;

    if (isSelected) {
      bgColor = theme.colorScheme.primary;
      borderColor = appColors.accentGold;
      primaryTextColor = theme.colorScheme.onPrimary;
      secondaryTextColor = theme.colorScheme.onPrimary.withValues(alpha: 0.78);
    } else if (day.isToday) {
      bgColor = appColors.badgeBackground;
      borderColor = appColors.accentGold;
      primaryTextColor = appColors.textPrimary;
      secondaryTextColor = appColors.textSecondary;
    } else {
      bgColor = appColors.surfaceSubtle.withValues(alpha: 0.65);
      borderColor = Colors.transparent;
      primaryTextColor = appColors.textPrimary;
      secondaryTextColor = appColors.textMuted;
    }

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${day.hijriDay} / ${day.gregorianDate.day}',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.r),
          child: Container(
            constraints: BoxConstraints(minHeight: 48.h),
            padding: EdgeInsets.symmetric(vertical: 5.h, horizontal: 2.w),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(
                color: borderColor,
                width: isSelected || day.isToday ? 1.1 : 0.6,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (day.hasOccasion)
                  Container(
                    width: 5.r,
                    height: 5.r,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSelected || day.hasMajorOrSacred
                          ? appColors.accentGold
                          : theme.colorScheme.primary,
                    ),
                  )
                else
                  Gap(5.r),
                Text(
                  '${day.hijriDay}',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontWeight: isSelected || day.isToday ? FontWeight.bold : FontWeight.w600,
                    color: primaryTextColor,
                    height: 1.15,
                  ),
                ),
                Gap(1.h),
                Text(
                  '${day.gregorianDate.day}',
                  style: TextStyle(
                    fontSize: 9.5.sp,
                    fontWeight: FontWeight.w500,
                    color: secondaryTextColor,
                    height: 1.1,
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
