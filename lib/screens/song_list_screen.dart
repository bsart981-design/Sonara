import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../services/library_provider.dart';
import '../services/player_service.dart';
import '../services/user_data_provider.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';

typedef SongsBuilder = List<SongModel> Function(
    LibraryProvider lib, UserDataProvider user);

class SongListScreen extends StatelessWidget {
  const SongListScreen({
    super.key,
    required this.title,
    required this.songsBuilder,
    this.subtitle,
    this.playlistName,
  });

  final String title;
  final String? subtitle;
  final String? playlistName;
  final SongsBuilder songsBuilder;

  @override
  Widget build(BuildContext context) {
    return Consumer2<LibraryProvider, UserDataProvider>(
      builder: (context, lib, user, _) {
        final songs = songsBuilder(lib, user);
        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle != null)
                  Text(subtitle!,
                      style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          body: songs.isEmpty
              ? const EmptyState(
                  icon: Icons.music_off,
                  text: 'No songs here yet',
                )
              : ListView.builder(
                  itemCount: songs.length + 1,
                  itemBuilder: (c, i) {
                    if (i == 0) return PlayAllHeader(songs: songs);
                    final idx = i - 1;
                    return SongTile(
                      song: songs[idx],
                      playlistName: playlistName,
                      onTap: () =>
                          PlayerService.instance.playQueue(songs, idx),
                    );
                  },
                ),
          bottomNavigationBar: const MiniPlayer(),
        );
      },
    );
  }
}
