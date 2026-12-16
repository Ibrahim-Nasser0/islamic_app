import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../domain/entities/prayer_time_entry.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';
import 'hero_day_arc_painter.dart';

/// Signature "Day Arc": one horizontal line linking today's prayers with a live "now" marker.
class HeroDayArc extends StatelessWidget {
  final List<PrayerTimeEntry> prayers;
  final DayAtmosphere atmosphere;
  final String sunriseTime;
  final String lastThirdTime;
  final DateTime? now;

  const HeroDayArc({
    super.key,
    required this.prayers,
    required this.atmosphere,
    this.sunriseTime = '--:--',
    required this.lastThirdTime,
    this.now,
  });

  /// Fractional index of "now" along the prayer nodes (0 .. n-1).
  static double nowPosition(List<PrayerTimeEntry> prayers, DateTime now) {
    if (prayers.length < 2) return 0;
    if (!now.isAfter(prayers.first.time)) return 0;
    for (var i = 0; i < prayers.length - 1; i++) {
      final a = prayers[i].time;
      final b = prayers[i + 1].time;
      if (now.isBefore(b)) {
        final span = b.difference(a).inSeconds;
        if (span <= 0) return i.toDouble();
        return i + now.difference(a).inSeconds / span;
      }
    }
    return (prayers.length - 1).toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final lang = context.locale.languageCode;
    final isAr = lang == 'ar';
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final pos = nowPosition(prayers, now ?? DateTime.now());
    final fmt = DateFormat('hh:mm a', lang);

    if (prayers.isEmpty) {
      return Row(
        children: [
          _MiniAnchor(icon: Icons.wb_twilight_rounded, label: 'hero_sunrise_label'.tr(), value: sunriseTime, accent: accent),
          const Gap(12),
          _MiniAnchor(icon: Icons.nights_stay_rounded, label: 'hero_last_third_label'.tr(), value: lastThirdTime, accent: accent),
        ],
      );
    }

    return Semantics(
      label: 'hero_day_arc_label'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.timeline_rounded, size: 13, color: accent),
              const Gap(5),
              Text(
                'hero_day_arc_label'.tr(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
              ),
              const Spacer(),
              _MiniAnchor(
                icon: Icons.nights_stay_rounded,
                label: 'hero_last_third_label'.tr(),
                value: lastThirdTime,
                accent: accent,
              ),
            ],
          ),
          const Gap(6),
          RepaintBoundary(
            child: CustomPaint(
              size: const Size(double.infinity, 18),
              painter: HeroDayArcPainter(
                count: prayers.length,
                nowPosition: pos,
                isRtl: isRtl,
                accent: accent,
              ),
            ),
          ),
          const Gap(4),
          Row(
            children: [
              for (var i = 0; i < prayers.length; i++)
                Expanded(
                  child: _ArcLabel(
                    name: isAr ? prayers[i].nameAr : prayers[i].nameEn,
                    time: fmt.format(prayers[i].time),
                    isNext: prayers[i].isNext,
                    accent: accent,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArcLabel extends StatelessWidget {
  final String name;
  final String time;
  final bool isNext;
  final Color accent;
  const _ArcLabel({required this.name, required this.time, required this.isNext, required this.accent});

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, fontWeight: isNext ? FontWeight.w800 : FontWeight.w600, color: isNext ? accent : Colors.white.withValues(alpha: 0.88)),
          ),
          Text(
            time,
            maxLines: 1,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: isNext ? 0.9 : 0.62),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      );
}

class _MiniAnchor extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accent;
  const _MiniAnchor({required this.icon, required this.label, required this.value, required this.accent});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: accent),
          const Gap(4),
          Text('$label: ', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w500, color: Colors.white.withValues(alpha: 0.72))),
          Text(value, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
        ],
      );
}
