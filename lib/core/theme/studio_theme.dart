import 'package:flutter/material.dart';

const Color kStudioGold = Color(0xFFFFC83D);
const Color kStudioGoldDeep = Color(0xFFB8860B);
const Color kStudioBlack = Color(0xFF050505);
const Color kStudioCard = Color(0xFF14110A);
const Color kStudioText = Color(0xFFFFF4D6);

/// Fixed black-and-gold look used by the equalizer studio.
ThemeData studioTheme() {
  final scheme = ColorScheme.dark(
    primary: kStudioGold,
    onPrimary: Colors.black,
    secondary: kStudioGoldDeep,
    surface: kStudioCard,
    onSurface: kStudioText,
    error: const Color(0xFFE5484D),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: scheme,
    scaffoldBackgroundColor: kStudioBlack,
    textTheme: ThemeData(brightness: Brightness.dark)
        .textTheme
        .apply(bodyColor: kStudioText, displayColor: kStudioText),
    sliderTheme: SliderThemeData(
      trackHeight: 5,
      activeTrackColor: kStudioGold,
      inactiveTrackColor: Colors.white.withValues(alpha: 0.12),
      thumbColor: kStudioGold,
      overlayColor: kStudioGold.withValues(alpha: 0.18),
      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? Colors.black
            : Colors.white70,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? kStudioGold
            : Colors.white24,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
  );
}
