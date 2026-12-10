import 'package:flutter/foundation.dart';

import '../../../features/home/data/datasources/hijri_date_helper.dart';
import '../../../features/home/data/datasources/prayer_calculation_service.dart';
import '../../../features/home/domain/entities/prayer_time_entry.dart';
import '../../../features/settings/data/datasources/settings_audio_store.dart';
import '../../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../../features/settings/domain/entities/audio_reminder_prefs.dart';
import '../../../features/settings/presentation/models/muadhin_option.dart';
import '../../di/injection_container.dart' as di;
import '../native/native_alarm_bridge_service.dart';
import 'notification_service.dart';
import 'post_prayer_schedule_calculator.dart';

class PrayerAlarmScheduler {
  static const int bridgeWindowDays = 7;

  final NotificationService _notificationService = NotificationService();
  final PrayerCalculationService _calculationService;
  final NativeAlarmBridgeService _nativeBridge;

  PrayerAlarmScheduler({
    PrayerCalculationService? calculationService,
    NativeAlarmBridgeService? nativeBridge,
  })  : _calculationService = calculationService ?? PrayerCalculationService(),
        _nativeBridge = nativeBridge ?? NativeAlarmBridgeService();

  Future<void> schedulePrayerAlarms({
    required double latitude,
    required double longitude,
    required bool adhanEnabled,
    required bool preAlertEnabled,
    bool? lockscreenEnabled,
    String? languageCode,
    MuadhinOption? muadhin,
    String? cityAr,
    String? cityEn,
  }) async {
    await _cancelLegacyPrayerNotifications();
    if (!_nativeBridge.isSupportedPlatform) return;

    final ds = _trySettingsDs();
    final audioPrefs = _tryAudioStore()?.load() ?? const AudioReminderPrefs();
    final postCheckinEnabled = audioPrefs.postPrayerCheckinEnabled;
    if (!adhanEnabled && !preAlertEnabled && !postCheckinEnabled) {
      await _nativeBridge.cancelAllPrayerAlarms();
      return;
    }

    final preOffsetMin = audioPrefs.prePrayerOffsetMinutes;
    final preToneKey = audioPrefs.prePrayerTone.key;
    final postDelayMin = audioPrefs.postPrayerDelayMinutes;
    final postSnoozeMin = audioPrefs.postPrayerSnoozeMinutes;
    final postSilent = audioPrefs.postPrayerSilent;
    final savedLoc = ds?.getLocation();
    final resolvedCityAr = (cityAr ?? savedLoc?.nameAr ?? '').trim();
    final resolvedCityEn = (cityEn ?? savedLoc?.nameEn ?? '').trim();
    final chosenMuadhin = muadhin ?? _resolveMuadhin(ds);
    final useLockscreen = lockscreenEnabled ?? (ds?.getAdhanLockscreen() ?? true);
    final lang = languageCode ?? (ds?.getLanguageCode() ?? 'ar');
    final now = DateTime.now();
    final locAr = resolvedCityAr.isNotEmpty ? resolvedCityAr : 'القاهرة';
    final locEn = resolvedCityEn.isNotEmpty ? resolvedCityEn : 'Cairo';

    final List<Map<String, dynamic>> entries = [];

    for (int dayOffset = 0; dayOffset < bridgeWindowDays; dayOffset++) {
      final targetDate = now.add(Duration(days: dayOffset));
      final hijriOffset = ds?.getHijriDayOffset() ?? 0;
      final schedule = _calculationService.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        locationNameAr: locAr,
        locationNameEn: locEn,
        targetDate: targetDate,
        hijriDayOffset: hijriOffset,
      );

      final adhanPrayers =
          schedule.prayers.where((p) => p.type != PrayerType.sunrise).toList();

      for (int i = 0; i < adhanPrayers.length; i++) {
        final prayer = adhanPrayers[i];
        final isFajr = prayer.type == PrayerType.fajr;
        final preTime = prayer.time.subtract(Duration(minutes: preOffsetMin));
        final nextPrayerTime = i + 1 < adhanPrayers.length ? adhanPrayers[i + 1].time : null;
        final postTime = PostPrayerScheduleCalculator.computeCheckinTime(
          adhanTime: prayer.time,
          delayMinutes: postDelayMin,
          nextPrayerTime: nextPrayerTime,
        );

        entries.add({
          'adhanId': 2000 + (dayOffset * 10) + i,
          'preId': 1000 + (dayOffset * 10) + i,
          'postId': 4000 + (dayOffset * 10) + i,
          'prayerIndex': i,
          'prayerKey': prayer.type.name,
          'dateKey': PostPrayerScheduleCalculator.formatDateKey(prayer.time),
          'titleAr': prayer.nameAr,
          'titleEn': prayer.nameEn,
          'adhanAtMillis': prayer.time.millisecondsSinceEpoch,
          'preAtMillis': preTime.millisecondsSinceEpoch,
          'postAtMillis': postTime?.millisecondsSinceEpoch ?? 0,
          'nextPrayerAtMillis': nextPrayerTime?.millisecondsSinceEpoch ?? 0,
          'preRawSound': audioPrefs.prePrayerTone.rawNameForPrayer(prayer.type.name),
          'rawSound': chosenMuadhin.getRawSound(isFajr: isFajr),
          'iosSound': chosenMuadhin.getIosCafSound(isFajr: isFajr),
          'channelId': chosenMuadhin.getChannelId(isFajr: isFajr),
          'hijriDateAr': schedule.hijriDateAr,
          'hijriDateEn': schedule.hijriDateEn,
        });
      }
    }

