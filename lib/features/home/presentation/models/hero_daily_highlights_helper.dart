import 'package:easy_localization/easy_localization.dart';

import '../../data/datasources/hijri_date_helper.dart';
import '../../data/datasources/hijri_occasions_catalog.dart';
import '../../domain/entities/daily_prayer_schedule.dart';
import '../../domain/entities/prayer_time_entry.dart';

/// Immutable snapshot of daily Islamic highlights displayed in [KaabaAtmosphericHeroCard].
class HeroDailyHighlights {
  final String sunriseTime;
  final String lastThirdTime;
  final String? occasionLabel;

  const HeroDailyHighlights({
    required this.sunriseTime,
    required this.lastThirdTime,
    this.occasionLabel,
  });

  /// Resolves Sunrise, Last Third of Night (Qiyam start), and any active Islamic occasion.
  factory HeroDailyHighlights.fromSchedule(
    DailyPrayerSchedule schedule, {
    required String langCode,
    int hijriDayOffset = 0,
  }) {
    final fmt = DateFormat('hh:mm a', langCode);

    PrayerTimeEntry? findType(PrayerType type) {
      for (final p in schedule.prayers) {
        if (p.type == type) return p;
      }
      return null;
    }

    final sunrise = findType(PrayerType.sunrise);
    final fajr = findType(PrayerType.fajr);
    final maghrib = findType(PrayerType.maghrib);

    String lastThirdStr = '--:--';
    if (fajr != null && maghrib != null) {
      var nextFajr = fajr.time;
      if (!nextFajr.isAfter(maghrib.time)) {
        nextFajr = nextFajr.add(const Duration(days: 1));
      }
      final nightMins = nextFajr.difference(maghrib.time).inMinutes;
      if (nightMins > 0) {
        final qiyamStart =
            maghrib.time.add(Duration(minutes: (nightMins * 2) ~/ 3));
        lastThirdStr = fmt.format(qiyamStart);
      }
    }

    final hijri = HijriDateHelper.getHijriDate(
      schedule.date,
      dayOffset: hijriDayOffset,
    );
    final occasions = HijriOccasionsCatalog.getOccasions(
      hMonth: hijri.month,
      hDay: hijri.day,
      weekday: schedule.date.weekday,
    );

    String? occasionLabel;
    if (occasions.isNotEmpty) {
      occasionLabel = occasions.first.titleFor(langCode);
    } else if (schedule.date.weekday == DateTime.friday) {
      occasionLabel = 'hero_friday_occasion'.tr();
    }

    return HeroDailyHighlights(
      sunriseTime: sunrise != null ? fmt.format(sunrise.time) : '--:--',
      lastThirdTime: lastThirdStr,
      occasionLabel: occasionLabel,
    );
  }
}
