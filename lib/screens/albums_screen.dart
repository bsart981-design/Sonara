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
    final isArabic = lang.toString().contains('ar');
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
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: (albums.length / 4).ceil(),
                    itemBuilder: (context, groupIndex) {
                      final group =
                          albums.skip(groupIndex * 4).take(4).toList();
                      return Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (int i = 0; i < 3; i++) ...[
                                if (i > 0) const SizedBox(width: 12),
                                Expanded(
                                  child: i < group.length
                                      ? _albumCard(context, group[i], lang)
                                      : const SizedBox(),
                                ),
                              ],
                            ],
                          ),
                          if (groupIndex == 0 && albums.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            _AlbumNamesMarquee(
                              albums: albums,
                              lang: lang,
                              isArabic: isArabic,
                            ),
                          ],
                          if (group.length == 4) ...[
                            const SizedBox(height: 14),
                            _albumCard(context, group[3], lang, large: true),
                          ],
                          const SizedBox(height: 20),
                        ],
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

  Widget _albumCard(BuildContext context, dynamic a, dynamic lang,
      {bool large = false}) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => openAlbumSongs(context
