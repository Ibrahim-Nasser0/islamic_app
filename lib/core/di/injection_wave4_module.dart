import 'package:get_it/get_it.dart';

import '../../features/onboarding/data/repositories/onboarding_repository_impl.dart';
import '../../features/onboarding/domain/repositories/onboarding_repository.dart';
import '../../features/onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../features/splash/splash_route_resolver.dart';

/// Modular DI registrations for Wave 4 features (`onboarding`, `splash`).
void registerWave4Module(GetIt sl) {
  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepositoryImpl(settingsDs: sl()),
  );
  sl.registerFactory(() => OnboardingCubit(repository: sl()));

  sl.registerFactory(
    () => SplashRouteResolver(
      nativeSync: sl(),
      notifications: sl(),
      settingsDs: sl(),
    ),
  );
}
