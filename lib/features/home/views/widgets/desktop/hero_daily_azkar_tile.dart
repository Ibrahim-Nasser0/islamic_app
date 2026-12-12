import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:gap/gap.dart';

import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';
import 'hero_sanctuary_counter_cell.dart';

/// Today's Azkar counter cell showing active timed session progress + Morning/Evening lights.
class HeroDailyAzkarTile extends StatelessWidget {
  final DesktopHeroTelemetry telemetry;
  final DayAtmosphere atmosphere;
  final VoidCallback? onTap;

  const HeroDailyAzkarTile({
    super.key,
    required this.telemetry,
    required this.atmosphere,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final hasItems = telemetry.azkarTotalCount > 0;
    final periodDone =
        hasItems && telemetry.azkarCompletedCount >= telemetry.azkarTotalCount;
    final valueText = hasItems
        ? '${telemetry.azkarCompletedCount} / ${telemetry.azkarTotalCount}'
        : (telemetry.morningAzkarDone || telemetry.eveningAzkarDone
            ? 'hero_wird_done_value'.tr()
            : '--');

    return HeroSanctuaryCounterCell(
      icon: periodDone ? Icons.check_circle_rounded : FlutterIslamicIcons.prayer,
      label: 'hero_azkar_today_label'.tr(),
      value: valueText,
      accent: accent,
      highlight: periodDone,
      onTap: onTap,
      trailingInline: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Gap(5),
          _PeriodDot(
            label: 'hero_azkar_morning_initial'.tr(),
            done: telemetry.morningAzkarDone,
            accent: accent,
          ),
          const Gap(3),
          _PeriodDot(
            label: 'hero_azkar_evening_initial'.tr(),
            done: telemetry.eveningAzkarDone,
            accent: accent,
          ),
        ],
      ),
    );
  }
}

class _PeriodDot extends StatelessWidget {
  final String label;
  final bool done;
  final Color accent;
  const _PeriodDot({required this.label, required this.done, required this.accent});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 4.5, vertical: 1),
        decoration: BoxDecoration(
          color: done ? accent.withValues(alpha: 0.24) : Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: done ? accent.withValues(alpha: 0.65) : Colors.white.withValues(alpha: 0.20),
            width: 0.65,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: done ? accent : Colors.white.withValues(alpha: 0.55)),
        ),
      );
}
