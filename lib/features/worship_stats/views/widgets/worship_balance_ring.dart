import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/utils/extensions.dart';

/// Compact animated circular balance gauge rendered inside the Sanctuary Hero Card.
class WorshipBalanceRing extends StatelessWidget {
  final double progress;

  const WorshipBalanceRing({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final ringSize = 78.w.clamp(68.0, 88.0);
    final targetPct = (progress * 100).round();

    return Semantics(
      label: 'worship_balance_ring_semantics'.tr(namedArgs: {'pct': '$targetPct'}),
      child: SizedBox(
        width: ringSize,
        height: ringSize,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress.clamp(0.0, 1.0)),
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (context, animatedValue, _) {
            final pct = (animatedValue * 100).round();
            return RepaintBoundary(
              child: CustomPaint(
                painter: _BalanceRingPainter(
                  progress: animatedValue,
                  trackColor: Colors.white.withValues(alpha: 0.14),
                  startColor: appColors.accentGold.withValues(alpha: 0.72),
                  endColor: appColors.accentGold,
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Text(
                        '$pct%',
                        style: TextStyle(
                          fontSize: 17.sp.clamp(14.5, 20.0),
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BalanceRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color startColor;
  final Color endColor;

  const _BalanceRingPainter({
    required this.progress,
    required this.trackColor,
    required this.startColor,
    required this.endColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5.5;

    canvas.drawCircle(
      center,
      radius + 3.5,
      Paint()
        ..color = endColor.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.75,
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7.2,
    );

    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress.clamp(0.0, 1.0);
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [startColor, endColor, Colors.white.withValues(alpha: 0.92)],
        stops: const [0.0, 0.78, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7.2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweep,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BalanceRingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.endColor != endColor;
}
