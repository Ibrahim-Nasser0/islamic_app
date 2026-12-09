import 'package:get_it/get_it.dart';

import '../../features/adhan/data/datasources/adhan_audio_service.dart';
import '../../features/adhan/data/repositories/adhan_repository_impl.dart';
import '../../features/adhan/domain/repositories/adhan_repository.dart';
import '../../features/adhan/presentation/cubit/adhan_cubit.dart';
import '../../features/qibla/data/repositories/qibla_repository_impl.dart';
import '../../features/qibla/domain/repositories/qibla_repository.dart';
import '../../features/qibla/presentation/cubit/qibla_cubit.dart';
import '../../features/quran/data/datasources/quran_local_data_source.dart';
import '../../features/quran/data/repositories/quran_repository_impl.dart';
import '../../features/quran/domain/repositories/quran_repository.dart';
import '../../features/quran/presentation/cubit/daily_wird_cubit.dart';
import '../../features/quran/presentation/cubit/quran_cubit.dart';
import '../../features/quran/presentation/cubit/quran_reader_cubit.dart';

/// Modular DI registrations for Wave 1 features keeping injection_container.dart under 200 lines.
void registerWave1Module(GetIt sl) {
  // Qibla Feature
  sl.registerLazySingleton<QiblaRepository>(
    () => QiblaRepositoryImpl(locationService: sl()),
  );
  sl.registerFactory(() => QiblaCubit(sl()));

  // Adhan Feature
  sl.registerFactory<AdhanAudioService>(() => AudioPlayersAdhanService());
  sl.registerFactory<AdhanRepository>(
    () => AdhanRepositoryImpl(
      settingsDataSource: sl(),
      audioService: sl(),
      notificationService: sl(),
    ),
  );
  sl.registerFactory(() => AdhanCubit(repository: sl()));

  // Quran Feature
  sl.registerLazySingleton<QuranLocalDataSource>(
    () => QuranLocalDataSourceImpl(quranDao: sl(), prefs: sl()),
  );
  sl.registerLazySingleton<QuranRepository>(
    () => QuranRepositoryImpl(localDataSource: sl()),
  );
  sl.registerFactory(() => QuranCubit(repository: sl()));
  sl.registerFactory(() => QuranReaderCubit(repository: sl()));
  sl.registerLazySingleton(() => DailyWirdCubit(settingsDs: sl()));
}
