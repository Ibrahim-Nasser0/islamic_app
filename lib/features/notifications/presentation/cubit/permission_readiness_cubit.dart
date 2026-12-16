import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../data/datasources/local_notifications_service.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';
import '../../domain/repositories/notification_scheduler_repository.dart';
import 'permission_readiness_state.dart';

/// ViewModel managing runtime permission checks and guided remediation for Adhan & Prayer alerts.
class PermissionReadinessCubit extends Cubit<PermissionReadinessState> {
  final AlarmPlatformGateway _gateway;
  final LocalNotificationsService _localNotifications;
  final NotificationSchedulerRepository _scheduler;
  final SettingsLocalDataSource _settingsDs;

  PermissionReadinessCubit({
    required AlarmPlatformGateway gateway,
    required LocalNotificationsService localNotifications,
    required NotificationSchedulerRepository scheduler,
    required SettingsLocalDataSource settingsDs,
  })  : _gateway = gateway,
        _localNotifications = localNotifications,
        _scheduler = scheduler,
        _settingsDs = settingsDs,
        super(const PermissionReadinessState());

  Future<void> refresh() async {
    final rel = await _gateway.checkReliability();
    final coverage = await _gateway.getAlarmCoverage();
    var locGranted = false;
    try {
      final perm = await Geolocator.checkPermission();
      locGranted = perm == LocationPermission.always ||
          perm == LocationPermission.whileInUse;
    } catch (e) {
      debugPrint('[PermissionReadinessCubit] location check error: $e');
      locGranted = false;
    }
    if (isClosed) return;
    emit(state.copyWith(
      notificationsGranted: rel.notifications,
      exactAlarmsGranted: rel.exactAlarms,
      fullScreenIntentGranted: rel.fullScreenIntent,
      batteryUnrestricted: rel.batteryUnrestricted,
      locationGranted: locGranted,
      scheduledDaysAhead: coverage.scheduledDaysAhead,
      cachedDaysRemaining: coverage.cachedDaysRemaining,
      autoRenewActive: coverage.autoRenewActive,
      infiniteCalculation: coverage.infiniteCalculation,
    ));
  }

  Future<void> requestNotifications() async {
    if (isClosed) return;
    emit(state.copyWith(isBusy: true));
    final granted = await _localNotifications.requestPermissions();
    if (!granted) {
      final rel = await _gateway.checkReliability();
      if (!rel.notifications) {
        await _gateway.openNotificationSettings();
      }
    }
    await _rescheduleAlarms();
    await refresh();
    if (!isClosed) emit(state.copyWith(isBusy: false));
  }

  Future<void> requestLocation() async {
    if (isClosed) return;
    emit(state.copyWith(isBusy: true));
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.deniedForever) {
        await Geolocator.openAppSettings();
      }
    } catch (e) {
      debugPrint('[PermissionReadinessCubit] requestLocation error: $e');
    }
    await _rescheduleAlarms();
    await refresh();
    if (!isClosed) emit(state.copyWith(isBusy: false));
  }

  Future<void> fixExactAlarms() async {
    await _gateway.openExactAlarmSettings();
    await _rescheduleAlarms();
    await refresh();
  }

  Future<void> fixFullScreenIntent() async {
    await _gateway.openFullScreenIntentSettings();
    await _rescheduleAlarms();
    await refresh();
  }

  Future<void> fixBatteryOptimization() async {
    await _gateway.openBatterySettings();
    await _rescheduleAlarms();
    await refresh();
  }

  Future<void> requestEssentialBatch() async {
    if (isClosed) return;
    emit(state.copyWith(isBusy: true));
    try {
      await _localNotifications.requestPermissions();
      final perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        await Geolocator.requestPermission();
      }
      await _rescheduleAlarms();
    } catch (e) {
      debugPrint('[PermissionReadinessCubit] requestEssentialBatch error: $e');
    }
    await refresh();
    if (!isClosed) emit(state.copyWith(isBusy: false));
  }

  Future<void> _rescheduleAlarms() async {
    try {
      final loc = _settingsDs.getLocation();
      await _scheduler.schedulePrayerAlarms(
        latitude: loc.lat,
        longitude: loc.lng,
        adhanEnabled:
            _settingsDs.getPrayerNotification() && _settingsDs.getAthanSound(),
        preAlertEnabled: _settingsDs.getPrayerNotification() &&
            _settingsDs.getPrePrayerNotification(),
      );
      await _scheduler.scheduleDailyAzkar(
        enabled: _settingsDs.getAzkarNotification(),
      );
    } catch (e) {
      debugPrint('[PermissionReadinessCubit] _rescheduleAlarms error: $e');
    }
  }
}
