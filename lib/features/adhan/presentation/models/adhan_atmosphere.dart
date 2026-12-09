import 'package:flutter/material.dart';

/// Semantic celestial dark palette tokens for the full-screen Adhan sanctuary.
class AdhanAtmosphere {
  final List<Color> gradientColors;
  final Color accentGlow;

  static const Color goldMuted = Color(0xFFE0B866);
  static const Color goldBright = Color(0xFFFFD54F);
  static const Color activeEmerald = Color(0xFF10B981);
  static const Color stopRed = Color(0xFFEF4444);
  static const Color mutedSlate = Color(0xFF9E9E9E);
  static const Color toastDark = Color(0xFF1F2937);

  const AdhanAtmosphere({
    required this.gradientColors,
    required this.accentGlow,
  });

  factory AdhanAtmosphere.fromPrayerKey(String key) {
    switch (key.toLowerCase()) {
      case 'fajr':
        return const AdhanAtmosphere(
          gradientColors: [
            Color(0xFF07141A),
            Color(0xFF0D2530),
            Color(0xFF143B4A),
            Color(0xFF1F5466),
          ],
          accentGlow: Color(0xFF64B5F6),
        );
      case 'dhuhr':
        return const AdhanAtmosphere(
          gradientColors: [
            Color(0xFF07201B),
            Color(0xFF0E3830),
            Color(0xFF145246),
            Color(0xFF1B6C5C),
          ],
          accentGlow: Color(0xFF4DB6AC),
        );
      case 'asr':
        return const AdhanAtmosphere(
          gradientColors: [
            Color(0xFF0D1B18),
            Color(0xFF16322C),
            Color(0xFF1E463E),
            Color(0xFF285C51),
          ],
          accentGlow: Color(0xFF81C784),
        );
      case 'maghrib':
        return const AdhanAtmosphere(
          gradientColors: [
            Color(0xFF1F1009),
            Color(0xFF331B10),
            Color(0xFF4A2718),
            Color(0xFF6B3822),
          ],
          accentGlow: Color(0xFFFFB74D),
        );
      case 'isha':
      default:
        return const AdhanAtmosphere(
          gradientColors: [
            Color(0xFF050B14),
            Color(0xFF0B172A),
            Color(0xFF11233E),
            Color(0xFF193257),
          ],
          accentGlow: Color(0xFF7986CB),
        );
    }
  }
}
