class Album {
  final int id;
  final String name;
  final String artist;
  final int songCount;

  const Album({
    required this.id,
    required this.name,
    required this.artist,
    required this.songCount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'artist': artist,
        'songCount': songCount,
      };

  factory Album.fromJson(Map<String, dynamic> j) => Album(
        id: j['id'] as int,
        name: j['name'] as String,
        artist: j['artist'] as String,
        songCount: j['songCount'] as int,
      );
}
