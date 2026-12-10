import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/services/native/native_alarm_bridge_service.dart';
import '../../../../core/services/notification/audio_reminders_scheduler.dart';
import '../../../../core/services/notification/azkar_alarm_scheduler.dart';
import '../../../../core/services/notification/prayer_alarm_scheduler.dart';
import '../../data/datasources/settings_audio_store.dart';
import '../../data/datasources/settings_local_data_source.dart';
import '../../domain/entities/audio_reminder_prefs.dart';
import '../models/muadhin_option.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsLocalDataSource _localDataSource;
  final SettingsAudioStore? _audioStore;
  final PrayerAlarmScheduler? _alarmScheduler;
  final AzkarAlarmScheduler? _azkarScheduler;
  final AudioRemindersScheduler? _audioScheduler;
  final NativeAlarmBridgeService? _nativeBridge;

  SettingsCubit(
    this._localDataSource, {
    SettingsAudioStore? audioStore,
    PrayerAlarmScheduler? alarmScheduler,
    AzkarAlarmScheduler? azkarScheduler,
    AudioRemindersScheduler? audioScheduler,
    NativeAlarmBridgeService? nativeBridge,
  })  : _audioStore = audioStore,
        _alarmScheduler = alarmScheduler,
        _azkarScheduler = azkarScheduler,
        _audioScheduler = audioScheduler,
        _nativeBridge = nativeBridge,
        super(_createInitialState(_localDataSource, audioStore));

  static SettingsState _createInitialState(
    SettingsLocalDataSource ds,
    SettingsAudioStore? audioStore,
  ) {
    final loc = ds.getLocation();
    final savedMuadhinId = ds.getMuadhinVoice();
    final selectedMuadhin = MuadhinOption.defaultList.firstWhere(
      (m) => m.id == savedMuadhinId,
      orElse: () => MuadhinOption.defaultList.first,
    );
    return SettingsState(
      prayerNotification: ds.getPrayerNotification(),
      prePrayerNotification: ds.getPrePrayerNotification(),
      azkarNotification: ds.getAzkarNotification(),
      athanSound: ds.getAthanSound(),
      adhanLockscreen: ds.getAdhanLockscreen(),
      selectedMuadhin: selectedMuadhin,
      locationNameAr: loc.nameAr, locationNameEn: loc.nameEn,
      latitude: loc.lat, longitude: loc.lng, isManualLocation: loc.isManual,
      languageCode: ds.getLanguageCode(),
      seasonalModePreference: ds.getSeasonalModePreference(),
      audioPrefs: audioStore?.load() ?? const AudioReminderPrefs(),
    );
  }

  Future<void> refreshReliability() async {
    final map = await _nativeBridge?.checkReliability();
    if (map != null && !isClosed) emit(state.copyWith(reliability: map));
  }

  Future<void> fixMissingPermissions() async {
    final rel = state.reliability;
    if (rel['notifications'] == false) {
      await _nativeBridge?.openNotificationSettings();
    } else if (rel['exactAlarms'] == false) {
      await _nativeBridge?.openExactAlarmSettings();
    } else if (rel['fullScreenIntent'] == false) {
      await _nativeBridge?.openFullScreenIntentSettings();
    } else {
      await _nativeBridge?.openBatterySettings();
    }
    await refreshReliability();
  }

  Future<void> previewNativeAdhan() =>
      _alarmScheduler?.triggerPreviewAdhan(
        muadhin: state.selectedMuadhin, languageCode: state.languageCode,
        cityAr: state.locationNameAr, cityEn: state.locationNameEn,
      ) ?? Future.value();

  Future<void> previewNativeAzkar() =>
      _azkarScheduler?.triggerPreviewAzkar(categoryId: 'morning', languageCode: state.languageCode) ??
      Future.value();

  Future<void> setPrayerNotification(bool v) async {
    emit(state.copyWith(prayerNotification: v));
    await _localDataSource.setPrayerNotification(v);
    _rescheduleAlarms();
  }

  Future<void> setPrePrayerNotification(bool v) async {
    emit(state.copyWith(prePrayerNotification: v));
    await _localDataSource.setPrePrayerNotification(v);
    _rescheduleAlarms();
  }

  Future<void> setAzkarNotification(bool v) async {
    emit(state.copyWith(azkarNotification: v));
    await _localDataSource.setAzkarNotification(v);
    _azkarScheduler?.scheduleDailyAzkar(enabled: v, languageCode: state.languageCode);
  }

  Future<void> setAthanSound(bool v) async {
    emit(state.copyWith(athanSound: v));
    await _localDataSource.setAthanSound(v);
    _rescheduleAlarms();
  }

  Future<void> setAdhanLockscreen(bool v) async {
    emit(state.copyWith(adhanLockscreen: v));
    await _localDataSource.setAdhanLockscreen(v);
    _rescheduleAlarms();
  }

  Future<void> setMuadhinVoice(MuadhinOption muadhin) async {
    emit(state.copyWith(selectedMuadhin: muadhin));
    await _localDataSource.setMuadhinVoice(muadhin.id);
    _rescheduleAlarms();
  }

  Future<void> setLanguageCode(String code) async {
    emit(state.copyWith(languageCode: code));
    await _localDataSource.setLanguageCode(code);
    _rescheduleAlarms();
    _azkarScheduler?.scheduleDailyAzkar(enabled: state.azkarNotification, languageCode: code);
    _audioScheduler?.syncAll(prefs: state.audioPrefs);
  }

  Future<void> setSeasonalModePreference(String prefKey) async {
    emit(state.copyWith(seasonalModePreference: prefKey));
    await _localDataSource.setSeasonalModePreference(prefKey);
    _audioScheduler?.syncSeasonalAudio(prefs: state.audioPrefs);
  }

  /// Atomically transforms live [SettingsState.audioPrefs] so modal sheets never clobber updates.
  Future<void> patchAudioPrefs(
    AudioReminderPrefs Function(AudioReminderPrefs current) transform, {
    bool reschedulePrayers = false,
    bool syncSalawat = false,
    bool syncSeasonal = false,
  }) =>
      updateAudioPrefs(
        transform(state.audioPrefs),
        reschedulePrayers: reschedulePrayers,
        syncSalawat: syncSalawat,
        syncSeasonal: syncSeasonal,
      );

  Future<void> updateAudioPrefs(
    AudioReminderPrefs next, {
    bool reschedulePrayers = false,
    bool syncSalawat = false,
    bool syncSeasonal = false,
  }) async {
    if (!isClosed) emit(state.copyWith(audioPrefs: next));
    await _audioStore?.save(next);
    if (reschedulePrayers) _rescheduleAlarms();
    if (syncSalawat) _audioScheduler?.syncSalawat(prefs: next);
    if (syncSeasonal) _audioScheduler?.syncSeasonalAudio(prefs: next);
  }

  Future<void> setManualLocation({
    required double lat, required double lng, required String nameAr, required String nameEn,
  }) async {
    emit(state.copyWith(latitude: lat, longitude: lng, locationNameAr: nameAr, locationNameEn: nameEn, isManualLocation: true));
    await _localDataSource.setManualLocation(lat: lat, lng: lng, nameAr: nameAr, nameEn: nameEn);
    _rescheduleAlarms();
  }

  Future<void> resetToGps({
    required double lat, required double lng, required String nameAr, required String nameEn,
  }) async {
    emit(state.copyWith(latitude: lat, longitude: lng, locationNameAr: nameAr, locationNameEn: nameEn, isManualLocation: false));
    await _localDataSource.resetToGps();
    _rescheduleAlarms();
  }

  void _rescheduleAlarms() => _alarmScheduler?.schedulePrayerAlarms(
        latitude: state.latitude, longitude: state.longitude,
        adhanEnabled: state.prayerNotification && state.athanSound,
        preAlertEnabled: state.prayerNotification && state.prePrayerNotification,
        lockscreenEnabled: state.adhanLockscreen, languageCode: state.languageCode,
        muadhin: state.selectedMuadhin, cityAr: state.locationNameAr, cityEn: state.locationNameEn,
      );
}
