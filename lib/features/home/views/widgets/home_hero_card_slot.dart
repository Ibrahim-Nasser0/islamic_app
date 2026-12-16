import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/routes/routes.dart';
import '../../../../core/widgets/custom_skeleton.dart';
import '../../../azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../../worship_stats/presentation/cubit/worship_stats_cubit.dart';
import '../../presentation/cubit/prayer_times_cubit.dart';
import '../../presentation/cubit/prayer_times_state.dart';
import '../../presentation/models/desktop_hero_telemetry_model.dart';
import '../../presentation/models/hero_daily_highlights_helper.dart';
import 'home_location_handler.dart';
import 'kaaba_atmospheric_hero_card.dart';

/// Connects [KaabaAtmosphericHeroCard] to prayer times, Azkar, Weekly Worship, & Quran.
class HomeHeroCardSlot extends StatelessWidget {
  final bool widescreenDesktop;
  final VoidCallback? onOpenAzkarTab;
  final VoidCallback? onOpenWorshipTab;

  const HomeHeroCardSlot({
    super.key,
    this.widescreenDesktop = false,
    this.onOpenAzkarTab,
    this.onOpenWorshipTab,
  });

  @override
  Widget build(BuildContext context) {
    final completedPrayersCount = context.select<WorshipCheckinCubit, int>((c) => c.state.length);
    final salawatCount = context.select<DailySalawatCubit, int>((c) => c.state);
    final wirdSnap = context.select<DailyWirdCubit, ({bool done, int count, int surah, int ayah, double pct})>(
      (c) => (
        done: c.state.isCompletedForCurrentBatch,
        count: c.state.dailyCount,
        surah: c.state.slice?.verses.first.surahNumber ?? 1,
        ayah: c.state.slice?.verses.first.ayahNumber ?? 1,
        pct: c.state.slice?.khatmahProgress ?? 0.0,
      ),
    );
    final azkarSnap = context.select<TimedAzkarCubit, ({int done, int total, String key})>((c) {
      final items = c.state.category?.items ?? const [];
      return (done: items.where((i) => i.isCompleted).length, total: items.length, key: c.state.selectedPeriod.titleKey);
    });
    final stats = context.select<WorshipStatsCubit, DesktopHeroTelemetry>((c) {
      final s = c.state.summary;
      final useWirdFallback = s.khatma.completedAyahs <= 0 && wirdSnap.pct > 0;
      return DesktopHeroTelemetry(
        azkarCompletedCount: azkarSnap.done,
        azkarTotalCount: azkarSnap.total,
        azkarPeriodTitleKey: azkarSnap.key,
        morningAzkarDone: s.morningAzkarDone,
        eveningAzkarDone: s.eveningAzkarDone,
        todayTasbeeh: s.todayTasbeeh,
        weeklyDays: s.dailyActivity,
        weeklyPrayersDone: s.windowPrayersDone,
        weeklyExpectedPrayers: s.windowExpectedPrayers,
        currentStreak: s.currentStreak,
        khatmaProgress: useWirdFallback ? wirdSnap.pct : s.khatma.progress,
        completedAyahs: s.khatma.completedAyahs,
        currentSurahNumber: s.khatma.completedAyahs > 0 ? s.khatma.currentSurahNumber : wirdSnap.surah,
        currentAyahInSurah: s.khatma.completedAyahs > 0 ? s.khatma.currentAyahInSurah : wirdSnap.ayah,
        currentSurahNameAr: s.khatma.currentSurahNameAr,
        currentSurahNameEn: s.khatma.currentSurahNameEn,
        currentJuz: s.khatma.currentJuz,
        wirdDoneToday: s.wirdDoneToday || wirdSnap.done,
      );
    });

    return BlocBuilder<PrayerTimesCubit, PrayerTimesState>(
      builder: (context, state) {
        if (state is! PrayerTimesLoaded) return CustomSkeleton(height: 230.h, borderRadius: 20);
        final schedule = state.schedule;
        final next = schedule.nextPrayer;
        final prev = schedule.currentPrayer;
        final lang = context.locale.languageCode;
        final isAr = lang == 'ar';
        final prevLabel = prev == null ? null : '${isAr ? prev.nameAr : prev.nameEn} ${DateFormat('hh:mm a', lang).format(prev.time)}';
        final hijriOffset = di.sl.isRegistered<SettingsLocalDataSource>() ? di.sl<SettingsLocalDataSource>().getHijriDayOffset() : 0;
        final highlights = HeroDailyHighlights.fromSchedule(schedule, langCode: lang, hijriDayOffset: hijriOffset);
        final telemetry = DesktopHeroTelemetry(
          azkarCompletedCount: stats.azkarCompletedCount, azkarTotalCount: stats.azkarTotalCount,
          azkarPeriodTitleKey: stats.azkarPeriodTitleKey, morningAzkarDone: stats.morningAzkarDone,
          eveningAzkarDone: stats.eveningAzkarDone, todayTasbeeh: stats.todayTasbeeh,
          weeklyDays: stats.weeklyDays, weeklyPrayersDone: stats.weeklyPrayersDone,
          weeklyExpectedPrayers: stats.weeklyExpectedPrayers, currentStreak: stats.currentStreak,
          khatmaProgress: stats.khatmaProgress, completedAyahs: stats.completedAyahs,
          currentSurahNumber: stats.currentSurahNumber, currentAyahInSurah: stats.currentAyahInSurah,
          currentSurahNameAr: stats.currentSurahNameAr, currentSurahNameEn: stats.currentSurahNameEn,
          currentJuz: stats.currentJuz, wirdDoneToday: stats.wirdDoneToday,
          sunriseTime: highlights.sunriseTime, lastThirdTime: highlights.lastThirdTime,
        );
        final (anchorIcon, anchorLabel, anchorVal, anchorHi, anchorTap) = _resolveAnchor(context, highlights, wirdSnap);

        return KaabaAtmosphericHeroCard(
          widescreenDesktop: widescreenDesktop,
          desktopTelemetry: telemetry,
          prayers: schedule.prayers,
          location: schedule.getLocalizedLocation(lang),
          hijriDate: schedule.getHijriDate(lang),
          gregorianDate: DateFormat('d MMMM yyyy', lang).format(schedule.date),
          nextPrayerName: isAr ? next.nameAr : next.nameEn,
          nextPrayerTime: DateFormat('hh:mm a', lang).format(next.time),
          remainingTime: state.formattedRemainingTime,
          prevPrayerLabel: prevLabel,
          intervalProgress: state.intervalProgress,
          isManualLocation: state.isManualLocation,
          isRefreshingLocation: state.isRefreshingLocation,
          completedPrayersCount: completedPrayersCount,
          salawatCount: salawatCount,
          smartAnchorIcon: anchorIcon, smartAnchorLabel: anchorLabel,
          smartAnchorValue: anchorVal, smartAnchorHighlight: anchorHi,
          todayOccasionLabel: highlights.occasionLabel,
          onLocationTap: () => handleHomeLocationTap(context),
          onDateTap: () => _openHijriCalendar(context),
          onWorshipTap: () => _openWorshipStats(context),
          onAzkarTap: onOpenAzkarTab,
          onSalawatTap: () => context.read<DailySalawatCubit>().increment(),
          onSmartAnchorTap: anchorTap,
          onQuranTap: () => Navigator.pushNamed(context, Routes.quranReader, arguments: {'surahNumber': telemetry.currentSurahNumber, 'initialAyah': telemetry.currentAyahInSurah}),
        );
      },
    );
  }

