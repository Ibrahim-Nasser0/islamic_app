import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../settings/domain/entities/audio_reminder_prefs.dart';
import '../entities/seasonal_entities.dart';

/// Persisted seasonal configuration values needed by [SeasonalCubit].
typedef SeasonalPreferencesSnapshot = ({
  int hijriDayOffset,
  SeasonalModePreference preference,
  int imsakOffsetMinutes,
});

/// Domain contract isolating seasonal settings and Ramadan/Eid audio sync.
abstract class SeasonalRepository {
  Either<Failure, SeasonalPreferencesSnapshot> loadPreferences();
  Future<Either<Failure, void>> setPreference(SeasonalModePreference pref);
  Future<Either<Failure, void>> setImsakOffsetMinutes(int minutes);
  Either<Failure, AudioReminderPrefs> loadAudioPrefs();
  Future<Either<Failure, void>> saveAndSyncAudioPrefs(AudioReminderPrefs prefs);
}
