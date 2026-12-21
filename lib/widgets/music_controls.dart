import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';

class MusicControls extends StatelessWidget {
  const MusicControls({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<PlayerProvider>();
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurface.withValues(alpha: 0.6);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          tooltip: AppStrings.tr('shuffle', lang),
          icon: Icon(Icons.shuffle, color: p.shuffle ? scheme.primary : muted),
          onPressed: () => p.setShuffle(!p.shuffle),
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_previous),
          onPressed: p.previous,
        ),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: scheme.primary,
          ),
          child: p.loading
              ? Padding(
                  padding: const EdgeInsets.all(22),
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: scheme.onPrimary,
                  ),
                )
              : IconButton(
                  iconSize: 40,
                  color: scheme.onPrimary,
                  icon: Icon(p.playing ? Icons.pause : Icons.play_arrow),
                  onPressed: p.togglePlay,
                ),
        ),
        IconButton(
          iconSize: 40,
          icon: const Icon(Icons.skip_next),
          onPressed: p.next,
        ),
        IconButton(
          tooltip: AppStrings.tr('repeat', lang),
          icon: Icon(
            p.loopMode == LoopMode.one ? Icons.repeat_one : Icons.repeat,
            color: p.loopMode == LoopMode.off ? muted : scheme.primary,
          ),
          onPressed: p.cycleRepeat,
        ),
      ],
    );
  }
}
