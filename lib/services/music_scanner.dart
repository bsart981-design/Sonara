import 'package:on_audio_query_pluse/on_audio_query.dart';

import '../core/constants/app_strings.dart';
import '../core/utils/song_utils.dart';
import '../models/album.dart';
import '../models/artist.dart';
import '../models/song.dart';

class LibraryData {
  final List<Song> songs;
  final List<Album> albums;
  final List<Artist> artists;

  const LibraryData({
    required this.songs,
    required this.albums,
    required this.artists,
  });

  static const LibraryData empty =
      LibraryData(songs: [], albums: [], artists: []);
}

/// Scans the phone's MediaStore for music and builds albums/artists.
class MusicScanner {
  final OnAudioQuery _query = OnAudioQuery();

  static const Set<String> supportedExtensions = {
    'mp3', 'flac', 'm4a', 'aac', 'wav', 'ogg', 'opus', 'amr', 'mka',
  };
  static const int minDurationMs = 10000;
  static const List<String> _excludedFolders = [
    '/ringtones/',
    '/notifications/',
    '/alarms/',
  ];

  Future<bool> hasPermission() => _query.permissionsStatus();

  Future<bool> requestPermission() =>
      _query.permissionsRequest(retryRequest: true);

  Future<LibraryData> scan() async {
    final raw = await _query.querySongs();
    final songs = raw.map(songFromModel).where(isSupported).toList();
    return buildLibrary(songs);
  }

  static String _text(Object? v, String fallback) =>
      (v is String && v.trim().isNotEmpty) ? v.trim() : fallback;

  static int _int(Object? v) => v is int ? v : 0;

  static String _titleFromPath(String path) {
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  static Song songFromModel(SongModel m) {
    final path = _text(m.data, '');
    return Song(
      id: m.id,
      title: _text(m.title, _titleFromPath(path)),
      artist: _text(m.artist, AppStrings.unknownMarker),
      album: _text(m.album, AppStrings.unknownMarker),
      albumId: _int(m.albumId),
      artistId: _int(m.artistId),
      path: path,
      durationMs: _int(m.duration),
      dateAddedSec: _int(m.dateAdded),
    );
  }

  /// Filters out corrupt files, non-music files, ringtones and alarms.
  static bool isSupported(Song s) {
    if (s.path.isEmpty || s.durationMs < minDurationMs) return false;
    final lower = s.path.toLowerCase();
    final dot = lower.lastIndexOf('.');
    if (dot < 0) return false;
    if (!supportedExtensions.contains(lower.substring(dot + 1))) return false;
    for (final folder in _excludedFolders) {
      if (lower.contains(folder)) return false;
    }
    return true;
  }

  static LibraryData buildLibrary(List<Song> input) {
    final songs = sortSongs(input, SongSort.title);
    final albumMap = <int, List<Song>>{};
    final artistMap = <String, List<Song>>{};
    for (final s in songs) {
      albumMap.putIfAbsent(s.albumId, () => <Song>[]).add(s);
      artistMap.putIfAbsent(s.artist, () => <Song>[]).add(s);
    }

    final albums = albumMap.entries.map((e) {
      final first = e.value.first;
      return Album(
        id: e.key,
        name: first.album,
        artist: first.artist,
        songCount: e.value.length,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    final artists = artistMap.entries.map((e) {
      return Artist(
        id: e.value.first.artistId,
        name: e.key,
        songCount: e.value.length,
        albumCount: e.value.map((s) => s.albumId).toSet().length,
      );
    }).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return LibraryData(songs: songs, albums: albums, artists: artists);
  }
}
