import 'package:flutter/material.dart';

/// Paints the Day Arc track, passed/upcoming prayer nodes, and the live "now" marker.
/// Nodes are centred over equal-width label cells so painter and labels always align.
class HeroDayArcPainter extends CustomPainter {
  final int count;
  final double nowPosition;
  final bool isRtl;
  final Color accent;

  const HeroDayArcPainter({
    required this.count,
    required this.nowPosition,
    required this.isRtl,
    required this.accent,
  });

  double _x(double index, double width) {
    final cell = width / count;
    final x = (index + 0.5) * cell;
    return isRtl ? width - x : x;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (count < 2 || size.width <= 0) return;
    final y = size.height / 2;
    final track = Paint()
      ..color = Colors.white.withValues(alpha: 0.16)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final fill = Paint()
      ..color = accent
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final first = _x(0, size.width);
    final last = _x(count - 1, size.width);
    final now = nowPosition.clamp(0.0, count - 1.0);
    final nowX = _x(now, size.width);
    canvas.drawLine(Offset(first, y), Offset(last, y), track);
    if ((nowX - first).abs() > 0.5) canvas.drawLine(Offset(first, y), Offset(nowX, y), fill);

    for (var i = 0; i < count; i++) {
      final passed = i <= now.floor() && now >= i;
      final center = Offset(_x(i.toDouble(), size.width), y);
      canvas.drawCircle(center, 4.4, Paint()..color = const Color(0xFF0B1F1A));
      canvas.drawCircle(
        center,
        4.4,
        Paint()
          ..color = passed ? accent : Colors.white.withValues(alpha: 0.45)
          ..style = passed ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
    }

    final marker = Offset(nowX, y);
    canvas.drawCircle(marker, 6.4, Paint()..color = Colors.white);
    canvas.drawCircle(
      marker,
      6.4,
      Paint()
        ..color = accent
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
  }

  @override
  bool shouldRepaint(HeroDayArcPainter old) =>
      old.count != count ||
      (old.nowPosition - nowPosition).abs() > 0.002 ||
      old.isRtl != isRtl ||
      old.accent != accent;
}