    await _nativeBridge.syncPrayerSchedule({
      'adhanEnabled': adhanEnabled,
      'preAlertEnabled': preAlertEnabled,
      'preAlertOffsetMinutes': preOffsetMin,
      'preAlertTone': preToneKey,
      'postCheckinEnabled': postCheckinEnabled,
      'postCheckinDelayMinutes': postDelayMin,
      'postCheckinSnoozeMinutes': postSnoozeMin,
      'postCheckinSilent': postSilent,
      'lockscreenEnabled': useLockscreen,
      'languageCode': lang,
      'latitude': latitude,
      'longitude': longitude,
      'calculationMethod': 'egyptian',
      'madhab': 'shafi',
      'muezzinId': chosenMuadhin.id,
      'muezzinNameAr': chosenMuadhin.nameAr,
      'muezzinNameEn': chosenMuadhin.nameEn,
      'muezzinLocation': chosenMuadhin.location,
      'regularRawSound': chosenMuadhin.getRawSound(isFajr: false),
      'fajrRawSound': chosenMuadhin.getRawSound(isFajr: true),
      'cityAr': resolvedCityAr,
      'cityEn': resolvedCityEn,
      'entries': entries,
    });
  }

  Future<void> triggerPreviewAdhan({MuadhinOption? muadhin, String? languageCode, String? cityAr, String? cityEn}) async {
    final ds = _trySettingsDs();
    final savedLoc = ds?.getLocation();
    final resolvedCityAr = (cityAr ?? savedLoc?.nameAr ?? '').trim();
    final resolvedCityEn = (cityEn ?? savedLoc?.nameEn ?? '').trim();
    final chosen = muadhin ?? _resolveMuadhin(ds);
    final lang = languageCode ?? (ds?.getLanguageCode() ?? 'ar');
    final hijri = HijriDateHelper.getHijriDate(DateTime.now(), dayOffset: ds?.getHijriDayOffset() ?? 0);
    await _nativeBridge.previewNativeAdhan({
      'prayerKey': 'fajr', 'titleAr': 'الفجر', 'titleEn': 'Fajr',
      'prayerTimeMillis': DateTime.now().millisecondsSinceEpoch,
      'rawSound': chosen.getRawSound(isFajr: true), 'iosSound': chosen.getIosCafSound(isFajr: true),
      'muezzinNameAr': chosen.nameAr, 'muezzinNameEn': chosen.nameEn, 'muezzinLocation': chosen.location,
      'hijriDateAr': hijri.formattedAr, 'hijriDateEn': hijri.formattedEn,
      'cityAr': resolvedCityAr, 'cityEn': resolvedCityEn, 'languageCode': lang,
    });
  }

  Future<void> _cancelLegacyPrayerNotifications() async {
    for (int dayOffset = 0; dayOffset < bridgeWindowDays; dayOffset++) {
      for (int i = 0; i < 5; i++) {
        await _notificationService.cancel(1000 + (dayOffset * 10) + i);
        await _notificationService.cancel(2000 + (dayOffset * 10) + i);
      }
    }
  }

  SettingsLocalDataSource? _trySettingsDs() {
    try {
      return di.sl<SettingsLocalDataSource>();
    } catch (e) {
      debugPrint('[PrayerAlarmScheduler] SettingsLocalDataSource unavailable: $e');
      return null;
    }
  }

  SettingsAudioStore? _tryAudioStore() {
    try {
      return di.sl<SettingsAudioStore>();
    } catch (e) {
      debugPrint('[PrayerAlarmScheduler] SettingsAudioStore unavailable: $e');
      return null;
    }
  }

  MuadhinOption _resolveMuadhin(SettingsLocalDataSource? ds) {
    final saved = ds?.getMuadhinVoice();
    return MuadhinOption.defaultList.firstWhere(
      (m) => m.id == saved,
      orElse: () => MuadhinOption.defaultList.first,
    );
  }
}
