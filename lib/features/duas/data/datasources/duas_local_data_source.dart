import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../../core/database/daos/duas_dao.dart';
import '../../domain/entities/dua_item.dart';

abstract class DuasLocalDataSource {
  Future<List<DuaItem>> loadCatalog();
  Future<Set<String>> getFavoriteIds();
  Future<bool> toggleFavorite(String duaId);
}

class DuasLocalDataSourceImpl implements DuasLocalDataSource {
  static const String _catalogPath = 'assets/duas/duas_catalog.json';

  final DuasDao? _duasDao;
  final AssetBundle? _assetBundle;
  final Set<String> _memoryFavorites = {};

  DuasLocalDataSourceImpl({
    DuasDao? duasDao,
    AssetBundle? assetBundle,
  })  : _duasDao = duasDao,
        _assetBundle = assetBundle;

  @override
  Future<List<DuaItem>> loadCatalog() async {
    final bundle = _assetBundle ?? rootBundle;
    final raw = await bundle.loadString(_catalogPath);
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map(DuaItem.fromJson)
        .toList();
  }

  @override
  Future<Set<String>> getFavoriteIds() async {
    final dao = _duasDao;
    if (dao != null) {
      return dao.getFavoriteIds();
    }
    debugPrint('[DuasLocalDataSource] DuasDao unavailable; using memory set');
    return Set<String>.from(_memoryFavorites);
  }

  @override
  Future<bool> toggleFavorite(String duaId) async {
    final dao = _duasDao;
    if (dao != null) {
      return dao.toggleFavorite(duaId);
    }
    if (_memoryFavorites.contains(duaId)) {
      _memoryFavorites.remove(duaId);
      return false;
    }
    _memoryFavorites.add(duaId);
    return true;
  }
}
