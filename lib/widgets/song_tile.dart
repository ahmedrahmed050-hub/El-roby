import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/song.dart';
import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../theme/app_theme.dart';
import 'playlist_sheets.dart';
import 'song_artwork.dart';

class SongTile extends StatelessWidget {
  const SongTile({
    super.key,
    required this.song,
    required this.onTap,
    this.trailingAction,
  });

  final Song song;
  final VoidCallback onTap;
  final Widget? trailingAction;

  @override
  Widget build(BuildContext context) {
    final player = context.watch<AudioPlayerController>();
    final library = context.watch<LibraryProvider>();
    final isCurrent = player.currentSong?.id == song.id;
    final isFavorite = library.isFavorite(song.id);

    return Material(
      color: isCurrent ? AppTheme.primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SongArtwork(song: song, size: 52, borderRadius: 12),
                  if (isCurrent)
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        player.isPlaying
                            ? Icons.graphic_eq_rounded
                            : Icons.pause_rounded,
                        color: AppTheme.primaryLight,
                        size: 26,
                      ),
                    ),
                ],
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: isCurrent
                            ? AppTheme.primaryLight
                            : AppTheme.textPrimary,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (song.isLocal) ...[
                          const Icon(
                            Icons.smartphone_rounded,
                            size: 13,
                            color: AppTheme.accentGold,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Expanded(
                          child: Text(
                            '${song.artist} • ${song.album}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (song.durationSeconds > 0)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    Song.formatDuration(song.duration),
                    style: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              IconButton(
                tooltip: isFavorite ? 'إزالة من المفضلة' : 'إضافة إلى المفضلة',
                icon: Icon(
                  isFavorite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavorite ? AppTheme.accentGold : AppTheme.textSecondary,
                  size: 21,
                ),
                onPressed: () => library.toggleFavorite(song.id),
              ),
              trailingAction ??
                  PopupMenuButton<String>(
                    tooltip: 'خيارات',
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppTheme.textSecondary,
                      size: 20,
                    ),
                    color: AppTheme.surfaceElevated,
                    onSelected: (value) async {
                      if (value == 'playlist') {
                        await showAddToPlaylistSheet(context, song);
                      } else if (value == 'delete_local') {
                        await library.removeLocalSong(song.id);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'playlist',
                        child: Row(
                          children: [
                            Icon(Icons.playlist_add_rounded, size: 20),
                            SizedBox(width: 8),
                            Text('إضافة إلى قائمة تشغيل'),
                          ],
                        ),
                      ),
                      if (song.isLocal)
                        const PopupMenuItem(
                          value: 'delete_local',
                          child: Row(
                            children: [
                              Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: AppTheme.danger,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'حذف من القائمة',
                                style: TextStyle(color: AppTheme.danger),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
