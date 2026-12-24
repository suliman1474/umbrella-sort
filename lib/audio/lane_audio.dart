import 'package:audioplayers/audioplayers.dart';

class LaneAudio {
  final AudioPlayer _sfx = AudioPlayer();
  bool effectsOn = true;

  Future<void> apply({required bool music, required bool effects}) async {
    effectsOn = effects;
  }

  Future<void> play(String name) async {
    if (!effectsOn) return;
    try {
      await _sfx.play(AssetSource('sounds/$name.wav')).timeout(const Duration(milliseconds: 250));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await _sfx.dispose();
  }
}
