class AppLanguage {
  final String code;
  final String nativeName;
  final String englishName;
  final bool rtl;

  const AppLanguage(
    this.code,
    this.nativeName,
    this.englishName, {
    this.rtl = false,
  });
}

/// Languages the app can switch to.
const List<AppLanguage> kLanguages = [
  AppLanguage('ar', 'العربية', 'Arabic', rtl: true),
  AppLanguage('en', 'English', 'English'),
  AppLanguage('fr', 'Français', 'French'),
  AppLanguage('es', 'Español', 'Spanish'),
  AppLanguage('tr', 'Türkçe', 'Turkish'),
  AppLanguage('fa', 'فارسی', 'Persian', rtl: true),
];

AppLanguage languageOf(String code) => kLanguages.firstWhere(
      (l) => l.code == code,
      orElse: () => kLanguages[1],
    );
