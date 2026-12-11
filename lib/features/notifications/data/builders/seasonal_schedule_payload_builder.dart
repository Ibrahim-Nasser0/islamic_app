import '../../../home/data/datasources/hijri_date_helper.dart';
import '../../../home/data/datasources/prayer_calculation_service.dart';
import '../../../home/domain/entities/prayer_time_entry.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../domain/services/salawat_schedule_calculator.dart';

/// Pure payload builder for Salawat periodic reminders and Ramadan/Eid audio schedules.
class SeasonalSchedulePayloadBuilder {
  final PrayerCalculationService _calculationService;

  const SeasonalSchedulePayloadBuilder(this._calculationService);

  Map<String, dynamic> buildSalawatPayload({
    required AudioReminderPrefs prefs,
    required String languageCode,
    DateTime? now,
  }) {
    final referenceNow = now ?? DateTime.now();
    final slots = prefs.salawatEnabled
        ? SalawatScheduleCalculator.generateSalawatSlots(
            from: referenceNow,
            intervalMinutes: prefs.salawatIntervalMinutes,
            quietEnabled: prefs.salawatQuietEnabled,
            quietStartMinutes: prefs.salawatQuietStartMinutes,
            quietEndMinutes: prefs.salawatQuietEndMinutes,
          )
        : const <DateTime>[];

    return {
      'enabled': prefs.salawatEnabled,
      'intervalMinutes': prefs.salawatIntervalMinutes,
      'quietEnabled': prefs.salawatQuietEnabled,
      'quietStartMinutes': prefs.salawatQuietStartMinutes,
      'quietEndMinutes': prefs.salawatQuietEndMinutes,
      'soundMode': prefs.salawatSoundMode.key,
      'rawSound': prefs.salawatSoundMode.rawName,
      'quickActionEnabled': prefs.salawatQuickActionEnabled,
      'languageCode': languageCode,
      'nextTriggerMillis':
          slots.isNotEmpty ? slots.first.millisecondsSinceEpoch : 0,
      'iosSlotMillis': slots.map((d) => d.millisecondsSinceEpoch).toList(),
    };
  }

  Map<String, dynamic> buildSeasonalAudioPayload({
    required AudioReminderPrefs prefs,
    required bool notificationsAllowed,
    required double latitude,
    required double longitude,
    required String locationNameAr,
    required String locationNameEn,
    required int hijriDayOffset,
    required String seasonalModePref,
    required String languageCode,
    DateTime? now,
  }) {
    if (!notificationsAllowed) {
      return {'enabled': false, 'languageCode': languageCode, 'events': const []};
    }

    final referenceNow = now ?? DateTime.now();
    final cutoff = referenceNow.add(const Duration(seconds: 5));
    final events = <Map<String, dynamic>>[];

    for (int d = 0; d < 14; d++) {
      final date = referenceNow.add(Duration(days: d));
      final hijri = HijriDateHelper.getHijriDate(date, dayOffset: hijriDayOffset);
      final isRamadan = hijri.month == 9 || seasonalModePref == 'ramadan';
      final isEidMorning = (hijri.month == 10 && hijri.day == 1) ||
          (hijri.month == 12 && hijri.day == 10);

      if (!isRamadan && !isEidMorning) continue;

      final sched = _calculationService.calculateSchedule(
        latitude: latitude,
        longitude: longitude,
        locationNameAr: locationNameAr,
        locationNameEn: locationNameEn,
        targetDate: date,
        hijriDayOffset: hijriDayOffset,
      );

      final fajr = sched.prayers.firstWhere((e) => e.type == PrayerType.fajr).time;
      final sunrise = sched.prayers.firstWhere((e) => e.type == PrayerType.sunrise).time;
      final maghrib = sched.prayers.firstWhere((e) => e.type == PrayerType.maghrib).time;
      final isha = sched.prayers.firstWhere((e) => e.type == PrayerType.isha).time;

      if (isRamadan) {
        if (prefs.ramadanSuhoorEnabled) {
          final at = fajr.subtract(Duration(minutes: prefs.ramadanSuhoorOffsetMin));
          if (at.isAfter(cutoff)) {
            events.add(_event(6100 + d, 'suhoor', at, 'pre_adhan_chime', prefs.ramadanSuhoorOffsetMin));
          }
        }
        if (prefs.ramadanTarawihEnabled) {
          final at = isha.add(Duration(minutes: prefs.ramadanTarawihOffsetMin));
          if (at.isAfter(cutoff)) {
            events.add(_event(6200 + d, 'tarawih', at, 'pre_adhan_chime', prefs.ramadanTarawihOffsetMin));
          }
        }
        final isOddQadr = (hijri.month == 9 && hijri.day >= 21 && hijri.day.isOdd) ||
            (seasonalModePref == 'ramadan' && d == 0);
        if (prefs.ramadanQadrEnabled && isOddQadr) {
          final nextSched = _calculationService.calculateSchedule(
            latitude: latitude,
            longitude: longitude,
            locationNameAr: locationNameAr,
            locationNameEn: locationNameEn,
            targetDate: date.add(const Duration(days: 1)),
            hijriDayOffset: hijriDayOffset,
          );
          final nextFajr = nextSched.prayers.firstWhere((e) => e.type == PrayerType.fajr).time;
          final qiyamAt = SalawatScheduleCalculator.computeLastThirdOfNight(
            maghrib: maghrib,
            nextFajr: nextFajr,
          );
          if (qiyamAt.isAfter(cutoff)) {
            events.add(_event(6300 + d, 'qadr', qiyamAt, 'pre_adhan_chime', hijri.day));
          }
        }
      }

      if (prefs.eidMorningTakbeerEnabled && isEidMorning) {
        final eidAt = sunrise.add(const Duration(minutes: 15));
        if (eidAt.isAfter(cutoff)) {
          events.add(_event(
            6400 + d,
            hijri.month == 10 ? 'eid_fitr' : 'eid_adha',
            eidAt,
            'takbeer_short',
            0,
          ));
        }
      }
    }

    return {
      'enabled': events.isNotEmpty,
      'languageCode': languageCode,
      'events': events,
    };
  }

  Map<String, dynamic> _event(
    int id,
    String type,
    DateTime at,
    String rawSound,
    int offsetMin,
  ) =>
      {
        'id': id,
        'type': type,
        'atMillis': at.millisecondsSinceEpoch,
        'rawSound': rawSound,
        'offsetMin': offsetMin,
      };
}
