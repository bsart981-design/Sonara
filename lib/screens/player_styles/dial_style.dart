import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../../core/constants/app_strings.dart';
import '../../core/helpers/format_helpers.dart';
import '../../core/utils/player_utils.dart';
import '../../widgets/album_art.dart';
import '../../widgets/dial_seek.dart';
import '../../widgets/track_info.dart';
import '../../widgets/volume_speed_row.dart';
import 'player_style_base.dart';

/// Jog-dial layout: progress ring with speed chips and 10-second skips.
class DialStyle extends PlayerStyleWidget {
  const DialStyle({
    super.key,
    required super.player,
    required super.song,
    required super.palette,
    required super.lang,
    required super.topPad,
  });

  static const List<double> _speeds = [0.5, 1.0, 2.0];

  static String _speedLabel(double v) =>
      v == v.roundToDouble() ? 'x${v.toInt()}' : 'x$v';

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final dialSize = math.min(width - 32, 340.0);
    final on = onPrimaryOf(palette);

    return ListView(
      padding: EdgeInsets.fromLTRB(16, topPad, 16, 24),
      children: [
        Center(
          child: DialSeek(
            positionStream: player.positionStream,
            total: song.duration,
            onSeek: player.seek,
            size: dialSize,
            tickColor: palette.text.withValues(alpha: 0.35),
            progressColor: palette.text,
            centerBuilder: (context, pos) => Directionality(
              textDirection: TextDirection.ltr,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final v in _speeds)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GestureDetector(
                            onTap: () => player.setSpeed(v),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: (player.speed - v).abs() < 0.01
                                    ? palette.primary
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: palette.text.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                _speedLabel(v),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: (player.speed - v).abs() < 0.01
                                      ? on
                                      : palette.text,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.replay_10, color: palette.text),
                        onPressed: () =>
                            seekBy(player, const Duration(seconds: -10)),
                      ),
                      AlbumArt(
                        id: song.albumId,
                        type: ArtworkType.ALBUM,
                        size: dialSize * 0.32,
                        circle: true,
                        decodeSize: 400,
                      ),
                      IconButton(
                        icon: Icon(Icons.forward_10, color: palette.text),
                        onPressed: () =>
                            seekBy(player, const Duration(seconds: 10)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    fmtDuration(pos),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: palette.text.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
          decoration: BoxDecoration(
            color: palette.primary,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                song.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: on,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                AppStrings.nameOrUnknown(song.artist, lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: on.withValues(alpha: 0.75)),
              ),
              Text(
                AppStrings.nameOrUnknown(song.album, lang),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: on.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 12),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RepeatButton(
                      player: player,
                      activeColor: on,
                      inactiveColor: on.withValues(alpha: 0.5),
                    ),
                    IconButton(
                      iconSize: 32,
                      icon: Icon(Icons.skip_previous, color: on),
                      onPressed: player.previous,
                    ),
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: on,
                      ),
                      child: IconButton(
                        iconSize: 36,
                        icon: Icon(
                          player.playing ? Icons.pause : Icons.play_arrow,
                          color: palette.primary,
                        ),
                        onPressed: player.togglePlay,
                      ),
                    ),
                    IconButton(
                      iconSize: 32,
                      icon: Icon(Icons.skip_next, color: on),
                      onPressed: player.next,
                    ),
                    FavoriteButton(
                      song: song,
                      color: on,
                      activeColor: on,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        VolumeSpeedRow(player: player, lang: lang, showSpeed: false),
      ],
    );
  }
}
