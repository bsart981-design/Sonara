import '../../l10n/l10n.dart';

/// Settings texts. The actual translations live in lib/l10n.
class SettingsStrings {
  SettingsStrings._();

  static Set<String> keys(String lang) => L10n.keys(lang);

  static String tr(String key, String lang) => L10n.tr(key, lang);
}
