import 'dart:io';

import 'package:get_it/get_it.dart';

import '../../core/services/windows/windows_desktop_cubit.dart';
import '../../core/services/windows/windows_island_focus_service.dart';
import '../../core/services/windows/windows_island_tasbeeh_helper.dart';
import '../../core/services/windows/windows_shell_service.dart';
import '../../features/notifications/data/datasources/local_notifications_service.dart';
import '../../features/notifications/data/datasources/mobile_alarm_channel_gateway.dart';
import '../../features/notifications/data/datasources/windows_alarm_gateway.dart';
import '../../features/notifications/data/datasources/windows_alarm_runtime.dart';
import '../../features/notifications/data/datasources/windows_audio_player.dart';
import '../../features/notifications/data/datasources/windows_island_bridge.dart';
import '../../features/notifications/data/repositories/notification_scheduler_repository_impl.dart';
import '../../features/notifications/data/sync/native_sync_coordinator.dart';
import '../../features/notifications/domain/repositories/alarm_platform_gateway.dart';
import '../../features/notifications/domain/repositories/notification_scheduler_repository.dart';
import '../../features/notifications/presentation/cubit/permission_readiness_cubit.dart';
import '../../features/settings/data/datasources/windows_desktop_store.dart';

/// Modular DI registration for the unified `notifications` feature across Android, iOS, & Windows.
void registerNotificationsModule(GetIt sl) {
  sl.registerLazySingleton<WindowsDesktopStore>(() => WindowsDesktopStore(sl()));
  sl.registerLazySingleton<WindowsIslandBridge>(() => WindowsIslandBridge());
  sl.registerLazySingleton<WindowsAlarmAudioPlayer>(
    () => AudioPlayersWindowsAlarmPlayer(),
  );
  sl.registerLazySingleton<WindowsAlarmRuntime>(
    () => WindowsAlarmRuntime(
      island: sl(),
      audio: sl(),
      desktopStore: sl(),
      worshipStatsDao: sl(),
    ),
  );
  sl.registerLazySingleton<WindowsDesktopCubit>(
    () => WindowsDesktopCubit(
      store: sl(),
      island: sl(),
      runtime: sl(),
    ),
  );
  sl.registerLazySingleton<WindowsShellService>(
    () => WindowsShellService(
      desktopCubit: sl(),
      runtime: sl(),
      island: sl(),
    ),
  );
  sl.registerLazySingleton<WindowsIslandFocusService>(
    () => WindowsIslandFocusService(),
  );
  sl.registerLazySingleton<WindowsIslandTasbeehHelper>(
    () => WindowsIslandTasbeehHelper(
      salawatCubit: sl(),
      tasbeehDao: sl(),
    ),
  );

  sl.registerLazySingleton<AlarmPlatformGateway>(
    () => Platform.isWindows
        ? WindowsAlarmGateway(runtime: sl())
        : const MobileAlarmChannelGateway(),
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
