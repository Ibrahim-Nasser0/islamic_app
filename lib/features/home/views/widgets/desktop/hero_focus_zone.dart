import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/theme/typography.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';

/// Focal zone of the desktop Hero: next prayer name, exact time and the live countdown pill.
/// The countdown is the single "big moment"; everything else stays quiet.
class HeroFocusZone extends StatelessWidget {
  final String nextPrayerName;
  final String nextPrayerTime;
  final String remainingTime;
  final DayAtmosphere atmosphere;
  final double scale;

  const HeroFocusZone({
    super.key,
    required this.nextPrayerName,
    required this.nextPrayerTime,
    required this.remainingTime,
    required this.atmosphere,
    this.scale = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;

    return Semantics(
      label: '${'prayer_name_format'.tr(namedArgs: {'name': nextPrayerName})} $nextPrayerTime $remainingTime',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'next_prayer'.tr(),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: accent),
                ),
              ),
              const Gap(8),
              Flexible(
                child: Text(
                  atmosphere.phaseLabelKey.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: Colors.white.withValues(alpha: 0.74)),
                ),
              ),
            ],
          ),
          const Gap(6),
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
                    fontSize: 27 * scale,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    height: 1.15,
                  ),
                ),
                const Gap(10),
                Text(
                  nextPrayerTime,
                  style: TextStyle(
                    fontSize: 19 * scale,
                    fontWeight: FontWeight.w800,
                    color: accent,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
          const Gap(8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [accent.withValues(alpha: 0.24), accent.withValues(alpha: 0.12)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: accent.withValues(alpha: 0.48), width: 0.85),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.hourglass_top_rounded, size: 14, color: accent),
                const Gap(6),
                Text(
                  'countdown_remaining'.tr(),
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.82)),
                ),
                const Gap(10),
                Text(
                  remainingTime,
                  style: TextStyle(
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.w800,
                    color: accent,
                    letterSpacing: 0.4,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
