import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/playlist_sheets.dart';
import '../widgets/song_tile.dart';
import 'playlist_detail_screen.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.read<AudioPlayerController>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مكتبتي'),
          actions: [
            IconButton(
              tooltip: 'قائمة تشغيل جديدة',
              icon: const Icon(Icons.playlist_add_rounded),
              onPressed: () => showCreatePlaylistDialog(context),
            ),
            IconButton(
              tooltip: 'إضافة ملف صوتي محلي',
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => _importLocal(context),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: AppTheme.primaryLight,
            labelColor: AppTheme.primaryLight,
            unselectedLabelColor: AppTheme.textSecondary,
            tabs: [
              Tab(text: 'المفضلة'),
              Tab(text: 'قوائم التشغيل'),
              Tab(text: 'ملفات الجهاز'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _FavoritesTab(library: library, player: player),
            _PlaylistsTab(library: library),
            _LocalFilesTab(library: library, player: player),
          ],
        ),
      ),
    );
  }

  Future<void> _importLocal(BuildContext context) async {
    final library = context.read<LibraryProvider>();
    final count = await library.importLocalSongs();
    if (!context.mounted) return;
    if (count > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم استيراد $count ملف صوتي بنجاح')),
      );
    }
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab({required this.library, required this.player});

  final LibraryProvider library;
  final AudioPlayerController player;

  @override
  Widget build(BuildContext context) {
    final favorites = library.favoriteSongs;
    if (favorites.isEmpty) {
      return const _EmptyState(
        icon: Icons.favorite_border_rounded,
        title: 'لا توجد مقاطع مفضلة بعد',
        subtitle: 'اضغط على أيقونة القلب بجانب أي أغنية لحفظها هنا.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final song = favorites[index];
        return SongTile(
          song: song,
          onTap: () => player.playSong(song, queue: favorites),
        );
      },
    );
  }
}

class _PlaylistsTab extends StatelessWidget {
  const _PlaylistsTab({required this.library});

  final LibraryProvider library;

  @override
  Widget build(BuildContext context) {
    final playlists = library.playlists;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        ElevatedButton.icon(
          onPressed: () => showCreatePlaylistDialog(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('إنشاء قائمة تشغيل جديدة'),
        ),
        const SizedBox(height: 14),
        if (playlists.isEmpty)
          const _EmptyState(
            icon: Icons.queue_music_rounded,
            title: 'لا توجد قوائم تشغيل',
            subtitle: 'أنشئ أول قائمة لتنظيم أغانيك المفضلة.',
          )
        else
          ...playlists.map((playlist) {
            final count = library.songsInPlaylist(playlist).length;
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                leading: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0F766E), AppTheme.primary],
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.queue_music_rounded,
                    color: Colors.white,
                  ),
                ),
                title: Text(
                  playlist.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  playlist.description.isNotEmpty
                      ? '${playlist.description} • $count مقطع'
                      : '$count مقطع',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppTheme.textSecondary),
                ),
                trailing: IconButton(
                  tooltip: 'حذف القائمة',
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    color: AppTheme.textSecondary,
                  ),
                  onPressed: () => library.deletePlaylist(playlist.id),
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) =>
                          PlaylistDetailScreen(playlistId: playlist.id),
                    ),
                  );
                },
              ),
            );
          }),
      ],
    );
  }
}

class _LocalFilesTab extends StatelessWidget {
  const _LocalFilesTab({required this.library, required this.player});

  final LibraryProvider library;
  final AudioPlayerController player;

  @override
  Widget build(BuildContext context) {
    final localSongs = library.localSongs;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        OutlinedButton.icon(
          onPressed: () async {
            final count = await library.importLocalSongs();
            if (!context.mounted) return;
            if (count > 0) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('تم استيراد $count ملف صوتي')),
              );
            }
          },
          icon: const Icon(Icons.folder_open_rounded),
          label: const Text('اختيار ملفات صوتية من الجهاز (MP3, M4A, WAV)'),
        ),
        const SizedBox(height: 14),
        if (localSongs.isEmpty)
          const _EmptyState(
            icon: Icons.smartphone_rounded,
            title: 'لم تضف ملفات محلية بعد',
            subtitle: 'اختر ملفاتك الصوتية من الهاتف لتشغيلها دون إنترنت.',
          )
        else
          ...localSongs.map(
            (song) => SongTile(
              song: song,
              onTap: () => player.playSong(song, queue: localSongs),
            ),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 56, horizontal: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 52, color: AppTheme.textSecondary),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 13.5,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
