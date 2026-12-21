import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/helpers/format_helpers.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import 'album_art.dart';

class SongTile extends StatelessWidget {
  final Song song;
  final VoidCallback? onTap;

  const SongTile({super.key, required this.song, this.onTap});

  @override
  Widget build(BuildContext context) {
    final lang = context.select<SettingsProvider, String>((s) => s.language);
    final isFav =
        context.select<LibraryProvider, bool>((l) => l.isFavorite(song.id));
    final scheme = Theme.of(context).colorScheme;

    return ListTile(
      leading: AlbumArt(
        id: song.id,
        type: ArtworkType.AUDIO,
        size: 52,
        radius: 10,
      ),
      title: Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis),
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
      onTap: onTap ??
          () {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(content: Text(AppStrings.tr('playback_soon', lang))),
              );
          },
    );
  }
}
