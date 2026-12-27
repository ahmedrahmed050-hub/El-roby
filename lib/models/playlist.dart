class Playlist {
  const Playlist({
    required this.id,
    required this.name,
    this.description = '',
    this.songIds = const [],
    this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final List<String> songIds;
  final DateTime? createdAt;

  factory Playlist.fromMap(String id, Map<String, dynamic> map) {
    DateTime? createdAt;
    final rawCreated = map['createdAt'];
    if (rawCreated is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(rawCreated);
    } else if (rawCreated is String) {
      createdAt = DateTime.tryParse(rawCreated);
    }

    final rawSongs = map['songIds'];
    final songIds = rawSongs is List
        ? rawSongs.map((e) => e.toString()).toList()
        : <String>[];

    return Playlist(
      id: id,
      name: (map['name'] as String?)?.trim().isNotEmpty == true
          ? (map['name'] as String).trim()
          : 'قائمة تشغيل جديدة',
      description: (map['description'] as String?) ?? '',
      songIds: songIds,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'songIds': songIds,
      'createdAt': (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
    };
  }

  Playlist copyWith({
    String? id,
    String? name,
    String? description,
    List<String>? songIds,
    DateTime? createdAt,
  }) {
    return Playlist(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      songIds: songIds ?? this.songIds,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
