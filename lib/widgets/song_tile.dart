import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';

import '../core/helpers.dart';
import '../services/player_service.dart';
import 'cover_art.dart';
import 'song_options_sheet.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.playlistName,
  });

  final SongModel song;
  final VoidCallback onTap;
  final String? playlistName;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: PlayerService.instance,
      builder: (context, _) {
        final current = PlayerService.instance.currentSong?.id == song.id;
        return ListTile(
          onTap: onTap,
          leading: CoverArt(id: song.id, size: 50),
          title: Text(
            song.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: current ? cs.primary : null,
              fontWeight: current ? FontWeight.bold : null,
            ),
          ),
          subtitle: Text(
            '${artistName(song.artist)} • ${fmtMs(song.duration)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () =>
                showSongOptions(context, song, playlistName: playlistName),
          ),
        );
      },
    );
  }
}

class PlayAllHeader extends StatelessWidget {
  const PlayAllHeader({super.key, required this.songs});
  final List<SongModel> songs;

  @override
  Widget build(BuildContext context) {
    final svc = PlayerService.instance;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              '${songs.length} songs',
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          FilledButton.icon(
            onPressed: () => svc.playQueue(songs, 0),
            icon: const Icon(Icons.play_arrow),
            label: const Text('Play'),
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            onPressed: () => svc.playShuffled(songs),
            icon: const Icon(Icons.shuffle),
            label: const Text('Shuffle'),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: Theme.of(context).disabledColor),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
