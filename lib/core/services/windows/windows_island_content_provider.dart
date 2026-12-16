import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../../features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../features/azkar/presentation/cubit/timed_azkar_state.dart';
import '../../../features/hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../features/home/domain/entities/prayer_time_entry.dart';
import '../../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../../features/notifications/data/datasources/windows_island_compact_payload.dart';
import '../../../features/notifications/data/datasources/windows_island_spiritual_helper.dart';
import '../../../features/notifications/data/datasources/windows_live_hud_snapshot.dart';
import '../../../features/quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../features/seasonal/presentation/cubit/eid_audio_cubit.dart';
import '../../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import 'windows_desktop_cubit.dart';
import 'windows_island_focus_service.dart';
import 'windows_island_seasonal_helper.dart';
import 'windows_island_tasbeeh_helper.dart';

/// Builds live Azkar, Tasbeeh, Focus, Seasonal, Audio, Hadith, & Wird content for Dynamic Island.
class WindowsIslandContentProvider {
  const WindowsIslandContentProvider._();

  static IslandAzkarSnapshot? buildAzkarSnapshot(
    GetIt sl, {
    required bool isAr,
  }) {
    if (!sl.isRegistered<TimedAzkarCubit>()) return null;
    try {
      final cubit = sl<TimedAzkarCubit>();
      final state = cubit.state;
      if (state.category == null) {
        unawaited(cubit.ensureLoaded());
        return null;
      }
      final active = state.activeDhikr;
      if (active == null) return null;

      final items = state.category!.items;
      final completed = items.where((i) => i.isCompleted).length;
      final total = items.length;
      final periodName = _periodTitle(state.selectedPeriod, isAr: isAr);

      return IslandAzkarSnapshot(
        header: '$periodName • ${completed + 1}/$total',
        text: active.arabicText,
        compactSnippet: '$periodName: ${active.arabicText}',
        actionLabel: isAr
            ? '✓ تسبيح (${active.remainingCount})'
            : '✓ Count (${active.remainingCount})',
        progress: total > 0 ? (completed / total).clamp(0.0, 1.0) : 0.0,
      );
    } catch (e) {
      debugPrint('[WindowsIslandContentProvider] Azkar snapshot error: $e');
      return null;
    }
  }

  static Future<IslandSpiritualCard?> buildSpiritualCard(
    GetIt sl, {
    required bool preferHadith,
    required bool isAr,
  }) async {
    try {
      if (preferHadith && sl.isRegistered<DailyHadithCubit>()) {
        final cubit = sl<DailyHadithCubit>();
        await cubit.loadDailyHadith();
        final entry = cubit.state.entry;
        if (entry != null) {
          return IslandSpiritualCard(
            alertType: 'hadith',
            title: isAr ? 'حديث شريف' : 'Prophetic Hadith',
            subtitle: entry.hadith.arabicText,
            primaryAction: 'hadith_next',
            primaryLabel: isAr ? 'حديث آخر' : 'Another',
            secondaryAction: 'open_app',
            secondaryLabel: isAr ? 'فتح نُورَك' : 'Open Noorak',
          );
        }
      }

      if (sl.isRegistered<DailyWirdCubit>()) {
        final cubit = sl<DailyWirdCubit>();
        if (cubit.state.slice == null) await cubit.loadWird();
        final slice = cubit.state.slice;
        if (slice != null && slice.verses.isNotEmpty) {
          final verse = slice.verses.first;
          final surah = isAr ? verse.surahNameAr : verse.surahNameEn;
          final done = cubit.state.isCompletedForCurrentBatch;
          return IslandSpiritualCard(
            alertType: 'wird',
            title: isAr
                ? 'الوِرد القرآني • سورة $surah (${verse.ayahNumber})'
                : 'Daily Wird • $surah (${verse.ayahNumber})',
            subtitle: verse.arabicText,
            primaryAction: done ? 'open_app' : 'wird_mark_done',
            primaryLabel: done
                ? (isAr ? 'فتح نُورَك' : 'Open Noorak')
                : (isAr ? 'تمت القراءة ✓' : 'Mark Read ✓'),
            secondaryAction: 'dismiss_spotlight',
            secondaryLabel: isAr ? 'إخفاء' : 'Dismiss',
          );
        }
      }
    } catch (e) {
      debugPrint('[WindowsIslandContentProvider] Spiritual card error: $e');
    }
    return null;
  }

