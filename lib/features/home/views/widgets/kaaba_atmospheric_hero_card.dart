import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';

import '../../../../core/widgets/widgets.dart';
import '../../../settings/presentation/views/widgets/settings_hero_painter.dart';
import '../../domain/entities/prayer_time_entry.dart';
import '../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../presentation/models/time_of_day_atmosphere.dart';
import 'desktop/home_desktop_hero_content.dart';
import 'hero_card_daily_dock.dart';
import 'hero_card_meta_bar.dart';
import 'hero_card_next_prayer_row.dart';
import 'hero_card_progress_track.dart';
import 'kaaba_silhouette_art.dart';

/// Compact Atmospheric Sanctuary Hero Card with layered skyline art, countdown, & daily dock.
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
  final int completedPrayersCount;
  final int salawatCount;
  final IconData smartAnchorIcon;
  final String smartAnchorLabel;
  final String smartAnchorValue;
  final bool smartAnchorHighlight;
  final String? todayOccasionLabel;
  final DesktopHeroTelemetry desktopTelemetry;
  final List<PrayerTimeEntry> prayers;
  final bool widescreenDesktop;
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;
  final VoidCallback? onWorshipTap;
  final VoidCallback? onAzkarTap;
  final VoidCallback? onSalawatTap;
  final VoidCallback? onSmartAnchorTap;
  final VoidCallback? onQuranTap;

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
    this.completedPrayersCount = 0,
    this.salawatCount = 0,
    this.smartAnchorIcon = Icons.wb_twilight_rounded,
    this.smartAnchorLabel = '',
    this.smartAnchorValue = '--:--',
    this.smartAnchorHighlight = false,
    this.todayOccasionLabel,
    this.desktopTelemetry = const DesktopHeroTelemetry(),
    this.prayers = const [],
    this.widescreenDesktop = false,
    this.onLocationTap,
    this.onDateTap,
    this.onWorshipTap,
    this.onAzkarTap,
    this.onSalawatTap,
    this.onSmartAnchorTap,
    this.onQuranTap,
  });

  @override
  Widget build(BuildContext context) {
    final atmosphere = DayAtmosphere.resolveCurrent();
    final dir = Directionality.of(context);
    final isRtl = dir == TextDirection.rtl;
    final outerRadius = BorderRadius.circular(20.r);
    final innerRadius = BorderRadius.circular(19.r);

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: outerRadius,
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            stops: const [0.0, 0.55, 1.0],
            colors: atmosphere.gradientColors,
          ),
          boxShadow: [
            BoxShadow(
              color: atmosphere.gradientColors.last.withValues(alpha: 0.20),
              blurRadius: 11,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: outerRadius,
          border: Border.all(color: atmosphere.accentColor.withValues(alpha: 0.40), width: 0.95),
        ),
        child: ClipRRect(
          borderRadius: innerRadius,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Cache intricate geometric & celestial art separately from 1s countdown updates
              Positioned.fill(
                child: ExcludeSemantics(
                  child: RepaintBoundary(
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned.fill(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: RadialGradient(
                                center: Alignment(isRtl ? -0.82 : 0.82, -0.78), radius: 1.05,
                                colors: [atmosphere.accentColor.withValues(alpha: 0.14), Colors.transparent],
                              ),
                            ),
                          ),
                        ),
                        Positioned.fill(child: CustomPaint(painter: SettingsHeroPainter(goldColor: atmosphere.accentColor, textDirection: dir))),
                        PositionedDirectional(
                          bottom: -8.h, end: -6.w,
                          child: Opacity(opacity: 0.26, child: KaabaSilhouetteArt(goldColor: atmosphere.accentColor, phase: atmosphere.phase)),
                        ),
                        ManuscriptCorners(color: atmosphere.accentColor.withValues(alpha: 0.38)),
                      ],
                    ),
                  ),
                ),
              ),
              if (widescreenDesktop)
                HomeDesktopHeroContent(
                  location: location, hijriDate: hijriDate, gregorianDate: gregorianDate,
                  nextPrayerName: nextPrayerName, nextPrayerTime: nextPrayerTime,
                  remainingTime: remainingTime, prayers: prayers,
                  isManualLocation: isManualLocation,
                  isRefreshingLocation: isRefreshingLocation,
                  completedPrayersCount: completedPrayersCount, salawatCount: salawatCount,
                  telemetry: desktopTelemetry, todayOccasionLabel: todayOccasionLabel,
                  atmosphere: atmosphere, onLocationTap: onLocationTap,
                  onDateTap: onDateTap, onWorshipTap: onWorshipTap,
                  onAzkarTap: onAzkarTap, onSalawatTap: onSalawatTap,
                  onQuranTap: onQuranTap,
                )
              else
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 15.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      HeroCardMetaBar(
                        location: location, hijriDate: hijriDate, gregorianDate: gregorianDate,
                        todayOccasionLabel: todayOccasionLabel, atmosphere: atmosphere,
                        isManualLocation: isManualLocation, isRefreshingLocation: isRefreshingLocation,
                        onLocationTap: onLocationTap, onDateTap: onDateTap,
                      ),
                      Gap(14.h),
                      HeroCardNextPrayerRow(
                        nextPrayerName: nextPrayerName, nextPrayerTime: nextPrayerTime,
                        remainingTime: remainingTime, atmosphere: atmosphere,
                      ),
                      Gap(11.h),
                      HeroCardProgressTrack(
                        prevPrayerLabel: prevPrayerLabel, nextPrayerName: nextPrayerName,
                        progress: intervalProgress, atmosphere: atmosphere,
                      ),
                      Gap(13.h),
                      HeroCardDailyDock(
                        completedPrayersCount: completedPrayersCount, salawatCount: salawatCount,
                        smartAnchorIcon: smartAnchorIcon, smartAnchorLabel: smartAnchorLabel,
                        smartAnchorValue: smartAnchorValue, smartAnchorHighlight: smartAnchorHighlight,
                        atmosphere: atmosphere, onWorshipTap: onWorshipTap,
                        onSalawatTap: onSalawatTap, onSmartAnchorTap: onSmartAnchorTap,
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
