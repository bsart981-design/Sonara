import 'package:flutter/material.dart';

import '../core/constants/app_strings.dart';
import '../providers/player_provider.dart';

class VolumeSpeedRow extends StatelessWidget {
  final PlayerProvider player;
  final String lang;
  final bool showSpeed;

  const VolumeSpeedRow({
    super.key,
    required this.player,
    required this.lang,
    this.showSpeed = true,
  });

  static const List<double> _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];

  static String _label(double v) =>
      v == v.roundToDouble() ? '${v.toInt()}x' : '${v}x';

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Volume slider: right = louder, regardless of the app language.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        children: [
          Icon(
            player.volume == 0 ? Icons.volume_off : Icons.volume_up,
            color: scheme.onSurface.withValues(alpha: 0.7),
          ),
          Expanded(
            child: Slider(
              value: player.volume.clamp(0.0, 1.0).toDouble(),
              onChanged: player.setVolume,
            ),
          ),
          if (showSpeed)
            PopupMenuButton<double>(
              tooltip: AppStrings.tr('speed', lang),
              initialValue: player.speed,
              onSelected: player.setSpeed,
              itemBuilder: (_) => [
                for (final v in _speeds)
                  PopupMenuItem(value: v, child: Text(_label(v))),
              ],
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.speed),
                    const SizedBox(width: 6),
                    Text(
                      _label(player.speed),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
