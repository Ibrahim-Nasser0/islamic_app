import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Injectable audio playback abstraction for Windows Adhan & voice alerts.
abstract class WindowsAlarmAudioPlayer {
  bool get isPlaying;
  Future<void> playAsset(String assetPath, {double volume = 0.85});
  Future<void> stop();
  Future<void> setVolume(double volume);
  Future<void> dispose();
}

/// Concrete [WindowsAlarmAudioPlayer] backed by `audioplayers_windows`.
class AudioPlayersWindowsAlarmPlayer implements WindowsAlarmAudioPlayer {
  AudioPlayer? _player;
  bool _isPlaying = false;
  StreamSubscription<void>? _completeSub;

  @override
  bool get isPlaying => _isPlaying;

  AudioPlayer _ensurePlayer() {
    if (_player != null) return _player!;
    final p = AudioPlayer();
    _completeSub = p.onPlayerComplete.listen((_) => _isPlaying = false);
    _player = p;
    return p;
  }

  @override
  Future<void> playAsset(String assetPath, {double volume = 0.85}) async {
    try {
      final p = _ensurePlayer();
      await p.stop();
      await p.setVolume(volume.clamp(0.0, 1.0));
      await p.play(AssetSource(assetPath));
      _isPlaying = true;
    } catch (e) {
      _isPlaying = false;
      debugPrint('[WindowsAlarmAudioPlayer] playAsset($assetPath) failed: $e');
    }
  }

  @override
  Future<void> stop() async {
    try {
      _isPlaying = false;
      await _player?.stop();
    } catch (e) {
      debugPrint('[WindowsAlarmAudioPlayer] stop failed: $e');
    }
  }

  @override
  Future<void> setVolume(double volume) async {
    try {
      await _player?.setVolume(volume.clamp(0.0, 1.0));
    } catch (e) {
      debugPrint('[WindowsAlarmAudioPlayer] setVolume failed: $e');
    }
  }

  @override
  Future<void> dispose() async {
    try {
      _isPlaying = false;
      await _completeSub?.cancel();
      await _player?.dispose();
      _player = null;
    } catch (e) {
      debugPrint('[WindowsAlarmAudioPlayer] dispose failed: $e');
    }
  }
}
