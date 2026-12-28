import 'package:just_audio/just_audio.dart';

class AudioFxEngine {
  final AndroidEqualizer equalizer = AndroidEqualizer();
  final AndroidLoudnessEnhancer loudness = AndroidLoudnessEnhancer();

  late final AudioPipeline pipeline = AudioPipeline(
    androidAudioEffects: [loudness, equalizer],
  );
}
