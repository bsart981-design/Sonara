import 'dart:math' as math;

/// Reference curves (dB) sampled at 5 points, low to high frequency.
const Map<String, List<double>> kEqPresets = {
  'normal':    [0, 0, 0, 0, 0],
  'rock':      [4, 2, -1, 2, 4],
  'pop':       [-1, 2, 4, 2, -1],
  'jazz':      [3, 1, -2, 1, 3],
  'classical': [4, 2, -1, 3, 4],
  // ✅ قوالب جديدة
  'bass':      [8, 5, 0, 1, 2],
  'vocal':     [-2, 0, 4, 4, 0],
  'treble':    [-2, 0, 2, 5, 7],
  'club':      [6, 3, 2, 4, 5],
  'flat':      [0, 0, 0, 0, 0],
};

const List<String> kEqPresetOrder = [
  'normal',
  'rock',
  'pop',
  'jazz',
  'classical',
  'bass',
  'vocal',
  'treble',
  'club',
  'custom',
];

/// Maximum extra gain (dB) added by the bass / treble sliders.
const double kBassTrebleMaxDb = 6.0;

List<double> presetGains(String name, int bandCount) {
  final ref = kEqPresets[name] ?? kEqPresets['normal']!;
  if (bandCount <= 0) return <double>[];
  if (bandCount == 1) return <double>[ref[ref.length ~/ 2]];
  return List<double>.generate(bandCount, (i) {
    final pos = i / (bandCount - 1) * (ref.length - 1);
    final lo = pos.floor();
    final hi = math.min(lo + 1, ref.length - 1);
    final frac = pos - lo;
    return ref[lo] + (ref[hi] - ref[lo]) * frac;
  });
}

List<double> effectiveGains({
  required List<double> base,
  required double bass,
  required double treble,
  required double minDb,
  required double maxDb,
}) {
  final n = base.length;
  final b = bass.clamp(0.0, 1.0).toDouble();
  final t = treble.clamp(0.0, 1.0).toDouble();
  return List<double>.generate(n, (i) {
    final pos = n <= 1 ? 0.5 : i / (n - 1);
    final extra = b * kBassTrebleMaxDb * (1 - pos) + t * kBassTrebleMaxDb * pos;
    return (base[i] + extra).clamp(minDb, maxDb).toDouble();
  });
}
