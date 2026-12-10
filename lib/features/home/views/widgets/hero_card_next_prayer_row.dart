import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/theme/typography.dart';
import '../../../../core/widgets/widgets.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';

/// Compact unified focal band combining Next Prayer name, exact time, and live countdown pill.
class HeroCardNextPrayerRow extends StatelessWidget {
  final String nextPrayerName;
  final String nextPrayerTime;
  final String remainingTime;
  final DayAtmosphere atmosphere;

  const HeroCardNextPrayerRow({
    super.key,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.remainingTime,
    required this.atmosphere,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6.w.clamp(4.0, 8.0),
                runSpacing: 3.h,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6.5.w.clamp(5.0, 9.0),
                      vertical: 2.h,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(7.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RubElHizbMark(size: 8.5.w.clamp(8.0, 11.0), color: accent),
                        Gap(4.w.clamp(3.0, 6.0)),
                        Flexible(
                          child: Text(
                            'next_prayer'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.sp.clamp(9.5, 13.0),
                              color: accent,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    atmosphere.phaseLabelKey.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.sp.clamp(9.5, 13.0),
                      color: Colors.white.withValues(alpha: 0.72),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Gap(4.h),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'prayer_name_format'.tr(namedArgs: {'name': nextPrayerName}),
                      style: AppTypography.quranAyah.copyWith(
                        fontSize: 21.sp.clamp(18.0, 26.0),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    Gap(8.w.clamp(6.0, 12.0)),
                    Text(
                      nextPrayerTime,
                      style: AppTypography.h2.copyWith(
                        fontSize: 17.5.sp.clamp(15.0, 22.0),
                        fontWeight: FontWeight.w800,
                        color: accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Gap(8.w.clamp(6.0, 12.0)),
        Container(
          padding: EdgeInsets.symmetric(
            horizontal: 10.w.clamp(8.0, 14.0),
            vertical: 6.h,
          ),
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(18.r),
            boxShadow: [
              BoxShadow(
                color: accent.withValues(alpha: 0.18),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_top_rounded, size: 11.sp.clamp(10.0, 14.0), color: const Color(0xFF141A16)),
                  Gap(3.w.clamp(2.0, 5.0)),
                  Text(
                    'countdown_remaining'.tr(),
                    style: TextStyle(
                      fontSize: 9.5.sp.clamp(9.0, 12.5),
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF141A16).withValues(alpha: 0.76),
                    ),
                  ),
                ],
              ),
              Gap(1.h),
              Text(
                remainingTime,
                style: TextStyle(
                  fontSize: 13.sp.clamp(12.0, 16.0),
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF141A16),
                  letterSpacing: 0.3,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
