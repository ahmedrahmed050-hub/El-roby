import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:musicapp/main.dart';
import 'package:musicapp/models/playlist.dart';
import 'package:musicapp/models/song.dart';
import 'package:musicapp/providers/library_provider.dart';
import 'package:musicapp/services/firebase_service.dart';
import 'package:musicapp/services/local_audio_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('Models', () {
    test('Song formats duration and serializes cleanly', () {
      const song = Song(
        id: 's1',
        title: 'نسيم',
        artist: 'فنان',
        album: 'ألبوم',
        audioUrl: 'https://example.com/a.mp3',
        durationSeconds: 185,
      );

      final roundTrip = Song.fromMap(song.id, song.toMap());
      expect(roundTrip.title, 'نسيم');
      expect(roundTrip.artist, 'فنان');
      expect(roundTrip.durationSeconds, 185);
      expect(Song.formatDuration(song.duration), '3:05');
      expect(Song.formatDuration(const Duration(seconds: 3661)), '1:01:01');
    });

    test('Playlist serializes songIds and metadata', () {
      final playlist = Playlist(
        id: 'p1',
        name: 'مفضلاتي',
        description: 'وصف',
        songIds: const ['s1', 's2'],
        createdAt: DateTime(2026, 1, 1),
      );

      final roundTrip = Playlist.fromMap(playlist.id, playlist.toMap());
      expect(roundTrip.name, 'مفضلاتي');
      expect(roundTrip.songIds, ['s1', 's2']);
    });
  });

  group('LibraryProvider', () {
    test('loads demo songs, toggles favorites, filters, and manages playlists',
        () async {
      final library = LibraryProvider(
        firebaseService: FirebaseService(),
        localAudioService: LocalAudioService(),
      );

      await library.initialize();
      expect(library.allSongs, isNotEmpty);
      expect(library.usingDemoSongs, isTrue);

      final firstSong = library.allSongs.first;
      await library.toggleFavorite(firstSong.id);
      expect(library.isFavorite(firstSong.id), isTrue);

      library.setArtistFilter(firstSong.artist);
      expect(
        library.filteredSongs.every((s) => s.artist == firstSong.artist),
        isTrue,
      );

      library.clearFilters();
      library.setSearchQuery(firstSong.title);
      expect(library.filteredSongs.any((s) => s.id == firstSong.id), isTrue);

      final created = await library.createPlaylist(name: 'قائمة اختبار');
      await library.toggleSongInPlaylist(created.id, firstSong.id);
      expect(library.songsInPlaylist(library.playlists.last), contains(firstSong));
    });
  });

  testWidgets('MusicApp renders in Arabic RTL with navigation tabs',
      (tester) async {
    final firebaseService = FirebaseService();
    await firebaseService.initialize();

    await tester.pumpWidget(
      MusicApp(
        firebaseService: firebaseService,
        localAudioService: LocalAudioService(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('El roby'), findsWidgets);
    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('بحث'), findsOneWidget);
    expect(find.text('مكتبتي'), findsOneWidget);
    expect(find.text('الحساب'), findsOneWidget);

    final directionality = tester.widget<Directionality>(
      find.descendant(
        of: find.byType(MaterialApp),
        matching: find.byType(Directionality).first,
      ),
    );
    expect(directionality.textDirection, TextDirection.rtl);
  });
}
