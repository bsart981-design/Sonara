import 'lang_ar.dart';
import 'lang_en.dart';
import 'lang_es.dart';
import 'lang_fa.dart';
import 'lang_fr.dart';
import 'lang_tr.dart';

/// Looks up UI texts. A missing text falls back to English, then to the key.
class L10n {
  L10n._();

  static const Map<String, Map<String, String>> _all = {
    'en': enStrings,
    'ar': arStrings,
    'fr': frStrings,
    'es': esStrings,
    'tr': trStrings,
    'fa': faStrings,
  };

  static Set<String> keys(String lang) =>
      (_all[lang] ?? const <String, String>{}).keys.toSet();

  static String tr(String key, String lang) =>
      _all[lang]?[key] ?? enStrings[key] ?? key;
}
