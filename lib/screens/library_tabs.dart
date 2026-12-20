import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/helpers.dart';
import '../services/library_provider.dart';
import '../services/player_service.dart';
import '../services/user_data_provider.dart';
import '../widgets/cover_art.dart';
import '../widgets/song_tile.dart';
import 'song_list_screen.dart';

// ======================= Songs =======================
class SongsTab extends StatelessWidget {
  const SongsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final songs = lib.songs;
    if (songs.isEmpty) {
      return const EmptyState(
        icon: Icons.music_off,
        text: 'No songs found on this device',
      );
    }
    return RefreshIndicator(
      onRefresh: () => lib.load(silent: true),
      child: ListView.builder(
        itemCount: songs.length + 1,
        itemBuilder: (c, i) {
          if (i == 0) return PlayAllHeader(songs: songs);
          final idx = i - 1;
          return SongTile(
            song: songs[idx],
            onTap: () => PlayerService.instance.playQueue(songs, idx),
          );
        },
      ),
    );
  }
}

// ======================= Albums =======================
class AlbumsTab extends StatelessWidget {
  const AlbumsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final albums = lib.albums;
    if (albums.isEmpty) {
      return const EmptyState(icon: Icons.album, text: 'No albums found');
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.78,
      ),
      itemCount: albums.length,
      itemBuilder: (c, i) {
        final a = albums[i];
        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SongListScreen(
                title: a.album,
                subtitle: artistName(a.artist),
                songsBuilder: (lib, user) => lib.songsOfAlbum(a.id),
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (c, cons) => CoverArt(
                    id: a.id,
                    type: ArtworkType.ALBUM,
                    size: cons.biggest.shortestSide,
                    radius: 16,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(a.album,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(artistName(a.artist),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        );
      },
    );
  }
}

// ======================= Artists =======================
class ArtistsTab extends StatelessWidget {
  const ArtistsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final artists = lib.artists;
    if (artists.isEmpty) {
      return const EmptyState(icon: Icons.person, text: 'No artists found');
    }
    return ListView.builder(
      itemCount: artists.length,
      itemBuilder: (c, i) {
        final a = artists[i];
        return ListTile(
          leading: CoverArt(
            id: a.id,
            type: ArtworkType.ARTIST,
            size: 52,
            radius: 26,
          ),
          title: Text(artistName(a.artist),
              maxLines: 1, overflow: TextOverflow.ellipsis),
          subtitle: Text('${a.numberOfTracks ?? 0} tracks'),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SongListScreen(
                title: artistName(a.artist),
                songsBuilder: (lib, user) => lib.songsOfArtist(a.id),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ======================= Playlists =======================
class PlaylistsTab extends StatelessWidget {
  const PlaylistsTab({super.key});

  Widget _smart(BuildContext context, IconData icon, String title,
      SongsBuilder builder) {
    return ListTile(
      leading: CircleAvatar(child: Icon(icon)),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => SongListScreen(title: title, songsBuilder: builder),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context) async {
    final user = context.read<UserDataProvider>();
    final n = await promptText(context, 'New playlist', hint: 'Playlist name');
    if (n == null || n.isEmpty || !context.mounted) return;
    if (!user.createPlaylist(n)) snack(context, 'Name already exists');
  }

  Future<void> _rename(BuildContext context, String name) async {
    final user = context.read<UserDataProvider>();
    final n = await promptText(context, 'Rename playlist', initial: name);
    if (n == null || n.isEmpty || !context.mounted) return;
    if (!user.renamePlaylist(name, n)) snack(context, 'Name already exists');
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserDataProvider>();
    final names = user.playlists.keys.toList();

    return ListView(
      children: [
        _smart(context, Icons.history, 'Recently played',
            (lib, u) => lib.songsByIds(u.recent)),
        _smart(context, Icons.trending_up, 'Most played',
            (lib, u) => lib.songsByIds(u.mostPlayedIds())),
        _smart(context, Icons.new_releases_outlined, 'Recently added',
            (lib, u) {
          final l = List<SongModel>.of(lib.songs)
            ..sort((a, b) => (b.dateAdded ?? 0).compareTo(a.dateAdded ?? 0));
          return l.take(50).toList();
        }),
        const Divider(),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
          child: Row(
            children: [
              Text('My playlists',
                  style: Theme.of(context).textTheme.titleMedium),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: const Text('New'),
              ),
            ],
          ),
        ),
        if (names.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: Text('No playlists yet')),
          ),
        for (final n in names)
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.queue_music)),
            title: Text(n),
            subtitle: Text('${user.playlists[n]!.length} songs'),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SongListScreen(
                  title: n,
                  playlistName: n,
                  songsBuilder: (lib, u) =>
                      lib.songsByIds(u.playlists[n] ?? const <int>[]),
                ),
              ),
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (v) {
                if (v == 'rename') _rename(context, n);
                if (v == 'delete') user.deletePlaylist(n);
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('Rename')),
                PopupMenuItem(value: 'delete', child: Text('Delete')),
              ],
            ),
          ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ======================= Favorites =======================
class FavoritesTab extends StatelessWidget {
  const FavoritesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();
    final user = context.watch<UserDataProvider>();
    final songs = lib.songsByIds(user.favorites);
    if (songs.isEmpty) {
      return const EmptyState(
        icon: Icons.favorite_border,
        text: 'No favorites yet.\nTap the heart in the player to add songs.',
      );
    }
    return ListView.builder(
      itemCount: songs.length + 1,
      itemBuilder: (c, i) {
        if (i == 0) return PlayAllHeader(songs: songs);
        final idx = i - 1;
        return SongTile(
          song: songs[idx],
          onTap: () => PlayerService.instance.playQueue(songs, idx),
        );
      },
    );
  }
}
