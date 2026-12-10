import 'package:equatable/equatable.dart';

import '../../../home/domain/entities/prayer_time_entry.dart';

/// Daily activity intensity slice used for 7-day rhythm strips and 30-day heatmaps.
class WorshipDailyActivity extends Equatable {
  final DateTime date;
  final int prayersDone;
  final bool hasExtraActivity;

  const WorshipDailyActivity({
    required this.date,
    required this.prayersDone,
    this.hasExtraActivity = false,
  });

  /// Normalized intensity level from 0 (none) to 5 (all five Fard prayers completed).
  int get intensityLevel {
    if (prayersDone > 0) return prayersDone.clamp(1, 5);
    return hasExtraActivity ? 1 : 0;
  }

  @override
  List<Object?> get props => [date, prayersDone, hasExtraActivity];
}

class KhatmaProgressSnapshot extends Equatable {
  final int completedAyahs;
  final int totalAyahs;
  final int currentSurahNumber;
  final int currentAyahInSurah;
  final String currentSurahNameAr;
  final String currentSurahNameEn;
  final int currentJuz;
  final int dailyTargetAyahs;
  final int estimatedDaysRemaining;

  const KhatmaProgressSnapshot({
    required this.completedAyahs,
    this.totalAyahs = 6236,
    this.currentSurahNumber = 1,
    this.currentAyahInSurah = 1,
    this.currentSurahNameAr = 'الفاتحة',
    this.currentSurahNameEn = 'Al-Fatihah',
    this.currentJuz = 1,
    this.dailyTargetAyahs = 5,
    this.estimatedDaysRemaining = 0,
  });

  double get progress =>
      totalAyahs <= 0 ? 0.0 : (completedAyahs / totalAyahs).clamp(0.0, 1.0);

  int get remainingAyahs => (totalAyahs - completedAyahs).clamp(0, totalAyahs);

  @override
  List<Object?> get props => [
        completedAyahs,
        totalAyahs,
        currentSurahNumber,
        currentAyahInSurah,
        currentSurahNameAr,
        currentSurahNameEn,
        currentJuz,
        dailyTargetAyahs,
        estimatedDaysRemaining,
      ];
}

class WorshipDashboardSummary extends Equatable {
  final String todayDateKey;
  final Set<PrayerType> todayCompletedPrayers;
  final bool morningAzkarDone;
  final bool eveningAzkarDone;
  final bool wirdDoneToday;
  final bool todayFastingDone;
  final int todayTasbeeh;
  final int todayQuranAyahs;
  final int windowDays;
  final int windowPrayersDone;
  final int windowExpectedPrayers;
  final Map<PrayerType, int> perPrayerCounts;
  final List<WorshipDailyActivity> dailyActivity;
  final int windowTasbeehTotal;
  final int windowQuranAyahsTotal;
  final int windowAzkarSessions;
  final int windowFastingDays;
  final int currentStreak;
  final int bestStreak;
  final KhatmaProgressSnapshot khatma;

  const WorshipDashboardSummary({
    required this.todayDateKey,
    this.todayCompletedPrayers = const {},
    this.morningAzkarDone = false,
    this.eveningAzkarDone = false,
    this.wirdDoneToday = false,
    this.todayFastingDone = false,
    this.todayTasbeeh = 0,
    this.todayQuranAyahs = 0,
    this.windowDays = 30,
    this.windowPrayersDone = 0,
    this.windowExpectedPrayers = 150,
    this.perPrayerCounts = const {},
    this.dailyActivity = const [],
    this.windowTasbeehTotal = 0,
    this.windowQuranAyahsTotal = 0,
    this.windowAzkarSessions = 0,
    this.windowFastingDays = 0,
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.khatma = const KhatmaProgressSnapshot(completedAyahs: 0),
  });

  double get todayBalanceScore {
    final azkarPts = (morningAzkarDone ? 1 : 0) + (eveningAzkarDone ? 1 : 0);
    final wirdPt = wirdDoneToday ? 1 : 0;
    return ((todayCompletedPrayers.length + azkarPts + wirdPt) / 8.0)
        .clamp(0.0, 1.0);
  }

  double get windowPrayerRate => windowExpectedPrayers <= 0
      ? 0.0
      : (windowPrayersDone / windowExpectedPrayers).clamp(0.0, 1.0);

  @override
  List<Object?> get props => [
        todayDateKey,
        todayCompletedPrayers,
        morningAzkarDone,
        eveningAzkarDone,
        wirdDoneToday,
        todayFastingDone,
        todayTasbeeh,
        todayQuranAyahs,
        windowDays,
        windowPrayersDone,
        windowExpectedPrayers,
        perPrayerCounts,
        dailyActivity,
        windowTasbeehTotal,
        windowQuranAyahsTotal,
        windowAzkarSessions,
        windowFastingDays,
        currentStreak,
        bestStreak,
        khatma,
      ];
}
