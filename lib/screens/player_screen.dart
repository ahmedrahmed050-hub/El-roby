import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/playlist_sheets.dart';
import '../widgets/song_artwork.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerController>();
    final library = context.watch<LibraryProvider>();
    final song = player.currentSong;

    if (song == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('المشغل')),
        body: const Center(
          child: Text('لم يتم اختيار أي مقطع للتشغيل بعد.'),
        ),
      );
    }

    final isFavorite = library.isFavorite(song.id);
    final maxMs = player.duration.inMilliseconds.toDouble();
    final currentMs = player.position.inMilliseconds
        .toDouble()
        .clamp(0.0, maxMs > 0 ? maxMs : 1.0);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Column(
          children: [
            const Text(
              'قيد التشغيل الآن',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
            Text(
              song.album,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'قائمة الانتظار',
            icon: const Icon(Icons.queue_music_rounded),
            onPressed: () => _showQueueSheet(context, player),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
          child: Column(
            children: [
              const Spacer(),
              Center(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withValues(alpha: 0.22),
                        blurRadius: 36,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: SongArtwork(
                    song: song,
                    size: MediaQuery.sizeOf(context).width.clamp(220.0, 320.0) -
                        40,
                    borderRadius: 28,
                  ),
                ),
              ),
              const Spacer(),
              if (player.errorMessage != null)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.danger.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    player.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.danger,
                      fontSize: 12.5,
                    ),
                  ),
                ),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          song.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          song.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إضافة إلى قائمة تشغيل',
                    icon: const Icon(Icons.playlist_add_rounded, size: 26),
                    onPressed: () => showAddToPlaylistSheet(context, song),
                  ),
                  IconButton(
                    tooltip:
                        isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: isFavorite
                          ? AppTheme.accentGold
                          : AppTheme.textPrimary,
                      size: 27,
                    ),
                    onPressed: () => library.toggleFavorite(song.id),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              // إبقاء شريط التقدم وأزرار السابق/التالي من اليسار لليمين لتطابق المعيار العالمي للمشغلات.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Column(
                  children: [
                    Slider(
                      value: maxMs > 0 ? currentMs : 0,
                      max: maxMs > 0 ? maxMs : 1,
                      onChanged: maxMs > 0
                          ? (value) => player.seek(
                                Duration(milliseconds: value.round()),
                              )
                          : null,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            Song.formatDuration(player.position),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                          Text(
                            Song.formatDuration(player.duration),
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          tooltip: 'تشغيل عشوائي',
                          icon: Icon(
                            Icons.shuffle_rounded,
                            color: player.isShuffleEnabled
                                ? AppTheme.primaryLight
                                : AppTheme.textSecondary,
                            size: 25,
                          ),
                          onPressed: player.toggleShuffle,
                        ),
                        IconButton(
                          tooltip: 'السابق',
                          icon: const Icon(
                            Icons.skip_previous_rounded,
                            color: AppTheme.textPrimary,
                            size: 38,
                          ),
                          onPressed: player.playPrevious,
                        ),
                        SizedBox(
                          width: 72,
                          height: 72,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.primary,
                              foregroundColor: const Color(0xFF052014),
                              shape: const CircleBorder(),
                              padding: EdgeInsets.zero,
                            ),
                            onPressed: player.togglePlayPause,
                            child: player.isLoading
                                ? const SizedBox(
                                    width: 28,
                                    height: 28,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.8,
                                      color: Color(0xFF052014),
                                    ),
                                  )
                                : Icon(
                                    player.isPlaying
                                        ? Icons.pause_rounded
                                        : Icons.play_arrow_rounded,
                                    size: 42,
                                  ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'التالي',
                          icon: const Icon(
                            Icons.skip_next_rounded,
                            color: AppTheme.textPrimary,
                            size: 38,
                          ),
                          onPressed: player.playNext,
                        ),
                        IconButton(
                          tooltip: switch (player.repeatMode) {
                            RepeatModeOption.off => 'التكرار: متوقف',
                            RepeatModeOption.all => 'تكرار القائمة',
                            RepeatModeOption.one => 'تكرار المقطع الحالي',
                          },
                          icon: Icon(
                            player.repeatMode == RepeatModeOption.one
                                ? Icons.repeat_one_rounded
                                : Icons.repeat_rounded,
                            color: player.repeatMode != RepeatModeOption.off
                                ? AppTheme.primaryLight
                                : AppTheme.textSecondary,
                            size: 25,
                          ),
                          onPressed: player.cycleRepeatMode,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  void _showQueueSheet(BuildContext context, AudioPlayerController player) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  'قائمة الانتظار (${player.queue.length})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: player.queue.length,
                    itemBuilder: (context, index) {
                      final item = player.queue[index];
                      final isActive = index == player.currentIndex;
                      return ListTile(
                        leading: SongArtwork(
                          song: item,
                          size: 42,
                          borderRadius: 10,
                        ),
                        title: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isActive
                                ? AppTheme.primaryLight
                                : AppTheme.textPrimary,
                            fontWeight:
                                isActive ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        subtitle: Text(
                          item.artist,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                        trailing: isActive
                            ? const Icon(
                                Icons.graphic_eq_rounded,
                                color: AppTheme.primaryLight,
                              )
                            : null,
                        onTap: () {
                          player.playAtIndex(index);
                          Navigator.of(sheetContext).pop();
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
