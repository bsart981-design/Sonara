import '../../l10n/l10n.dart';

/// UI texts. The actual translations live in lib/l10n.
class AppStrings {
  AppStrings._();

  /// Value Android returns when a tag is missing.
  static const String unknownMarker = '<unknown>';

  static Set<String> keys(String lang) => L10n.keys(lang);

  static String tr(String key, String lang) => L10n.tr(key, lang);

  /// Shows a localized "Unknown" for missing artist/album names.
  static String nameOrUnknown(String raw, String lang) =>
      (raw.isEmpty || raw == unknownMarker) ? tr('unknown', lang) : raw;
}
