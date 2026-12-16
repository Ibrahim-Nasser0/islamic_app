import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class EidAudioState extends Equatable {
  final bool isPlaying;
  final bool isLooping;
  final Duration position;
  final Duration duration;

  const EidAudioState({
    this.isPlaying = false,
    this.isLooping = true,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  double get progress {
    if (duration.inMilliseconds <= 0) return 0;
    return (position.inMilliseconds / duration.inMilliseconds).clamp(0.0, 1.0);
  }

  EidAudioState copyWith({
    bool? isPlaying,
    bool? isLooping,
    Duration? position,
    Duration? duration,
  }) {
    return EidAudioState(
      isPlaying: isPlaying ?? this.isPlaying,
      isLooping: isLooping ?? this.isLooping,
      position: position ?? this.position,
      duration: duration ?? this.duration,
    );
  }

  @override
  List<Object?> get props => [isPlaying, isLooping, position, duration];
}

/// Manages compressed Eid Takbeerat playback lifecycle with loop and AudioFocus safety.
class EidAudioCubit extends Cubit<EidAudioState> {
  static final ValueNotifier<bool> globalIsPlaying = ValueNotifier(false);
  static EidAudioCubit? activeCubit;
  static const String _takbeerAsset = 'audio/seasonal/takbeerat_eid.mp3';
  AudioPlayer? _player;
  final List<StreamSubscription<dynamic>> _subs = [];
  bool _initialized = false;

  EidAudioCubit({AudioPlayer? player})
      : _player = player,
        super(const EidAudioState()) {
    activeCubit = this;
    if (_player != null) _bindPlayerStreams(_player!);
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final created = AudioPlayer();
    _player = created;
    _bindPlayerStreams(created);
    return created;
  }

  void _bindPlayerStreams(AudioPlayer player) {
    try {
      _subs.add(
        player.onDurationChanged.listen((d) {
          if (!isClosed) emit(state.copyWith(duration: d));
        }),
      );
      _subs.add(
        player.onPositionChanged.listen((p) {
          if (!isClosed) emit(state.copyWith(position: p));
        }),
      );
      _subs.add(
        player.onPlayerStateChanged.listen((s) {
          final playing = s == PlayerState.playing;
          globalIsPlaying.value = playing;
          if (!isClosed) emit(state.copyWith(isPlaying: playing));
        }),
      );
      _subs.add(
        player.onPlayerComplete.listen((_) {
          if (!isClosed && !state.isLooping) {
            globalIsPlaying.value = false;
            emit(state.copyWith(isPlaying: false, position: Duration.zero));
          }
        }),
      );
    } catch (e) {
      debugPrint('[EidAudioCubit] Failed binding audio streams: $e');
    }
  }

  Future<void> togglePlayPause() async {
    try {
      final p = _ensurePlayer();
      if (state.isPlaying) {
        await p.pause();
        return;
      }
      await p.setReleaseMode(
        state.isLooping ? ReleaseMode.loop : ReleaseMode.release,
      );
      if (!_initialized) {
        _initialized = true;
        await p.play(AssetSource(_takbeerAsset));
      } else {
        await p.resume();
      }
    } catch (e) {
      debugPrint('[EidAudioCubit] Playback toggle failed: $e');
    }
  }

  Future<void> toggleLoop() async {
    final next = !state.isLooping;
    emit(state.copyWith(isLooping: next));
    final p = _player;
    if (p == null) return;
    try {
      await p.setReleaseMode(
        next ? ReleaseMode.loop : ReleaseMode.release,
      );
    } catch (e) {
      debugPrint('[EidAudioCubit] Toggle loop failed: $e');
    }
  }

  Future<void> seekRatio(double ratio) async {
    final p = _player;
    if (p == null || state.duration.inMilliseconds <= 0) return;
    final targetMs =
        (state.duration.inMilliseconds * ratio.clamp(0.0, 1.0)).round();
    try {
      await p.seek(Duration(milliseconds: targetMs));
    } catch (e) {
      debugPrint('[EidAudioCubit] Seek failed: $e');
    }
  }

  Future<void> stopExternal() async {
    final p = _player;
    if (p == null || !state.isPlaying) return;
    try {
      await p.stop();
      _initialized = false;
      if (!isClosed) {
        emit(state.copyWith(isPlaying: false, position: Duration.zero));
      }
    } catch (e) {
      debugPrint('[EidAudioCubit] External stop failed: $e');
    }
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    final p = _player;
    if (p != null) {
      try {
        await p.stop().timeout(const Duration(milliseconds: 250));
        await p.dispose().timeout(const Duration(milliseconds: 250));
      } catch (e) {
        debugPrint('[EidAudioCubit] Dispose error: $e');
      }
    }
    if (activeCubit == this) activeCubit = null;
    globalIsPlaying.value = false;
    return super.close();
  }
}
