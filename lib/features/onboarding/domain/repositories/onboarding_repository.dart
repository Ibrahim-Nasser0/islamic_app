import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';

/// Domain contract for Onboarding completion state.
abstract class OnboardingRepository {
  Future<Either<Failure, void>> completeOnboarding();
}
