import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../../core/theme/app_theme.dart';
import '../../models/song.dart';
import '../../providers/player_provider.dart';

/// Shared inputs for every player layout.
abstract class PlayerStyleWidget extends StatelessWidget {
  final PlayerProvider player;
  final Song song;
  final SonaraPalette palette;
  final String lang;
  final double topPad;

  const PlayerStyleWidget({
    super.key,
    required this.player,
    required this.song,
    required this.palette,
    required this.lang,
    required this.topPad,
  });
}

/// An icon color that stays readable on top of the theme's primary color.
Color onPrimaryOf(SonaraPalette p) =>
    p.brightness == Brightness.dark ? Colors.black : Colors.white;

class PillButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final Color background;
  final Color foreground;
  final double width;
  final double height;
  final double iconSize;

  const PillButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.background,
    required this.foreground,
    this.width = 72,
    this.height = 52,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);
    return Material(
      color: background,
      borderRadius: radius,
      child: InkWell(
        borderRadius: radius,
        onTap: onPressed,
        child: SizedBox(
          width: width,
          height: height,
          child: Icon(icon, color: foreground, size: iconSize),
        ),
      ),
    );
  }
}

class ShuffleButton extends StatelessWidget {
  final PlayerProvider player;
  final Color? activeColor;
  final Color? inactiveColor;

  const ShuffleButton({
    super.key,
    required this.player,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      icon: Icon(
        Icons.shuffle,
        color: player.shuffle
            ? (activeColor ?? scheme.primary)
            : (inactiveColor ?? scheme.onSurface.withValues(alpha: 0.55)),
      ),
      onPressed: () => player.setShuffle(!player.shuffle),
    );
  }
}

class RepeatButton extends StatelessWidget {
  final PlayerProvider player;
  final Color? activeColor;
  final Color? inactiveColor;

  const RepeatButton({
    super.key,
    required this.player,
    this.activeColor,
    this.inactiveColor,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final off = player.loopMode == LoopMode.off;
    return IconButton(
      icon: Icon(
        player.loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
        color: off
            ? (inactiveColor ?? scheme.onSurface.withValues(alpha: 0.55))
            : (activeColor ?? scheme.primary),
      ),
      onPressed: player.cycleRepeat,
    );
  }
}
