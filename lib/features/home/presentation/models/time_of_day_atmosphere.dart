import 'package:flutter/material.dart';

/// Enum representing the atmospheric phase of the day based on sun cycle.
enum DayAtmospherePhase { dawn, noon, afternoon, sunset, night }

/// Helper model for dynamic Celestial Sanctuary atmosphere styling with localized phase keys.
class DayAtmosphere {
  final DayAtmospherePhase phase;
  final String phaseLabelKey;
  final List<Color> gradientColors;
  final Color accentColor;
  final IconData skyIcon;

  const DayAtmosphere({
    required this.phase,
    required this.phaseLabelKey,
    required this.gradientColors,
    required this.accentColor,
    required this.skyIcon,
  });

  /// Resolves a rich, high-contrast Sanctuary atmosphere tailored to the current hour.
  static DayAtmosphere resolveCurrent([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;

    if (hour >= 4 && hour < 6) {
      return const DayAtmosphere(
        phase: DayAtmospherePhase.dawn,
        phaseLabelKey: 'atmosphere_dawn',
        gradientColors: [Color(0xFF0E2126), Color(0xFF153437), Color(0xFF0B191D)],
        accentColor: Color(0xFFE6C275),
        skyIcon: Icons.wb_twilight_rounded,
      );
    } else if (hour >= 6 && hour < 12) {
      return const DayAtmosphere(
        phase: DayAtmospherePhase.noon,
        phaseLabelKey: 'atmosphere_noon',
        gradientColors: [Color(0xFF15473C), Color(0xFF0E352D), Color(0xFF08211C)],
        accentColor: Color(0xFFE9C97A),
        skyIcon: Icons.wb_sunny_rounded,
      );
    } else if (hour >= 12 && hour < 16) {
      return const DayAtmosphere(
        phase: DayAtmospherePhase.afternoon,
        phaseLabelKey: 'atmosphere_afternoon',
        gradientColors: [Color(0xFF164238), Color(0xFF1A372D), Color(0xFF0D201A)],
        accentColor: Color(0xFFE4BE6B),
        skyIcon: Icons.wb_cloudy_rounded,
      );
    } else if (hour >= 16 && hour < 19) {
      return const DayAtmosphere(
        phase: DayAtmospherePhase.sunset,
        phaseLabelKey: 'atmosphere_sunset',
        gradientColors: [Color(0xFF1E2230), Color(0xFF2E2233), Color(0xFF17131D)],
        accentColor: Color(0xFFE8AD64),
        skyIcon: Icons.brightness_medium_rounded,
      );
    } else {
      return const DayAtmosphere(
        phase: DayAtmospherePhase.night,
        phaseLabelKey: 'atmosphere_night',
        gradientColors: [Color(0xFF0B161A), Color(0xFF10242A), Color(0xFF071114)],
        accentColor: Color(0xFFDAB75F),
        skyIcon: Icons.nightlight_round,
      );
    }
  }
}
