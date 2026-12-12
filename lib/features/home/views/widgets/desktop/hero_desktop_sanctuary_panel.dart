import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:gap/gap.dart';

import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';
import 'hero_daily_azkar_tile.dart';
import 'hero_khatma_ring_card.dart';
import 'hero_sanctuary_counter_cell.dart';
import 'hero_weekly_prayer_strip.dart';

/// Widescreen Desktop Hero sanctuary panel: 3 daily counters + 7-day log & Khatma ring.
class HeroDesktopSanctuaryPanel extends StatelessWidget {
  final int completedPrayersCount;
  final int salawatCount;
  final DesktopHeroTelemetry telemetry;
  final DayAtmosphere atmosphere;
  final bool compactLabels;
  final VoidCallback? onWorshipTap;
  final VoidCallback? onAzkarTap;
  final VoidCallback? onSalawatTap;
  final VoidCallback? onQuranTap;

  const HeroDesktopSanctuaryPanel({
    super.key,
    required this.completedPrayersCount,
    required this.salawatCount,
    required this.telemetry,
    required this.atmosphere,
    this.compactLabels = false,
    this.onWorshipTap,
    this.onAzkarTap,
    this.onSalawatTap,
    this.onQuranTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final allDone = completedPrayersCount >= 5;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.09),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withValues(alpha: 0.17), width: 0.8),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: HeroSanctuaryCounterCell(
                    icon: allDone ? Icons.check_circle_rounded : FlutterIslamicIcons.solidPrayer,
                    label: 'hero_prayers_today_label'.tr(),
                    value: '$completedPrayersCount / 5',
                    accent: accent,
                    highlight: allDone,
                    onTap: onWorshipTap,
                  ),
                ),
                const _HairlineDivider(),
                Expanded(
                  child: HeroDailyAzkarTile(
                    telemetry: telemetry,
                    atmosphere: atmosphere,
                    onTap: onAzkarTap,
                  ),
                ),
                const _HairlineDivider(),
                Expanded(
                  child: Semantics(
                    button: onSalawatTap != null,
                    label: 'hero_salawat_tap_semantics'.tr(namedArgs: {'count': '$salawatCount'}),
                    child: HeroSanctuaryCounterCell(
                      icon: FlutterIslamicIcons.solidMohammad,
                      label: 'hero_salawat_today_label'.tr(),
                      value: '$salawatCount',
                      badge: onSalawatTap != null ? '+1' : null,
                      subCaption: telemetry.todayTasbeeh > 0 && !compactLabels
                          ? 'hero_tasbeeh_short'.tr(namedArgs: {'count': '${telemetry.todayTasbeeh}'})
                          : null,
                      accent: accent,
                      highlight: salawatCount > 0,
                      onTap: onSalawatTap,
                      useSelectionHaptic: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Gap(8),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: HeroWeeklyPrayerStrip(
                  telemetry: telemetry,
                  atmosphere: atmosphere,
                  compactLabels: compactLabels,
                  onTap: onWorshipTap,
                ),
              ),
              const Gap(8),
              Expanded(
                flex: 5,
                child: HeroKhatmaRingCard(
                  telemetry: telemetry,
                  atmosphere: atmosphere,
                  compactLabels: compactLabels,
                  onTap: onQuranTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();
  @override
  Widget build(BuildContext context) => Container(
        width: 0.75,
        margin: const EdgeInsets.symmetric(vertical: 9),
        color: Colors.white.withValues(alpha: 0.15),
      );
}
