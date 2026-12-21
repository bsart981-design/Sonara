import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../models/album.dart';
import '../models/artist.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';
import '../widgets/song_tile.dart';

/// Generic reactive list of songs chosen by [selector].
class SongListScreen extends StatelessWidget {
  final String title;
  final String emptyText;
  final List<Song> Function(LibraryProvider lib) selector;

  const SongListScreen({
    super.key,
    required this.title,
    required this.emptyText,
    required this.selector,
  });

  @override
  Widget build(BuildContext context) {
    final songs = selector(context.watch<LibraryProvider>());
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: songs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(emptyText, textAlign: TextAlign.center),
              ),
            )
          : ListView.builder(
              itemCount: songs.length,
              itemBuilder: (_, i) => SongTile(song: songs[i], queue: songs),
            ),
    );
  }
}

void openAlbumSongs(BuildContext context, Album album, String lang) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SongListScreen(
        title: AppStrings.nameOrUnknown(album.name, lang),
        emptyText: AppStrings.tr('no_results', lang),
        selector: (lib) => lib.songsOfAlbum(album.id),
      ),
    ),
  );
}

void openArtistSongs(BuildContext context, Artist artist, String lang) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SongListScreen(
        title: AppStrings.nameOrUnknown(artist.name, lang),
        emptyText: AppStrings.tr('no_results', lang),
        selector: (lib) => lib.songsOfArtist(artist.name),
      ),
    ),
  );
}
