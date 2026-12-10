import 'dart:math' as math;

import 'package:quran/quran.dart' as quran;

import '../../../../core/database/app_database.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../quran/data/datasources/daily_wird_calculator.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../domain/entities/worship_dashboard_summary.dart';

/// Pure aggregation helper turning raw Drift rows into dashboard metrics & Khatma stats.
class WorshipSummaryCalculator {
  final DailyWirdCalculator _wirdCalculator;

  const WorshipSummaryCalculator({
    DailyWirdCalculator wirdCalculator = const DailyWirdCalculator(),
  }) : _wirdCalculator = wirdCalculator;

  static String formatDateKey(DateTime dt) {
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '${dt.year}-$m-$d';
  }

  static Set<PrayerType> extractPrayers(PrayerDailyLog? row) {
    if (row == null) return const {};
    return {
      if (row.fajrDone) PrayerType.fajr,
      if (row.dhuhrDone) PrayerType.dhuhr,
      if (row.asrDone) PrayerType.asr,
      if (row.maghribDone) PrayerType.maghrib,
      if (row.ishaDone) PrayerType.isha,
    };
  }

  WorshipDashboardSummary compute({
    required DateTime now,
    required int windowDays,
    required List<PrayerDailyLog> prayerLogs,
    required List<TasbeehDailyLog> tasbeehLogs,
    QuranReadingState? readingState,
    SettingsLocalDataSource? settingsDs,
  }) {
    final todayKey = formatDateKey(now);
    final prayerByDay = {for (final r in prayerLogs) r.dateKey: r};
    final tasbeehByDay = {for (final r in tasbeehLogs) r.dateKey: r};

    final todayPrayer = prayerByDay[todayKey];
    final todayTasbeehRow = tasbeehByDay[todayKey];
    final wirdDone = (settingsDs?.isDailyWirdCursorCompleted() ?? false) &&
        settingsDs?.getDailyWirdCompletedDate() == todayKey;

    final counts = {
      PrayerType.fajr: 0,
      PrayerType.dhuhr: 0,
      PrayerType.asr: 0,
      PrayerType.maghrib: 0,
      PrayerType.isha: 0,
    };
    int windowPrayers = 0, windowTasbeeh = 0, windowQuran = 0;
    int windowAzkar = 0, windowFasting = 0;
    final activity = <WorshipDailyActivity>[];

    for (int i = windowDays - 1; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      final key = formatDateKey(date);
      final p = prayerByDay[key];
      int dayPrayers = 0;
      bool dayExtra = false;
      if (p != null) {
        if (p.fajrDone) { counts[PrayerType.fajr] = counts[PrayerType.fajr]! + 1; windowPrayers++; dayPrayers++; }
        if (p.dhuhrDone) { counts[PrayerType.dhuhr] = counts[PrayerType.dhuhr]! + 1; windowPrayers++; dayPrayers++; }
        if (p.asrDone) { counts[PrayerType.asr] = counts[PrayerType.asr]! + 1; windowPrayers++; dayPrayers++; }
        if (p.maghribDone) { counts[PrayerType.maghrib] = counts[PrayerType.maghrib]! + 1; windowPrayers++; dayPrayers++; }
        if (p.ishaDone) { counts[PrayerType.isha] = counts[PrayerType.isha]! + 1; windowPrayers++; dayPrayers++; }
        if (p.azkarMorningDone) { windowAzkar++; dayExtra = true; }
        if (p.azkarEveningDone) { windowAzkar++; dayExtra = true; }
        if (p.sunnahFasting) { windowFasting++; dayExtra = true; }
      }
      final t = tasbeehByDay[key];
      if (t != null) {
        windowTasbeeh += t.tasbeehCount;
        windowQuran += t.quranAyahsRead;
        if (t.tasbeehCount > 0 || t.quranAyahsRead > 0 || t.allWirdCompleted) {
          dayExtra = true;
        }
      }
      activity.add(WorshipDailyActivity(
        date: date,
        prayersDone: dayPrayers,
        hasExtraActivity: dayExtra,
      ));
    }

    final streaks = _computeStreaks(now, prayerByDay, tasbeehByDay);
    final khatma = _computeKhatma(readingState, settingsDs);

    return WorshipDashboardSummary(
      todayDateKey: todayKey,
      todayCompletedPrayers: extractPrayers(todayPrayer),
      morningAzkarDone: todayPrayer?.azkarMorningDone ?? false,
      eveningAzkarDone: todayPrayer?.azkarEveningDone ?? false,
      wirdDoneToday: wirdDone || ((todayTasbeehRow?.quranAyahsRead ?? 0) > 0),
      todayFastingDone: todayPrayer?.sunnahFasting ?? false,
      todayTasbeeh: todayTasbeehRow?.tasbeehCount ?? 0,
      todayQuranAyahs: todayTasbeehRow?.quranAyahsRead ?? 0,
      windowDays: windowDays,
      windowPrayersDone: windowPrayers,
      windowExpectedPrayers: windowDays * 5,
      perPrayerCounts: counts,
      dailyActivity: activity,
      windowTasbeehTotal: windowTasbeeh,
      windowQuranAyahsTotal: windowQuran,
      windowAzkarSessions: windowAzkar,
      windowFastingDays: windowFasting,
      currentStreak: streaks.current,
      bestStreak: streaks.best,
      khatma: khatma,
    );
  }

