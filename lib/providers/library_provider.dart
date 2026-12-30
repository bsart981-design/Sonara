import 'package:flutter/widgets.dart';

import '../core/utils/song_utils.dart';
import '../models/album.dart';
import '../models/artist.dart';
import '../models/song.dart';
import '../services/favorites_service.dart';
import '../services/music_scanner.dart';
import '../services/song_edits_service.dart';

enum LibraryStatus { loading, needsPermission, ready, error }

class LibraryProvider extends ChangeNotifier with WidgetsBindingObserver {
  final MusicScanner _scanner;
  final FavoritesService _favoritesService;

  LibraryData _data = LibraryData.empty;
  LibraryStatus _status = LibraryStatus.loading;
  SongSort _sort = SongSort.title;
  String _error = '';
  bool _scanning = false;
  late final Set<int> _favorites;

  Map<int, SongEdit> _edits = {};
  SongEditsService? _editsService;

  LibraryProvider(this._scanner, this._favoritesService) {
    _favorites = _favoritesService.load();
    WidgetsBinding.instance.addObserver(this);
    _loadEdits();
  }

  Future<void> _loadEdits() async {
    _editsService = await SongEditsService.create();
    _edits = _editsService!.load();
    notifyListeners();
  }

  LibraryStatus get status => _status;
  String get errorMessage => _error;
  SongSort get sort => _sort;

  Song _applyEdit(Song s) {
    final e = _edits[s.id];
    if (e == null) return s;
    return s.copyWith(title: e.title, artist: e.artist, album: e.album);
  }

  List<Song> get songs => _data.songs.map(_applyEdit).toList();
  List<Album> get albums => _data.albums;
  List<Artist> get artists => _data.artists;

  List<Song> get sortedSongs => sortSongs(songs, _sort);

  List<Song> get recentSongs =>
      sortSongs(songs, SongSort.dateAdded).take(30).toList();

  List<Song> get favoriteSongs => sortSongs(
        songs.where((s) => _favorites.contains(s.id)).toList(),
        SongSort.title,
      );

  List<Song> songsOfAlbum(int albumId) => sortSongs(
        songs.where((s) => s.albumId == albumId).toList(),
        SongSort.title,
      );

  List<Song> songsOfArtist(String name) => sortSongs(
        songs.where((s) => s.artist == name).toList(),
        SongSort.title,
      );

  List<Song> search(String query) => searchSongs(songs, query);

  bool isFavorite(int id) => _favorites.contains(id);

  // ---- song edits ----
  SongEdit? editFor(int songId) => _edits[songId];

  String? customArtPathForAlbum(int albumId) {
    for (final e in _edits.values.toList().reversed) {
      if (e.albumId == albumId &&
          e.artPath != null &&
          e.artPath!.isNotEmpty) {
        return e.artPath;
      }
    }
    return null;
  }

  Future<void> _persistEdits() async {
    _editsService ??= await SongEditsService.create();
    await _editsService!.save(_edits);
  }

  Future<void> saveEdit({
    required Song song,
    String? title,
    String? artist,
    String? album,
    String? artPath,
    bool clearArt = false,
  }) async {
    final old = _edits[song.id];
    _edits[song.id] = SongEdit(
      title: (title == null || title.trim().isEmpty) ? null : title.trim(),
      artist:
          (artist == null || artist.trim().isEmpty) ? null : artist.trim(),
      album: (album == null || album.trim().isEmpty) ? null : album.trim(),
      albumId: song.albumId,
      artPath: clearArt ? null : (artPath ?? old?.artPath),
    );
    notifyListeners();
    await _persistEdits();
  }

  Future<void> clearEdit(int songId) async {
    _edits.remove(songId);
    notifyListeners();
    await _persistEdits();
  }

  Future<void> init() => refresh(ask: true);

  Future<void> refresh({bool ask = false}) async {
    if (_scanning) return;
    _scanning = true;
    try {
      var ok = await _scanner.hasPermission();
      if (!ok && ask) ok = await _scanner.requestPermission();
      if (!ok) {
        _status = LibraryStatus.needsPermission;
        return;
      }
      if (_data.songs.isEmpty) {
        _status = LibraryStatus.loading;
        notifyListeners();
      }
      _data = await _scanner.scan();
      _status = LibraryStatus.ready;
      final ids = _data.songs.map((s) => s.id).toSet();
      final before = _favorites.length;
      _favorites.retainAll(ids);
      if (_favorites.length != before) {
        await _favoritesService.save(_favorites);
      }
    } catch (e) {
      _status = LibraryStatus.error;
      _error = e.toString();
    } finally {
      _scanning = false;
      notifyListeners();
    }
  }

  void setSort(SongSort value) {
    _sort = value;
    notifyListeners();
  }

  Future<void> toggleFavorite(int id) async {
    if (!_favorites.add(id)) _favorites.remove(id);
    notifyListeners();
    await _favoritesService.save(_favorites);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
