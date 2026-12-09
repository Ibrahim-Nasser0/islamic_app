import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/utils/extensions.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';

/// Horizontal progress bars breaking down 5 Fard prayer commitment over the period.
class WorshipPrayerBars extends StatelessWidget {
  final List<(PrayerType, String)> fardList;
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

    return Column(
      children: fardList.map((entry) {
        final type = entry.$1;
        final name = entry.$2.tr();
        final count = perPrayerCounts[type] ?? 0;
        final ratio = (count / expectedDays).clamp(0.0, 1.0);
        final pct = (ratio * 100).round();

        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Row(
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: 56.w, maxWidth: 88.w),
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
              Gap(8.w),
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
              ConstrainedBox(
                constraints: BoxConstraints(minWidth: 36.w),
                child: Text(
                  '$pct%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w700,
                    color: appColors.textPrimary,
                    fontFeatures: const [FontFeature.tabularFigures()],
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
