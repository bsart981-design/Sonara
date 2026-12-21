class Artist {
  final int id;
  final String name;
  final int songCount;
  final int albumCount;

  const Artist({
    required this.id,
    required this.name,
    required this.songCount,
    required this.albumCount,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'songCount': songCount,
        'albumCount': albumCount,
      };

  factory Artist.fromJson(Map<String, dynamic> j) => Artist(
        id: j['id'] as int,
        name: j['name'] as String,
        songCount: j['songCount'] as int,
        albumCount: j['albumCount'] as int,
      );
}
