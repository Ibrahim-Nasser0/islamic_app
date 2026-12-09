import 'package:drift/drift.dart';

/// Daily prayer, morning/evening Azkar & fasting log keyed by yyyy-MM-dd.
class PrayerDailyLogs extends Table {
  TextColumn get dateKey => text()();
  BoolColumn get fajrDone => boolean().withDefault(const Constant(false))();
  BoolColumn get dhuhrDone => boolean().withDefault(const Constant(false))();
  BoolColumn get asrDone => boolean().withDefault(const Constant(false))();
  BoolColumn get maghribDone => boolean().withDefault(const Constant(false))();
  BoolColumn get ishaDone => boolean().withDefault(const Constant(false))();
  BoolColumn get azkarMorningDone =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get azkarEveningDone =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get sunnahFasting =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {dateKey};
}
