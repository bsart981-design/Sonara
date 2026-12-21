/// Simple in-app localization (English + Arabic).
class AppStrings {
  AppStrings._();

  static const Map<String, Map<String, String>> _data = {
    'en': {
      'appearance': 'Appearance & Themes',
      'themes': 'Themes',
      'language': 'Language',
      'english': 'English',
      'arabic': 'العربية',
      'selected': 'Selected',
      'tagline': 'Feel the vinyl',
    },
    'ar': {
      'appearance': 'المظهر والثيمات',
      'themes': 'الثيمات',
      'language': 'اللغة',
      'english': 'English',
      'arabic': 'العربية',
      'selected': 'محدد',
      'tagline': 'اشعر بالأسطوانة',
    },
  };

  static String tr(String key, String lang) =>
      _data[lang]?[key] ?? _data['en']![key] ?? key;
}
