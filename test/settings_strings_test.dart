import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/constants/settings_strings.dart';

void main() {
  test('settings strings exist in both languages', () {
    expect(SettingsStrings.keys('en'), SettingsStrings.keys('ar'));
    expect(SettingsStrings.tr('settings', 'en'), 'Settings');
  });
}
