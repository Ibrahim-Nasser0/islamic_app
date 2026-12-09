import 'package:audioplayers/audioplayers.dart';

/// Platform audio abstraction enabling clean Adhan playback and unit testing.
abstract class AdhanAudioService {
  Stream<void> get onComplete;
  Future<void> playAsset(String assetPath);
  Future<void> stop();
  Future<void> dispose();
}

/// Default [AdhanAudioService] backed by `package:audioplayers`.
class AudioPlayersAdhanService implements AdhanAudioService {
  final AudioPlayer _player;

  AudioPlayersAdhanService({AudioPlayer? player})
      : _player = player ?? AudioPlayer();

  @override
  Stream<void> get onComplete => _player.onPlayerComplete;

  @override
  Future<void> playAsset(String assetPath) async {
    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.play(AssetSource(assetPath));
  }

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
