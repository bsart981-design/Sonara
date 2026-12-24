import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../core/utils/color_utils.dart';
import 'artwork_cache.dart';

/// Finds the main color of an album cover (cached per album).
class ArtColorService {
  ArtColorService._();
  static final ArtColorService instance = ArtColorService._();

  final Map<int, Future<Color?>> _cache = {};

  Future<Color?> colorFor(int albumId) {
    if (albumId <= 0) return Future<Color?>.value(null);
    return _cache.putIfAbsent(albumId, () => _compute(albumId));
  }

  Future<Color?> _compute(int albumId) async {
    try {
      final bytes =
          await ArtworkCache.instance.get(albumId, ArtworkType.ALBUM, 200);
      if (bytes == null || bytes.isEmpty) return null;
      final codec = await ui.instantiateImageCodec(
        bytes,
        targetWidth: 24,
        targetHeight: 24,
      );
      final frame = await codec.getNextFrame();
      final data =
          await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      frame.image.dispose();
      codec.dispose();
      if (data == null) return null;
      return dominantColorFromRgba(data.buffer.asUint8List());
    } catch (_) {
      return null;
    }
  }
}
