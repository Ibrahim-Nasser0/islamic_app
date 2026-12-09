import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/dua_item.dart';
import '../../domain/repositories/duas_repository.dart';
import '../datasources/duas_local_data_source.dart';

class DuasRepositoryImpl implements DuasRepository {
  final DuasLocalDataSource _localDataSource;

  DuasRepositoryImpl({required DuasLocalDataSource localDataSource})
      : _localDataSource = localDataSource;

  @override
  Future<Either<Failure, List<DuaItem>>> getAllDuas() async {
    try {
      final list = await _localDataSource.loadCatalog();
      return Right(list);
    } catch (e, stackTrace) {
      debugPrint('[DuasRepositoryImpl] getAllDuas error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to load duas library'));
    }
  }

  @override
  Future<Either<Failure, Set<String>>> getFavoriteIds() async {
    try {
      final ids = await _localDataSource.getFavoriteIds();
      return Right(ids);
    } catch (e, stackTrace) {
      debugPrint('[DuasRepositoryImpl] getFavoriteIds error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to load favorite duas'));
    }
  }

  @override
  Future<Either<Failure, bool>> toggleFavorite(String duaId) async {
    try {
      final isNowFav = await _localDataSource.toggleFavorite(duaId);
      return Right(isNowFav);
    } catch (e, stackTrace) {
      debugPrint('[DuasRepositoryImpl] toggleFavorite error: $e\n$stackTrace');
      return const Left(CacheFailure('Failed to update favorite dua'));
    }
  }
}
