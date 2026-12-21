import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/app_strings.dart';
import '../providers/settings_provider.dart';
import '../widgets/album_carousel.dart';
import '../widgets/library_gate.dart';
import '../widgets/song_tile.dart';
import 'favorites_screen.dart';
import 'recent_screen.dart';
import 'song_list_screen.dart';
import 'themes_screen.dart';

class HomeScreen extends StatelessWidget {
  final VoidCallback onSeeAllSongs;

  const HomeScreen({super.key, required this.onSeeAllSongs});

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<SettingsProvider>();
    final lang = s.language;
    final p = s.palette;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 4),
            child: Row(
              children: [
                Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 5,
                    color: p.primary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.palette_outlined),
                  tooltip: AppStrings.tr('themes', lang),
                  onPressed: () => _push(context, const ThemesScreen()),
                ),
              ],
            ),
          ),
          Expanded(
            child: LibraryGate(
              builder: (context, lib) {
                final albums = lib.albums;
                final recent = lib.recentSongs.take(5).toList();
                final favs = lib.favoriteSongs;
                final all = lib.sortedSongs.take(10).toList();
                return RefreshIndicator(
                  onRefresh: lib.refresh,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 24),
                    children: [
                      _SectionHeader(title: AppStrings.tr('albums', lang)),
                      AlbumCarousel(
                        albums: albums,
                        lang: lang,
                        onTap: (a) => openAlbumSongs(context, a, lang),
                      ),
                      _SectionHeader(
                        title: AppStrings.tr('recent', lang),
                        seeAllLabel: AppStrings.tr('see_all', lang),
                        onSeeAll: () => _push(context, const RecentScreen()),
                      ),
                      for (final song in recent) SongTile(song: song),
                      _SectionHeader(
                        title: AppStrings.tr('favorites', lang),
                        seeAllLabel: AppStrings.tr('see_all', lang),
                        onSeeAll: favs.isEmpty
                            ? null
                            : () => _push(context, const FavoritesScreen()),
                      ),
                      if (favs.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          child: Text(AppStrings.tr('no_favorites', lang)),
                        )
                      else
                        for (final song in favs.take(5)) SongTile(song: song),
                      _SectionHeader(
                        title: AppStrings.tr('all_songs', lang),
                        seeAllLabel: AppStrings.tr('see_all', lang),
                        onSeeAll: onSeeAllSongs,
                      ),
                      for (final song in all) SongTile(song: song),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String? seeAllLabel;
  final VoidCallback? onSeeAll;

  const _SectionHeader({
    required this.title,
    this.seeAllLabel,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ),
          if (onSeeAll != null && seeAllLabel != null)
            TextButton(onPressed: onSeeAll, child: Text(seeAllLabel!)),
        ],
      ),
    );
  }
}
