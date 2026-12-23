import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/player_style.dart';
import '../../models/song.dart';
import '../../providers/player_provider.dart';
import 'arc_style.dart';
import 'dial_style.dart';
import 'oval_style.dart';
import 'turntable_style.dart';
import 'vinyl_style.dart';
import 'wave_style.dart';

/// Picks the player layout of the current theme.
class PlayerStyleView extends StatelessWidget {
  final PlayerProvider player;
  final Song song;
  final SonaraPalette palette;
  final String lang;
  final double topPad;

  const PlayerStyleView({
    super.key,
    required this.player,
    required this.song,
    required this.palette,
    required this.lang,
    required this.topPad,
  });

  @override
  Widget build(BuildContext context) {
    return switch (palette.style) {
      PlayerStyle.vinyl => VinylStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
      PlayerStyle.turntable => TurntableStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
      PlayerStyle.arc => ArcStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
      PlayerStyle.wave => WaveStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
      PlayerStyle.oval => OvalStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
      PlayerStyle.dial => DialStyle(
          player: player,
          song: song,
          palette: palette,
          lang: lang,
          topPad: topPad,
        ),
    };
  }
}
