import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/song_utils.dart';
import '../providers/library_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/library_gate.dart';
import '../widgets/song_tile.dart';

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