  static WindowsIslandCompactExtras buildCompactExtras(
    GetIt sl, {
    required List<Map<String, dynamic>> prayerEntries,
    required bool isAr,
  }) {
    final now = DateTime.now();
    final completedToday = sl.isRegistered<WorshipCheckinCubit>()
        ? sl<WorshipCheckinCubit>().state
        : const <PrayerType>{};
    final live = WindowsLiveHudSnapshot.compute(
      entries: prayerEntries,
      now: now,
      isAr: isAr,
      completedToday: completedToday,
    );
    final focus = sl.isRegistered<WindowsIslandFocusService>()
        ? sl<WindowsIslandFocusService>().snapshot(isAr: isAr, nextPrayerName: live.nextPrayerName)
        : const IslandFocusSnapshot();
    final tasbeeh = sl.isRegistered<WindowsIslandTasbeehHelper>()
        ? sl<WindowsIslandTasbeehHelper>().snapshot(isAr: isAr)
        : const IslandTasbeehSnapshot();
    final seasonal = WindowsIslandSeasonalHelper.build(
      sl,
      prayerEntries: prayerEntries,
      now: now,
      isAr: isAr,
    );
    final adhanAudio = sl.isRegistered<WindowsAlarmRuntime>() && sl<WindowsAlarmRuntime>().isAudioPlaying;
    final eidAudio = EidAudioCubit.globalIsPlaying.value;
    final audioTitle = adhanAudio
        ? (isAr ? 'الأذان يصدح الآن' : 'Adhan Playing')
        : (eidAudio ? (isAr ? 'تكبيرات العيد' : 'Eid Takbeerat') : '');

    var hadithText = '';
    if (sl.isRegistered<DailyHadithCubit>()) {
      final hCubit = sl<DailyHadithCubit>();
      if (hCubit.state.entry == null) unawaited(hCubit.loadDailyHadith());
      hadithText = hCubit.state.entry?.hadith.arabicText ?? '';
    }
    final cadenceMin = sl.isRegistered<WindowsDesktopCubit>()
        ? sl<WindowsDesktopCubit>().state.islandSpotlightIntervalMinutes
        : 30;
    final preferHadith = hadithText.isNotEmpty &&
        ((now.millisecondsSinceEpoch ~/ (cadenceMin.clamp(5, 240) * 60000)).isOdd ||
            seasonal.wirdDone);

    return WindowsIslandCompactExtras(
      azkarSkipLabel: isAr ? 'إتمام الذكر' : 'Finish Dhikr',
      preAdhanActive: live.preAdhanActive,
      preAdhanLabel: live.preAdhanLabel,
      prayerGraceActive: live.prayerGraceActive,
      prayerGraceTitle: live.prayerGraceTitle,
      prayerGraceActionLabel: live.prayerGraceActionLabel,
      graceDateKey: live.graceDateKey,
      gracePrayerKey: live.gracePrayerKey,
      focusActive: focus.focusActive,
      focusLabel: focus.focusLabel,
      focusProgress: focus.focusProgress,
      focusBtnLabel: focus.focusButtonLabel,
      dndActive: focus.dndActive,
      dndLabel: focus.dndLabel,
      seasonalBanner: seasonal.seasonalBanner,
      tasbeehFormula: tasbeeh.formula,
      tasbeehCountText: tasbeeh.countText,
      tasbeehProgress: tasbeeh.progress,
      tasbeehActionLabel: tasbeeh.actionLabel,
      wirdTitle: seasonal.wirdTitle,
      wirdText: seasonal.wirdText,
      wirdDone: seasonal.wirdDone,
      wirdActionLabel: seasonal.wirdActionLabel,
      hadithTitle: isAr ? 'حديث اليوم الشريف' : 'Prophetic Hadith',
      hadithText: hadithText,
      hadithActionLabel: isAr ? 'حديث آخر ↻' : 'Another ↻',
      preferHadithInStream: preferHadith,
      audioPlaying: adhanAudio || eidAudio,
      audioTitle: audioTitle,
    );
  }

  static String _periodTitle(AzkarTimePeriod period, {required bool isAr}) {
    return switch (period) {
      AzkarTimePeriod.wakingUp => isAr ? 'أذكار الاستيقاظ' : 'Waking Azkar',
      AzkarTimePeriod.morning => isAr ? 'أذكار الصباح' : 'Morning Azkar',
      AzkarTimePeriod.evening => isAr ? 'أذكار المساء' : 'Evening Azkar',
      AzkarTimePeriod.sleep => isAr ? 'أذكار النوم' : 'Sleep Azkar',
    };
  }
}
