import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/utils/eq_presets.dart';

void main() {
  test('normal preset is flat', () {
    expect(presetGains('normal', kRefHz), everyElement(0.0));
  });

  test('every preset has 10 values inside the range', () {
    for (final entry in kEqPresets.entries) {
      expect(entry.value.length, 10, reason: entry.key);
      for (final g in entry.value) {
        expect(g.abs() <= kEqRangeDb, isTrue, reason: entry.key);
      }
    }
  });

  test('resampling at the reference frequencies keeps the curve', () {
    final rock = kEqPresets['rock']!;
    final back = resampleCurve(kRefHz, rock, kRefHz);
    for (var i = 0; i < rock.length; i++) {
      expect(back[i], closeTo(rock[i], 0.0001));
    }
  });

  test('bass preset maps to a 5-band device: low bands are boosted', () {
    final g = presetGains('bass', [60, 230, 910, 3600, 14000]);
    expect(g.length, 5);
    expect(g.first, greaterThan(5));
    expect(g.last, lessThan(1));
  });

  test('bass boost lifts low bands only and the result is clamped', () {
    final eff = effectiveGains(
      base: [14.0, 0.0, 0.0],
      hz: [60, 1000, 10000],
      preamp: 0,
      bass: 1,
      treble: 0,
      minDb: -12,
      maxDb: 12,
    );
    expect(eff[0], 12.0);
    expect(eff[1], closeTo(0.0, 0.001));
    expect(eff[2], closeTo(0.0, 0.001));
  });

  test('treble boost lifts high bands', () {
    final eff = effectiveGains(
      base: [0.0],
      hz: [10000],
      preamp: 0,
      bass: 0,
      treble: 1,
      minDb: -12,
      maxDb: 12,
    );
    expect(eff.first, closeTo(kBassTrebleMaxDb, 0.001));
  });

  test('preamp shifts every band', () {
    final eff = effectiveGains(
      base: [1.0, -2.0],
      hz: [100, 5000],
      preamp: -3,
      bass: 0,
      treble: 0,
      minDb: -12,
      maxDb: 12,
    );
    expect(eff, [-2.0, -5.0]);
  });
}
