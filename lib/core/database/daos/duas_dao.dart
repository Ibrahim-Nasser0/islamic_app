import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/duas_tables.dart';

part 'duas_dao.g.dart';

@DriftAccessor(tables: [FavoriteDuas])
class DuasDao extends DatabaseAccessor<AppDatabase> with _$DuasDaoMixin {
  DuasDao(super.db);

  Future<Set<String>> getFavoriteIds() async {
    final rows = await select(favoriteDuas).get();
    return rows.map((r) => r.duaId).toSet();
  }

  Stream<Set<String>> watchFavoriteIds() {
    return select(favoriteDuas)
        .watch()
        .map((rows) => rows.map((r) => r.duaId).toSet());
  }

  Future<bool> toggleFavorite(String duaId) async {
    final existing = await (select(favoriteDuas)
          ..where((t) => t.duaId.equals(duaId)))
        .getSingleOrNull();
    if (existing != null) {
      await (delete(favoriteDuas)..where((t) => t.duaId.equals(duaId))).go();
      return false;
    }
    await into(favoriteDuas).insert(
      FavoriteDuasCompanion(
        duaId: Value(duaId),
        createdAt: Value(DateTime.now()),
      ),
    );
    return true;
  }
}
