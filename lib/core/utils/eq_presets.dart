import 'dart:math' as math;

/// Frequencies (Hz) at which the built-in presets are defined.
const List<double> kRefHz = [31, 62, 125, 250, 500, 1000, 2000, 4000, 8000, 16000];

/// Built-in presets: gains (dB) at [kRefHz], within -12..+12.
const Map<String, List<double>> kEqPresets = {
  'normal': [0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
  'rock': [4, 3, 2, 0, -2, -1, 1, 3, 4, 4],
  'pop': [-1, 1, 3, 4, 3, 1, 0, -1, 1, 2],
  'jazz': [3, 2, 1, 2, -2, -2, 0, 1, 2, 3],
  'classical': [4, 3, 2, 1, 0, 0, 0, 2, 3, 4],
  'hiphop': [6, 5, 3, 2, 0, -1, 1, 0, 1, 2],
  'bass': [8, 7, 5, 3, 1, 0, 0, 0, 0, 0],
  'acoustic': [3, 3, 2, 1, 1, 0, 1, 2, 3, 2],
  'dance': [6, 5, 3, 0, 0, -2, -1, 2, 4, 4],
};

/// Display order. 'custom' is the user's own manual curve.
const List<String> kEqPresetOrder = [
  'normal',
  'rock',
  'pop',
  'jazz',
  'classical',
  'hiphop',
  'bass',
  'acoustic',
  'dance',
  'custom',
];

/// Range shown in the UI (dB).
const double kEqRangeDb = 12.0;

/// Extra gain (dB) added by the bass / treble sliders at 100%.
const double kBassTrebleMaxDb = 8.0;

double _valueAt(List<double> hz, List<double> db, double f) {
  if (f <= hz.first) return db.first;
  if (f >= hz.last) return db.last;
  for (var i = 1; i < hz.length; i++) {
    if (f <= hz[i]) {
      final t = (math.log(f) - math.log(hz[i - 1])) /
          (math.log(hz[i]) - math.log(hz[i - 1]));
      return db[i - 1] + (db[i] - db[i - 1]) * t;
    }
  }
  return db.last;
}

/// Moves a curve to other frequencies (linear in log-frequency).
List<double> resampleCurve(
  List<double> srcHz,
  List<double> srcDb,
  List<double> dstHz,
) {
  if (srcHz.isEmpty || srcHz.length != srcDb.length) {
    return List<double>.filled(dstHz.length, 0.0);
  }
  return [for (final f in dstHz) _valueAt(srcHz, srcDb, f)];
}

/// Gains of a built-in preset for the given band frequencies.
List<double> presetGains(String id, List<double> hz) {
  final curve = kEqPresets[id] ?? kEqPresets['normal']!;
  return resampleCurve(kRefHz, curve, hz);
}

double _bassWeight(double hz) => (1 -
        (math.log(hz) - math.log(100)) /
            (math.log(1000) - math.log(100)))
    .clamp(0.0, 1.0)
    .toDouble();

double _trebleWeight(double hz) =>
    ((math.log(hz) - math.log(2000)) / (math.log(8000) - math.log(2000)))
        .clamp(0.0, 1.0)
        .toDouble();

/// Base gains + preamp + bass/treble extras, clamped to the device range.
List<double> effectiveGains({
  required List<double> base,
  required List<double> hz,
  required double preamp,
  required double bass,
  required double treble,
  required double minDb,
  required double maxDb,
}) {
  final b = bass.clamp(0.0, 1.0).toDouble();
  final t = treble.clamp(0.0, 1.0).toDouble();
  return List<double>.generate(base.length, (i) {
    final f = i < hz.length ? hz[i] : 1000.0;
    final extra = b * kBassTrebleMaxDb * _bassWeight(f) +
        t * kBassTrebleMaxDb * _trebleWeight(f);
    return (base[i] + preamp + extra).clamp(minDb, maxDb).toDouble();
  });
}
