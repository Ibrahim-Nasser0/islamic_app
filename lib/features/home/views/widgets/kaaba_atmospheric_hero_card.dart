import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/widgets.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';
import 'hero_card_countdown_badge.dart';
import 'hero_card_meta_bar.dart';
import 'hero_card_next_prayer_row.dart';
import 'hero_card_progress_track.dart';
import 'kaaba_silhouette_art.dart';

/// Atmospheric Sanctuary Hero Card with Mecca skyline, dates, prayer countdown, and interval progress.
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
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;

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
    this.onLocationTap,
    this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    final atmosphere = DayAtmosphere.resolveCurrent();
    final outerRadius = BorderRadius.circular(24.r);
    final innerRadius = BorderRadius.circular(23.r);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: outerRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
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
          width: 1.1,
        ),
      ),
      child: ClipRRect(
        borderRadius: innerRadius,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            ManuscriptCorners(
              color: atmosphere.accentColor.withValues(alpha: 0.45),
            ),
            PositionedDirectional(
              bottom: -4.h,
              end: -6.w,
              child: Opacity(
                opacity: 0.34,
                child: KaabaSilhouetteArt(
                  goldColor: atmosphere.accentColor,
                  phase: atmosphere.phase,
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: innerRadius,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.centerStart,
                    end: AlignmentDirectional.centerEnd,
                    colors: [
                      atmosphere.gradientColors.first.withValues(alpha: 0.42),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(20.r),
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
                  Gap(16.h),
                  HeroCardNextPrayerRow(
                    nextPrayerName: nextPrayerName,
                    atmosphere: atmosphere,
                  ),
                  Gap(14.h),
                  HeroCardCountdownBadge(
                    nextPrayerTime: nextPrayerTime,
                    remainingTime: remainingTime,
                    atmosphere: atmosphere,
                  ),
                  Gap(14.h),
                  HeroCardProgressTrack(
                    prevPrayerLabel: prevPrayerLabel,
                    nextPrayerName: nextPrayerName,
                    progress: intervalProgress,
                    atmosphere: atmosphere,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
