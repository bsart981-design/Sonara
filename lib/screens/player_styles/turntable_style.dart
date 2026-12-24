import 'package:flutter/material.dart';

import '../../widgets/seek_bar.dart';
import '../../widgets/track_info.dart';
import '../../widgets/vinyl_player.dart';
import '../../widgets/volume_speed_row.dart';
import 'player_style_base.dart';

/// Close-up turntable: a large record (slightly cropped on the left)
/// with the tonearm. The whole record bottom stays visible.
class TurntableStyle extends PlayerStyleWidget {
  const TurntableStyle({
    super.key,
    required super.player,
    required super.song,
    required super.palette,
    required super.lang,
    required super.topPad,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final big = width * 1.1;
    final on = onPrimaryOf(palette);
    return ListView(
      padding: EdgeInsets.only(top: topPad - 8, bottom: 24),
      children: [
        ClipRect(
          child: SizedBox(
            width: width,
            height: big * 0.99,
            child: OverflowBox(
              alignment: Alignment.topRight,
              minWidth: big,
              maxWidth: big,
              minHeight: big,
              maxHeight: big,
              child: VinylPlayer(
                albumId: song.albumId,
                playing: player.playing,
                size: big,
                accent: palette.primary,
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Row(
            children: [
              Expanded(child: TrackInfo(song: song, lang: lang)),
              FavoriteButton(song: song),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SeekBar(
            positionStream: player.positionStream,
            total: song.duration,
            onSeek: player.seek,
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PillButton(
                icon: Icons.skip_previous,
                onPressed: player.previous,
                background: palette.surface,
                foreground: palette.text,
              ),
              const SizedBox(width: 16),
              PillButton(
                icon: player.playing ? Icons.pause : Icons.play_arrow,
                onPressed: player.togglePlay,
                background: palette.primary,
                foreground: on,
                width: 104,
                iconSize: 34,
              ),
              const SizedBox(width: 16),
              PillButton(
                icon: Icons.skip_next,
                onPressed: player.next,
                background: palette.surface,
                foreground: palette.text,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: VolumeSpeedRow(player: player, lang: lang),
        ),
      ],
    );
  }
}
