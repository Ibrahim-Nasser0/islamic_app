import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/extensions.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';

/// Horizontal progress bars breaking down 5 Fard prayer commitment over the period.
class WorshipPrayerBars extends StatelessWidget {
  final List<(PrayerType, String, String)> fardList;
  final Map<PrayerType, int> perPrayerCounts;
  final int expectedDays;
  final bool isArabic;

  const WorshipPrayerBars({
    super.key,
    required this.fardList,
    required this.perPrayerCounts,
    required this.expectedDays,
    required this.isArabic,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;

    return Column(
      children: fardList.map((entry) {
        final type = entry.$1;
        final name = isArabic ? entry.$2 : entry.$3;
        final count = perPrayerCounts[type] ?? 0;
        final ratio = (count / expectedDays).clamp(0.0, 1.0);
        final pct = (ratio * 100).round();

        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Row(
            children: [
              SizedBox(
                width: 62.w,
                child: Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: appColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999.r),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8.h,
                    backgroundColor: appColors.surfaceSubtle,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      ratio >= 0.7
                          ? theme.colorScheme.primary
                          : appColors.accentGold,
                    ),
                  ),
                ),
              ),
              Gap(10.w),
              SizedBox(
                width: 38.w,
                child: Text(
                  '$pct%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: appColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
