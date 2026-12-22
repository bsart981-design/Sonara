import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/constants/feature_strings.dart';

void main() {
  test('feature strings exist in both languages', () {
    expect(FeatureStrings.keys('en'), FeatureStrings.keys('ar'));
    expect(FeatureStrings.tr('equalizer', 'en'), 'Equalizer');
  });
}
