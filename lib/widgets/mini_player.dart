import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../core/helpers.dart';
import '../screens/player_screen.dart';
import '../services/player_service.dart';
import 'cover_art.dart';

void _openPlayer(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => const PlayerScreen(),
    ),
  );
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final svc = PlayerService.instance;
    return ListenableBuilder(
      listenable: svc,
      builder: (context, _) {
        final song = svc.currentSong;
        if (song == null) return const SizedBox.shrink();
        final cs = Theme.of(context).colorScheme;

        return Material(
          color: cs.surfaceContainerHigh,
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StreamBuilder<Duration>(
                  stream: svc.player.positionStream,
                  builder: (c, s) {
                    final dur = svc.player.duration?.inMilliseconds ?? 0;
                    final pos = s.data?.inMilliseconds ?? 0;
                    final v =
                        dur > 0 ? (pos / dur).clamp(0.0, 1.0).toDouble() : 0.0;
                    return LinearProgressIndicator(value: v, minHeight: 2);
                  },
                ),
                ListTile(
                  onTap: () => _openPlayer(context),
                  leading: CoverArt(id: song.id, size: 46),
                  title: Text(song.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(artistName(song.artist),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StreamBuilder<PlayerState>(
                        stream: svc.player.playerStateStream,
                        builder: (c, s) {
                          final playing = s.data?.playing ?? false;
                          return IconButton(
                            icon: Icon(
                                playing ? Icons.pause : Icons.play_arrow),
                            onPressed:
                                playing ? svc.player.pause : svc.player.play,
                          );
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.skip_next),
                        onPressed: svc.player.seekToNext,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
