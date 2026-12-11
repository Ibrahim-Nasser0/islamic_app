/// Pure scheduling math for Salawat Quiet Hours, Last Third of Night, and iOS caps.
class SalawatScheduleCalculator {
  const SalawatScheduleCalculator._();

  /// Returns true if [minuteOfDay] (`0..1439`) falls inside [startMin]..[endMin].
  /// Handles both same-day and midnight-wrapping quiet ranges cleanly.
  static bool isWithinQuietHours({
    required int minuteOfDay,
    required int startMin,
    required int endMin,
  }) {
    final m = minuteOfDay % 1440;
    final s = startMin % 1440;
    final e = endMin % 1440;
    if (s == e) return false;
    if (s < e) {
      return m >= s && m < e;
    }
    return m >= s || m < e;
  }

  /// Computes next trigger after [from], skipping Quiet Hours when enabled.
  static DateTime computeNextSalawatTrigger({
    required DateTime from,
    required int intervalMinutes,
    required bool quietEnabled,
    required int quietStartMinutes,
    required int quietEndMinutes,
  }) {
    final safeInterval = intervalMinutes.clamp(5, 720);
    final candidate = from.add(Duration(minutes: safeInterval));
    if (!quietEnabled || quietStartMinutes == quietEndMinutes) {
      return candidate;
    }

    final candMin = candidate.hour * 60 + candidate.minute;
    if (!isWithinQuietHours(
      minuteOfDay: candMin,
      startMin: quietStartMinutes,
      endMin: quietEndMinutes,
    )) {
      return candidate;
    }

    final endHour = (quietEndMinutes % 1440) ~/ 60;
    final endMinute = (quietEndMinutes % 1440) % 60;
    var resumeAt = DateTime(
      candidate.year,
      candidate.month,
      candidate.day,
      endHour,
      endMinute,
    );
    if (!resumeAt.isAfter(candidate)) {
      resumeAt = resumeAt.add(const Duration(days: 1));
    }
    return resumeAt.add(const Duration(minutes: 1));
  }

  /// Generates up to [count] upcoming Salawat slots respecting Quiet Hours.
  static List<DateTime> generateSalawatSlots({
    required DateTime from,
    required int intervalMinutes,
    required bool quietEnabled,
    required int quietStartMinutes,
    required int quietEndMinutes,
    int count = 8,
  }) {
    final out = <DateTime>[];
    var cursor = from;
    for (int i = 0; i < count; i++) {
      final next = computeNextSalawatTrigger(
        from: cursor,
        intervalMinutes: intervalMinutes,
        quietEnabled: quietEnabled,
        quietStartMinutes: quietStartMinutes,
        quietEndMinutes: quietEndMinutes,
      );
      out.add(next);
      cursor = next;
    }
    return out;
  }

  /// Computes astronomical Last Third of the Night between [maghrib] and [nextFajr].
  static DateTime computeLastThirdOfNight({
    required DateTime maghrib,
    required DateTime nextFajr,
  }) {
    final totalMs = nextFajr.difference(maghrib).inMilliseconds;
    if (totalMs <= 0) return nextFajr.subtract(const Duration(hours: 2));
    return nextFajr.subtract(Duration(milliseconds: totalMs ~/ 3));
  }

  /// Balances iOS's strict 64 pending UNNotificationRequest limit.
  static ({int prayerBudget, int salawatBudget, int seasonalBudget})
      allocateIosNotificationBudget({
    required int azkarCount,
    required bool salawatEnabled,
    required int seasonalCandidates,
    int totalCap = 60,
  }) {
    final salawatBudget = salawatEnabled ? 8 : 0;
    final seasonalBudget = seasonalCandidates.clamp(0, 6);
    final used = azkarCount.clamp(0, 4) + salawatBudget + seasonalBudget;
    final prayerBudget = (totalCap - used).clamp(32, totalCap);
    return (
      prayerBudget: prayerBudget,
      salawatBudget: salawatBudget,
      seasonalBudget: seasonalBudget,
    );
  }
}
