import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';

import '../../domain/repositories/adhan_repository.dart';
import '../models/adhan_args.dart';
import 'adhan_state.dart';

/// Cubit managing Adhan voice resolution, playback lifecycle, and alarm cancellation.
class AdhanCubit extends Cubit<AdhanState> {
  final AdhanRepository _repository;
  StreamSubscription<void>? _completionSubscription;

  AdhanCubit({
    required AdhanRepository repository,
    AdhanArgs? initialArgs,
  })  : _repository = repository,
        super(
          AdhanState.initial(
            initialArgs ??
                AdhanArgs(
                  prayerKey: 'fajr',
                  prayerName: '',
                  prayerTime: DateTime.now(),
                ),
          ),
        );

  Future<void> initialize(AdhanArgs args) async {
    emit(state.copyWith(args: args, isPlaying: true, audioFailed: false));

    await _completionSubscription?.cancel();
    _completionSubscription = _repository.onAudioComplete.listen(
      (_) {
        if (!isClosed && state.isPlaying) {
          emit(state.copyWith(isPlaying: false));
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('[AdhanCubit] Audio completion stream error: $error\n$stackTrace');
      },
    );

    final muadhinResult = await _repository.getSelectedMuadhin();
    if (isClosed) return;

    final selected = muadhinResult.fold(
      (failure) {
        debugPrint('[AdhanCubit] Using default muadhin fallback: ${failure.message}');
        return state.muadhin;
      },
      (m) => m,
    );

    emit(state.copyWith(muadhin: selected));

    final isFajr = args.prayerKey.toLowerCase() == 'fajr';
    final assetPath = isFajr ? selected.fajrAudioPath : selected.regularAudioPath;

    final playResult = await _repository.playAdhanAudio(assetPath: assetPath);
    if (isClosed) return;

    playResult.fold(
      (failure) {
        debugPrint('[AdhanCubit] Playback start failed: ${failure.message}');
        emit(state.copyWith(isPlaying: false, audioFailed: true));
      },
      (_) => _cancelNotificationIfAny(args.notificationId),
    );
  }

  Future<void> stopAdhan() async {
    await _cancelNotificationIfAny(state.args.notificationId);
    final stopResult = await _repository.stopAdhanAudio();
    stopResult.fold(
      (failure) => debugPrint('[AdhanCubit] stopAdhan warning: ${failure.message}'),
      (_) {},
    );
    if (!isClosed) {
      emit(state.copyWith(isPlaying: false));
    }
  }

  Future<void> dismissAdhan() async {
    await _cancelNotificationIfAny(state.args.notificationId);
    await _repository.stopAdhanAudio();
  }

  Future<void> _cancelNotificationIfAny(int? id) async {
    if (id == null) return;
    final res = await _repository.cancelNotification(id);
    res.fold(
      (failure) => debugPrint('[AdhanCubit] cancelNotification($id) failed: ${failure.message}'),
      (_) {},
    );
  }

  @override
  Future<void> close() async {
    await _completionSubscription?.cancel();
    await _repository.dispose();
    return super.close();
  }
}
