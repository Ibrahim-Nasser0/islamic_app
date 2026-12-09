import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/tasbeeh_snapshot.dart';

/// Domain contract for loading and persisting Smart Tasbeeh and Daily Wird state.
abstract class TasbeehRepository {
  Either<Failure, TasbeehSnapshot> loadSnapshot({DateTime? now});
  Future<Either<Failure, void>> saveSnapshot(
    TasbeehSnapshot snapshot, {
    DateTime? now,
  });
}
