import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

class AlbumArt extends StatelessWidget {
  final int id;
  final ArtworkType type;
  final double size;
  final bool circle;
  final double radius;
  final int decodeSize;

  const AlbumArt({
    super.key,
    required this.id,
    required this.type,
    required this.size,
    this.circle = false,
    this.radius = 12,
    this.decodeSize = 200,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: size,
      height: size,
      color: scheme.primary.withValues(alpha: 0.12),
      child: Icon(Icons.music_note, size: size * 0.4, color: scheme.primary),
    );
    final art = QueryArtworkWidget(
      id: id,
      type: type,
      size: decodeSize,
      quality: 85,
      artworkWidth: size,
      artworkHeight: size,
      artworkFit: BoxFit.cover,
      artworkBorder: BorderRadius.zero,
      nullArtworkWidget: fallback,
    );
    final sized = SizedBox(width: size, height: size, child: art);
    return circle
        ? ClipOval(child: sized)
        : ClipRRect(borderRadius: BorderRadius.circular(radius), child: sized);
  }
}
