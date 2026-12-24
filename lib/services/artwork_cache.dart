import 'dart:typed_data';

import 'package:on_audio_query_pluse/on_audio_query.dart';

/// Keeps loaded cover bytes in memory so covers never flicker or reload.
class ArtworkCache {
  ArtworkCache._();
  static final ArtworkCache instance = ArtworkCache._();

  static const int _maxEntries = 300;
  final OnAudioQuery _query = OnAudioQuery();
  final Map<String, Future<Uint8List?>> _futures = {};
  final Map<String, Uint8List?> _resolved = {};

  String _key(int id, ArtworkType type, int size) =>
      '${type.index}-$id-$size';

  /// Bytes already loaded, or null (not loaded yet / no cover).
  Uint8List? peek(int id, ArtworkType type, int size) =>
      _resolved[_key(id, type, size)];

  Future<Uint8List?> get(int id, ArtworkType type, int size) {
    final key = _key(id, type, size);
    final hit = _futures[key];
    if (hit != null) return hit;
    if (_futures.length >= _maxEntries) {
      final oldest = _futures.keys.first;
      _futures.remove(oldest);
      _resolved.remove(oldest);
    }
    final future = _load(key, id, type, size);
    _futures[key] = future;
    return future;
  }

  Future<Uint8List?> _load(
    String key,
    int id,
    ArtworkType type,
    int size,
  ) async {
    Uint8List? bytes;
    try {
      bytes = await _query.queryArtwork(
        id,
        type,
        format: ArtworkFormat.JPEG,
        size: size,
      );
    } catch (_) {
      bytes = null;
    }
    _resolved[key] = bytes;
    return bytes;
  }
}
