import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../services/firebase_service.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.read<AudioPlayerController>();
    final firebase = context.read<FirebaseService>();
    final songs = library.allSongs;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primary, Color(0xFF0F766E)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.music_note_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Text('El roby'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'إضافة ملف صوتي من الجهاز',
            icon: const Icon(Icons.file_upload_outlined),
            onPressed: () => _importLocal(context),
          ),
          IconButton(
            tooltip: 'تحديث القائمة',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: library.refreshSongs,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: library.refreshSongs,
        color: AppTheme.primaryLight,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            if (!firebase.isAvailable || library.usingDemoSongs)
              _buildStatusBanner(context, firebase, library),
            _buildHeroBanner(context, library, player),
            const SizedBox(height: 18),
            _buildQuickStats(library),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'كل المقاطع',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.textPrimary,
                  ),
                ),
                Text(
                  '${songs.length} مقطع',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (library.isLoading && songs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryLight),
                ),
              )
            else if (songs.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: Text(
                    'لا توجد أغاني حالياً. أضف ملفات صوتية من جهازك أو اربط Firebase.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ),
              )
            else
              ...songs.map(
                (song) => SongTile(
                  song: song,
                  onTap: () => player.playSong(song, queue: songs),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBanner(
    BuildContext context,
    FirebaseService firebase,
    LibraryProvider library,
  ) {
    final text = !firebase.isAvailable
        ? firebase.statusMessage ??
            'وضع المعاينة المحلية: لإظهار أغاني Firebase (music-9c115)، استخدم ملف google-services.json الحقيقي.'
        : 'تم الاتصال بـ Firebase بنجاح، ولا توجد مستندات بعد في مجموعة songs؛ يتم عرض مقاطع تجريبية.';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.accentGold.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.accentGold.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppTheme.accentGold,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(
    BuildContext context,
    LibraryProvider library,
    AudioPlayerController player,
  ) {
    final songs = library.allSongs;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFF065F46),
            Color(0xFF0F766E),
            Color(0xFF134E4A),
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'أهلاً بك في El roby',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'مكتبتك الموسيقية، أونلاين ومن جهازك، من غير إعلانات.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.88),
              fontSize: 13.5,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.block_rounded, color: Colors.white, size: 15),
                SizedBox(width: 6),
                Text(
                  'بدون إعلانات',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF065F46),
                ),
                onPressed: songs.isEmpty
                    ? null
                    : () => player.playSong(songs.first, queue: songs),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('تشغيل الكل'),
              ),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                ),
                onPressed: () => _importLocal(context),
                icon: const Icon(Icons.folder_open_rounded, size: 19),
                label: const Text('من الجهاز'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(LibraryProvider library) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.favorite_rounded,
            color: AppTheme.accentGold,
            label: 'المفضلة',
            value: '${library.favoriteSongs.length}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.queue_music_rounded,
            color: AppTheme.primaryLight,
            label: 'القوائم',
            value: '${library.playlists.length}',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icons.smartphone_rounded,
            color: const Color(0xFF38BDF8),
            label: 'المحلية',
            value: '${library.localSongs.length}',
          ),
        ),
      ],
    );
  }

  Future<void> _importLocal(BuildContext context) async {
    final library = context.read<LibraryProvider>();
    final added = await library.importLocalSongs();
    if (!context.mounted) return;
    if (added > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تمت إضافة $added ملف صوتي من جهازك')),
      );
    }
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.divider, width: 0.7),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
