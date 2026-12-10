import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Subtle Islamic geometric rosette and concentric sanctuary arch ornament for [SettingsHeroHeader].
class SettingsHeroPainter extends CustomPainter {
  final Color goldColor;
  final TextDirection textDirection;

  const SettingsHeroPainter({
    required this.goldColor,
    this.textDirection = TextDirection.rtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()
      ..color = goldColor.withValues(alpha: 0.11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9;

    final arcPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.85;

    final isRtl = textDirection == TextDirection.rtl;
    final center = Offset(isRtl ? 26.0 : size.width - 26.0, 28.0);

    // Concentric faint sanctuary arcs
    for (final radius in const [46.0, 74.0, 102.0]) {
      canvas.drawCircle(center, radius, arcPaint);
    }

    // 8-point Rub el Hizb geometric star
    const side = 46.0;
    _drawRotatedSquare(canvas, center, side, 0, starPaint);
    _drawRotatedSquare(canvas, center, side, math.pi / 4, starPaint);
    canvas.drawCircle(center, 11.0, starPaint);
  }

  void _drawRotatedSquare(
    Canvas canvas,
    Offset center,
    double side,
    double angle,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final half = side / 2;
    canvas.drawRect(Rect.fromLTRB(-half, -half, half, half), paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SettingsHeroPainter oldDelegate) =>
      oldDelegate.goldColor != goldColor ||
      oldDelegate.textDirection != textDirection;
}
