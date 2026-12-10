import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/widgets/widgets.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';
import 'hero_card_countdown_badge.dart';
import 'hero_card_daily_dock.dart';
import 'hero_card_meta_bar.dart';
import 'hero_card_next_prayer_row.dart';
import 'hero_card_progress_track.dart';
import 'kaaba_silhouette_art.dart';

/// Atmospheric Sanctuary Hero Card with Mecca skyline, countdown, occasion pill, and daily dock.
class KaabaAtmosphericHeroCard extends StatelessWidget {
  final String location;
  final String hijriDate;
  final String gregorianDate;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String remainingTime;
  final String? prevPrayerLabel;
  final double intervalProgress;
  final bool isManualLocation;
  final bool isRefreshingLocation;
  final String sunriseTime;
  final String lastThirdTime;
  final int completedPrayersCount;
  final String? todayOccasionLabel;
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;
  final VoidCallback? onWorshipTap;

  const KaabaAtmosphericHeroCard({
    super.key,
    this.location = 'القاهرة، مصر',
    this.hijriDate = '15 شعبان 1448 هـ',
    this.gregorianDate = '23 نوفمبر',
    this.nextPrayerName = 'الظهر',
    this.nextPrayerTime = '11:45 ص',
    this.remainingTime = '01:15:00',
    this.prevPrayerLabel,
    this.intervalProgress = 0.0,
    this.isManualLocation = false,
    this.isRefreshingLocation = false,
    this.sunriseTime = '--:--',
    this.lastThirdTime = '--:--',
    this.completedPrayersCount = 0,
    this.todayOccasionLabel,
    this.onLocationTap,
    this.onDateTap,
    this.onWorshipTap,
  });

  @override
  Widget build(BuildContext context) {
    final atmosphere = DayAtmosphere.resolveCurrent();
    final outerRadius = BorderRadius.circular(22.r);
    final innerRadius = BorderRadius.circular(21.r);

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: outerRadius,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: atmosphere.gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: atmosphere.gradientColors.first.withValues(alpha: 0.14),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: outerRadius,
          border: Border.all(
            color: atmosphere.accentColor.withValues(alpha: 0.36),
            width: 1.0,
          ),
        ),
        child: ClipRRect(
          borderRadius: innerRadius,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              ManuscriptCorners(
                color: atmosphere.accentColor.withValues(alpha: 0.42),
              ),
              PositionedDirectional(
                bottom: -4.h,
                end: -6.w,
                child: ExcludeSemantics(
                  child: Opacity(
                    opacity: 0.30,
                    child: KaabaSilhouetteArt(
                      goldColor: atmosphere.accentColor,
                      phase: atmosphere.phase,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: ExcludeSemantics(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: innerRadius,
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          atmosphere.gradientColors.first.withValues(alpha: 0.40),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeroCardMetaBar(
                      location: location,
                      hijriDate: hijriDate,
                      gregorianDate: gregorianDate,
                      atmosphere: atmosphere,
                      isManualLocation: isManualLocation,
                      isRefreshingLocation: isRefreshingLocation,
                      onLocationTap: onLocationTap,
                      onDateTap: onDateTap,
                    ),
                    if (todayOccasionLabel != null &&
                        todayOccasionLabel!.isNotEmpty) ...[
                      Gap(8.h),
                      HeroOccasionPill(
                        label: todayOccasionLabel!,
                        atmosphere: atmosphere,
                        onTap: onDateTap,
                      ),
                    ],
                    Gap(11.h),
                    HeroCardNextPrayerRow(
                      nextPrayerName: nextPrayerName,
                      atmosphere: atmosphere,
                    ),
                    Gap(9.h),
                    HeroCardCountdownBadge(
                      nextPrayerTime: nextPrayerTime,
                      remainingTime: remainingTime,
                      atmosphere: atmosphere,
                    ),
                    Gap(11.h),
                    HeroCardProgressTrack(
                      prevPrayerLabel: prevPrayerLabel,
                      nextPrayerName: nextPrayerName,
                      progress: intervalProgress,
                      atmosphere: atmosphere,
                    ),
                    Gap(11.h),
                    HeroCardDailyDock(
                      sunriseTime: sunriseTime,
                      lastThirdTime: lastThirdTime,
                      completedPrayersCount: completedPrayersCount,
                      atmosphere: atmosphere,
                      onWorshipTap: onWorshipTap,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
