import '../../../home/data/datasources/hijri_date_helper.dart';
import '../../../home/data/datasources/prayer_calculation_service.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../../settings/presentation/models/muadhin_option.dart';
import '../../domain/services/post_prayer_schedule_calculator.dart';

/// Pure payload builder for multi-day prayer, pre-Adhan, post-prayer check-in, & preview alarms.
class PrayerSchedulePayloadBuilder {
  static const int bridgeWindowDays = 7;

  final PrayerCalculationService _calculationService;

  const PrayerSchedulePayloadBuilder(this._calculationService);

  Map<String, dynamic> buildSchedulePayload({
    required double latitude,
    required double longitude,
    required bool adhanEnabled,
    required bool preAlertEnabled,
    required bool lockscreenEnabled,
    required String languageCode,
    required MuadhinOption muadhin,
    required AudioReminderPrefs audioPrefs,
    required int hijriDayOffset,
    required String cityAr,
    required String cityEn,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final locAr = cityAr.trim().isNotEmpty ? cityAr.trim() : 'القاهرة';
    final locEn = cityEn.trim().isNotEmpty ? cityEn.trim() : 'Cairo';
    final preOffsetMin = audioPrefs.prePrayerOffsetMinutes;
    final postDelayMin = audioPrefs.postPrayerDelayMinutes;
    final entries = <Map<String, dynamic>>[];

    for (int dayOffset = 0; dayOffset < bridgeWindowDays; dayOffset++) {
      final targetDate = referenceNow.add(Duration(days: dayOffset));
      final schedule = _calculationService.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        locationNameAr: locAr,
        locationNameEn: locEn,
        targetDate: targetDate,
        hijriDayOffset: hijriDayOffset,
      );

      final adhanPrayers =
          schedule.prayers.where((p) => p.type != PrayerType.sunrise).toList();

      for (int i = 0; i < adhanPrayers.length; i++) {
        final prayer = adhanPrayers[i];
        final isFajr = prayer.type == PrayerType.fajr;
        final preTime = prayer.time.subtract(Duration(minutes: preOffsetMin));
        final nextPrayerTime =
            i + 1 < adhanPrayers.length ? adhanPrayers[i + 1].time : null;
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
          'preRawSound':
              audioPrefs.prePrayerTone.rawNameForPrayer(prayer.type.name),
          'rawSound': muadhin.getRawSound(isFajr: isFajr),
          'iosSound': muadhin.getIosCafSound(isFajr: isFajr),
          'channelId': muadhin.getChannelId(isFajr: isFajr),
          'hijriDateAr': schedule.hijriDateAr,
          'hijriDateEn': schedule.hijriDateEn,
        });
      }
    }

    return {
      'adhanEnabled': adhanEnabled,
      'preAlertEnabled': preAlertEnabled,
      'preAlertOffsetMinutes': preOffsetMin,
      'preAlertTone': audioPrefs.prePrayerTone.key,
      'postCheckinEnabled': audioPrefs.postPrayerCheckinEnabled,
      'postCheckinDelayMinutes': postDelayMin,
      'postCheckinSnoozeMinutes': audioPrefs.postPrayerSnoozeMinutes,
      'postCheckinSilent': audioPrefs.postPrayerSilent,
      'lockscreenEnabled': lockscreenEnabled,
      'languageCode': languageCode,
      'latitude': latitude,
      'longitude': longitude,
      'calculationMethod': 'egyptian',
      'madhab': 'shafi',
      'muezzinId': muadhin.id,
      'muezzinNameAr': muadhin.nameAr,
      'muezzinNameEn': muadhin.nameEn,
      'muezzinLocation': muadhin.location,
      'regularRawSound': muadhin.getRawSound(isFajr: false),
      'fajrRawSound': muadhin.getRawSound(isFajr: true),
      'cityAr': cityAr.trim(),
      'cityEn': cityEn.trim(),
      'entries': entries,
    };
  }

  Map<String, dynamic> buildPreviewPayload({
    required MuadhinOption muadhin,
    required String languageCode,
    required int hijriDayOffset,
    required String cityAr,
    required String cityEn,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final hijri =
        HijriDateHelper.getHijriDate(referenceNow, dayOffset: hijriDayOffset);
    return {
      'prayerKey': 'fajr',
      'titleAr': 'الفجر',
      'titleEn': 'Fajr',
      'prayerTimeMillis': referenceNow.millisecondsSinceEpoch,
      'rawSound': muadhin.getRawSound(isFajr: true),
      'iosSound': muadhin.getIosCafSound(isFajr: true),
      'muezzinNameAr': muadhin.nameAr,
      'muezzinNameEn': muadhin.nameEn,
      'muezzinLocation': muadhin.location,
      'hijriDateAr': hijri.formattedAr,
      'hijriDateEn': hijri.formattedEn,
      'cityAr': cityAr.trim(),
      'cityEn': cityEn.trim(),
      'languageCode': languageCode,
    };
  }
}
