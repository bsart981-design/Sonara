import 'package:flutter/material.dart';
import 'package:on_audio_query_forked/on_audio_query.dart';

class CoverArt extends StatelessWidget {
  const CoverArt({
    super.key,
    required this.id,
    this.type = ArtworkType.AUDIO,
    this.size = 50,
    this.radius = 10,
    this.hq = false,
  });

  final int id;
  final ArtworkType type;
  final double size;
  final double radius;
  final bool hq;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Icon(
        type == ArtworkType.ARTIST ? Icons.person : Icons.music_note,
        size: size * 0.5,
        color: cs.onPrimary,
      ),
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: QueryArtworkWidget(
          id: id,
          type: type,
          size: hq ? 800 : 200,
          quality: hq ? 100 : 60,
          artworkWidth: size,
          artworkHeight: size,
          artworkFit: BoxFit.cover,
          artworkBorder: BorderRadius.zero,
          nullArtworkWidget: placeholder,
        ),
      ),
    );
  }
}
