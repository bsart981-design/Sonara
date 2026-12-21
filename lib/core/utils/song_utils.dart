import '../../models/song.dart';

enum SongSort { title, dateAdded, artist }

int _cmp(String a, String b) => a.toLowerCase().compareTo(b.toLowerCase());

List<Song> sortSongs(List<Song> input, SongSort sort) {
  final list = List<Song>.of(input);
  switch (sort) {
    case SongSort.title:
      list.sort((a, b) => _cmp(a.title, b.title));
    case SongSort.dateAdded:
      list.sort((a, b) => b.dateAddedSec.compareTo(a.dateAddedSec));
    case SongSort.artist:
      list.sort((a, b) {
        final c = _cmp(a.artist, b.artist);
        return c != 0 ? c : _cmp(a.title, b.title);
      });
  }
  return list;
}

List<Song> searchSongs(List<Song> songs, String query) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return const [];
  return songs
      .where((s) =>
          s.title.toLowerCase().contains(q) ||
          s.artist.toLowerCase().contains(q) ||
          s.album.toLowerCase().contains(q))
      .toList();
}

/// True when both lists contain the same songs in the same order.
bool sameQueue(List<Song> a, List<Song> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i].id != b[i].id) return false;
  }
  return true;
}
