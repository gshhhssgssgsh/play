import 'package:flutter/foundation.dart';

/// AudioService acts as a placeholder for Flame Audio or Just Audio.
/// Add 'flame_audio' to pubspec.yaml and drop audio files in assets/audio/
/// then uncomment the FlameAudio calls here.
class AudioService {
  static bool bgmEnabled = true;
  static bool sfxEnabled = true;

  static Future<void> init() async {
    // await FlameAudio.audioCache.loadAll(['jump.wav', 'gem.wav', 'hit.wav', 'win.wav']);
  }

  static void playBgm(String theme) {
    if (!bgmEnabled) return;
    if (kDebugMode) {
      print('Playing BGM for theme: $theme');
    }
    // FlameAudio.bgm.play('bgm_$theme.mp3');
  }

  static void stopBgm() {
    if (kDebugMode) {
      print('Stopping BGM');
    }
    // FlameAudio.bgm.stop();
  }

  static void playSfx(String effect) {
    if (!sfxEnabled) return;
    if (kDebugMode) {
      print('Playing SFX: $effect');
    }
    // FlameAudio.play('$effect.wav');
  }
}
