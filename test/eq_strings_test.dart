import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/constants/eq_strings.dart';
import 'package:sonara/core/utils/eq_presets.dart';

void main() {
  test('equalizer strings exist in both languages', () {
    expect(EqStrings.keys('en'), EqStrings.keys('ar'));
  });

  test('every preset has a name', () {
    for (final id in kEqPresetOrder) {
      expect(EqStrings.keys('en'), contains('p_$id'));
    }
  });
}
