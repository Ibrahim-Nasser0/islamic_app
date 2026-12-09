import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

/// Domain contract for reading and persisting the Hijri crescent day offset.
abstract class HijriCalendarRepository {
  Either<Failure, int> getHijriDayOffset();
  Future<Either<Failure, void>> setHijriDayOffset(int offset);
}
