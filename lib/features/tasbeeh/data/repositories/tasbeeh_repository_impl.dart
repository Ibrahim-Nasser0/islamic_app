import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/repositories/tasbeeh_repository.dart';
import '../datasources/tasbeeh_local_data_source.dart';

/// Concrete [TasbeehRepository] wrapping local persistence with [Failure] mapping.
class TasbeehRepositoryImpl implements TasbeehRepository {
  final TasbeehLocalDataSource localDataSource;

  TasbeehRepositoryImpl({required this.localDataSource});

  @override
  Either<Failure, TasbeehSnapshot> loadSnapshot({DateTime? now}) {
    try {
      return Right(localDataSource.loadSnapshot(now: now));
    } catch (e, stackTrace) {
      debugPrint('[TasbeehRepository] loadSnapshot failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveSnapshot(
    TasbeehSnapshot snapshot, {
    DateTime? now,
  }) async {
    try {
      await localDataSource.saveSnapshot(snapshot, now: now);
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[TasbeehRepository] saveSnapshot failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }
}
