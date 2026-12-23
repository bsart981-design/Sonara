import 'package:flutter/material.dart';

import 'player_style.dart';

class SonaraPalette {
  final String id;
  final String nameEn;
  final String nameAr;
  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color primary;
  final Color accent;
  final Color text;
  final PlayerStyle style;

  const SonaraPalette({
    required this.id,
    required this.nameEn,
    required this.nameAr,
    required this.brightness,
    required this.background,
    required this.surface,
    required this.primary,
    required this.accent,
    required this.text,
    required this.style,
  });

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}

class AppTheme {
  AppTheme._();

  static const List<SonaraPalette> palettes = [
    SonaraPalette(
      id: 'classic_vinyl',
      nameEn: 'Classic Vinyl',
      nameAr: 'فينيل كلاسيكي',
      brightness: Brightness.dark,
      background: Color(0xFF14110F),
      surface: Color(0xFF241E1A),
      primary: Color(0xFFD9A441),
      accent: Color(0xFF8B5A2B),
      text: Color(0xFFF3E9DC),
      style: PlayerStyle.vinyl,
    ),
    SonaraPalette(
      id: 'black_gold',
      nameEn: 'Black Gold',
      nameAr: 'أسود ذهبي',
      brightness: Brightness.dark,
      background: Color(0xFF000000),
      surface: Color(0xFF16130C),
      primary: Color(0xFFFFC83D),
      accent: Color(0xFFB8860B),
      text: Color(0xFFFFF4D6),
      style: PlayerStyle.turntable,
    ),
    SonaraPalette(
      id: 'neon_future',
      nameEn: 'Neon Future',
      nameAr: 'نيون مستقبلي',
      brightness: Brightness.dark,
      background: Color(0xFF0A0A1F),
      surface: Color(0xFF15153A),
      primary: Color(0xFF00F5D4),
      accent: Color(0xFFFF2E93),
      text: Color(0xFFE8F9FF),
      style: PlayerStyle.dial,
    ),
    SonaraPalette(
      id: 'glass_design',
      nameEn: 'Glass Design',
      nameAr: 'تصميم زجاجي',
      brightness: Brightness.dark,
      background: Color(0xFF1B2735),
      surface: Color(0xFF2B3A4F),
      primary: Color(0xFF8EC5FF),
      accent: Color(0xFFB794F6),
      text: Color(0xFFF1F6FB),
      style: PlayerStyle.oval,
    ),
    SonaraPalette(
      id: 'midnight_purple',
      nameEn: 'Midnight Purple',
      nameAr: 'بنفسجي منتصف الليل',
      brightness: Brightness.dark,
      background: Color(0xFF120A24),
      surface: Color(0xFF211440),
      primary: Color(0xFFB57BFF),
      accent: Color(0xFF6C3BD1),
      text: Color(0xFFF1E9FF),
      style: PlayerStyle.wave,
    ),
    SonaraPalette(
      id: 'ocean_blue',
      nameEn: 'Ocean Blue',
      nameAr: 'أزرق المحيط',
      brightness: Brightness.dark,
      background: Color(0xFF06202B),
      surface: Color(0xFF0B3447),
      primary: Color(0xFF2EC4F1),
      accent: Color(0xFF1B8FB8),
      text: Color(0xFFE6F7FD),
      style: PlayerStyle.dial,
    ),
    SonaraPalette(
      id: 'luxury_dark',
      nameEn: 'Luxury Dark',
      nameAr: 'فخامة داكنة',
      brightness: Brightness.dark,
      background: Color(0xFF0F0F10),
      surface: Color(0xFF1C1C1E),
      primary: Color(0xFFE5E5EA),
      accent: Color(0xFFC9A96E),
      text: Color(0xFFF5F5F7),
      style: PlayerStyle.oval,
    ),
    SonaraPalette(
      id: 'minimal_white',
      nameEn: 'Minimal White',
      nameAr: 'أبيض بسيط',
      brightness: Brightness.light,
      background: Color(0xFFFAFAFA),
      surface: Color(0xFFFFFFFF),
      primary: Color(0xFF111111),
      accent: Color(0xFF6B7280),
      text: Color(0xFF111111),
      style: PlayerStyle.arc,
    ),
  ];

  static SonaraPalette paletteAt(int index) =>
      palettes[index.clamp(0, palettes.length - 1)];

  static ThemeData build(SonaraPalette p) {
    final scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.brightness == Brightness.dark ? Colors.black : Colors.white,
      secondary: p.accent,
      onSecondary: Colors.white,
      error: const Color(0xFFE5484D),
      onError: Colors.white,
      surface: p.surface,
      onSurface: p.text,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      cardColor: p.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.text,
        elevation: 0,
        centerTitle: true,
      ),
      textTheme: ThemeData(brightness: p.brightness)
          .textTheme
          .apply(bodyColor: p.text, displayColor: p.text),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        thumbColor: p.primary,
        inactiveTrackColor: p.primary.withValues(alpha: 0.25),
      ),
    );
  }
}
