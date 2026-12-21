import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Persistent local settings (theme + language).
class SettingsService {
  final SharedPreferences _prefs;
  SettingsService._(this._prefs);

  static Future<SettingsService> create() async =>
      SettingsService._(await SharedPreferences.getInstance());

  int get themeIndex => _prefs.getInt(AppConstants.keyThemeIndex) ?? 0;
  String get language => _prefs.getString(AppConstants.keyLanguage) ?? 'ar';

  Future<void> setThemeIndex(int i) =>
      _prefs.setInt(AppConstants.keyThemeIndex, i);
  Future<void> setLanguage(String code) =>
      _prefs.setString(AppConstants.keyLanguage, code);
}
