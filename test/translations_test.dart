import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/constants/app_languages.dart';
import 'package:sonara/l10n/l10n.dart';

void main() {
  test('every listed language translates exactly the same keys as English', () {
    final en = L10n.keys('en');
    for (final l in kLanguages) {
      final keys = L10n.keys(l.code);
      expect(en.difference(keys), isEmpty, reason: '${l.code} is missing keys');
      expect(keys.difference(en), isEmpty, reason: '${l.code} has unknown keys');
    }
  });

  test('no translation is empty', () {
    for (final l in kLanguages) {
      for (final k in L10n.keys('en')) {
        expect(L10n.tr(k, l.code).trim(), isNotEmpty, reason: '${l.code}:$k');
      }
    }
  });

  test('unknown keys and languages fall back safely', () {
    expect(L10n.tr('no_such_key', 'fr'), 'no_such_key');
    expect(L10n.tr('settings', 'xx'), 'Settings');
  });

  test('language lookup knows right-to-left languages', () {
    expect(languageOf('fa').rtl, isTrue);
    expect(languageOf('fr').rtl, isFalse);
    expect(languageOf('xx').code, 'en');
  });
}
