import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// User edits for one song, stored inside the app only.
/// The original audio file is never touched.
class SongEdit {
  final String? title;
  final String? artist;
  final String? album;
  final int albumId;
  final String? artPath;

  const SongEdit({
    this.title,
    this.artist,
    this.album,
    required this.albumId,
    this.artPath,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'artist': artist,
        'album': album,
        'albumId': albumId,
        'artPath': artPath,
      };

  factory SongEdit.fromJson(Map<String, dynamic> j) => SongEdit(
        title: j['title'] as String?,
        artist: j['artist'] as String?,
        album: j['album'] as String?,
        albumId: (j['albumId'] as num?)?.toInt() ?? 0,
        artPath: j['artPath'] as String?,
      );
}

class SongEditsService {
  static const String _key = 'song_edits_v1';
  final SharedPreferences _prefs;

  SongEditsService._(this._prefs);

  static Future<SongEditsService> create() async =>
      SongEditsService._(await SharedPreferences.getInstance());

  Map<int, SongEdit> load() {
    final raw = _prefs.getString(_key);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <int, SongEdit>{};
      decoded.forEach((key, value) {
        final id = int.tryParse(key);
        if (id != null && value is Map<String, dynamic>) {
          result[id] = SongEdit.fromJson(value);
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> save(Map<int, SongEdit> edits) {
    final encoded = jsonEncode({
      for (final e in edits.entries) e.key.toString(): e.value.toJson(),
    });
    return _prefs.setString(_key, encoded);
  }
}