  Future<void> _openHijriCalendar(BuildContext context) async {
    await Navigator.pushNamed(context, Routes.hijriCalendar);
    if (!context.mounted) return;
    context.read<PrayerTimesCubit>().loadPrayerTimes();
    context.read<SeasonalCubit>().refresh();
  }

  Future<void> _openWorshipStats(BuildContext context) async {
    if (widescreenDesktop && onOpenWorshipTab != null) {
      onOpenWorshipTab!();
      return;
    }
    await Navigator.pushNamed(context, Routes.worshipStats);
    if (context.mounted) {
      context.read<WorshipCheckinCubit>().loadToday();
      context.read<WorshipStatsCubit>().loadDashboard(windowDays: 7);
    }
  }

  (IconData, String, String, bool, VoidCallback?) _resolveAnchor(
    BuildContext context, HeroDailyHighlights h, ({bool done, int count, int surah, int ayah, double pct}) wird,
  ) => switch (h.smartAnchorKind) {
    HeroSmartAnchorKind.sunrise => (Icons.wb_twilight_rounded, 'hero_sunrise_label'.tr(), h.sunriseTime, false, null),
    HeroSmartAnchorKind.lastThird => (Icons.nights_stay_rounded, 'hero_last_third_label'.tr(), h.lastThirdTime, false, null),
    HeroSmartAnchorKind.dailyWird => (
      wird.done ? Icons.check_circle_rounded : FlutterIslamicIcons.solidQuran2,
      'hero_wird_today_label'.tr(),
      wird.done ? 'hero_wird_done_value'.tr() : 'worship_khatma_ayahs_value'.tr(namedArgs: {'count': '${wird.count}'}),
      wird.done,
      () => Navigator.pushNamed(context, Routes.quranReader, arguments: {'surahNumber': wird.surah, 'initialAyah': wird.ayah}),
    ),
  };
}
