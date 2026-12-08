import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../../home/data/datasources/hijri_occasions_catalog.dart';
import '../../../home/domain/entities/daily_prayer_schedule.dart';
import '../../domain/entities/hijri_calendar_day.dart';

/// Displays prayer times and Islamic occasions for the currently selected Hijri calendar day.
class SelectedDayPrayersPanel extends StatelessWidget {
  final HijriCalendarDay day;
  final DailyPrayerSchedule? schedule;

  const SelectedDayPrayersPanel({
    super.key,
    required this.day,
    required this.schedule,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final lang = context.locale.languageCode;
    final isAr = lang == 'ar';

    final gregorianFull =
        DateFormat.yMMMMEEEEd(lang).format(day.gregorianDate);
    final hijriFull = isAr
        ? (schedule?.hijriDateAr ?? '${day.hijriDay}/${day.hijriMonth}/${day.hijriYear}')
        : (schedule?.hijriDateEn ?? '${day.hijriDay}/${day.hijriMonth}/${day.hijriYear}');
    final prayers = schedule?.prayers ?? const [];
    final isRamadan = day.hijriMonth == 9;
    final fajrTime = prayers.isNotEmpty ? prayers.first.time : null;
    final imsakTime = fajrTime?.subtract(const Duration(minutes: 10));

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: Container(
        key: ValueKey('${day.hijriYear}_${day.hijriMonth}_${day.hijriDay}'),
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
            Text(
              hijriFull,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: appColors.accentGold,
              ),
            ),
            Gap(2.h),
            Text(
              gregorianFull,
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: appColors.textSecondary,
              ),
            ),
            if (day.occasions.isNotEmpty) ...[
              Gap(10.h),
              Wrap(
                spacing: 6.w,
                runSpacing: 6.h,
                children: day.occasions.map((occ) {
                  final isMajor = occ.kind != HijriOccasionKind.weeklyFasting;
                  final tint = isMajor
                      ? appColors.accentGold
                      : theme.colorScheme.primary;
                  return Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999.r),
                      border: Border.all(
                        color: tint.withValues(alpha: 0.30),
                        width: 0.7,
                      ),
                    ),
                    child: Text(
                      occ.titleFor(lang),
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: tint,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
            if (isRamadan && imsakTime != null) ...[
              Gap(10.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: appColors.badgeBackground,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  'hijri_ramadan_imsak_note'.tr(namedArgs: {
                    'time': DateFormat('hh:mm a', lang).format(imsakTime),
                  }),
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
            Gap(14.h),
            if (prayers.isNotEmpty)
              LayoutBuilder(
                builder: (context, constraints) {
                  final cols = constraints.maxWidth >= 340 ? 3 : 2;
                  final spacing = 8.w;
                  final tileWidth =
                      (constraints.maxWidth - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 8.h,
                    children: prayers.map((p) {
                      final formattedTime =
                          DateFormat('hh:mm a', lang).format(p.time);
                      return Container(
                        width: tileWidth,
                        padding: EdgeInsets.symmetric(
                          horizontal: 8.w,
                          vertical: 10.h,
                        ),
                        decoration: BoxDecoration(
                          color: appColors.surfaceSubtle,
                          borderRadius: BorderRadius.circular(14.r),
                          border: Border.all(
                            color: appColors.cardBorder,
                            width: 0.8,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(p.icon, size: 16.sp, color: appColors.accentGold),
                            Gap(4.h),
                            Text(
                              isAr ? p.nameAr : p.nameEn,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5.sp,
                                fontWeight: FontWeight.w600,
                                color: appColors.textSecondary,
                              ),
                            ),
                            Gap(2.h),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formattedTime,
                                style: TextStyle(
                                  fontSize: 12.5.sp,
                                  fontWeight: FontWeight.bold,
                                  color: appColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
