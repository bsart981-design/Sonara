import '../../l10n/l10n.dart';

/// Texts for the equalizer entry, sleep timer and themes.
/// The actual translations live in lib/l10n.
class FeatureStrings {
  FeatureStrings._();

  static Set<String> keys(String lang) => L10n.keys(lang);

  static String tr(String key, String lang) => L10n.tr(key, lang);
}
