import 'dart:math' as math;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:flutter/material.dart';

import '../../../../core/utils/extensions.dart';

/// Circular balance progress ring + compact metric & badge tiles for Worship Dashboard.
class WorshipBalanceRing extends StatelessWidget {
  final double progress;

  const WorshipBalanceRing({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final appColors = context.appColors;
    final pct = (progress * 100).round();
    final ringSize = 82.w.clamp(68.0, 92.0);

    return Semantics(
      label: 'worship_balance_ring_semantics'.tr(namedArgs: {'pct': '$pct'}),
      child: SizedBox(
        width: ringSize,
        height: ringSize,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _BalanceRingPainter(
              progress: progress,
              trackColor: appColors.surfaceSubtle,
              progressColor: theme.colorScheme.primary,
              accentColor: appColors.accentGold,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: EdgeInsets.all(8.r),
                  child: Text(
                    '$pct%',
                    style: TextStyle(
                      fontSize: 18.sp.clamp(15.0, 22.0),
                      fontWeight: FontWeight.w800,
                      color: appColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class WorshipMetricTile extends StatelessWidget {
  final String label;
  final String value;
  final String sub;

  const WorshipMetricTile({
    super.key,
    required this.label,
    required this.value,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    final appColors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: appColors.surfaceSubtle,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: appColors.cardBorder, width: 0.75),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.w800,
              color: appColors.textPrimary,
            ),
          ),
          Gap(2.h),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.5.sp,
              fontWeight: FontWeight.w600,
              color: appColors.textSecondary,
            ),
          ),
          Gap(2.h),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5.sp,
              color: appColors.accentGold,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;
  final Color accentColor;

  _BalanceRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 5;
    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8.5;
    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;
    final arcPaint = Paint()
      ..shader = SweepGradient(
        startAngle: -math.pi / 2,
        endAngle: 3 * math.pi / 2,
        colors: [progressColor, accentColor],
      ).createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _BalanceRingPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
