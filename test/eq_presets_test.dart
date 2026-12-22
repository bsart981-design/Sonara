import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/utils/eq_presets.dart';

void main() {
  test('normal preset is flat', () {
    expect(presetGains('normal', 5), everyElement(0.0));
  });

  test('preset interpolates to other band counts', () {
    final g = presetGains('rock', 10);
    expect(g.length, 10);
    expect(g.first, 4.0);
    expect(g.last, 4.0);
  });

  test('effectiveGains adds bass to low bands and clamps to range', () {
    final eff = effectiveGains(
      base: [14.0, 0.0, 0.0],
      bass: 1,
      treble: 0,
      minDb: -15,
      maxDb: 15,
    );
    expect(eff.first, 15.0);
    expect(eff.last, closeTo(0.0, 0.001));
  });
}
