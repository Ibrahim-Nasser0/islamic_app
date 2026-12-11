import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;

import '../../../settings/presentation/models/muadhin_option.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';

/// Injectable wrapper around `flutter_local_notifications` with zero silent catches
/// and one-time legacy notification cleanup.
class LocalNotificationsService {
  static const String _legacyCleanedKey = 'legacy_fln_alarms_cleaned_v1';

  static const String adhanChannelId = 'prayer_adhan_channel';
  static const String adhanChannelName = 'الأذان ومواقيت الصلاة';
  static const String adhanChannelDesc = 'تنبيهات وقت الصلاة الفعلي والأذان الكامل';

  static const String preChannelId = 'prayer_pre_channel';
  static const String preChannelName = 'تنبيه ما قبل الصلاة (5 دقائق)';
  static const String preChannelDesc = 'تنبيه استباقي للاستعداد والوضوء';

  static const String azkarChannelId = 'prayer_azkar_channel';
  static const String azkarChannelName = 'أذكار الصباح والمساء';
  static const String azkarChannelDesc = 'تنبيهات الأذكار اليومية والأدعية النبوية';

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
    );
    if (!Platform.isIOS) {
      await _plugin.initialize(initSettings, onDidReceiveNotificationResponse: onNotificationTap);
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
    if (Platform.isAndroid) unawaited(_createNotificationChannels());
  }

  Future<void> _createNotificationChannels() async {
    try {
      final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin == null) return;

      for (final ch in const [
        AndroidNotificationChannel(
          preChannelId, preChannelName,
          description: preChannelDesc, importance: Importance.high,
        ),
        AndroidNotificationChannel(
          azkarChannelId, azkarChannelName,
          description: azkarChannelDesc, importance: Importance.high,
        ),
      ]) {
        await androidPlugin.createNotificationChannel(ch);
      }

      for (final muezzin in MuadhinOption.defaultList) {
        for (final isFajr in const [false, true]) {
          await androidPlugin.createNotificationChannel(
            AndroidNotificationChannel(
              muezzin.getChannelId(isFajr: isFajr),
              'أذان ${muezzin.location} (${isFajr ? 'الفجر' : 'العام'})',
              description: 'تشغيل أذان ${muezzin.location} تلقائياً',
              importance: Importance.max,
              audioAttributesUsage: AudioAttributesUsage.alarm,
            ),
          );
        }
      }
    } catch (e) {
      // Non-critical: Channel pre-creation may fail in headless or unsupported environments
      debugPrint('[LocalNotificationsService] createNotificationChannels failed: $e');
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
      await _plugin.cancel(id);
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
