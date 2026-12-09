import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../../../settings/presentation/models/muadhin_option.dart';

/// Contract handling Adhan playback, muezzin lookup, and active alarm dismissal.
abstract class AdhanRepository {
  /// Emits whenever the current Adhan playback completes naturally.
  Stream<void> get onAudioComplete;

  /// Resolves the user's configured [MuadhinOption] from local settings.
  Future<Either<Failure, MuadhinOption>> getSelectedMuadhin();

  /// Starts playing the Adhan audio asset for the given path.
  Future<Either<Failure, void>> playAdhanAudio({required String assetPath});

  /// Stops active Adhan playback immediately.
  Future<Either<Failure, void>> stopAdhanAudio();

  /// Dismisses the associated OS notification if present.
  Future<Either<Failure, void>> cancelNotification(int notificationId);

  /// Releases underlying audio resources when the owning flow closes.
  Future<void> dispose();
}
