import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/library_provider.dart';
import '../services/audio_player_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final library = context.watch<LibraryProvider>();
    final player = context.read<AudioPlayerController>();
    final results = library.filteredSongs;
    final hasFilters = library.searchQuery.isNotEmpty ||
        library.selectedArtist != null ||
        library.selectedAlbum != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('بحث وتصفية'),
        actions: [
          if (hasFilters)
            TextButton(
              onPressed: () {
                _controller.clear();
                library.clearFilters();
              },
              child: const Text('مسح الكل'),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          TextField(
            controller: _controller,
            onChanged: library.setSearchQuery,
            decoration: InputDecoration(
              hintText: 'ابحث باسم الأغنية أو الفنان أو الألبوم...',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      tooltip: 'مسح البحث',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        library.setSearchQuery('');
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'تصفية حسب الفنان',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: library.artists.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final artist = library.artists[index];
                final selected = library.selectedArtist == artist;
                return FilterChip(
                  label: Text(artist),
                  selected: selected,
                  onSelected: (_) => library.setArtistFilter(artist),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'تصفية حسب الألبوم',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: library.albums.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final album = library.albums[index];
                final selected = library.selectedAlbum == album;
                return FilterChip(
                  label: Text(album),
                  selected: selected,
                  onSelected: (_) => library.setAlbumFilter(album),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'النتائج',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                '${results.length} نتيجة',
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (results.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Column(
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 48,
                    color: AppTheme.textSecondary,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'لا توجد نتائج مطابقة لبحثك.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),
                ],
              ),
            )
          else
            ...results.map(
              (song) => SongTile(
                song: song,
                onTap: () => player.playSong(song, queue: results),
              ),
            ),
        ],
      ),
    );
  }
}
