import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:islamic_app/core/errors/failure.dart';

import '../../domain/entities/azkar_category.dart';
import '../../domain/repositories/azkar_repository.dart';
import '../datasources/azkar_local_data_source.dart';

/// Concrete [AzkarRepository] mapping storage exceptions to typed [Failure]s.
class AzkarRepositoryImpl implements AzkarRepository {
  final AzkarLocalDataSource localDataSource;

  AzkarRepositoryImpl({required this.localDataSource});

  Future<Either<Failure, T>> _guard<T>(
    String op,
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
    } catch (e, stackTrace) {
      debugPrint('[AzkarRepository] $op failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<AzkarCategory>>> getCategories() =>
      _guard('getCategories', localDataSource.getCategories);

  @override
  Future<Either<Failure, AzkarCategory>> getCategoryById(String id) =>
      _guard('getCategoryById($id)', () => localDataSource.getCategoryById(id));

  @override
  Future<Either<Failure, void>> updateDhikrCount(
    String categoryId,
    String dhikrId,
    int remaining,
  ) =>
      _guard(
        'updateDhikrCount($categoryId/$dhikrId)',
        () => localDataSource.updateDhikrCount(categoryId, dhikrId, remaining),
      );

  @override
  Future<Either<Failure, void>> resetCategory(String categoryId) =>
      _guard('resetCategory($categoryId)', () => localDataSource.resetCategory(categoryId));
}
