class Playlist {
  final String id;
  final String name;
  final List<int> songIds;

  const Playlist({required this.id, required this.name, required this.songIds});

  Playlist copyWith({String? name, List<int>? songIds}) => Playlist(
        id: id,
        name: name ?? this.name,
        songIds: songIds ?? this.songIds,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'songIds': songIds};

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'] as String,
        name: j['name'] as String,
        songIds: (j['songIds'] as List).cast<int>(),
      );
}
