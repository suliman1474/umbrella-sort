import 'package:audioplayers/audioplayers.dart';

class LaneAudio {
  final AudioPlayer _music = AudioPlayer();
  final AudioPlayer _sfx = AudioPlayer();
  bool musicOn = true;
  bool effectsOn = true;
  bool _musicStarted = false;

  Future<void> apply({required bool music, required bool effects}) async {
    musicOn = music;
    effectsOn = effects;
    if (!musicOn) {
      await _music.stop();
      _musicStarted = false;
    } else {
      await startMusic();
    }
  }

  Future<void> startMusic() async {
    if (!musicOn || _musicStarted) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop).timeout(const Duration(seconds: 2));
      await _music.setVolume(0.28).timeout(const Duration(seconds: 2));
      await _music.play(AssetSource('sounds/rain.wav')).timeout(const Duration(seconds: 2));
      _musicStarted = true;
    } catch (_) {}
  }

  Future<void> play(String name) async {
    if (!effectsOn) return;
    try {
      await _sfx.stop().timeout(const Duration(seconds: 1));
      await _sfx.play(AssetSource('sounds/$name.wav')).timeout(const Duration(seconds: 1));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _music.dispose();
    await _sfx.dispose();
  }
}
