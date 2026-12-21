import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/settings_provider.dart';
import '../widgets/library_gate.dart';
import 'song_list_screen.dart';

class ArtistsScreen extends StatelessWidget {
  const ArtistsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                AppStrings.tr('nav_artists', lang),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Expanded(
            child: LibraryGate(
              builder: (context, lib) {
                final artists = lib.artists;
                return RefreshIndicator(
                  onRefresh: lib.refresh,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: artists.length,
                    itemBuilder: (context, i) {
                      final a = artists[i];
                      final name = AppStrings.nameOrUnknown(a.name, lang);
                      final initial = String.fromCharCode(name.runes.first);
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              scheme.primary.withValues(alpha: 0.15),
                          child: Text(
                            initial,
                            style: TextStyle(color: scheme.primary),
                          ),
                        ),
                        title: Text(name,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          '${a.songCount} ${AppStrings.tr('songs_word', lang)} • ${a.albumCount} ${AppStrings.tr('albums_word', lang)}',
                        ),
                        onTap: () => openArtistSongs(context, a, lang),
                      );
                    },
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
