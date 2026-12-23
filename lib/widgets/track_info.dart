import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_strings.dart';
import '../models/song.dart';
import '../providers/library_provider.dart';

class TrackInfo extends StatelessWidget {
  final Song song;
  final String lang;
  final CrossAxisAlignment alignment;
  final TextAlign textAlign;
  final Color? color;

  const TrackInfo({
    super.key,
    required this.song,
    required this.lang,
    this.alignment = CrossAxisAlignment.start,
    this.textAlign = TextAlign.start,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final base = color ?? Theme.of(context).colorScheme.onSurface;
    return Column(
      crossAxisAlignment: alignment,
      children: [
        Text(
          song.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          AppStrings.nameOrUnknown(song.artist, lang),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: textAlign,
          style: TextStyle(
            fontSize: 15,
            color: base.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

class FavoriteButton extends StatelessWidget {
  final Song song;
  final Color? color;
  final Color? activeColor;

  const FavoriteButton({
    super.key,
    required this.song,
    this.color,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final isFav =
        context.select<LibraryProvider, bool>((l) => l.isFavorite(song.id));
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      iconSize: 28,
      icon: Icon(
        isFav ? Icons.favorite : Icons.favorite_border,
        color: isFav ? (activeColor ?? scheme.primary) : color,
      ),
      onPressed: () => context.read<LibraryProvider>().toggleFavorite(song.id),
    );
  }
}
