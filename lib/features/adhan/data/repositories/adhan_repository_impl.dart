import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/errors/failure.dart';
import '../../../notifications/data/datasources/local_notifications_service.dart';
import '../../../settings/data/datasources/settings_local_data_source.dart';
import '../../../settings/presentation/models/muadhin_option.dart';
import '../../domain/repositories/adhan_repository.dart';
import '../datasources/adhan_audio_service.dart';

/// Concrete implementation of [AdhanRepository] with explicit failure mapping.
class AdhanRepositoryImpl implements AdhanRepository {
  final SettingsLocalDataSource _settingsDataSource;
  final AdhanAudioService _audioService;
  final LocalNotificationsService _notificationService;

  AdhanRepositoryImpl({
    required SettingsLocalDataSource settingsDataSource,
    required AdhanAudioService audioService,
    required LocalNotificationsService notificationService,
  })  : _settingsDataSource = settingsDataSource,
        _audioService = audioService,
        _notificationService = notificationService;

  @override
  Stream<void> get onAudioComplete => _audioService.onComplete;

  Future<Either<Failure, T>> _guard<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return Right(await action());
    } catch (e, stackTrace) {
      debugPrint('[AdhanRepository] $operation failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, MuadhinOption>> getSelectedMuadhin() async {
    try {
      final savedId = _settingsDataSource.getMuadhinVoice();
      final selected = MuadhinOption.defaultList.firstWhere(
        (m) => m.id == savedId,
        orElse: () => MuadhinOption.defaultList.first,
      );
      return Right(selected);
    } catch (e, stackTrace) {
      debugPrint('[AdhanRepository] getSelectedMuadhin failed: $e\n$stackTrace');
      return Left(CacheFailure(e.toString(), message: e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> playAdhanAudio({required String assetPath}) =>
      _guard('playAdhanAudio($assetPath)', () => _audioService.playAsset(assetPath));

  @override
  Future<Either<Failure, void>> stopAdhanAudio() =>
      _guard('stopAdhanAudio', _audioService.stop);

  @override
  Future<Either<Failure, void>> cancelNotification(int notificationId) => _guard(
        'cancelNotification($notificationId)',
        () => _notificationService.cancel(notificationId),
      );

  @override
  Future<void> dispose() async {
    try {
      await _audioService.stop();
      await _audioService.dispose();
    } catch (e) {
      // Non-critical: player may already be released on native teardown
      debugPrint('[AdhanRepository] dispose warning: $e');
    }
  }
}
