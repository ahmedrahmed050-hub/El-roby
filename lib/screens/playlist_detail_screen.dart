import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';

class PlaylistDetailScreen extends StatelessWidget {
  const PlaylistDetailScreen({super.key, required this.playlistId});

  final String playlistId;

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.read<AudioPlayerController>();

    final index = library.playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) {
      return Scaffold(
        appBar: AppBar(title: const Text('قائمة التشغيل')),
        body: const Center(
          child: Text('تم حذف هذه القائمة.'),
        ),
      );
    }

    final playlist = library.playlists[index];
    final songs = library.songsInPlaylist(playlist);

    return Scaffold(
      appBar: AppBar(
        title: Text(playlist.name),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Color(0xFF0F766E), Color(0xFF1E293B)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  playlist.name,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                if (playlist.description.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    playlist.description,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13.5,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Text(
                  '${songs.length} مقطع',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton.icon(
                  onPressed: songs.isEmpty
                      ? null
                      : () => player.playSong(songs.first, queue: songs),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('تشغيل القائمة'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (songs.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Text(
                'هذه القائمة فارغة.\nأضف أغاني من قائمة الخيارات بجانب أي أغنية.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  height: 1.5,
                ),
              ),
            )
          else
            ...songs.map(
              (song) => SongTile(
                song: song,
                onTap: () => player.playSong(song, queue: songs),
                trailingAction: IconButton(
                  tooltip: 'إزالة من القائمة',
                  icon: const Icon(
                    Icons.remove_circle_outline_rounded,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () =>
                      library.toggleSongInPlaylist(playlist.id, song.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
