enum SongSource {
  cloud,
  local,
  demo,
}

class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.audioUrl,
    this.coverUrl,
    this.storagePath,
    this.durationSeconds = 0,
    this.source = SongSource.cloud,
    this.genre = '',
    this.createdAt,
  });

  final String id;
  final String title;
  final String artist;
  final String album;
  final String audioUrl;
  final String? coverUrl;
  final String? storagePath;
  final int durationSeconds;
  final SongSource source;
  final String genre;
  final DateTime? createdAt;

  bool get isLocal => source == SongSource.local;
  bool get isDemo => source == SongSource.demo;

  Duration get duration => Duration(seconds: durationSeconds);

  factory Song.fromMap(String id, Map<String, dynamic> map) {
    final rawSource = map['source'] as String?;
    final source = switch (rawSource) {
      'local' => SongSource.local,
      'demo' => SongSource.demo,
      _ => SongSource.cloud,
    };

    DateTime? createdAt;
    final rawCreated = map['createdAt'];
    if (rawCreated is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(rawCreated);
    } else if (rawCreated is String) {
      createdAt = DateTime.tryParse(rawCreated);
    }

    return Song(
      id: id,
      title: (map['title'] as String?)?.trim().isNotEmpty == true
          ? (map['title'] as String).trim()
          : 'مقطع بدون عنوان',
      artist: (map['artist'] as String?)?.trim().isNotEmpty == true
          ? (map['artist'] as String).trim()
          : 'فنان غير معروف',
      album: (map['album'] as String?)?.trim().isNotEmpty == true
          ? (map['album'] as String).trim()
          : 'ألبوم منفرد',
      audioUrl: (map['audioUrl'] as String?) ?? '',
      coverUrl: map['coverUrl'] as String?,
      storagePath: map['storagePath'] as String?,
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      source: source,
      genre: (map['genre'] as String?) ?? '',
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'artist': artist,
      'album': album,
      'audioUrl': audioUrl,
      'coverUrl': coverUrl,
      'storagePath': storagePath,
      'durationSeconds': durationSeconds,
      'source': source.name,
      'genre': genre,
      'createdAt': createdAt?.millisecondsSinceEpoch,
    };
  }

  Song copyWith({
    String? id,
    String? title,
    String? artist,
    String? album,
    String? audioUrl,
    String? coverUrl,
    String? storagePath,
    int? durationSeconds,
    SongSource? source,
    String? genre,
    DateTime? createdAt,
  }) {
    return Song(
      id: id ?? this.id,
      title: title ?? this.title,
      artist: artist ?? this.artist,
      album: album ?? this.album,
      audioUrl: audioUrl ?? this.audioUrl,
      coverUrl: coverUrl ?? this.coverUrl,
      storagePath: storagePath ?? this.storagePath,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      source: source ?? this.source,
      genre: genre ?? this.genre,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static String formatDuration(Duration duration) {
    final totalSeconds = duration.inSeconds.clamp(0, 86400 * 10);
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    final secStr = seconds.toString().padLeft(2, '0');
    if (hours > 0) {
      final minStr = minutes.toString().padLeft(2, '0');
      return '$hours:$minStr:$secStr';
    }
    return '$minutes:$secStr';
  }
}
