import 'package:get_it/get_it.dart';

import '../../features/notifications/data/datasources/local_notifications_service.dart';
import '../../features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import '../../features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import '../../features/notifications/data/sync/native_sync_coordinator.dart';
import '../../features/notifications/domain/repositories/alarm_platform_gateway.dart';
import '../../features/notifications/domain/repositories/notification_scheduler_repository.dart';
import '../../features/notifications/presentation/cubit/permission_readiness_cubit.dart';

/// Modular DI registration for the unified `notifications` feature.
///
/// Registers the platform-abstract [AlarmPlatformGateway] (swappable per OS),
/// [LocalNotificationsService], [NotificationSchedulerRepository],
/// [NativeSyncCoordinator], and [PermissionReadinessCubit].
void registerNotificationsModule(GetIt sl) {
  sl.registerLazySingleton<AlarmPlatformGateway>(
    () => MobileAlarmChannelGateway(),
  );
  sl.registerLazySingleton<LocalNotificationsService>(
    () => LocalNotificationsService(gateway: sl(), prefs: sl()),
  );
  sl.registerLazySingleton<NotificationSchedulerRepository>(
    () => NotificationSchedulerRepositoryImpl(
      gateway: sl(),
      localNotifications: sl(),
      settingsDs: sl(),
      audioStore: sl(),
      calculationService: sl(),
    ),
  );
  sl.registerLazySingleton<NativeSyncCoordinator>(
    () => NativeSyncCoordinator(
      gateway: sl(),
      azkarLocalDataSource: sl(),
      tasbeehDao: sl(),
      dailySalawatCubit: sl(),
      worshipStatsDao: sl(),
      worshipCheckinCubit: sl(),
    ),
  );
  sl.registerFactory<PermissionReadinessCubit>(
    () => PermissionReadinessCubit(
      gateway: sl(),
      localNotifications: sl(),
      scheduler: sl(),
      settingsDs: sl(),
    ),
  );
}