  ({int current, int best}) _computeStreaks(
    DateTime now,
    Map<String, PrayerDailyLog> prayerByDay,
    Map<String, TasbeehDailyLog> tasbeehByDay,
  ) {
    bool hasActivity(String key) {
      final p = prayerByDay[key];
      if (p != null &&
          (p.fajrDone || p.dhuhrDone || p.asrDone || p.maghribDone || p.ishaDone ||
              p.azkarMorningDone || p.azkarEveningDone || p.sunnahFasting)) {
        return true;
      }
      final t = tasbeehByDay[key];
      return t != null &&
          (t.tasbeehCount > 0 || t.quranAyahsRead > 0 || t.allWirdCompleted);
    }

    int current = 0;
    final startIdx = hasActivity(formatDateKey(now)) ? 0 : 1;
    for (int i = startIdx; i < 90; i++) {
      final key = formatDateKey(DateTime(now.year, now.month, now.day - i));
      if (!hasActivity(key)) break;
      current++;
    }

    int best = current;
    int run = 0;
    for (int i = 0; i < 90; i++) {
      final key = formatDateKey(DateTime(now.year, now.month, now.day - i));
      if (hasActivity(key)) {
        run++;
        if (run > best) best = run;
      } else {
        run = 0;
      }
    }
    return (current: current, best: best);
  }

  KhatmaProgressSnapshot _computeKhatma(
    QuranReadingState? readingState,
    SettingsLocalDataSource? settingsDs,
  ) {
    final total = _wirdCalculator.totalQuranVerses;
    final cursor = readingState?.wirdCursorAyah ?? settingsDs?.getDailyWirdCursor() ?? 1;
    final batchEnd = readingState?.wirdLastBatchEnd ?? settingsDs?.getDailyWirdLastBatchEnd() ?? 0;
    final dailyCount = (readingState?.wirdDailyCount ?? settingsDs?.getDailyWirdCount() ?? 5).clamp(1, 50);
    final completed = math.max(cursor - 1, batchEnd).clamp(0, total);
    final coords = _wirdCalculator.globalToSurahAyah(math.max(1, cursor));
    final remaining = (total - completed).clamp(0, total);
    return KhatmaProgressSnapshot(
      completedAyahs: completed,
      totalAyahs: total,
      currentSurahNumber: coords.surah,
      currentAyahInSurah: coords.ayah,
      currentSurahNameAr: quran.getSurahNameArabic(coords.surah),
      currentSurahNameEn: quran.getSurahName(coords.surah),
      currentJuz: quran.getJuzNumber(coords.surah, coords.ayah),
      dailyTargetAyahs: dailyCount,
      estimatedDaysRemaining: (remaining / dailyCount).ceil(),
    );
  }
}
