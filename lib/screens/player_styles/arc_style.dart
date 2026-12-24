import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../../core/constants/app_strings.dart';
import '../../core/helpers/format_helpers.dart';
import '../../widgets/album_art.dart';
import '../../widgets/arc_seek_bar.dart';
import '../../widgets/track_info.dart';
import '../../widgets/vinyl_disc.dart';
import '../../widgets/volume_speed_row.dart';
import 'player_style_base.dart';

/// A spinning record inside a U-shaped card with an arc seek bar below it.
class ArcStyle extends PlayerStyleWidget {
  const ArcStyle({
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
    final uW = math.min(width - 56, 320.0);
    final art = uW * 0.72;
    final on = onPrimaryOf(palette);
    final muted = palette.text.withValues(alpha: 0.65);

    return ListView(
      padding: EdgeInsets.fromLTRB(16, topPad, 16, 24),
      children: [
        Center(
          child: Container(
            width: uW,
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 26),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(28),
                topRight: const Radius.circular(28),
                bottomLeft: Radius.circular(uW / 2),
                bottomRight: Radius.circular(uW / 2),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TrackInfo(
                  song: song,
                  lang: lang,
                  alignment: CrossAxisAlignment.center,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                VinylDisc(
                  size: art,
                  spinning: player.playing,
                  label: AlbumArt(
                    id: song.albumId,
                    type: ArtworkType.ALBUM,
                    size: art * 0.8,
                    circle: true,
                    decodeSize: 400,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Center(
          child: SizedBox(
            width: uW + 24,
            child: ArcSeekBar(
              positionStream: player.positionStream,
              total: song.duration,
              onSeek: player.seek,
              height: 86,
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
        const SizedBox(height: 16),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ShuffleButton(player: player, activeColor: palette.primary),
              const SizedBox(width: 4),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.skip_previous, color: palette.text),
                      onPressed: player.previous,
                    ),
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: palette.primary,
                      ),
                      child: IconButton(
                        icon: Icon(
                          player.playing ? Icons.pause : Icons.play_arrow,
                          color: on,
                          size: 30,
                        ),
                        onPressed: player.togglePlay,
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.skip_next, color: palette.text),
                      onPressed: player.next,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              RepeatButton(player: player, activeColor: palette.primary),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                AppStrings.nameOrUnknown(song.album, lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: muted),
              ),
            ),
            FavoriteButton(song: song),
          ],
        ),
        const SizedBox(height: 8),
        VolumeSpeedRow(player: player, lang: lang),
      ],
    );
  }
}
