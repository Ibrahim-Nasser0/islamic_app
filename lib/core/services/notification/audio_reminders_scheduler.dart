import '../../../features/home/data/datasources/hijri_date_helper.dart';
import '../../../features/home/data/datasources/prayer_calculation_service.dart';
import '../../../features/home/domain/entities/prayer_time_entry.dart';
import '../../../features/settings/data/datasources/settings_audio_store.dart';
import '../../../features/settings/data/datasources/settings_local_data_source.dart';
import '../../../features/settings/domain/entities/audio_reminder_prefs.dart';
import '../native/native_alarm_bridge_service.dart';
import 'salawat_schedule_calculator.dart';

/// Coordinates Salawat periodic reminders and Ramadan/Eid seasonal audio alerts.
class AudioRemindersScheduler {
  final NativeAlarmBridgeService _bridge;
  final PrayerCalculationService _calc;
  final SettingsLocalDataSource _settingsDs;
  final SettingsAudioStore _audioStore;

  const AudioRemindersScheduler({
    required NativeAlarmBridgeService bridge,
    required PrayerCalculationService calc,
    required SettingsLocalDataSource settingsDs,
    required SettingsAudioStore audioStore,
  })  : _bridge = bridge,
        _calc = calc,
        _settingsDs = settingsDs,
        _audioStore = audioStore;

  Future<void> syncAll({AudioReminderPrefs? prefs}) async {
    final resolved = prefs ?? _audioStore.load();
    await syncSalawat(prefs: resolved);
    await syncSeasonalAudio(prefs: resolved);
  }

  Future<void> syncSalawat({AudioReminderPrefs? prefs}) async {
    if (!_bridge.isSupportedPlatform) return;
    final p = prefs ?? _audioStore.load();
    final lang = _settingsDs.getLanguageCode();
    final now = DateTime.now();

    final slots = p.salawatEnabled
        ? SalawatScheduleCalculator.generateSalawatSlots(
            from: now,
            intervalMinutes: p.salawatIntervalMinutes,
            quietEnabled: p.salawatQuietEnabled,
            quietStartMinutes: p.salawatQuietStartMinutes,
            quietEndMinutes: p.salawatQuietEndMinutes,
          )
        : const <DateTime>[];

    await _bridge.syncSalawatSchedule({
      'enabled': p.salawatEnabled,
      'intervalMinutes': p.salawatIntervalMinutes,
      'quietEnabled': p.salawatQuietEnabled,
      'quietStartMinutes': p.salawatQuietStartMinutes,
      'quietEndMinutes': p.salawatQuietEndMinutes,
      'soundMode': p.salawatSoundMode.key,
      'rawSound': p.salawatSoundMode.rawName,
      'quickActionEnabled': p.salawatQuickActionEnabled,
      'languageCode': lang,
      'nextTriggerMillis':
          slots.isNotEmpty ? slots.first.millisecondsSinceEpoch : 0,
      'iosSlotMillis': slots.map((d) => d.millisecondsSinceEpoch).toList(),
    });
  }

