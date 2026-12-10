import 'package:equatable/equatable.dart';

/// Sound style options for pre-Adhan prayer reminders.
enum PreAdhanTone {
  prayerVoice('prayer_voice', 'pre_tone_prayer_voice', 'pre_tone_prayer_voice_sub'),
  zedgeCall('zedge_call', 'pre_tone_zedge', 'pre_tone_zedge_sub'),
  chime('chime', 'pre_tone_chime', 'pre_tone_chime_sub'),
  silent('silent', 'pre_tone_silent', 'pre_tone_silent_sub');

  final String key;
  final String titleKey;
  final String subtitleKey;

  const PreAdhanTone(this.key, this.titleKey, this.subtitleKey);

  static PreAdhanTone fromKey(String? raw) => values.firstWhere(
        (t) => t.key == raw,
        orElse: () => PreAdhanTone.prayerVoice,
      );

  /// Android res/raw resource identifier (without extension) for [prayerKey].
  String rawNameForPrayer(String prayerKey) {
    switch (this) {
      case PreAdhanTone.prayerVoice:
        final p = prayerKey.toLowerCase();
        if (const {'fajr', 'dhuhr', 'asr', 'maghrib', 'isha'}.contains(p)) {
          return 'pre_adhan_$p';
        }
        return 'pre_adhan_chime';
      case PreAdhanTone.zedgeCall:
        return 'pre_adhan_zedge';
      case PreAdhanTone.chime:
        return 'pre_adhan_chime';
      case PreAdhanTone.silent:
        return '';
    }
  }

  /// Flutter asset path relative to `assets/` for in-app preview playback.
  String? previewAssetPath([String prayerKey = 'asr']) {
    switch (this) {
      case PreAdhanTone.prayerVoice:
        return 'audio/tones/pre_adhan_$prayerKey.mp3';
      case PreAdhanTone.zedgeCall:
        return 'audio/tones/pre_adhan_zedge.mp3';
      case PreAdhanTone.chime:
        return 'audio/tones/pre_adhan_chime.wav';
      case PreAdhanTone.silent:
        return null;
    }
  }
}

/// Sound options for recurring "Salli Ala Muhammad" reminders.
enum SalawatSoundMode {
  voice('voice', 'salawat_sound_voice'),
  chime('chime', 'salawat_sound_chime'),
  silent('silent', 'salawat_sound_silent');

  final String key;
  final String titleKey;

  const SalawatSoundMode(this.key, this.titleKey);

  static SalawatSoundMode fromKey(String? raw) => values.firstWhere(
        (m) => m.key == raw,
        orElse: () => SalawatSoundMode.voice,
      );

  String get rawName => switch (this) {
        SalawatSoundMode.voice => 'salawat_voice',
        SalawatSoundMode.chime => 'pre_adhan_chime',
        SalawatSoundMode.silent => '',
      };

  String? get assetPath => switch (this) {
        SalawatSoundMode.voice => 'audio/tones/salawat_voice.mp3',
        SalawatSoundMode.chime => 'audio/tones/pre_adhan_chime.wav',
        SalawatSoundMode.silent => null,
      };
}

/// Immutable preferences governing all Phase 5 audio & periodic reminders.
class AudioReminderPrefs extends Equatable {
  final int prePrayerOffsetMinutes;
  final PreAdhanTone prePrayerTone;
  final bool salawatEnabled;
  final int salawatIntervalMinutes;
  final bool salawatQuietEnabled;
  final int salawatQuietStartMinutes;
  final int salawatQuietEndMinutes;
  final SalawatSoundMode salawatSoundMode;
  final bool salawatQuickActionEnabled;
  final bool ramadanSuhoorEnabled;
  final int ramadanSuhoorOffsetMin;
  final bool ramadanTarawihEnabled;
  final int ramadanTarawihOffsetMin;
  final bool ramadanQadrEnabled;
  final bool eidMorningTakbeerEnabled;
  final bool postPrayerCheckinEnabled;
  final int postPrayerDelayMinutes;
  final int postPrayerSnoozeMinutes;
  final bool postPrayerSilent;

