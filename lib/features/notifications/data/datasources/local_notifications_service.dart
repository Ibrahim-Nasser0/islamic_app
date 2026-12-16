import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../domain/repositories/alarm_platform_gateway.dart';
import 'android_notification_channels.dart';

/// Injectable wrapper around `flutter_local_notifications` v23+ (Android, iOS, & Windows Toast).
class LocalNotificationsService {
  static const String _legacyCleanedKey = 'legacy_fln_alarms_cleaned_v1';
  static const String _windowsAppUserModelId = 'com.ibrahimnasser.noorak';
  static const String _windowsGuid = '7d8b51b4-9a4e-4e9d-b4c1-2f5a90e7c821';

  final FlutterLocalNotificationsPlugin _plugin;
  final AlarmPlatformGateway _gateway;
  final SharedPreferences? _prefs;

  bool didNotificationLaunchApp = false;
  String? pendingPayload;

  LocalNotificationsService({
    required AlarmPlatformGateway gateway,
    FlutterLocalNotificationsPlugin? plugin,
    SharedPreferences? prefs,
  })  : _gateway = gateway,
        _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _prefs = prefs;

  String? consumePendingPayload() {
    final payload = pendingPayload;
    pendingPayload = null;
    didNotificationLaunchApp = false;
    return payload;
  }

  Future<void> init({
    void Function(NotificationResponse)? onNotificationTap,
  }) async {
    tz.initializeTimeZones();
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@drawable/ic_stat_mosque'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
      windows: WindowsInitializationSettings(
        appName: 'Noorak',
        appUserModelId: _windowsAppUserModelId,
        guid: _windowsGuid,
        groupName: 'noorak',
      ),
    );
    if (!Platform.isIOS) {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: onNotificationTap,
      );
      final launch = await _plugin.getNotificationAppLaunchDetails();
      if (launch?.didNotificationLaunchApp ?? false) {
        didNotificationLaunchApp = true;
        pendingPayload = launch?.notificationResponse?.payload;
        final launchId = launch?.notificationResponse?.id;
        if ((pendingPayload?.startsWith('adhan:') ?? false) && launchId != null) {
          await cancel(launchId);
        }
      }
    }
    if (Platform.isAndroid) {
      unawaited(AndroidNotificationChannels.createAll(_plugin));
    }
  }

  /// Shows a native Windows Toast notification with optional interactive buttons.
  Future<void> showWindowsToast({
    required int id,
    required String title,
    required String body,
    String? payload,
    List<WindowsAction> actions = const [],
    WindowsNotificationScenario? scenario,
  }) async {
    if (!Platform.isWindows) return;
    try {
      await _plugin.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          windows: WindowsNotificationDetails(
            actions: actions,
            scenario: scenario,
            duration: WindowsNotificationDuration.long,
          ),
        ),
        payload: payload,
      );
    } catch (e) {
      debugPrint('[LocalNotificationsService] showWindowsToast failed: $e');
    }
  }

  /// Cancels legacy pre-native scheduled IDs exactly once per installation.
  Future<void> cleanLegacyScheduledIdsOnce() async {
    if (_prefs?.getBool(_legacyCleanedKey) == true) return;
    if (!Platform.isAndroid) {
      await _prefs?.setBool(_legacyCleanedKey, true);
      return;
    }
    try {
      for (int d = 0; d < 7; d++) {
        for (int i = 0; i < 5; i++) {
          await cancel(1000 + (d * 10) + i);
          await cancel(2000 + (d * 10) + i);
        }
      }
      for (int id = 3000; id <= 3030; id++) {
        await cancel(id);
      }
      await _prefs?.setBool(_legacyCleanedKey, true);
    } catch (e) {
      debugPrint('[LocalNotificationsService] cleanLegacyScheduledIdsOnce failed: $e');
    }
  }

  Future<void> cancel(int id) async {
    if (Platform.isIOS) return;
    try {
      await _plugin.cancel(id: id);
    } catch (e) {
      // Non-critical: Plugin may not be initialized in headless unit tests
      debugPrint('[LocalNotificationsService] cancel($id) skipped: $e');
    }
  }

  Future<void> cancelAll() async {
    if (Platform.isIOS) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('[LocalNotificationsService] cancelAll failed: $e');
    }
  }

  Future<bool> requestPermissions() async {
    try {
      if (Platform.isAndroid) {
        if (await _gateway.requestNotificationPermission()) return true;
        final ap = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        return await ap?.requestNotificationsPermission() ?? false;
      }
      if (Platform.isIOS) return await _gateway.requestIosPermissions();
      return true;
    } catch (e) {
      debugPrint('[LocalNotificationsService] requestPermissions failed: $e');
      return false;
    }
  }

  Future<bool> requestExactAlarmsPermission() async {
    if (!Platform.isAndroid) return true;
    try {
      final ap = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await ap?.requestExactAlarmsPermission() ?? false;
    } catch (e) {
      debugPrint('[LocalNotificationsService] requestExactAlarmsPermission failed: $e');
      return false;
    }
  }

  Future<bool> canScheduleExactAlarms() async {
    if (!Platform.isAndroid) return true;
    try {
      final ap = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      return await ap?.canScheduleExactNotifications() ?? true;
    } catch (e) {
      debugPrint('[LocalNotificationsService] canScheduleExactAlarms failed: $e');
      return true;
    }
  }
}
