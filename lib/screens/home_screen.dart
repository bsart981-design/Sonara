import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/library_provider.dart';
import '../services/player_service.dart';
import '../widgets/mini_player.dart';
import '../widgets/song_tile.dart';
import 'library_tabs.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lib = context.watch<LibraryProvider>();

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Sonara',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => showSearch<void>(
                context: context,
                delegate: SongSearchDelegate(lib),
              ),
            ),
            PopupMenuButton<SortMode>(
              icon: const Icon(Icons.sort),
              tooltip: 'Sort',
              onSelected: lib.setSort,
              itemBuilder: (_) => [
                _sortItem(lib, SortMode.title, 'Title'),
                _sortItem(lib, SortMode.artist, 'Artist'),
                _sortItem(lib, SortMode.dateAdded, 'Recently added'),
                _sortItem(lib, SortMode.duration, 'Duration'),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              ),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Songs'),
              Tab(text: 'Albums'),
              Tab(text: 'Artists'),
              Tab(text: 'Playlists'),
              Tab(text: 'Favorites'),
            ],
          ),
        ),
        body: lib.loading
            ? const Center(child: CircularProgressIndicator())
            : !lib.granted
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock_outline, size: 64),
                        const SizedBox(height: 12),
                        const Text('Sonara needs access to your music'),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: lib.load,
                          child: const Text('Allow access'),
                        ),
                      ],
                    ),
                  )
                : const TabBarView(
                    children: [
                      SongsTab(),
                      AlbumsTab(),
                      ArtistsTab(),
                      PlaylistsTab(),
                      FavoritesTab(),
                    ],
                  ),
        bottomNavigationBar: const MiniPlayer(),
      ),
    );
  }

  PopupMenuItem<SortMode> _sortItem(
      LibraryProvider lib, SortMode mode, String label) {
    return CheckedPopupMenuItem<SortMode>(
      value: mode,
      checked: lib.sortMode == mode,
      child: Text(label),
    );
  }
}

class SongSearchDelegate extends SearchDelegate<void> {
  SongSearchDelegate(this.lib);
  final LibraryProvider lib;

  @override
  List<Widget>? buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _list(context);

  @override
  Widget buildSuggestions(BuildContext context) => _list(context);

  Widget _list(BuildContext context) {
    if (query.trim().isEmpty) {
      return const EmptyState(
        icon: Icons.search,
        text: 'Search songs, artists or albums',
      );
    }
    final res = lib.search(query);
    if (res.isEmpty) {
      return const EmptyState(icon: Icons.search_off, text: 'No results');
    }
    return ListView.builder(
      itemCount: res.length,
      itemBuilder: (c, i) => SongTile(
        song: res[i],
        onTap: () => PlayerService.instance.playQueue(res, i),
      ),
    );
  }
}
