import 'package:flutter/material.dart';

import '../core/constants/app_languages.dart';
import '../core/theme/app_theme.dart';
import '../services/settings_service.dart';
import '../services/theme_service.dart';

class SettingsProvider extends ChangeNotifier {
  final SettingsService _service;
  late int _themeIndex;
  late String _language;
  late bool _dynamicBg;

  SettingsProvider(this._service) {
    _themeIndex = _service.themeIndex;
    _language = _service.language;
    _dynamicBg = _service.dynamicBackground;
  }

  int get themeIndex => _themeIndex;
  String get language => _language;
  Locale get locale => Locale(_language);
  bool get isRtl => languageOf(_language).rtl;
  bool get dynamicBackground => _dynamicBg;
  SonaraPalette get palette => AppTheme.paletteAt(_themeIndex);
  ThemeData get themeData => ThemeService.themeFor(_themeIndex);

  Future<void> setTheme(int index) async {
    _themeIndex = index;
    notifyListeners();
    await _service.setThemeIndex(index);
  }

  Future<void> setLanguage(String code) async {
    _language = code;
    notifyListeners();
    await _service.setLanguage(code);
  }

  Future<void> setDynamicBackground(bool value) async {
    _dynamicBg = value;
    notifyListeners();
    await _service.setDynamicBackground(value);
  }
}
