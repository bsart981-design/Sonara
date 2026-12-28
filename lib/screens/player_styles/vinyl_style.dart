import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/settings_provider.dart';
import '../../widgets/audio_visualizer.dart';
import '../../widgets/music_controls.dart';
import '../../widgets/seek_bar.dart';
import '../../widgets/track_info.dart';
import '../../widgets/vinyl_player.dart';
import '../../widgets/volume_speed_row.dart';
import 'player_style_base.dart';

class VinylStyle extends PlayerStyleWidget {
  const VinylStyle({
    super.key,
    required super.player,
    required super.song,
    required super.palette,
    required super.lang,
    required super.topPad,
  });

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    final width = MediaQuery.of(context).size.width;
    final stage = math.min(width - 32, 380.0);
    return ListView(
      padding: EdgeInsets.fromLTRB(16, topPad, 16, 24),
      children: [
        Center(
          child: VinylPlayer(
            albumId: song.albumId,
            playing: player.playing,
            size: stage,
            accent: palette.primary,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: TrackInfo(song: song, lang: lang)),
            FavoriteButton(song: song),
          ],
        ),
        const SizedBox(height: 8),
        AudioVisualizer(
          type: settings.visualizerType,
          playing: player.playing,
          color: palette.primary,
          height: 44,
        ),
        const SizedBox(height: 4),
        SeekBar(
          positionStream: player.positionStream,
          total: song.duration,
          onSeek: player.seek,
        ),
        const SizedBox(height: 8),
        const MusicControls(),
        const SizedBox(height: 16),
        VolumeSpeedRow(player: player, lang: lang),
      ],
    );
  }
}
