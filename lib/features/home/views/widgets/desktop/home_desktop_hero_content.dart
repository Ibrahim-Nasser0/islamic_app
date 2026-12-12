import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';
import '../hero_card_meta_bar.dart';
import '../hero_card_next_prayer_row.dart';
import '../hero_card_progress_track.dart';
import 'hero_desktop_sanctuary_panel.dart';

/// Widescreen Desktop Cockpit layout inside [KaabaAtmosphericHeroCard].
///
/// Balances the live prayer chronometer + Sunrise/Last-Third anchors (Start, flex 6)
/// with the interactive daily worship, 7-day log & Khatma panel (End, flex 6).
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
  final DesktopHeroTelemetry telemetry;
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
    required this.prevPrayerLabel,
    required this.intervalProgress,
    required this.isManualLocation,
    required this.isRefreshingLocation,
    required this.completedPrayersCount,
    required this.salawatCount,
    required this.telemetry,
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
        final compactLabels = constraints.maxWidth < 1120;
        final padH = compactLabels ? 20.0 : 24.0;
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: padH, vertical: 18),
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
              const Gap(14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 6,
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
                        const Gap(12),
                        _TemporalAnchorsStrip(
                          sunriseTime: telemetry.sunriseTime,
                          lastThirdTime: telemetry.lastThirdTime,
                          accent: atmosphere.accentColor,
                        ),
                      ],
                    ),
                  ),
                  const Gap(20),
                  Container(width: 1, height: 112, color: Colors.white.withValues(alpha: 0.16)),
                  const Gap(20),
                  Expanded(
                    flex: 6,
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
            ],
          ),
        );
      },
    );
  }
}

class _TemporalAnchorsStrip extends StatelessWidget {
  final String sunriseTime;
  final String lastThirdTime;
  final Color accent;
  const _TemporalAnchorsStrip({required this.sunriseTime, required this.lastThirdTime, required this.accent});

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          _AnchorPill(icon: Icons.wb_twilight_rounded, label: 'hero_sunrise_label'.tr(), value: sunriseTime, accent: accent),
          _AnchorPill(icon: Icons.nights_stay_rounded, label: 'hero_last_third_label'.tr(), value: lastThirdTime, accent: accent),
        ],
      );
}

class _AnchorPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  const _AnchorPill({required this.icon, required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4.5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: Colors.white.withValues(alpha: 0.14), width: 0.7),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: accent),
            const Gap(5),
            Text('$label: ', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.72))),
            Text(value, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
          ],
        ),
      );
}
