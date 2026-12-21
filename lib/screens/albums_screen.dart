import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../providers/settings_provider.dart';
import '../widgets/album_art.dart';
import '../widgets/library_gate.dart';
import 'song_list_screen.dart';

class AlbumsScreen extends StatelessWidget {
  const AlbumsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<SettingsProvider>().language;
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 8),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                AppStrings.tr('nav_albums', lang),
                style:
                    const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
              ),
            ),
          ),
          Expanded(
            child: LibraryGate(
              builder: (context, lib) {
                final albums = lib.albums;
                return RefreshIndicator(
                  onRefresh: lib.refresh,
                  child: GridView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      childAspectRatio: 0.78,
                    ),
                    itemCount: albums.length,
                    itemBuilder: (context, i) {
                      final a = albums[i];
                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => openAlbumSongs(context, a, lang),
                        child: LayoutBuilder(
                          builder: (context, box) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AlbumArt(
                                id: a.id,
                                type: ArtworkType.ALBUM,
                                size: box.maxWidth,
                                radius: 16,
                                decodeSize: 400,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                AppStrings.nameOrUnknown(a.name, lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700),
                              ),
                              Text(
                                AppStrings.nameOrUnknown(a.artist, lang),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ],
                          ),
                        ),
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
