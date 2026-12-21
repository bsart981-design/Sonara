import 'package:shared_preferences/shared_preferences.dart';

class FavoritesService {
  static const String _key = 'favorite_song_ids';
  final SharedPreferences _prefs;
  FavoritesService._(this._prefs);

  static Future<FavoritesService> create() async =>
      FavoritesService._(await SharedPreferences.getInstance());

  Set<int> load() => (_prefs.getStringList(_key) ?? const <String>[])
      .map(int.tryParse)
      .whereType<int>()
      .toSet();

  Future<void> save(Set<int> ids) =>
      _prefs.setStringList(_key, ids.map((e) => e.toString()).toList());
}
