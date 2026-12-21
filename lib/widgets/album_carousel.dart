import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../core/constants/app_strings.dart';
import '../models/album.dart';
import 'album_art.dart';

class AlbumCarousel extends StatelessWidget {
  final List<Album> albums;
  final String lang;
  final ValueChanged<Album> onTap;

  const AlbumCarousel({
    super.key,
    required this.albums,
    required this.lang,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 195,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: albums.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          final a = albums[i];
          return InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onTap(a),
            child: SizedBox(
              width: 120,
              child: Column(
                children: [
                  AlbumArt(
                    id: a.id,
                    type: ArtworkType.ALBUM,
                    size: 120,
                    circle: true,
                    decodeSize: 300,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    AppStrings.nameOrUnknown(a.name, lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    AppStrings.nameOrUnknown(a.artist, lang),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Theme.of(context)
                          .colorScheme
                          .onSurface
                          .withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
