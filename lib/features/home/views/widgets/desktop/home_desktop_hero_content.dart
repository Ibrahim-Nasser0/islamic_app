import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../presentation/models/time_of_day_atmosphere.dart';
import '../hero_card_daily_dock.dart';
import '../hero_card_meta_bar.dart';
import '../hero_card_next_prayer_row.dart';
import '../hero_card_progress_track.dart';

/// Widescreen Desktop Cockpit layout inside [KaabaAtmosphericHeroCard].
///
/// Separates the live prayer chronometer & progress (Start, flex 7) from the
/// sculpted interactive daily worship dock (End, flex 5) for one-glance clarity.
class HomeDesktopHeroContent extends StatelessWidget {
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
  final DayAtmosphere atmosphere;
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;
  final VoidCallback? onWorshipTap;
  final VoidCallback? onSalawatTap;
  final VoidCallback? onSmartAnchorTap;

  const HomeDesktopHeroContent({
    super.key,
    required this.location,
    required this.hijriDate,
    required this.gregorianDate,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.remainingTime,
    required this.prevPrayerLabel,
    required this.intervalProgress,
    required this.isManualLocation,
    required this.isRefreshingLocation,
    required this.completedPrayersCount,
    required this.salawatCount,
    required this.smartAnchorIcon,
    required this.smartAnchorLabel,
    required this.smartAnchorValue,
    required this.smartAnchorHighlight,
    required this.todayOccasionLabel,
    required this.atmosphere,
    this.onLocationTap,
    this.onDateTap,
    this.onWorshipTap,
    this.onSalawatTap,
    this.onSmartAnchorTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroCardMetaBar(
            location: location,
            hijriDate: hijriDate,
            gregorianDate: gregorianDate,
            todayOccasionLabel: todayOccasionLabel,
            atmosphere: atmosphere,
            isManualLocation: isManualLocation,
            isRefreshingLocation: isRefreshingLocation,
            onLocationTap: onLocationTap,
            onDateTap: onDateTap,
          ),
          const Gap(16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 7,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    HeroCardNextPrayerRow(
                      nextPrayerName: nextPrayerName,
                      nextPrayerTime: nextPrayerTime,
                      remainingTime: remainingTime,
                      atmosphere: atmosphere,
                    ),
                    const Gap(12),
                    HeroCardProgressTrack(
                      prevPrayerLabel: prevPrayerLabel,
                      nextPrayerName: nextPrayerName,
                      progress: intervalProgress,
                      atmosphere: atmosphere,
                    ),
                  ],
                ),
              ),
              const Gap(24),
              Container(
                width: 1,
                height: 76,
                color: Colors.white.withValues(alpha: 0.16),
              ),
              const Gap(24),
              Expanded(
                flex: 5,
                child: HeroCardDailyDock(
                  completedPrayersCount: completedPrayersCount,
                  salawatCount: salawatCount,
                  smartAnchorIcon: smartAnchorIcon,
                  smartAnchorLabel: smartAnchorLabel,
                  smartAnchorValue: smartAnchorValue,
                  smartAnchorHighlight: smartAnchorHighlight,
                  atmosphere: atmosphere,
                  onWorshipTap: onWorshipTap,
                  onSalawatTap: onSalawatTap,
                  onSmartAnchorTap: onSmartAnchorTap,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
