// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'worship_stats_dao.dart';

// ignore_for_file: type=lint
mixin _$WorshipStatsDaoMixin on DatabaseAccessor<AppDatabase> {
  $PrayerDailyLogsTable get prayerDailyLogs => attachedDatabase.prayerDailyLogs;
  $TasbeehDailyLogsTable get tasbeehDailyLogs =>
      attachedDatabase.tasbeehDailyLogs;
  $QuranReadingStatesTable get quranReadingStates =>
      attachedDatabase.quranReadingStates;
  WorshipStatsDaoManager get managers => WorshipStatsDaoManager(this);
}

class WorshipStatsDaoManager {
  final _$WorshipStatsDaoMixin _db;
  WorshipStatsDaoManager(this._db);
  $$PrayerDailyLogsTableTableManager get prayerDailyLogs =>
      $$PrayerDailyLogsTableTableManager(
        _db.attachedDatabase,
        _db.prayerDailyLogs,
      );
  $$TasbeehDailyLogsTableTableManager get tasbeehDailyLogs =>
      $$TasbeehDailyLogsTableTableManager(
        _db.attachedDatabase,
        _db.tasbeehDailyLogs,
      );
  $$QuranReadingStatesTableTableManager get quranReadingStates =>
      $$QuranReadingStatesTableTableManager(
        _db.attachedDatabase,
        _db.quranReadingStates,
      );
}
