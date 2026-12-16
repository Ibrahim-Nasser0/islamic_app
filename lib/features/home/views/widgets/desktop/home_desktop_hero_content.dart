import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../domain/entities/prayer_time_entry.dart';
import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';
import '../hero_card_meta_bar.dart';
import 'hero_day_arc.dart';
import 'hero_desktop_sanctuary_panel.dart';
import 'hero_focus_zone.dart';

/// Widescreen Desktop Hero cockpit inside [KaabaAtmosphericHeroCard]:
/// Focus zone (next prayer + countdown) | Today glance (worship counters) over the Day Arc.
class HomeDesktopHeroContent extends StatelessWidget {
  final String location;
  final String hijriDate;
  final String gregorianDate;
  final String nextPrayerName;
  final String nextPrayerTime;
  final String remainingTime;
  final bool isManualLocation;
  final bool isRefreshingLocation;
  final int completedPrayersCount;
  final int salawatCount;
  final DesktopHeroTelemetry telemetry;
  final List<PrayerTimeEntry> prayers;
  final String? todayOccasionLabel;
  final DayAtmosphere atmosphere;
  final VoidCallback? onLocationTap;
  final VoidCallback? onDateTap;
  final VoidCallback? onWorshipTap;
  final VoidCallback? onAzkarTap;
  final VoidCallback? onSalawatTap;
  final VoidCallback? onQuranTap;

  const HomeDesktopHeroContent({
    super.key,
    required this.location,
    required this.hijriDate,
    required this.gregorianDate,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.remainingTime,
    required this.isManualLocation,
    required this.isRefreshingLocation,
    required this.completedPrayersCount,
    required this.salawatCount,
    required this.telemetry,
    required this.prayers,
    required this.todayOccasionLabel,
    required this.atmosphere,
    this.onLocationTap,
    this.onDateTap,
    this.onWorshipTap,
    this.onAzkarTap,
    this.onSalawatTap,
    this.onQuranTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (_, constraints) {
        final w = constraints.maxWidth;
        final compactLabels = w < 1120;
        final scale = w < 1120 ? 1.0 : (w < 1500 ? 1.08 : 1.18);
        return Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compactLabels ? 20 : 24,
            vertical: 14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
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
                        const Gap(10),
                        HeroFocusZone(
                          nextPrayerName: nextPrayerName,
                          nextPrayerTime: nextPrayerTime,
                          remainingTime: remainingTime,
                          atmosphere: atmosphere,
                          scale: scale,
                        ),
                      ],
                    ),
                  ),
                  const Gap(18),
                  Container(
                    width: 1,
                    height: 112,
                    color: Colors.white.withValues(alpha: 0.14),
                  ),
                  const Gap(18),
                  Expanded(
                    flex: 7,
                    child: HeroDesktopSanctuaryPanel(
                      completedPrayersCount: completedPrayersCount,
                      salawatCount: salawatCount,
                      telemetry: telemetry,
                      atmosphere: atmosphere,
                      compactLabels: compactLabels,
                      onWorshipTap: onWorshipTap,
                      onAzkarTap: onAzkarTap,
                      onSalawatTap: onSalawatTap,
                      onQuranTap: onQuranTap,
                    ),
                  ),
                ],
              ),
              const Gap(10),
              HeroDayArc(
                prayers: prayers,
                atmosphere: atmosphere,
                sunriseTime: telemetry.sunriseTime,
                lastThirdTime: telemetry.lastThirdTime,
              ),
            ],
          ),
        );
      },
    );
  }
}
