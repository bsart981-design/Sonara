import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../services/artwork_cache.dart';

class AlbumArt extends StatefulWidget {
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
    this.circle = true,
    this.radius = 12,
    this.decodeSize = 200,
  });

  @override
  State<AlbumArt> createState() => _AlbumArtState();
}

class _AlbumArtState extends State<AlbumArt> {
  late Future<Uint8List?> _future = _load();

  Future<Uint8List?> _load() =>
      ArtworkCache.instance.get(widget.id, widget.type, widget.decodeSize);

  @override
  void didUpdateWidget(AlbumArt oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id ||
        oldWidget.type != widget.type ||
        oldWidget.decodeSize != widget.decodeSize) {
      _future = _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = widget.size;
    final customPath = context.select<LibraryProvider, String?>(
      (l) => widget.type == ArtworkType.ALBUM
          ? l.customArtPathForAlbum(widget.id)
          : null,
    );
    final fallback = Container(
      width: s,
      height: s,
      color: scheme.primary.withValues(alpha: 0.12),
      child: Icon(Icons.music_note, size: s * 0.4, color: scheme.primary),
    );

    final Widget art;
    if (customPath != null) {
      art = Image.file(
        File(customPath),
        key: ValueKey(customPath),
        width: s,
        height: s,
        fit: BoxFit.cover,
        cacheWidth: widget.decodeSize,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) => fallback,
      );
    } else {
      art = FutureBuilder<Uint8List?>(
        key: ValueKey('${widget.id}-${widget.type.index}-${widget.decodeSize}'),
        future: _future,
        initialData: ArtworkCache.instance
            .peek(widget.id, widget.type, widget.decodeSize),
        builder: (context, snap) {
          final bytes = snap.data;
          if (bytes == null || bytes.isEmpty) return fallback;
          return Image.memory(
            bytes,
            width: s,
            height: s,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          );
        },
      );
    }

    final sized = SizedBox(width: s, height: s, child: art);
    return widget.circle
        ? ClipOval(child: sized)
        : ClipRRect(
            borderRadius: BorderRadius.circular(widget.radius),
            child: sized,
          );
  }
}
