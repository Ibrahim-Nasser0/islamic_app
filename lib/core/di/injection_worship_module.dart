import 'package:get_it/get_it.dart';

import '../../features/seasonal/data/repositories/seasonal_repository_impl.dart';
import '../../features/seasonal/domain/repositories/seasonal_repository.dart';
import '../../features/seasonal/domain/services/ramadan_imsakiyah_service.dart';
import '../../features/seasonal/domain/services/seasonal_mode_service.dart';
import '../../features/seasonal/presentation/cubit/eid_audio_cubit.dart';
import '../../features/seasonal/presentation/cubit/seasonal_cubit.dart';
import '../../features/settings/data/datasources/settings_audio_store.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';
import '../../features/worship_stats/data/repositories/worship_stats_repository_impl.dart';
import '../../features/worship_stats/domain/repositories/worship_stats_repository.dart';
import '../../features/worship_stats/presentation/cubit/daily_salawat_cubit.dart';
import '../../features/worship_stats/presentation/cubit/worship_checkin_cubit.dart';
import '../../features/worship_stats/presentation/cubit/worship_stats_cubit.dart';
import '../database/app_database.dart';
import '../database/daos/worship_stats_dao.dart';
import '../services/native/native_sync_coordinator.dart';
import '../services/notification/audio_reminders_scheduler.dart';

/// Modular DI registration keeping injection_container.dart strictly under 200 lines.
void registerPlan4Dependencies(GetIt sl) {
  sl.registerLazySingleton<WorshipStatsDao>(() => sl<AppDatabase>().worshipStatsDao);
  sl.registerLazySingleton<WorshipStatsRepository>(
    () => WorshipStatsRepositoryImpl(dao: sl(), settingsDs: sl(), nativeBridge: sl()),
  );
  sl.registerFactory(() => WorshipStatsCubit(repository: sl()));
  sl.registerLazySingleton(
    () => WorshipCheckinCubit(repository: sl(), nativeBridge: sl()),
  );
  sl.registerLazySingleton(
    () => DailySalawatCubit(prefs: sl(), tasbeehDao: sl()),
  );

  sl.registerLazySingleton(() => const SeasonalModeService());
  sl.registerLazySingleton(
    () => RamadanImsakiyahService(calculationService: sl()),
  );
  sl.registerLazySingleton<SeasonalRepository>(
    () => SeasonalRepositoryImpl(
      settingsDs: sl(),
      audioStore: sl(),
      audioScheduler: sl(),
    ),
  );
  sl.registerLazySingleton(
    () => SeasonalCubit(
      repository: sl(),
      modeService: sl(),
      imsakiyahService: sl(),
    ),
  );
}

/// Phase 5 audio & periodic reminder registrations.
void registerPlan5Dependencies(GetIt sl) {
  sl.registerLazySingleton(() => SettingsAudioStore(sl()));
  sl.registerLazySingleton<NativeSyncCoordinator>(
    () => NativeSyncCoordinator(
      bridge: sl(),
      azkarLocalDataSource: sl(),
      tasbeehDao: sl(),
      dailySalawatCubit: sl(),
      worshipStatsDao: sl(),
      worshipCheckinCubit: sl(),
    ),
  );
  sl.registerLazySingleton<AudioRemindersScheduler>(
    () => AudioRemindersScheduler(
      bridge: sl(),
      calc: sl(),
      settingsDs: sl(),
      audioStore: sl(),
    ),
  );
  sl.registerFactory(
    () => SettingsCubit(
      sl(),
      audioStore: sl(),
      alarmScheduler: sl(),
      azkarScheduler: sl(),
      audioScheduler: sl(),
      nativeBridge: sl(),
    ),
  );
  sl.registerFactory(() => EidAudioCubit());
}