  const AudioReminderPrefs({
    this.prePrayerOffsetMinutes = 5,
    this.prePrayerTone = PreAdhanTone.prayerVoice,
    this.salawatEnabled = false,
    this.salawatIntervalMinutes = 60,
    this.salawatQuietEnabled = true,
    this.salawatQuietStartMinutes = 23 * 60,
    this.salawatQuietEndMinutes = 5 * 60,
    this.salawatSoundMode = SalawatSoundMode.voice,
    this.salawatQuickActionEnabled = true,
    this.ramadanSuhoorEnabled = true,
    this.ramadanSuhoorOffsetMin = 45,
    this.ramadanTarawihEnabled = true,
    this.ramadanTarawihOffsetMin = 20,
    this.ramadanQadrEnabled = true,
    this.eidMorningTakbeerEnabled = true,
    this.postPrayerCheckinEnabled = false,
    this.postPrayerDelayMinutes = 30,
    this.postPrayerSnoozeMinutes = 15,
    this.postPrayerSilent = false,
  });

  AudioReminderPrefs copyWith({
    int? prePrayerOffsetMinutes,
    PreAdhanTone? prePrayerTone,
    bool? salawatEnabled,
    int? salawatIntervalMinutes,
    bool? salawatQuietEnabled,
    int? salawatQuietStartMinutes,
    int? salawatQuietEndMinutes,
    SalawatSoundMode? salawatSoundMode,
    bool? salawatQuickActionEnabled,
    bool? ramadanSuhoorEnabled,
    int? ramadanSuhoorOffsetMin,
    bool? ramadanTarawihEnabled,
    int? ramadanTarawihOffsetMin,
    bool? ramadanQadrEnabled,
    bool? eidMorningTakbeerEnabled,
    bool? postPrayerCheckinEnabled,
    int? postPrayerDelayMinutes,
    int? postPrayerSnoozeMinutes,
    bool? postPrayerSilent,
  }) {
    return AudioReminderPrefs(
      prePrayerOffsetMinutes:
          (prePrayerOffsetMinutes ?? this.prePrayerOffsetMinutes).clamp(5, 30),
      prePrayerTone: prePrayerTone ?? this.prePrayerTone,
      salawatEnabled: salawatEnabled ?? this.salawatEnabled,
      salawatIntervalMinutes:
          (salawatIntervalMinutes ?? this.salawatIntervalMinutes).clamp(5, 720),
      salawatQuietEnabled: salawatQuietEnabled ?? this.salawatQuietEnabled,
      salawatQuietStartMinutes:
          (salawatQuietStartMinutes ?? this.salawatQuietStartMinutes) % 1440,
      salawatQuietEndMinutes:
          (salawatQuietEndMinutes ?? this.salawatQuietEndMinutes) % 1440,
      salawatSoundMode: salawatSoundMode ?? this.salawatSoundMode,
      salawatQuickActionEnabled:
          salawatQuickActionEnabled ?? this.salawatQuickActionEnabled,
      ramadanSuhoorEnabled: ramadanSuhoorEnabled ?? this.ramadanSuhoorEnabled,
      ramadanSuhoorOffsetMin:
          (ramadanSuhoorOffsetMin ?? this.ramadanSuhoorOffsetMin).clamp(15, 90),
      ramadanTarawihEnabled:
          ramadanTarawihEnabled ?? this.ramadanTarawihEnabled,
      ramadanTarawihOffsetMin:
          (ramadanTarawihOffsetMin ?? this.ramadanTarawihOffsetMin).clamp(10, 45),
      ramadanQadrEnabled: ramadanQadrEnabled ?? this.ramadanQadrEnabled,
      eidMorningTakbeerEnabled:
          eidMorningTakbeerEnabled ?? this.eidMorningTakbeerEnabled,
      postPrayerCheckinEnabled:
          postPrayerCheckinEnabled ?? this.postPrayerCheckinEnabled,
      postPrayerDelayMinutes:
          (postPrayerDelayMinutes ?? this.postPrayerDelayMinutes).clamp(5, 120),
      postPrayerSnoozeMinutes:
          (postPrayerSnoozeMinutes ?? this.postPrayerSnoozeMinutes).clamp(5, 45),
      postPrayerSilent: postPrayerSilent ?? this.postPrayerSilent,
    );
  }

  @override
  List<Object?> get props => [
        prePrayerOffsetMinutes, prePrayerTone, salawatEnabled, salawatIntervalMinutes,
        salawatQuietEnabled, salawatQuietStartMinutes, salawatQuietEndMinutes,
        salawatSoundMode, salawatQuickActionEnabled, ramadanSuhoorEnabled,
        ramadanSuhoorOffsetMin, ramadanTarawihEnabled, ramadanTarawihOffsetMin,
        ramadanQadrEnabled, eidMorningTakbeerEnabled, postPrayerCheckinEnabled,
        postPrayerDelayMinutes, postPrayerSnoozeMinutes, postPrayerSilent,
      ];
}
