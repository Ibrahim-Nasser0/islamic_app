import 'package:drift/drift.dart';

/// Persisted favorite Dua IDs stored locally in SQLite.
class FavoriteDuas extends Table {
  TextColumn get duaId => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {duaId};
}
