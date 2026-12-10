import '../../../features/home/domain/entities/prayer_time_entry.dart';

/// Pure calculator clamping post-prayer check-in times safely before the next prayer window.
class PostPrayerScheduleCalculator {
  const PostPrayerScheduleCalculator._();

  static const int minDelayMinutes = 5;
  static const int maxDelayMinutes = 120;
  static const int safetyGapBeforeNextMinutes = 5;

  /// Computes check-in timestamp for [adhanTime] + [delayMinutes], clamped safely
  /// before [nextPrayerTime] - 5 min so notifications never collide with the next Adhan.
  static DateTime? computeCheckinTime({
    required DateTime adhanTime,
    required int delayMinutes,
    DateTime? nextPrayerTime,
  }) {
    final safeDelay = delayMinutes.clamp(minDelayMinutes, maxDelayMinutes);
    var target = adhanTime.add(Duration(minutes: safeDelay));
    if (nextPrayerTime != null) {
      final maxAllowed =
          nextPrayerTime.subtract(const Duration(minutes: safetyGapBeforeNextMinutes));
      final minAllowed = adhanTime.add(const Duration(minutes: minDelayMinutes));
      if (maxAllowed.isBefore(minAllowed)) return null;
      if (target.isAfter(maxAllowed)) target = maxAllowed;
    }
    return target;
  }

  /// Parses canonical prayer keys (`fajr`, `dhuhr`, `asr`, `maghrib`, `isha`) safely.
  static PrayerType? parsePrayerKey(String? key) => switch (key?.toLowerCase()) {
        'fajr' => PrayerType.fajr,
        'dhuhr' => PrayerType.dhuhr,
        'asr' => PrayerType.asr,
        'maghrib' => PrayerType.maghrib,
        'isha' => PrayerType.isha,
        _ => null,
      };

  static String formatDateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }
}