  Future<void> syncSeasonalAudio({AudioReminderPrefs? prefs}) async {
    if (!_bridge.isSupportedPlatform) return;
    final p = prefs ?? _audioStore.load();
    final notificationsAllowed = _settingsDs.getPrayerNotification();
    if (!notificationsAllowed) {
      await _bridge.syncSeasonalAudioSchedule({'enabled': false, 'events': []});
      return;
    }

    final loc = _settingsDs.getLocation();
    final hijriOffset = _settingsDs.getHijriDayOffset();
    final modePref = _settingsDs.getSeasonalModePreference();
    final lang = _settingsDs.getLanguageCode();
    final now = DateTime.now();
    final events = <Map<String, dynamic>>[];

    for (int d = 0; d < 14; d++) {
      final date = now.add(Duration(days: d));
      final hijri = HijriDateHelper.getHijriDate(date, dayOffset: hijriOffset);
      final isRamadan = hijri.month == 9 || modePref == 'ramadan';
      final isEidMorning = (hijri.month == 10 && hijri.day == 1) ||
          (hijri.month == 12 && hijri.day == 10);

      if (!isRamadan && !isEidMorning) continue;

      final sched = _calc.calculateSchedule(
        latitude: loc.lat,
        longitude: loc.lng,
        locationNameAr: loc.nameAr,
        locationNameEn: loc.nameEn,
        targetDate: date,
        hijriDayOffset: hijriOffset,
      );

      final fajr = sched.prayers
          .firstWhere((e) => e.type == PrayerType.fajr)
          .time;
      final sunrise = sched.prayers
          .firstWhere((e) => e.type == PrayerType.sunrise)
          .time;
      final maghrib = sched.prayers
          .firstWhere((e) => e.type == PrayerType.maghrib)
          .time;
      final isha = sched.prayers
          .firstWhere((e) => e.type == PrayerType.isha)
          .time;

      if (isRamadan) {
        if (p.ramadanSuhoorEnabled) {
          final suhoorAt =
              fajr.subtract(Duration(minutes: p.ramadanSuhoorOffsetMin));
          if (suhoorAt.isAfter(now.add(const Duration(seconds: 5)))) {
            events.add({
              'id': 6100 + d,
              'type': 'suhoor',
              'atMillis': suhoorAt.millisecondsSinceEpoch,
              'rawSound': 'pre_adhan_chime',
              'offsetMin': p.ramadanSuhoorOffsetMin,
            });
          }
        }
        if (p.ramadanTarawihEnabled) {
          final tarawihAt =
              isha.add(Duration(minutes: p.ramadanTarawihOffsetMin));
          if (tarawihAt.isAfter(now.add(const Duration(seconds: 5)))) {
            events.add({
              'id': 6200 + d,
              'type': 'tarawih',
              'atMillis': tarawihAt.millisecondsSinceEpoch,
              'rawSound': 'pre_adhan_chime',
              'offsetMin': p.ramadanTarawihOffsetMin,
            });
          }
        }
        final isOddQadr = (hijri.month == 9 && hijri.day >= 21 && hijri.day.isOdd) ||
            (modePref == 'ramadan' && d == 0);
        if (p.ramadanQadrEnabled && isOddQadr) {
          final nextSched = _calc.calculateSchedule(
            latitude: loc.lat,
            longitude: loc.lng,
            locationNameAr: loc.nameAr,
            locationNameEn: loc.nameEn,
            targetDate: date.add(const Duration(days: 1)),
            hijriDayOffset: hijriOffset,
          );
          final nextFajr = nextSched.prayers
              .firstWhere((e) => e.type == PrayerType.fajr)
              .time;
          final qiyamAt = SalawatScheduleCalculator.computeLastThirdOfNight(
            maghrib: maghrib,
            nextFajr: nextFajr,
          );
          if (qiyamAt.isAfter(now.add(const Duration(seconds: 5)))) {
            events.add({
              'id': 6300 + d,
              'type': 'qadr',
              'atMillis': qiyamAt.millisecondsSinceEpoch,
              'rawSound': 'pre_adhan_chime',
              'offsetMin': hijri.day,
            });
          }
        }
      }

      if (p.eidMorningTakbeerEnabled && isEidMorning) {
        final eidAt = sunrise.add(const Duration(minutes: 15));
        if (eidAt.isAfter(now.add(const Duration(seconds: 5)))) {
          events.add({
            'id': 6400 + d,
            'type': hijri.month == 10 ? 'eid_fitr' : 'eid_adha',
            'atMillis': eidAt.millisecondsSinceEpoch,
            'rawSound': 'takbeer_short',
            'offsetMin': 0,
          });
        }
      }
    }

    await _bridge.syncSeasonalAudioSchedule({
      'enabled': events.isNotEmpty,
      'languageCode': lang,
      'events': events,
    });
  }
}
