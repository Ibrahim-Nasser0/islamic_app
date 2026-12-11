import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../../notifications/domain/repositories/notification_scheduler_repository.dart';
import '../../../settings/data/datasources/settings_audio_store.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../../domain/entities/seasonal_entities.dart';
import '../../domain/repositories/seasonal_repository.dart';

/// Concrete [SeasonalRepository] backed by settings & audio notification stores.
class SeasonalRepositoryImpl implements SeasonalRepository {
  final SettingsLocalDataSource _settingsDs;
  final SettingsAudioStore? _audioStore;
  final NotificationSchedulerRepository? _scheduler;

  SeasonalRepositoryImpl({
    required SettingsLocalDataSource settingsDs,
    SettingsAudioStore? audioStore,
    NotificationSchedulerRepository? scheduler,
  })  : _settingsDs = settingsDs,
        _audioStore = audioStore,
        _scheduler = scheduler;

  @override
  Either<Failure, SeasonalPreferencesSnapshot> loadPreferences() {
    try {
      return Right((
        hijriDayOffset: _settingsDs.getHijriDayOffset(),
        preference: SeasonalModePreference.fromKey(
          _settingsDs.getSeasonalModePreference(),
        ),
        imsakOffsetMinutes: _settingsDs.getImsakOffsetMinutes(),
      ));
    } catch (e, stackTrace) {
      debugPrint('[SeasonalRepo] loadPreferences failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setPreference(SeasonalModePreference pref) async {
    try {
      await _settingsDs.setSeasonalModePreference(pref.key);
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[SeasonalRepo] setPreference failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> setImsakOffsetMinutes(int minutes) async {
    try {
      await _settingsDs.setImsakOffsetMinutes(minutes);
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[SeasonalRepo] setImsakOffset failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Either<Failure, AudioReminderPrefs> loadAudioPrefs() {
    try {
      return Right(_audioStore?.load() ?? const AudioReminderPrefs());
    } catch (e, stackTrace) {
      debugPrint('[SeasonalRepo] loadAudioPrefs failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> saveAndSyncAudioPrefs(
    AudioReminderPrefs prefs,
  ) async {
    try {
      await _audioStore?.save(prefs);
      await _scheduler?.syncSeasonalAudio(prefs: prefs);
      return const Right(null);
    } catch (e, stackTrace) {
      debugPrint('[SeasonalRepo] saveAndSyncAudio failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }
}
