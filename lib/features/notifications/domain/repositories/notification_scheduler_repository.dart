import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../../settings/presentation/models/muadhin_option.dart';

/// Single Source of Truth (SSOT) contract for scheduling all Noorak alerts & previews.
abstract class NotificationSchedulerRepository {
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
  });

  Future<void> scheduleDailyAzkar({
    required bool enabled,
    String? languageCode,
  });

  Future<void> syncAudioReminders({AudioReminderPrefs? prefs});
  Future<void> syncSalawat({AudioReminderPrefs? prefs});
  Future<void> syncSeasonalAudio({AudioReminderPrefs? prefs});

  Future<void> triggerPreviewAdhan({
    MuadhinOption? muadhin,
    String? languageCode,
    String? cityAr,
    String? cityEn,
  });

  Future<void> triggerPreviewAzkar({
    String categoryId = 'morning',
    String? languageCode,
  });
}
