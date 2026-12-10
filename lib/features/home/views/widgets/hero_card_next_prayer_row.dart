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
                      horizontal: 8.w.clamp(6.0, 10.0),
                      vertical: 3.h,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RubElHizbMark(size: 9.w.clamp(8.5, 11.5), color: accent),
                        Gap(4.5.w.clamp(3.5, 6.0)),
                        Flexible(
                          child: Text(
                            'next_prayer'.tr(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5.sp.clamp(10.0, 13.5),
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
                      fontSize: 10.5.sp.clamp(10.0, 13.5),
                      color: Colors.white.withValues(alpha: 0.76),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              Gap(6.h),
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
                        fontSize: 24.sp.clamp(20.0, 28.0),
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        height: 1.18,
                      ),
                    ),
                    Gap(8.w.clamp(6.0, 12.0)),
                    Text(
                      nextPrayerTime,
                      style: AppTypography.h2.copyWith(
                        fontSize: 19.sp.clamp(16.0, 23.0),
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
            horizontal: 12.w.clamp(9.0, 15.0),
            vertical: 8.h,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                accent.withValues(alpha: 0.24),
                accent.withValues(alpha: 0.12),
              ],
            ),
            borderRadius: BorderRadius.circular(15.r),
            border: Border.all(color: accent.withValues(alpha: 0.48), width: 0.85),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.hourglass_top_rounded, size: 11.5.sp.clamp(10.5, 14.0), color: accent),
                  Gap(3.5.w.clamp(2.5, 5.0)),
                  Text(
                    'countdown_remaining'.tr(),
                    style: TextStyle(
                      fontSize: 9.5.sp.clamp(9.0, 12.5),
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.82),
                    ),
                  ),
                ],
              ),
              Gap(2.5.h),
              Text(
                remainingTime,
                style: TextStyle(
                  fontSize: 14.5.sp.clamp(13.0, 17.5),
                  fontWeight: FontWeight.w800,
                  color: accent,
                  letterSpacing: 0.35,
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
