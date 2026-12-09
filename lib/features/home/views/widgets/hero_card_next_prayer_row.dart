import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';
import 'home_staggered_entry.dart';

/// Displays the upcoming prayer badge, phase label, prayer title, and breathing sky icon.
class HeroCardNextPrayerRow extends StatelessWidget {
  final String nextPrayerName;
  final DayAtmosphere atmosphere;

  const HeroCardNextPrayerRow({
    super.key,
    required this.nextPrayerName,
    required this.atmosphere,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6.w,
                runSpacing: 4.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
                    decoration: BoxDecoration(
                      color: atmosphere.accentColor.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RubElHizbMark(size: 10.w, color: atmosphere.accentColor),
                        Gap(5.w),
                        Text(
                          'next_prayer'.tr(),
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: atmosphere.accentColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    atmosphere.phaseLabelKey.tr(),
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      color: Colors.white.withValues(alpha: 0.72),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Gap(6.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'prayer_name_format'.tr(namedArgs: {'name': nextPrayerName}),
                  style: AppTypography.quranAyah.copyWith(
                    fontSize: 25.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
              ),
            ],
          ),
        ),
        Gap(10.w),
        SanctuaryBreathingPulse(
          child: Container(
            width: 44.w,
            height: 44.w,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.black.withValues(alpha: 0.22),
              border: Border.all(
                color: atmosphere.accentColor.withValues(alpha: 0.38),
                width: 1.0,
              ),
            ),
            child: Icon(atmosphere.skyIcon, size: 22.sp, color: atmosphere.accentColor),
          ),
        ),
      ],
    );
  }
}
