import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import '../models/song.dart';

/// خدمة لاختيار ملفات الصوت المحلية من جهاز المستخدم.
class LocalAudioService {
  static const List<String> supportedExtensions = [
    'mp3',
    'm4a',
    'wav',
    'aac',
    'ogg',
    'flac',
  ];

  Future<List<Song>> pickLocalAudioFiles() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.audio,
        dialogTitle: 'اختر ملفات صوتية من جهازك',
      );
      if (files.isEmpty) return const [];

      final songs = <Song>[];
      for (final file in files) {
        final path = file.path;
        if (path == null || path.isEmpty) continue;

        final rawName = file.name;
        final cleanedTitle = _stripExtension(rawName);
        songs.add(
          Song(
            id: 'local_${path.hashCode}_${cleanedTitle.hashCode}',
            title: cleanedTitle,
            artist: 'ملف محلي',
            album: 'موسيقى الجهاز',
            audioUrl: path,
            source: SongSource.local,
            createdAt: DateTime.now(),
          ),
        );
      }
      return songs;
    } catch (e) {
      debugPrint('Error picking local audio files: $e');
      rethrow;
    }
  }

  String _stripExtension(String fileName) {
    final dotIndex = fileName.lastIndexOf('.');
    if (dotIndex <= 0) return fileName;
    return fileName.substring(0, dotIndex).replaceAll('_', ' ').trim();
  }
}
