import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/audio_reminder_prefs.dart';

/// SharedPreferences store dedicated to Phase 5 audio & periodic reminder prefs.
class SettingsAudioStore {
  static const _kPreOffset = 'audio_pre_prayer_offset_min';
  static const _kPreTone = 'audio_pre_prayer_tone';
  static const _kSalawatEnabled = 'audio_salawat_enabled';
  static const _kSalawatInterval = 'audio_salawat_interval_min';
  static const _kQuietEnabled = 'audio_salawat_quiet_enabled';
  static const _kQuietStart = 'audio_salawat_quiet_start_min';
  static const _kQuietEnd = 'audio_salawat_quiet_end_min';
  static const _kSalawatSound = 'audio_salawat_sound_mode';
  static const _kSalawatQuickAction = 'audio_salawat_quick_action';
  static const _kSuhoorEnabled = 'audio_ramadan_suhoor_enabled';
  static const _kSuhoorOffset = 'audio_ramadan_suhoor_offset_min';
  static const _kTarawihEnabled = 'audio_ramadan_tarawih_enabled';
  static const _kTarawihOffset = 'audio_ramadan_tarawih_offset_min';
  static const _kQadrEnabled = 'audio_ramadan_qadr_enabled';
  static const _kEidTakbeerEnabled = 'audio_eid_takbeer_enabled';
  static const _kPostEnabled = 'audio_post_prayer_enabled';
  static const _kPostDelay = 'audio_post_prayer_delay_min';
  static const _kPostSnooze = 'audio_post_prayer_snooze_min';
  static const _kPostSilent = 'audio_post_prayer_silent';

  final SharedPreferences _prefs;

  const SettingsAudioStore(this._prefs);

  AudioReminderPrefs load() {
    return AudioReminderPrefs(
      prePrayerOffsetMinutes: (_prefs.getInt(_kPreOffset) ?? 5).clamp(5, 30),
      prePrayerTone: PreAdhanTone.fromKey(_prefs.getString(_kPreTone)),
      salawatEnabled: _prefs.getBool(_kSalawatEnabled) ?? false,
      salawatIntervalMinutes:
          (_prefs.getInt(_kSalawatInterval) ?? 60).clamp(5, 720),
      salawatQuietEnabled: _prefs.getBool(_kQuietEnabled) ?? true,
      salawatQuietStartMinutes: (_prefs.getInt(_kQuietStart) ?? 23 * 60) % 1440,
      salawatQuietEndMinutes: (_prefs.getInt(_kQuietEnd) ?? 5 * 60) % 1440,
      salawatSoundMode:
          SalawatSoundMode.fromKey(_prefs.getString(_kSalawatSound)),
      salawatQuickActionEnabled: _prefs.getBool(_kSalawatQuickAction) ?? true,
      ramadanSuhoorEnabled: _prefs.getBool(_kSuhoorEnabled) ?? true,
      ramadanSuhoorOffsetMin: (_prefs.getInt(_kSuhoorOffset) ?? 45).clamp(15, 90),
      ramadanTarawihEnabled: _prefs.getBool(_kTarawihEnabled) ?? true,
      ramadanTarawihOffsetMin:
          (_prefs.getInt(_kTarawihOffset) ?? 20).clamp(10, 45),
      ramadanQadrEnabled: _prefs.getBool(_kQadrEnabled) ?? true,
      eidMorningTakbeerEnabled: _prefs.getBool(_kEidTakbeerEnabled) ?? true,
      postPrayerCheckinEnabled: _prefs.getBool(_kPostEnabled) ?? false,
      postPrayerDelayMinutes: (_prefs.getInt(_kPostDelay) ?? 30).clamp(5, 120),
      postPrayerSnoozeMinutes: (_prefs.getInt(_kPostSnooze) ?? 15).clamp(5, 45),
      postPrayerSilent: _prefs.getBool(_kPostSilent) ?? false,
    );
  }

  Future<void> save(AudioReminderPrefs p) async {
    await _prefs.setInt(_kPreOffset, p.prePrayerOffsetMinutes);
    await _prefs.setString(_kPreTone, p.prePrayerTone.key);
    await _prefs.setBool(_kSalawatEnabled, p.salawatEnabled);
    await _prefs.setInt(_kSalawatInterval, p.salawatIntervalMinutes);
    await _prefs.setBool(_kQuietEnabled, p.salawatQuietEnabled);
    await _prefs.setInt(_kQuietStart, p.salawatQuietStartMinutes);
    await _prefs.setInt(_kQuietEnd, p.salawatQuietEndMinutes);
    await _prefs.setString(_kSalawatSound, p.salawatSoundMode.key);
    await _prefs.setBool(_kSalawatQuickAction, p.salawatQuickActionEnabled);
    await _prefs.setBool(_kSuhoorEnabled, p.ramadanSuhoorEnabled);
    await _prefs.setInt(_kSuhoorOffset, p.ramadanSuhoorOffsetMin);
    await _prefs.setBool(_kTarawihEnabled, p.ramadanTarawihEnabled);
    await _prefs.setInt(_kTarawihOffset, p.ramadanTarawihOffsetMin);
    await _prefs.setBool(_kQadrEnabled, p.ramadanQadrEnabled);
    await _prefs.setBool(_kEidTakbeerEnabled, p.eidMorningTakbeerEnabled);
    await _prefs.setBool(_kPostEnabled, p.postPrayerCheckinEnabled);
    await _prefs.setInt(_kPostDelay, p.postPrayerDelayMinutes);
    await _prefs.setInt(_kPostSnooze, p.postPrayerSnoozeMinutes);
    await _prefs.setBool(_kPostSilent, p.postPrayerSilent);
  }
}
