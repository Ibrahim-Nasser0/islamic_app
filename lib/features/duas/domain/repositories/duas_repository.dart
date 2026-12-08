import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/dua_item.dart';

abstract class DuasRepository {
  Future<Either<Failure, List<DuaItem>>> getAllDuas();
  Future<Either<Failure, Set<String>>> getFavoriteIds();
  Future<Either<Failure, bool>> toggleFavorite(String duaId);
}
