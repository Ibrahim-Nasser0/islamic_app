import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../../core/utils/haptics.dart';
import '../../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../../presentation/models/time_of_day_atmosphere.dart';

/// Compact Quran Khatma percentage ring & Daily Wird status card for Desktop Hero.
class HeroKhatmaRingCard extends StatelessWidget {
  final DesktopHeroTelemetry telemetry;
  final DayAtmosphere atmosphere;
  final bool compactLabels;
  final VoidCallback? onTap;

  const HeroKhatmaRingCard({
    super.key,
    required this.telemetry,
    required this.atmosphere,
    this.compactLabels = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final accent = atmosphere.accentColor;
    final isAr = context.locale.languageCode == 'ar';
    final surahName = isAr ? telemetry.currentSurahNameAr : telemetry.currentSurahNameEn;
    final juzShort = 'hero_juz_short'.tr(namedArgs: {'juz': '${telemetry.currentJuz}'});

    final content = Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.16), width: 0.8),
      ),
      child: Row(
        children: [
          _KhatmaMiniRing(
            progress: telemetry.khatmaProgress,
            label: telemetry.khatmaPercentCompact,
            accent: accent,
          ),
          const Gap(9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'hero_quran_khatma_label'.tr(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: Colors.white.withValues(alpha: 0.85)),
                ),
                const Gap(2),
                Text(
                  compactLabels ? juzShort : '$surahName · $juzShort',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.white.withValues(alpha: 0.68)),
                ),
                const Gap(4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                  decoration: BoxDecoration(
                    color: telemetry.wirdDoneToday ? accent.withValues(alpha: 0.22) : Colors.white.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: telemetry.wirdDoneToday ? accent.withValues(alpha: 0.50) : Colors.white.withValues(alpha: 0.18),
                      width: 0.65,
                    ),
                  ),
                  child: Text(
                    telemetry.wirdDoneToday ? 'hero_wird_done_badge'.tr() : 'hero_wird_pending_badge'.tr(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: telemetry.wirdDoneToday ? accent : Colors.white.withValues(alpha: 0.80)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () {
          AppHaptics.light();
          onTap!();
        },
        borderRadius: BorderRadius.circular(14),
        child: content,
      ),
    );
  }
}

class _KhatmaMiniRing extends StatelessWidget {
  final double progress;
  final String label;
  final Color accent;
  const _KhatmaMiniRing({required this.progress, required this.label, required this.accent});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      width: 40,
      height: 40,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
        duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
        curve: Curves.easeOutCubic,
        builder: (_, value, child) => CustomPaint(
          painter: _MiniRingPainter(progress: value, trackColor: Colors.white.withValues(alpha: 0.14), fillColor: accent),
          child: child,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white, fontFeatures: [FontFeature.tabularFigures()])),
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color fillColor;
  const _MiniRingPainter({required this.progress, required this.trackColor, required this.fillColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - 4) / 2;
    canvas.drawCircle(center, radius, Paint()..color = trackColor..style = PaintingStyle.stroke..strokeWidth = 3.2);
    if (progress <= 0) return;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      math.pi * 2 * progress.clamp(0.02, 1.0),
      false,
      Paint()..color = fillColor..style = PaintingStyle.stroke..strokeWidth = 3.2..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_MiniRingPainter old) => old.progress != progress || old.trackColor != trackColor || old.fillColor != fillColor;
}
