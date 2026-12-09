import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../domain/repositories/onboarding_repository.dart';

/// Concrete [OnboardingRepository] persisting completion in settings storage.
class OnboardingRepositoryImpl implements OnboardingRepository {
  final SettingsLocalDataSource _settingsDs;

  OnboardingRepositoryImpl({required SettingsLocalDataSource settingsDs})
      : _settingsDs = settingsDs;

  @override
  Future<Either<Failure, void>> completeOnboarding() async {
    try {
      await _settingsDs.setOnboardingCompleted();
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[OnboardingRepo] completeOnboarding failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }
}
