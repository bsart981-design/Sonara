import 'package:just_audio/just_audio.dart';

/// Owns the Android audio effects attached to the player.
class AudioFxEngine {
  final AndroidEqualizer equalizer = AndroidEqualizer();
  final AndroidLoudnessEnhancer loudness = AndroidLoudnessEnhancer();

  late final AudioPipeline pipeline = AudioPipeline(
    androidAudioEffects: [loudness, equalizer],
  );
}
