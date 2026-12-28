import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/helpers/format_helpers.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../screens/player_screen.dart';
import 'album_art.dart';
import 'edit_song_sheet.dart';

class SongTile extends StatelessWidget {
  final Song song;

  /// The list this tile belongs to; becomes the playback queue on tap.
  final List<Song>? queue;

  const SongTile({super.key, required this.song, this.queue});

  @override
  Widget build(BuildContext context) {
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final isFav =
        context.select<LibraryProvider, bool>((l) => l.isFavorite(song.id));
    final isCurrent = context
        .select<PlayerProvider, bool>((p) => p.currentSong?.id == song.id);
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: AlbumArt(
        id: song.albumId,
        type: ArtworkType.ALBUM,
        size: 52,
        radius: 10,
      ),
      title: Text(
        song.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: isCurrent ? scheme.primary : null,
          fontWeight: isCurrent ? FontWeight.w800 : null,
        ),
      ),
      subtitle: Text(
        '${AppStrings.nameOrUnknown(song.artist, lang)} • ${fmtDuration(song.duration)}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: IconButton(
        icon: Icon(
          isFav ? Icons.favorite : Icons.favorite_border,
          color: isFav ? scheme.primary : null,
        ),
        onPressed: () =>
            context.read<LibraryProvider>().toggleFavorite(song.id),
      ),
      onTap: () {
        final q = queue ?? [song];
        final i = q.indexWhere((s) => s.id == song.id);
        context.read<PlayerProvider>().playQueue(q, i < 0 ? 0 : i);
        openPlayer(context);
      },
      onLongPress: () => showEditSongSheet(context, song),
    );
  }
}
