import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/services/notification/prayer_alarm_scheduler.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';

/// Tracks last scheduled coordinates & triggers idempotent native alarm rescheduling.
class PrayerAlarmSyncHelper {
  String? _lastScheduledKey;

  void syncIfChanged({
    required PrayerAlarmScheduler? scheduler,
    required SettingsLocalDataSource? settingsDs,
    required double lat,
    required double lng,
    String? cityAr,
    String? cityEn,
  }) {
    if (scheduler == null || settingsDs == null) return;
    final offset = settingsDs.getHijriDayOffset();
    final key = '${lat.toStringAsFixed(3)},${lng.toStringAsFixed(3)},$offset';
    if (_lastScheduledKey == key) return;
    _lastScheduledKey = key;
    unawaited(
      scheduler
          .schedulePrayerAlarms(
            latitude: lat,
            longitude: lng,
            adhanEnabled:
                settingsDs.getPrayerNotification() && settingsDs.getAthanSound(),
            preAlertEnabled: settingsDs.getPrayerNotification() &&
                settingsDs.getPrePrayerNotification(),
            cityAr: cityAr,
            cityEn: cityEn,
          )
          .catchError((Object e) {
        debugPrint('[PrayerAlarmSyncHelper] Alarm reschedule failed: $e');
      }),
    );
  }
}
