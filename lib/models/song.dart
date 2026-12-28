class Song {
  final int id;
  final String title;
  final String artist;
  final String album;
  final int albumId;
  final int artistId;
  final String path;
  final int durationMs;
  final int dateAddedSec;

  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.albumId,
    required this.artistId,
    required this.path,
    required this.durationMs,
    required this.dateAddedSec,
  });

  Duration get duration => Duration(milliseconds: durationMs);

  Song copyWith({String? title, String? artist, String? album}) {
    return Song(
      id: id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      albumId: albumId,
      artistId: artistId,
      path: path,
      durationMs: durationMs,
      dateAddedSec: dateAddedSec,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'album': album,
        'albumId': albumId,
        'artistId': artistId,
        'path': path,
        'durationMs': durationMs,
        'dateAddedSec': dateAddedSec,
      };

  factory Song.fromJson(Map<String, dynamic> j) => Song(
        id: j['id'] as int,
        title: j['title'] as String,
        artist: j['artist'] as String,
        album: j['album'] as String,
        albumId: j['albumId'] as int,
        artistId: j['artistId'] as int,
        path: j['path'] as String,
        durationMs: j['durationMs'] as int,
        dateAddedSec: j['dateAddedSec'] as int,
      );
}
