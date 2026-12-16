import 'package:get_it/get_it.dart';

import '../../../features/home/data/datasources/hijri_date_helper.dart';
import '../../../features/notifications/data/datasources/windows_prayer_entry_reader.dart';
import '../../../features/quran/presentation/cubit/daily_wird_cubit.dart';
import '../../../features/settings/data/datasources/settings_local_data_source.dart';

/// Seasonal status strip & Daily Quran Wird Tab snapshot for the Dynamic Island.
class IslandWirdAndSeasonalSnapshot {
  final String seasonalBanner;
  final String wirdTitle;
  final String wirdText;
  final bool wirdDone;
  final String wirdActionLabel;

  const IslandWirdAndSeasonalSnapshot({
    this.seasonalBanner = '',
    this.wirdTitle = '',
    this.wirdText = '',
    this.wirdDone = false,
    this.wirdActionLabel = '',
  });
}

/// Computes Ramadan Iftar/Imsak or Friday live banners & multi-verse Daily Wird Tab data.
class WindowsIslandSeasonalHelper {
  const WindowsIslandSeasonalHelper._();

  static IslandWirdAndSeasonalSnapshot build(
    GetIt sl, {
    required List<Map<String, dynamic>> prayerEntries,
    required DateTime now,
    required bool isAr,
  }) {
    final banner = buildSeasonalBanner(
      sl,
      prayerEntries: prayerEntries,
      now: now,
      isAr: isAr,
    );

    if (!sl.isRegistered<DailyWirdCubit>()) {
      return IslandWirdAndSeasonalSnapshot(seasonalBanner: banner);
    }
    final cubit = sl<DailyWirdCubit>();
    final slice = cubit.state.slice;
    if (slice == null || slice.verses.isEmpty) {
      return IslandWirdAndSeasonalSnapshot(
        seasonalBanner: banner,
        wirdTitle: isAr ? 'الوِرد اليومي' : 'Daily Wird',
        wirdText: isAr ? 'افتح نُورَك لتحميل وِردك اليومي' : 'Open Noorak to load your Daily Wird',
        wirdActionLabel: isAr ? 'فتح نُورَك' : 'Open Noorak',
      );
    }

    final first = slice.verses.first;
    final surah = isAr ? first.surahNameAr : first.surahNameEn;
    final combinedVerses = slice.verses
        .map((v) => '${v.arabicText} ﴿${v.ayahNumber}﴾')
        .join('  ');
    final done = cubit.state.isCompletedForCurrentBatch;

    return IslandWirdAndSeasonalSnapshot(
      seasonalBanner: banner,
      wirdTitle: isAr
          ? 'سورة $surah (${first.ayahNumber}–${slice.verses.last.ayahNumber})'
          : '$surah (${first.ayahNumber}–${slice.verses.last.ayahNumber})',
      wirdText: combinedVerses,
      wirdDone: done,
      wirdActionLabel: done
          ? (isAr ? 'أُنجز اليوم ✓' : 'Completed ✓')
          : (isAr ? 'أتممت الوِرد ✓' : 'Mark Read ✓'),
    );
  }

  static String buildSeasonalBanner(
    GetIt sl, {
    required List<Map<String, dynamic>> prayerEntries,
    required DateTime now,
    required bool isAr,
  }) {
    final offset = sl.isRegistered<SettingsLocalDataSource>()
        ? sl<SettingsLocalDataSource>().getHijriDayOffset()
        : 0;
    final hijri = HijriDateHelper.getHijriDate(now, dayOffset: offset);

    if (hijri.month == 9) {
      final fajr = _findPrayerTime(prayerEntries, 'fajr', now);
      final maghrib = _findPrayerTime(prayerEntries, 'maghrib', now);
      if (fajr != null) {
        final imsak = fajr.subtract(const Duration(minutes: 10));
        if (now.isBefore(imsak) && imsak.difference(now).inMinutes <= 90) {
          final m = imsak.difference(now).inMinutes;
          return isAr ? '🌙 الإمساك خلال $m د' : '🌙 Imsak in ${m}m';
        }
      }
      if (maghrib != null && now.isBefore(maghrib) && (fajr == null || !now.isBefore(fajr))) {
        final d = maghrib.difference(now);
        final hh = d.inHours.toString().padLeft(2, '0');
        final mm = (d.inMinutes % 60).toString().padLeft(2, '0');
        return isAr ? '🌙 الإفطار بعد $hh:$mm' : '🌙 Iftar in $hh:$mm';
      }
    }

    if (now.weekday == DateTime.friday && now.hour < 18) {
      return isAr ? '🕌 الجمعة • سورة الكهف' : '🕌 Friday • Al-Kahf';
    }
    return '';
  }

  static DateTime? _findPrayerTime(
    List<Map<String, dynamic>> entries,
    String key,
    DateTime now,
  ) {
    for (final e in entries) {
      if (e['prayerKey']?.toString() != key) continue;
      final ms = WindowsPrayerEntryReader.epochMillis(e);
      if (ms <= 0) continue;
      final t = DateTime.fromMillisecondsSinceEpoch(ms);
      if (t.year == now.year && t.month == now.month && t.day == now.day) {
        return t;
      }
    }
    return null;
  }
}
