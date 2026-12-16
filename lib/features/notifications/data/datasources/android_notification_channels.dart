import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../../settings/presentation/models/muadhin_option.dart';

/// Creates Android notification channels for Adhan, Pre-Adhan, and Azkar alerts.
class AndroidNotificationChannels {
  static const String adhanChannelId = 'prayer_adhan_channel';
  static const String preChannelId = 'prayer_pre_channel';
  static const String preChannelName = 'تنبيه ما قبل الصلاة (5 دقائق)';
  static const String preChannelDesc = 'تنبيه استباقي للاستعداد والوضوء';
  static const String azkarChannelId = 'prayer_azkar_channel';
  static const String azkarChannelName = 'أذكار الصباح والمساء';
  static const String azkarChannelDesc = 'تنبيهات الأذكار اليومية والأدعية النبوية';

  const AndroidNotificationChannels._();

  static Future<void> createAll(FlutterLocalNotificationsPlugin plugin) async {
    try {
      final androidPlugin = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      if (androidPlugin == null) return;

      for (final ch in const [
        AndroidNotificationChannel(
          preChannelId,
          preChannelName,
          description: preChannelDesc,
          importance: Importance.high,
        ),
        AndroidNotificationChannel(
          azkarChannelId,
          azkarChannelName,
          description: azkarChannelDesc,
          importance: Importance.high,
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
      debugPrint('[AndroidNotificationChannels] createAll failed: $e');
    }
  }
}
