import 'package:material_ui/material_ui.dart';

import '../models/song.dart';

class SongArtwork extends StatelessWidget {
  const SongArtwork({
    super.key,
    required this.song,
    this.size = 52,
    this.borderRadius = 12,
  });

  final Song song;
  final double size;
  final double borderRadius;

  static const List<List<Color>> _gradients = [
    [Color(0xFF0F766E), Color(0xFF1DB979)],
    [Color(0xFF1D4ED8), Color(0xFF06B6D4)],
    [Color(0xFF6D28D9), Color(0xFFEC4899)],
    [Color(0xFFB45309), Color(0xFFF59E0B)],
    [Color(0xFF334155), Color(0xFF1DB979)],
    [Color(0xFF9F1239), Color(0xFFF97316)],
  ];

  @override
  Widget build(BuildContext context) {
    final palette = _gradients[song.id.hashCode.abs() % _gradients.length];
    final coverUrl = song.coverUrl;

    Widget child;
    if (coverUrl != null && coverUrl.startsWith('http')) {
      child = Image.network(
        coverUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _gradientFallback(palette),
        loadingBuilder: (context, img, progress) {
          if (progress == null) return img;
          return _gradientFallback(palette);
        },
      );
    } else {
      child = _gradientFallback(palette);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: SizedBox(width: size, height: size, child: child),
    );
  }

  Widget _gradientFallback(List<Color> colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: colors,
        ),
      ),
      child: Center(
        child: Icon(
          song.isLocal ? Icons.audio_file_rounded : Icons.music_note_rounded,
          color: Colors.white.withValues(alpha: 0.92),
          size: size * 0.44,
        ),
      ),
    );
  }
}
