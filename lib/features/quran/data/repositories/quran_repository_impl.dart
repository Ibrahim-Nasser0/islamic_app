import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failure.dart';
import '../../domain/entities/juz_info.dart';
import '../../domain/entities/quran_bookmark.dart';
import '../../domain/entities/surah_info.dart';
import '../../domain/repositories/quran_repository.dart';
import '../datasources/quran_local_data_source.dart';

/// Concrete [QuranRepository] wrapping persistence operations in explicit [Failure] results.
class QuranRepositoryImpl implements QuranRepository {
  final QuranLocalDataSource localDataSource;

  QuranRepositoryImpl({required this.localDataSource});

  Future<Either<Failure, T>> _guard<T>(
    String op,
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
    } on AppException catch (e, stackTrace) {
      debugPrint('[QuranRepository] $op failed: ${e.message}\n$stackTrace');
      return Left(CacheFailure(e.message, message: e.message));
    } catch (e, stackTrace) {
      debugPrint('[QuranRepository] $op unexpected error: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  List<SurahInfo> getSurahs() => localDataSource.getSurahs();

  @override
  List<JuzInfo> getAjzaa() => localDataSource.getAjzaa();

  @override
  Future<Either<Failure, QuranBookmark?>> getLastRead() =>
      _guard('getLastRead', localDataSource.getLastRead);

  @override
  Future<Either<Failure, void>> saveLastRead(QuranBookmark bookmark) =>
      _guard('saveLastRead', () => localDataSource.saveLastRead(bookmark));

  @override
  Future<Either<Failure, List<QuranBookmark>>> getBookmarks() =>
      _guard('getBookmarks', localDataSource.getBookmarks);

  @override
  Future<Either<Failure, void>> toggleBookmark(QuranBookmark bookmark) =>
      _guard('toggleBookmark', () => localDataSource.toggleBookmark(bookmark));

  @override
  Future<Either<Failure, double>> getFontSize() =>
      _guard('getFontSize', localDataSource.getFontSize);

  @override
  Future<Either<Failure, void>> saveFontSize(double size) =>
      _guard('saveFontSize($size)', () => localDataSource.saveFontSize(size));
}
