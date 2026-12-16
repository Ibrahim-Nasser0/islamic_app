import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:islamic_app/features/home/domain/entities/prayer_time_entry.dart';
import 'package:islamic_app/features/home/views/widgets/desktop/hero_day_arc.dart';

PrayerTimeEntry _p(PrayerType t, int h, int m) => PrayerTimeEntry(
      type: t,
      nameAr: t.name,
      nameEn: t.name,
      time: DateTime(2026, 12, 13, h, m),
      icon: Icons.circle,
    );

void main() {
  final prayers = [
    _p(PrayerType.fajr, 5, 0),
    _p(PrayerType.sunrise, 6, 30),
    _p(PrayerType.dhuhr, 12, 0),
    _p(PrayerType.asr, 15, 0),
    _p(PrayerType.maghrib, 18, 0),
    _p(PrayerType.isha, 19, 30),
  ];

  group('HeroDayArc.nowPosition', () {
    test('clamps to the first node before Fajr and the last node after Isha', () {
      expect(HeroDayArc.nowPosition(prayers, DateTime(2026, 12, 13, 3)), 0);
      expect(HeroDayArc.nowPosition(prayers, DateTime(2026, 12, 13, 23)), 5);
    });

    test('interpolates between surrounding prayers', () {
      expect(HeroDayArc.nowPosition(prayers, DateTime(2026, 12, 13, 5, 45)), closeTo(0.5, 0.001));
      expect(HeroDayArc.nowPosition(prayers, DateTime(2026, 12, 13, 13, 30)), closeTo(2.5, 0.001));
    });

    test('handles degenerate schedules', () {
      expect(HeroDayArc.nowPosition(const [], DateTime(2026, 12, 13)), 0);
    });
  });
}
