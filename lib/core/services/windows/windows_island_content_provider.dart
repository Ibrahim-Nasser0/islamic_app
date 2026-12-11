import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

import '../../../features/azkar/presentation/cubit/timed_azkar_cubit.dart';
import '../../../features/azkar/presentation/cubit/timed_azkar_state.dart';
import '../../../features/hadith/presentation/cubit/daily_hadith_cubit.dart';
import '../../../features/notifications/data/datasources/windows_island_spiritual_helper.dart';
import '../../../features/quran/presentation/cubit/daily_wird_cubit.dart';

/// Builds live Azkar, Hadith, and Daily Wird content for the Windows Dynamic Island.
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

  static String _periodTitle(AzkarTimePeriod period, {required bool isAr}) {
    return switch (period) {
      AzkarTimePeriod.wakingUp => isAr ? 'أذكار الاستيقاظ' : 'Waking Azkar',
      AzkarTimePeriod.morning => isAr ? 'أذكار الصباح' : 'Morning Azkar',
      AzkarTimePeriod.evening => isAr ? 'أذكار المساء' : 'Evening Azkar',
      AzkarTimePeriod.sleep => isAr ? 'أذكار النوم' : 'Sleep Azkar',
    };
  }
}
