import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/models/eq_user_preset.dart';

void main() {
  test('EqUserPreset survives a JSON round trip and can be renamed', () {
    const p = EqUserPreset(
      id: '1',
      name: 'Mine',
      hz: [60, 230, 910],
      gains: [3, -2, 1.5],
      preamp: -1,
      bassOn: true,
      bass: 0.4,
      trebleOn: false,
      treble: 0,
      loudnessOn: true,
      loudness: 0.7,
    );
    final back = EqUserPreset.fromJson(p.toJson());
    expect(back.name, 'Mine');
    expect(back.gains, [3, -2, 1.5]);
    expect(back.loudnessOn, isTrue);
    expect(back.copyWith(name: 'New').name, 'New');
    expect(back.copyWith(name: 'New').id, '1');
  });
}
