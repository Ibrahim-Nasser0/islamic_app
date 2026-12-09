// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'duas_dao.dart';

// ignore_for_file: type=lint
mixin _$DuasDaoMixin on DatabaseAccessor<AppDatabase> {
  $FavoriteDuasTable get favoriteDuas => attachedDatabase.favoriteDuas;
  DuasDaoManager get managers => DuasDaoManager(this);
}

class DuasDaoManager {
  final _$DuasDaoMixin _db;
  DuasDaoManager(this._db);
  $$FavoriteDuasTableTableManager get favoriteDuas =>
      $$FavoriteDuasTableTableManager(_db.attachedDatabase, _db.favoriteDuas);
}
