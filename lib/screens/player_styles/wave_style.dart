import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../../core/helpers/format_helpers.dart';
import '../../providers/settings_provider.dart';
import '../../widgets/album_art.dart';
import '../../widgets/audio_visualizer.dart';
import '../../widgets/track_info.dart';
import '../../widgets/vinyl_disc.dart';
import '../../widgets/volume_speed_row.dart';
import '../../widgets/wave_seek_bar.dart';
import 'player_style_base.dart';

/// Square cover with a spinning record behind it and a wavy seek line.
class WaveStyle extends PlayerStyleWidget {
  const WaveStyle({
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
    final art = math.min(width * 0.52, 230.0);
    final disc = art * 0.9;
    final on = onPrimaryOf(palette);
    final muted = TextStyle(
      fontSize: 12,
      color: palette.text.withValues(alpha: 0.6),
    );

    return ListView(
      padding: EdgeInsets.fromLTRB(20, topPad, 20, 24),
      children: [
        Center(
          child: SizedBox(
            width: art * 1.5,
            height: art,
            child: Stack(
              children: [
                Positioned(
                  right: 0,
                  top: art * 0.05,
                  child: VinylDisc(
                    size: disc,
                    spinning: player.playing,
                    label: AlbumArt(
                      id: song.albumId,
                      type: ArtworkType.ALBUM,
                      size: disc * 0.44,
                      circle: true,
                      decodeSize: 400,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: Container(
                    width: art,
                    height: art,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: AlbumArt(
                      id: song.albumId,
                      type: ArtworkType.ALBUM,
                      size: art,
                      radius: 20,
                      decodeSize: 400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: TrackInfo(
                song: song,
                lang: lang,
                alignment: CrossAxisAlignment.center,
                textAlign: TextAlign.center,
              ),
            ),
            FavoriteButton(song: song),
          ],
        ),
        const SizedBox(height: 8),
        if (settings.visualizerEnabled)
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (context, snap) {
              final totalMs = song.duration.inMilliseconds;
              final posMs = (snap.data ?? Duration.zero).inMilliseconds;
              final progress =
                  totalMs == 0 ? 0.0 : (posMs / totalMs).clamp(0.0, 1.0);
              return LayoutBuilder(
                builder: (context, box) => GestureDetector(
                  onTapDown: (d) => player.seek(Duration(
                    milliseconds:
                        (totalMs * (d.localPosition.dx / box.maxWidth))
                            .round()
                            .clamp(0, totalMs),
                  )),
                  child: AudioVisualizer(
                    type: settings.visualizerType,
                    color: palette.primary,
                    playing: player.playing,
                    progress: progress,
                    height: 80,
                  ),
                ),
              );
            },
          )
        else
          WaveSeekBar(
            positionStream: player.positionStream,
            total: song.duration,
            onSeek: player.seek,
            height: 80,
            activeColor: palette.primary,
            trackColor: palette.text.withValues(alpha: 0.22),
          ),
        StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, snap) => Directionality(
            textDirection: TextDirection.ltr,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(fmtDuration(snap.data ?? Duration.zero), style: muted),
                  Text(fmtDuration(song.duration), style: muted),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RepeatButton(player: player, activeColor: palette.primary),
              IconButton(
                iconSize: 34,
                icon: Icon(Icons.skip_previous, color: palette.text),
                onPressed: player.previous,
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: palette.primary,
                  boxShadow: [
                    BoxShadow(
                      color: palette.primary.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: IconButton(
                  iconSize: 38,
                  icon: Icon(
                    player.playing ? Icons.pause : Icons.play_arrow,
                    color: on,
                  ),
                  onPressed: player.togglePlay,
                ),
              ),
              IconButton(
                iconSize: 34,
                icon: Icon(Icons.skip_next, color: palette.text),
                onPressed: player.next,
              ),
              ShuffleButton(player: player, activeColor: palette.primary),
            ],
          ),
        ),
        const SizedBox(height: 12),
        VolumeSpeedRow(player: player, lang: lang),
      ],
    );
  }
}
