import '../../../home/data/datasources/prayer_calculation_service.dart';
import '../../../settings/data/datasources/settings_audio_store.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../../settings/presentation/models/muadhin_option.dart';
import '../../domain/repositories/alarm_platform_gateway.dart';
import '../../domain/repositories/notification_scheduler_repository.dart';
import '../builders/azkar_schedule_payload_builder.dart';
import '../builders/prayer_schedule_payload_builder.dart';
import '../builders/seasonal_schedule_payload_builder.dart';
import '../datasources/local_notifications_service.dart';

/// Unified scheduler repository delegating all alerts through [AlarmPlatformGateway].
class NotificationSchedulerRepositoryImpl
    implements NotificationSchedulerRepository {
  final AlarmPlatformGateway _gateway;
  final LocalNotificationsService _localNotifications;
  final SettingsLocalDataSource _settingsDs;
  final SettingsAudioStore _audioStore;
  final PrayerSchedulePayloadBuilder _prayerBuilder;
  final AzkarSchedulePayloadBuilder _azkarBuilder;
  final SeasonalSchedulePayloadBuilder _seasonalBuilder;

  NotificationSchedulerRepositoryImpl({
    required AlarmPlatformGateway gateway,
    required LocalNotificationsService localNotifications,
    required SettingsLocalDataSource settingsDs,
    required SettingsAudioStore audioStore,
    required PrayerCalculationService calculationService,
    PrayerSchedulePayloadBuilder? prayerBuilder,
    AzkarSchedulePayloadBuilder? azkarBuilder,
    SeasonalSchedulePayloadBuilder? seasonalBuilder,
  })  : _gateway = gateway,
        _localNotifications = localNotifications,
        _settingsDs = settingsDs,
        _audioStore = audioStore,
        _prayerBuilder =
            prayerBuilder ?? PrayerSchedulePayloadBuilder(calculationService),
        _azkarBuilder = azkarBuilder ?? const AzkarSchedulePayloadBuilder(),
        _seasonalBuilder = seasonalBuilder ??
            SeasonalSchedulePayloadBuilder(calculationService);

  @override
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
    await _localNotifications.cleanLegacyScheduledIdsOnce();
    if (!_gateway.isSupportedPlatform) return;

    final audioPrefs = _audioStore.load();
    final postCheckinEnabled = audioPrefs.postPrayerCheckinEnabled;
    if (!adhanEnabled && !preAlertEnabled && !postCheckinEnabled) {
      await _gateway.cancelAllPrayerAlarms();
      return;
    }

    final savedLoc = _settingsDs.getLocation();
    final payload = _prayerBuilder.buildSchedulePayload(
      latitude: latitude,
      longitude: longitude,
      adhanEnabled: adhanEnabled,
      preAlertEnabled: preAlertEnabled,
      lockscreenEnabled: lockscreenEnabled ?? _settingsDs.getAdhanLockscreen(),
      languageCode: languageCode ?? _settingsDs.getLanguageCode(),
      muadhin: muadhin ?? _resolveMuadhin(),
      audioPrefs: audioPrefs,
      hijriDayOffset: _settingsDs.getHijriDayOffset(),
      cityAr: cityAr ?? savedLoc.nameAr,
      cityEn: cityEn ?? savedLoc.nameEn,
    );
    await _gateway.syncPrayerSchedule(payload);
  }

  @override
  Future<void> scheduleDailyAzkar({
    required bool enabled,
    String? languageCode,
  }) async {
    await _localNotifications.cleanLegacyScheduledIdsOnce();
    if (!_gateway.isSupportedPlatform) return;
    if (!enabled) {
      await _gateway.cancelAllAzkarAlarms();
      return;
    }

    final payload = _azkarBuilder.buildSchedulePayload(
      enabled: enabled,
      languageCode: languageCode ?? _settingsDs.getLanguageCode(),
    );
    await _gateway.syncAzkarSchedule(payload);
  }

  @override
  Future<void> syncAudioReminders({AudioReminderPrefs? prefs}) async {
    final resolved = prefs ?? _audioStore.load();
    await syncSalawat(prefs: resolved);
    await syncSeasonalAudio(prefs: resolved);
  }

  @override
  Future<void> syncSalawat({AudioReminderPrefs? prefs}) async {
    if (!_gateway.isSupportedPlatform) return;
    final payload = _seasonalBuilder.buildSalawatPayload(
      prefs: prefs ?? _audioStore.load(),
      languageCode: _settingsDs.getLanguageCode(),
    );
    await _gateway.syncSalawatSchedule(payload);
  }

  @override
  Future<void> syncSeasonalAudio({AudioReminderPrefs? prefs}) async {
    if (!_gateway.isSupportedPlatform) return;
    final loc = _settingsDs.getLocation();
    final payload = _seasonalBuilder.buildSeasonalAudioPayload(
      prefs: prefs ?? _audioStore.load(),
      notificationsAllowed: _settingsDs.getPrayerNotification(),
      latitude: loc.lat,
      longitude: loc.lng,
      locationNameAr: loc.nameAr,
      locationNameEn: loc.nameEn,
      hijriDayOffset: _settingsDs.getHijriDayOffset(),
      seasonalModePref: _settingsDs.getSeasonalModePreference(),
      languageCode: _settingsDs.getLanguageCode(),
    );
    await _gateway.syncSeasonalAudioSchedule(payload);
  }

  @override
  Future<void> triggerPreviewAdhan({
    MuadhinOption? muadhin,
    String? languageCode,
    String? cityAr,
    String? cityEn,
  }) async {
    final savedLoc = _settingsDs.getLocation();
    final payload = _prayerBuilder.buildPreviewPayload(
      muadhin: muadhin ?? _resolveMuadhin(),
      languageCode: languageCode ?? _settingsDs.getLanguageCode(),
      hijriDayOffset: _settingsDs.getHijriDayOffset(),
      cityAr: cityAr ?? savedLoc.nameAr,
      cityEn: cityEn ?? savedLoc.nameEn,
    );
    await _gateway.previewNativeAdhan(payload);
  }

  @override
  Future<void> triggerPreviewAzkar({
    String categoryId = 'morning',
    String? languageCode,
  }) async {
    final payload = _azkarBuilder.buildPreviewPayload(
      categoryId: categoryId,
      languageCode: languageCode ?? _settingsDs.getLanguageCode(),
    );
    await _gateway.previewNativeAzkar(payload);
  }

  MuadhinOption _resolveMuadhin() {
    final saved = _settingsDs.getMuadhinVoice();
    return MuadhinOption.defaultList.firstWhere(
      (m) => m.id == saved,
      orElse: () => MuadhinOption.defaultList.first,
    );
  }
}
