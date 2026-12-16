import 'package:equatable/equatable.dart';

import '../../../worship_stats/domain/entities/worship_dashboard_summary.dart';

/// Immutable snapshot of worship, weekly rhythm, and Quran telemetry for Desktop Hero.
class DesktopHeroTelemetry extends Equatable {
  final int azkarCompletedCount;
  final int azkarTotalCount;
  final String azkarPeriodTitleKey;
  final bool morningAzkarDone;
  final bool eveningAzkarDone;
  final int todayTasbeeh;
  final List<WorshipDailyActivity> weeklyDays;
  final int weeklyPrayersDone;
  final int weeklyExpectedPrayers;
  final int currentStreak;
  final double khatmaProgress;
  final int completedAyahs;
  final int currentSurahNumber;
  final int currentAyahInSurah;
  final String currentSurahNameAr;
  final String currentSurahNameEn;
  final int currentJuz;
  final bool wirdDoneToday;
  final String sunriseTime;
  final String lastThirdTime;

  const DesktopHeroTelemetry({
    this.azkarCompletedCount = 0,
    this.azkarTotalCount = 0,
    this.azkarPeriodTitleKey = 'azkar_morning',
    this.morningAzkarDone = false,
    this.eveningAzkarDone = false,
    this.todayTasbeeh = 0,
    this.weeklyDays = const [],
    this.weeklyPrayersDone = 0,
    this.weeklyExpectedPrayers = 35,
    this.currentStreak = 0,
    this.khatmaProgress = 0.0,
    this.completedAyahs = 0,
    this.currentSurahNumber = 1,
    this.currentAyahInSurah = 1,
    this.currentSurahNameAr = 'الفاتحة',
    this.currentSurahNameEn = 'Al-Fatihah',
    this.currentJuz = 1,
    this.wirdDoneToday = false,
    this.sunriseTime = '--:--',
    this.lastThirdTime = '--:--',
  });

  /// Formats Khatma progress cleanly (`18.4%` when < 10%, `18%` or `0.4%` cleanly).
  String get khatmaPercentCompact {
    final pct = (khatmaProgress * 100).clamp(0.0, 100.0);
    if (pct == 0) return '0%';
    if (pct < 10) return '${pct.toStringAsFixed(1)}%';
    return '${pct.round()}%';
  }

  /// Detailed 1-decimal percentage string (`18.4%`).
  String get khatmaPercentDetailed =>
      '${(khatmaProgress * 100).clamp(0.0, 100.0).toStringAsFixed(1)}%';

  @override
  List<Object?> get props => [
        azkarCompletedCount,
        azkarTotalCount,
        azkarPeriodTitleKey,
        morningAzkarDone,
        eveningAzkarDone,
        todayTasbeeh,
        weeklyDays,
        weeklyPrayersDone,
        weeklyExpectedPrayers,
        currentStreak,
        khatmaProgress,
        completedAyahs,
        currentSurahNumber,
        currentAyahInSurah,
        currentSurahNameAr,
        currentSurahNameEn,
        currentJuz,
        wirdDoneToday,
        sunriseTime,
        lastThirdTime,
      ];
}
