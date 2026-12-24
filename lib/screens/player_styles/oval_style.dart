import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../../core/helpers/format_helpers.dart';
import '../../core/utils/player_utils.dart';
import '../../widgets/album_art.dart';
import '../../widgets/arc_seek_bar.dart';
import '../../widgets/track_info.dart';
import '../../widgets/vinyl_disc.dart';
import '../../widgets/volume_speed_row.dart';
import 'player_style_base.dart';

/// Oval cover with a spinning record peeking out behind it.
class OvalStyle extends PlayerStyleWidget {
  const OvalStyle({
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
    final ovalW = math.min(width * 0.56, 240.0);
    final ovalH = ovalW * 1.28;
    final disc = ovalW * 0.78;
    final muted = palette.text.withValues(alpha: 0.7);

    Widget roundButton(IconData icon, Duration delta) {
      return Container(
        decoration:
            BoxDecoration(shape: BoxShape.circle, color: palette.surface),
        child: IconButton(
          icon: Icon(icon, color: palette.text),
          onPressed: () => seekBy(player, delta),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(16, topPad, 16, 24),
      children: [
        Center(
          child: SizedBox(
            width: ovalW * 1.45,
            height: ovalH,
            child: Stack(
              children: [
                Positioned(
                  right: 0,
                  bottom: ovalH * 0.04,
                  child: VinylDisc(
                    size: disc,
                    spinning: player.playing,
                    label: AlbumArt(
                      id: song.albumId,
                      type: ArtworkType.ALBUM,
                      size: disc * 0.42,
                      circle: true,
                      decodeSize: 400,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  child: SizedBox(
                    width: ovalW,
                    height: ovalH,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        ClipOval(
                          child: SizedBox(
                            width: ovalW,
                            height: ovalH,
                            child: FittedBox(
                              fit: BoxFit.cover,
                              child: AlbumArt(
                                id: song.albumId,
                                type: ArtworkType.ALBUM,
                                size: ovalH,
                                radius: 0,
                                decodeSize: 600,
                              ),
                            ),
                          ),
                        ),
                        Material(
                          color: Colors.black.withValues(alpha: 0.45),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: player.togglePlay,
                            child: SizedBox(
                              width: 60,
                              height: 60,
                              child: Icon(
                                player.playing
                                    ? Icons.pause
                                    : Icons.play_arrow,
                                color: Colors.white,
                                size: 36,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: SizedBox(
            width: ovalW * 1.35,
            child: ArcSeekBar(
              positionStream: player.positionStream,
              total: song.duration,
              onSeek: player.seek,
              height: 70,
              activeColor: palette.primary,
              trackColor: palette.text.withValues(alpha: 0.22),
            ),
          ),
        ),
        StreamBuilder<Duration>(
          stream: player.positionStream,
          builder: (context, snap) => Directionality(
            textDirection: TextDirection.ltr,
            child: Text(
              '${fmtDuration(snap.data ?? Duration.zero)} / ${fmtDuration(song.duration)}',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w700, color: muted),
            ),
          ),
        ),
        const SizedBox(height: 12),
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
        const SizedBox(height: 12),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ShuffleButton(player: player, activeColor: palette.primary),
              IconButton(
                iconSize: 32,
                icon: Icon(Icons.skip_previous, color: palette.text),
                onPressed: player.previous,
              ),
              roundButton(Icons.replay_10, const Duration(seconds: -10)),
              roundButton(Icons.forward_10, const Duration(seconds: 10)),
              IconButton(
                iconSize: 32,
                icon: Icon(Icons.skip_next, color: palette.text),
                onPressed: player.next,
              ),
              RepeatButton(player: player, activeColor: palette.primary),
            ],
          ),
        ),
        const SizedBox(height: 8),
        VolumeSpeedRow(player: player, lang: lang),
      ],
    );
  }
}
