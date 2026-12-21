import 'package:flutter_test/flutter_test.dart';
import 'package:sonara/core/helpers/format_helpers.dart';
import 'package:sonara/core/utils/song_utils.dart';
import 'package:sonara/models/song.dart';
import 'package:sonara/services/music_scanner.dart';

Song _song(
  int id,
  String title,
  String artist,
  String album,
  int albumId, {
  int added = 0,
  int ms = 180000,
  String path = '/music/x.mp3',
}) =>
    Song(
      id: id,
      title: title,
      artist: artist,
      album: album,
      albumId: albumId,
      artistId: artist.length,
      path: path,
      durationMs: ms,
      dateAddedSec: added,
    );

void main() {
  test('buildLibrary groups albums and artists', () {
    final lib = MusicScanner.buildLibrary([
      _song(1, 'B', 'Art1', 'AlbA', 10),
      _song(2, 'A', 'Art1', 'AlbB', 11),
      _song(3, 'C', 'Art2', 'AlbA', 10),
    ]);
    expect(lib.songs.map((s) => s.title).toList(), ['A', 'B', 'C']);
    expect(lib.albums.length, 2);
    expect(lib.albums.first.name, 'AlbA');
    expect(lib.albums.first.songCount, 2);
    expect(lib.artists.length, 2);
    expect(lib.artists.first.name, 'Art1');
    expect(lib.artists.first.albumCount, 2);
  });

  test('sortSongs by date added is newest first', () {
    final sorted = sortSongs([
      _song(1, 'old', 'a', 'x', 1, added: 5),
      _song(2, 'new', 'a', 'x', 1, added: 50),
    ], SongSort.dateAdded);
    expect(sorted.first.title, 'new');
  });

  test('searchSongs matches title, artist and album', () {
    final songs = [
      _song(1, 'Hello', 'Adele', 'Album25', 1),
      _song(2, 'Other', 'Someone', 'Else', 2),
    ];
    expect(searchSongs(songs, 'adele').length, 1);
    expect(searchSongs(songs, 'else').length, 1);
    expect(searchSongs(songs, '  ').length, 0);
  });

  test('isSupported rejects short, wrong format and ringtones', () {
    expect(MusicScanner.isSupported(_song(1, 't', 'a', 'x', 1)), isTrue);
    expect(MusicScanner.isSupported(_song(1, 't', 'a', 'x', 1, ms: 2000)),
        isFalse);
    expect(
        MusicScanner.isSupported(
            _song(1, 't', 'a', 'x', 1, path: '/m/file.txt')),
        isFalse);
    expect(
        MusicScanner.isSupported(
            _song(1, 't', 'a', 'x', 1, path: '/Ringtones/r.mp3')),
        isFalse);
  });

  test('fmtDuration formats minutes and hours', () {
    expect(fmtDuration(const Duration(minutes: 3, seconds: 7)), '3:07');
    expect(fmtDuration(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '1:02:03');
  });
}
