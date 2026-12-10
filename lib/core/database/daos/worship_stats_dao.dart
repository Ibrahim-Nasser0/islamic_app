import 'package:drift/drift.dart';

import '../../../features/home/domain/entities/prayer_time_entry.dart';
import '../app_database.dart';
import '../tables/quran_tables.dart';
import '../tables/tasbeeh_tables.dart';
import '../tables/worship_tables.dart';

part 'worship_stats_dao.g.dart';

@DriftAccessor(tables: [PrayerDailyLogs, TasbeehDailyLogs, QuranReadingStates])
class WorshipStatsDao extends DatabaseAccessor<AppDatabase>
    with _$WorshipStatsDaoMixin {
  WorshipStatsDao(super.db);

  Future<PrayerDailyLog?> getPrayerLogForDate(String dateKey) =>
      (select(prayerDailyLogs)..where((t) => t.dateKey.equals(dateKey)))
          .getSingleOrNull();

  Stream<PrayerDailyLog?> watchPrayerLogForDate(String dateKey) =>
      (select(prayerDailyLogs)..where((t) => t.dateKey.equals(dateKey)))
          .watchSingleOrNull();

  Future<bool> togglePrayer(String dateKey, PrayerType type) async {
    if (type == PrayerType.sunrise) return false;
    return transaction(() async {
      final row = await getPrayerLogForDate(dateKey);
      final current = switch (type) {
        PrayerType.fajr => row?.fajrDone ?? false,
        PrayerType.dhuhr => row?.dhuhrDone ?? false,
        PrayerType.asr => row?.asrDone ?? false,
        PrayerType.maghrib => row?.maghribDone ?? false,
        PrayerType.isha => row?.ishaDone ?? false,
        PrayerType.sunrise => false,
      };
      final next = !current;
      await into(prayerDailyLogs).insertOnConflictUpdate(
        PrayerDailyLogsCompanion(
          dateKey: Value(dateKey),
          fajrDone: Value(type == PrayerType.fajr ? next : (row?.fajrDone ?? false)),
          dhuhrDone: Value(type == PrayerType.dhuhr ? next : (row?.dhuhrDone ?? false)),
          asrDone: Value(type == PrayerType.asr ? next : (row?.asrDone ?? false)),
          maghribDone:
              Value(type == PrayerType.maghrib ? next : (row?.maghribDone ?? false)),
          ishaDone: Value(type == PrayerType.isha ? next : (row?.ishaDone ?? false)),
          azkarMorningDone: Value(row?.azkarMorningDone ?? false),
          azkarEveningDone: Value(row?.azkarEveningDone ?? false),
          sunnahFasting: Value(row?.sunnahFasting ?? false),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return next;
    });
  }

  /// Idempotently sets [type] done state for [dateKey] without toggling/unchecking accidentally.
  Future<void> setPrayerDone(
    String dateKey,
    PrayerType type,
    bool done,
  ) async {
    if (type == PrayerType.sunrise) return;
    await transaction(() async {
      final row = await getPrayerLogForDate(dateKey);
      await into(prayerDailyLogs).insertOnConflictUpdate(
        PrayerDailyLogsCompanion(
          dateKey: Value(dateKey),
          fajrDone: Value(type == PrayerType.fajr ? done : (row?.fajrDone ?? false)),
          dhuhrDone: Value(type == PrayerType.dhuhr ? done : (row?.dhuhrDone ?? false)),
          asrDone: Value(type == PrayerType.asr ? done : (row?.asrDone ?? false)),
          maghribDone: Value(type == PrayerType.maghrib ? done : (row?.maghribDone ?? false)),
          ishaDone: Value(type == PrayerType.isha ? done : (row?.ishaDone ?? false)),
          azkarMorningDone: Value(row?.azkarMorningDone ?? false),
          azkarEveningDone: Value(row?.azkarEveningDone ?? false),
          sunnahFasting: Value(row?.sunnahFasting ?? false),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> markAzkarDone(String dateKey, {required String categoryId}) async {
    if (categoryId != 'morning' && categoryId != 'evening') return;
    await transaction(() async {
      final row = await getPrayerLogForDate(dateKey);
      await into(prayerDailyLogs).insertOnConflictUpdate(
        PrayerDailyLogsCompanion(
          dateKey: Value(dateKey),
          fajrDone: Value(row?.fajrDone ?? false),
          dhuhrDone: Value(row?.dhuhrDone ?? false),
          asrDone: Value(row?.asrDone ?? false),
          maghribDone: Value(row?.maghribDone ?? false),
          ishaDone: Value(row?.ishaDone ?? false),
          azkarMorningDone: Value(
            categoryId == 'morning' ? true : (row?.azkarMorningDone ?? false),
          ),
          azkarEveningDone: Value(
            categoryId == 'evening' ? true : (row?.azkarEveningDone ?? false),
          ),
          sunnahFasting: Value(row?.sunnahFasting ?? false),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  Future<bool> toggleFasting(String dateKey) async {
    return transaction(() async {
      final row = await getPrayerLogForDate(dateKey);
      final next = !(row?.sunnahFasting ?? false);
      await into(prayerDailyLogs).insertOnConflictUpdate(
        PrayerDailyLogsCompanion(
          dateKey: Value(dateKey),
          fajrDone: Value(row?.fajrDone ?? false),
          dhuhrDone: Value(row?.dhuhrDone ?? false),
          asrDone: Value(row?.asrDone ?? false),
          maghribDone: Value(row?.maghribDone ?? false),
          ishaDone: Value(row?.ishaDone ?? false),
          azkarMorningDone: Value(row?.azkarMorningDone ?? false),
          azkarEveningDone: Value(row?.azkarEveningDone ?? false),
          sunnahFasting: Value(next),
          updatedAt: Value(DateTime.now()),
        ),
      );
      return next;
    });
  }

  Future<List<PrayerDailyLog>> getRecentPrayerLogs({int limit = 90}) =>
      (select(prayerDailyLogs)
            ..orderBy([(t) => OrderingTerm.desc(t.dateKey)])
            ..limit(limit))
          .get();

  Future<List<TasbeehDailyLog>> getRecentTasbeehLogs({int limit = 90}) =>
      (select(tasbeehDailyLogs)
            ..orderBy([(t) => OrderingTerm.desc(t.dateKey)])
            ..limit(limit))
          .get();

  Future<QuranReadingState?> getReadingState() =>
      (select(quranReadingStates)..where((t) => t.id.equals(1)))
          .getSingleOrNull();
}
