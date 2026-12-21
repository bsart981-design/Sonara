import 'package:flutter/widgets.dart';

import '../core/utils/song_utils.dart';
import '../models/album.dart';
import '../models/artist.dart';
import '../models/song.dart';
import '../services/favorites_service.dart';
import '../services/music_scanner.dart';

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

  LibraryProvider(this._scanner, this._favoritesService) {
    _favorites = _favoritesService.load();
    WidgetsBinding.instance.addObserver(this);
  }

  LibraryStatus get status => _status;
  String get errorMessage => _error;
  SongSort get sort => _sort;
  List<Song> get songs => _data.songs;
  List<Album> get albums => _data.albums;
  List<Artist> get artists => _data.artists;

  List<Song> get sortedSongs => sortSongs(_data.songs, _sort);

  List<Song> get recentSongs =>
      sortSongs(_data.songs, SongSort.dateAdded).take(30).toList();

  List<Song> get favoriteSongs => sortSongs(
        _data.songs.where((s) => _favorites.contains(s.id)).toList(),
        SongSort.title,
      );

  List<Song> songsOfAlbum(int albumId) => sortSongs(
        _data.songs.where((s) => s.albumId == albumId).toList(),
        SongSort.title,
      );

  List<Song> songsOfArtist(String name) => sortSongs(
        _data.songs.where((s) => s.artist == name).toList(),
        SongSort.title,
      );

  List<Song> search(String query) => searchSongs(_data.songs, query);

  bool isFavorite(int id) => _favorites.contains(id);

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
