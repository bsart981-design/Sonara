import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/song_utils.dart';
import '../providers/library_provider.dart';
import '../providers/player_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/album_art.dart';
import '../widgets/library_gate.dart';
import '../widgets/song_tile.dart';
import 'player_screen.dart';

String _labelKey(SongSort s) => switch (s) {
      SongSort.title => 'sort_title',
      SongSort.dateAdded => 'sort_date',
      SongSort.artist => 'sort_artist',
    };

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final lib = context.watch<LibraryProvider>();

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${AppStrings.tr('all_songs', lang)} (${lib.songs.length})',
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                PopupMenuButton<SongSort>(
                  icon: const Icon(Icons.sort),
                  tooltip: AppStrings.tr('sort', lang),
                  initialValue: lib.sort,
                  onSelected: lib.setSort,
                  itemBuilder: (_) => [
                    for (final m in SongSort.values)
                      PopupMenuItem(
                        value: m,
                        child: Text(AppStrings.tr(_labelKey(m), lang)),
                      ),
                  ],
                ),
              ],
            ),
          ),
          const _NowPlayingCard(),
          Expanded(
            child: LibraryGate(
              builder: (context, lib) {
                final songs = lib.sortedSongs;
                return RefreshIndicator(
                  onRefresh: lib.refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: songs.length,
                    itemBuilder: (_, i) =>
                        SongTile(song: songs[i], queue: songs),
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

class _NowPlayingCard extends StatelessWidget {
  const _NowPlayingCard();

  @override
  Widget build(BuildContext context) {
    final player = context.watch<PlayerProvider>();
    final song = player.currentSong;
    if (song == null) return const SizedBox.shrink();
    final lang = context.watch<SettingsProvider>().language;
    final scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Material(
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        color: scheme.surfaceContainerHighest,
        child: InkWell(
          onTap: () => openPlayer(context),
          child: SizedBox(
            height: 210,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    OverflowBox(
                      maxHeight: constraints.maxWidth,
                      alignment: Alignment.center,
                      child: AlbumArt(
                        id: song.albumId,
                        type: ArtworkType.ALBUM,
                        size: constraints.maxWidth,
                        circle: false,
                        radius: 0,
                        decodeSize: 800,
                      ),
                    ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black87],
                          stops: [0.35, 1],
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      start: 16,
                      end: 16,
                      bottom: 14,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${AppStrings.nameOrUnknown(song.artist, lang)} • ${AppStrings.nameOrUnknown(song.album, lang)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Material(
                            color: scheme.primary,
                            shape: const CircleBorder(),
                            child: IconButton(
                              iconSize: 30,
                              color: scheme.onPrimary,
                              icon: Icon(player.playing
                                  ? Icons.pause
                                  : Icons.play_arrow),
                              onPressed: player.togglePlay,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
