import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../screens/player_screen.dart';
import 'album_art.dart';

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();

    final scheme = Theme.of(context).colorScheme;
    final subtitle = player.hasError
        ? (lang == 'ar' ? 'تعذّر تشغيل هذا الملف' : 'Could not play this file')
        : AppStrings.nameOrUnknown(song.artist, lang);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => openPlayer(context),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(10, 8, 4, 6),
              child: Row(
                children: [
                  AlbumArt(
                    id: song.albumId,
                    type: ArtworkType.ALBUM,
                    size: 44,
                    circle: true,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: scheme.onSurface.withValues(alpha: 0.65),
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.skip_previous),
                    onPressed: player.previous,
                  ),
                  player.loading
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        )
                      : IconButton(
                          iconSize: 32,
                          icon: Icon(player.playing
                              ? Icons.pause_circle_filled
                              : Icons.play_circle_filled),
                          color: scheme.primary,
                          onPressed: player.togglePlay,
                        ),
                  IconButton(
                    icon: const Icon(Icons.skip_next),
                    onPressed: player.next,
                  ),
                ],
              ),
            ),
          ),
          StreamBuilder<Duration>(
            stream: player.positionStream,
            builder: (context, snap) {
              final pos = snap.data ?? Duration.zero;
              final total = song.durationMs;
              final value = total > 0
                  ? (pos.inMilliseconds / total).clamp(0.0, 1.0).toDouble()
                  : 0.0;
              return LinearProgressIndicator(
                value: value,
                minHeight: 3,
                backgroundColor: scheme.primary.withValues(alpha: 0.15),
              );
            },
          ),
        ],
      ),
    );
  }
}
