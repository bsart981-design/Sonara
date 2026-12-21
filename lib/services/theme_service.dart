import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class ThemeService {
  ThemeService._();

  static ThemeData themeFor(int index) =>
      AppTheme.build(AppTheme.paletteAt(index));
}
