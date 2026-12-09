import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../models/adhan_atmosphere.dart';

/// Atmospheric celestial backdrop tailored per prayer window with isolated geometry paint.
class AdhanAtmosphericBackground extends StatelessWidget {
  final String prayerKey;

  const AdhanAtmosphericBackground({
    super.key,
    required this.prayerKey,
  });

  @override
  Widget build(BuildContext context) {
    final atmosphere = AdhanAtmosphere.fromPrayerKey(prayerKey);

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Base Celestial Gradient
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: atmosphere.gradientColors,
              stops: const [0.0, 0.35, 0.7, 1.0],
            ),
          ),
        ),

        // 2. Heavenly Zenith Radial Light (restrained opacity)
        Positioned(
          top: -100,
          left: 0,
          right: 0,
          height: 380,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.topCenter,
                radius: 1.1,
                colors: [
                  atmosphere.accentGlow.withValues(alpha: 0.18),
                  atmosphere.accentGlow.withValues(alpha: 0.06),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),

        // 3. Ambient Islamic Geometric Watermark isolated on its own layer
        Positioned.fill(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _IslamicGeometricPatternPainter(
                color: Colors.white.withValues(alpha: 0.025),
              ),
            ),
          ),
        ),

        // 4. Subtle Horizon Accent Sphere
        Positioned(
          bottom: -60,
          right: -40,
          child: Container(
            width: 260,
            height: 260,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: atmosphere.accentGlow.withValues(alpha: 0.05),
            ),
          ),
        ),
      ],
    );
  }
}

class _IslamicGeometricPatternPainter extends CustomPainter {
  final Color color;

  const _IslamicGeometricPatternPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height * 0.45);
    final maxRadius = size.width * 0.65;

    for (double r = 40; r <= maxRadius; r += 55) {
      canvas.drawCircle(center, r, paint);
    }

    for (int i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4;
      final dx = center.dx + maxRadius * math.cos(angle);
      final dy = center.dy + maxRadius * math.sin(angle);
      canvas.drawLine(center, Offset(dx, dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _IslamicGeometricPatternPainter oldDelegate) =>
      oldDelegate.color != color;
}
