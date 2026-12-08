import 'package:get_it/get_it.dart';

import '../../features/seasonal/domain/services/ramadan_imsakiyah_service.dart';
import '../../features/seasonal/domain/services/seasonal_mode_service.dart';
import '../../features/seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../features/worship_stats/data/repositories/worship_stats_repository_impl.dart';
import '../../features/worship_stats/domain/repositories/worship_stats_repository.dart';
import '../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../features/worship_stats/presentation/cubit/worship_stats_cubit.dart';
import '../database/app_database.dart';
import '../database/daos/worship_stats_dao.dart';

/// Modular DI registration keeping injection_container.dart strictly under 200 lines.
void registerPlan4Dependencies(GetIt sl) {
  sl.registerLazySingleton<WorshipStatsDao>(() => sl<AppDatabase>().worshipStatsDao);
  sl.registerLazySingleton<WorshipStatsRepository>(
    () => WorshipStatsRepositoryImpl(dao: sl(), settingsDs: sl()),
  );
  sl.registerFactory(() => WorshipStatsCubit(repository: sl()));
  sl.registerFactory(() => WorshipCheckinCubit(repository: sl()));

  sl.registerLazySingleton(() => const SeasonalModeService());
  sl.registerLazySingleton(
    () => RamadanImsakiyahService(calculationService: sl()),
  );
  sl.registerLazySingleton(
    () => SeasonalCubit(
      settingsDs: sl(),
      modeService: sl(),
      imsakiyahService: sl(),
    ),
  );
}
