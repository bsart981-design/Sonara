import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/helpers.dart';
import '../services/player_service.dart';
import '../services/user_data_provider.dart';
import 'cover_art.dart';

Future<void> showSongOptions(
  BuildContext context,
  SongModel song, {
  String? playlistName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheetCtx) => SafeArea(
      child: SingleChildScrollView(
        child: Consumer<UserDataProvider>(
          builder: (ctx, user, _) {
            final fav = user.isFavorite(song.id);
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: CoverArt(id: song.id, size: 52),
                  title: Text(song.title,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(artistName(song.artist),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.playlist_play),
                  title: const Text('Play next'),
                  onTap: () {
                    PlayerService.instance.playNext(song);
                    Navigator.pop(sheetCtx);
                    snack(context, 'Will play next');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.queue_music),
                  title: const Text('Add to queue'),
                  onTap: () {
                    PlayerService.instance.addToQueue(song);
                    Navigator.pop(sheetCtx);
                    snack(context, 'Added to queue');
                  },
                ),
                ListTile(
                  leading: Icon(fav ? Icons.favorite : Icons.favorite_border,
                      color: fav ? Colors.redAccent : null),
                  title: Text(
                      fav ? 'Remove from favorites' : 'Add to favorites'),
                  onTap: () {
                    user.toggleFavorite(song.id);
                    Navigator.pop(sheetCtx);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.playlist_add),
                  title: const Text('Add to playlist'),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _pickPlaylist(context, song);
                  },
                ),
                if (playlistName != null)
                  ListTile(
                    leading: const Icon(Icons.remove_circle_outline),
                    title: Text('Remove from "$playlistName"'),
                    onTap: () {
                      user.removeFromPlaylist(playlistName, song.id);
                      Navigator.pop(sheetCtx);
                    },
                  ),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('Song info'),
                  onTap: () {
                    Navigator.pop(sheetCtx);
                    _showInfo(context, song);
                  },
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    ),
  );
}

Future<void> _pickPlaylist(BuildContext context, SongModel song) async {
  final user = context.read<UserDataProvider>();
  final choice = await showDialog<String>(
    context: context,
    builder: (ctx) => SimpleDialog(
      title: const Text('Add to playlist'),
      children: [
        SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, '__new__'),
          child: const Row(
            children: [
              Icon(Icons.add),
              SizedBox(width: 12),
              Text('New playlist'),
            ],
          ),
        ),
        for (final n in user.playlists.keys)
          SimpleDialogOption(
            onPressed: () => Navigator.pop(ctx, n),
            child: Text(n),
          ),
      ],
    ),
  );
  if (choice == null || !context.mounted) return;

  var name = choice;
  if (choice == '__new__') {
    final n = await promptText(context, 'New playlist', hint: 'Playlist name');
    if (n == null || n.isEmpty || !context.mounted) return;
    user.createPlaylist(n);
    name = n;
  }
  user.addToPlaylist(name, song.id);
  if (context.mounted) snack(context, 'Added to $name');
}

void _showInfo(BuildContext context, SongModel s) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Song info'),
      content: SingleChildScrollView(
        child: SelectableText(
          'Title: ${s.title}\n'
          'Artist: ${artistName(s.artist)}\n'
          'Album: ${s.album ?? '-'}\n'
          'Duration: ${fmtMs(s.duration)}\n'
          'Path: ${s.data}',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}
