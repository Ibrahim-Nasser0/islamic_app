import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../domain/repositories/hijri_calendar_repository.dart';

/// Concrete [HijriCalendarRepository] backed by local preferences storage.
class HijriCalendarRepositoryImpl implements HijriCalendarRepository {
  final SettingsLocalDataSource _settingsDs;

  HijriCalendarRepositoryImpl({required SettingsLocalDataSource settingsDs})
      : _settingsDs = settingsDs;

  @override
  Either<Failure, int> getHijriDayOffset() {
    try {
      return Right(_settingsDs.getHijriDayOffset());
    } catch (e, stackTrace) {
      debugPrint('[HijriCalendarRepo] getHijriDayOffset failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setHijriDayOffset(int offset) async {
    try {
      await _settingsDs.setHijriDayOffset(offset);
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[HijriCalendarRepo] setHijriDayOffset failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }
}
