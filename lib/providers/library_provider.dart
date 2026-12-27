import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/sample_songs.dart';
import '../models/playlist.dart';
import '../models/song.dart';
import '../services/firebase_service.dart';
import '../services/local_audio_service.dart';

class LibraryProvider extends ChangeNotifier {
  LibraryProvider({
    required this.firebaseService,
    required this.localAudioService,
  });

  static const String _prefsFavoritesKey = 'favorite_song_ids';
  static const String _prefsPlaylistsKey = 'playlists_json';
  static const String _prefsLocalSongsKey = 'local_songs_json';

  final FirebaseService firebaseService;
  final LocalAudioService localAudioService;

  List<Song> _remoteSongs = [];
  List<Song> _localSongs = [];
  Set<String> _favoriteIds = {};
  List<Playlist> _playlists = [];

  bool _isLoading = false;
  bool _usingDemoSongs = false;
  String? _errorMessage;
  String _searchQuery = '';
  String? _selectedArtist;
  String? _selectedAlbum;
  String? _activeUid;

  bool get isLoading => _isLoading;
  bool get usingDemoSongs => _usingDemoSongs;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String? get selectedArtist => _selectedArtist;
  String? get selectedAlbum => _selectedAlbum;

  List<Song> get localSongs => List.unmodifiable(_localSongs);
  List<Song> get remoteSongs => List.unmodifiable(_remoteSongs);
  List<Song> get allSongs => List.unmodifiable([..._localSongs, ..._remoteSongs]);
  Set<String> get favoriteIds => Set.unmodifiable(_favoriteIds);
  List<Playlist> get playlists => List.unmodifiable(_playlists);

  List<Song> get favoriteSongs =>
      allSongs.where((s) => _favoriteIds.contains(s.id)).toList();

  List<String> get artists {
    final set = allSongs.map((s) => s.artist).toSet().toList()..sort();
    return set;
  }

  List<String> get albums {
    final set = allSongs.map((s) => s.album).toSet().toList()..sort();
    return set;
  }

  List<Song> get filteredSongs {
    final query = _searchQuery.trim().toLowerCase();
    return allSongs.where((song) {
      if (_selectedArtist != null && song.artist != _selectedArtist) {
        return false;
      }
      if (_selectedAlbum != null && song.album != _selectedAlbum) {
        return false;
      }
      if (query.isEmpty) return true;
      return song.title.toLowerCase().contains(query) ||
          song.artist.toLowerCase().contains(query) ||
          song.album.toLowerCase().contains(query) ||
          song.genre.toLowerCase().contains(query);
    }).toList();
  }

  bool isFavorite(String songId) => _favoriteIds.contains(songId);

  List<Song> songsInPlaylist(Playlist playlist) {
    final songMap = {for (final s in allSongs) s.id: s};
    return playlist.songIds
        .map((id) => songMap[id])
        .whereType<Song>()
        .toList();
  }

  Future<void> initialize() async {
    await _loadLocalCache();
    await refreshSongs();
  }

  Future<void> onUserChanged(String? uid) async {
    if (_activeUid == uid) return;
    _activeUid = uid;
    if (uid != null && firebaseService.isAvailable) {
      await _syncUserDataFromCloud(uid);
    }
  }

  Future<void> refreshSongs() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (firebaseService.isAvailable) {
        final cloudSongs = await firebaseService.fetchCloudSongs();
        if (cloudSongs.isNotEmpty) {
          _remoteSongs = cloudSongs;
          _usingDemoSongs = false;
        } else {
          _remoteSongs = List<Song>.from(demoSongs);
          _usingDemoSongs = true;
        }
      } else {
        _remoteSongs = List<Song>.from(demoSongs);
        _usingDemoSongs = true;
      }
    } catch (e) {
      _remoteSongs = List<Song>.from(demoSongs);
      _usingDemoSongs = true;
      _errorMessage = 'تعذر تحميل الأغاني السحابية؛ تم عرض المقاطع التجريبية.';
      debugPrint('Failed to load cloud songs: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> importLocalSongs() async {
    try {
      final picked = await localAudioService.pickLocalAudioFiles();
      if (picked.isEmpty) return 0;

      final existingIds = _localSongs.map((s) => s.id).toSet();
      final newSongs =
          picked.where((s) => !existingIds.contains(s.id)).toList();
      if (newSongs.isEmpty) return 0;

      _localSongs = [...newSongs, ..._localSongs];
      await _saveLocalSongs();
      notifyListeners();

      unawaited(
        firebaseService.logEvent(
          'local_song_added',
          parameters: {'count': newSongs.length},
        ),
      );
      return newSongs.length;
    } catch (e) {
      _errorMessage = 'تعذر فتح ملفات الصوت المحلية.';
      notifyListeners();
      return 0;
    }
  }

  Future<void> removeLocalSong(String songId) async {
    _localSongs = _localSongs.where((s) => s.id != songId).toList();
    _favoriteIds.remove(songId);
    _playlists = _playlists
        .map((p) => p.copyWith(
              songIds: p.songIds.where((id) => id != songId).toList(),
            ))
        .toList();
    await Future.wait([
      _saveLocalSongs(),
      _saveFavorites(),
      _savePlaylists(),
    ]);
    notifyListeners();
  }

  Future<void> toggleFavorite(String songId) async {
    final added = _favoriteIds.add(songId);
    if (!added) {
      _favoriteIds.remove(songId);
    }
    notifyListeners();
    await _saveFavorites();
    final uid = _activeUid;
    if (uid != null && firebaseService.isAvailable) {
      unawaited(firebaseService.saveFavoriteIds(uid, _favoriteIds));
    }
    unawaited(
      firebaseService.logEvent(
        'song_favorited',
        parameters: {'song_id': songId, 'added': added ? 1 : 0},
      ),
    );
  }

  Future<Playlist> createPlaylist({
    required String name,
    String description = '',
    List<String> initialSongIds = const [],
  }) async {
    final playlist = Playlist(
      id: 'pl_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      description: description.trim(),
      songIds: List<String>.from(initialSongIds),
      createdAt: DateTime.now(),
    );
    _playlists = [..._playlists, playlist];
    notifyListeners();
    await _savePlaylists();

    final uid = _activeUid;
    if (uid != null && firebaseService.isAvailable) {
      unawaited(firebaseService.savePlaylist(uid, playlist));
    }
    unawaited(
      firebaseService.logEvent(
        'playlist_created',
        parameters: {'playlist_id': playlist.id},
      ),
    );
    return playlist;
  }

  Future<void> deletePlaylist(String playlistId) async {
    _playlists = _playlists.where((p) => p.id != playlistId).toList();
    notifyListeners();
    await _savePlaylists();

    final uid = _activeUid;
    if (uid != null && firebaseService.isAvailable) {
      unawaited(firebaseService.deletePlaylist(uid, playlistId));
    }
  }

  Future<void> toggleSongInPlaylist(String playlistId, String songId) async {
    final index = _playlists.indexWhere((p) => p.id == playlistId);
    if (index < 0) return;

    final current = _playlists[index];
    final updatedIds = List<String>.from(current.songIds);
    if (updatedIds.contains(songId)) {
      updatedIds.remove(songId);
    } else {
      updatedIds.add(songId);
    }

    final updated = current.copyWith(songIds: updatedIds);
    _playlists[index] = updated;
    notifyListeners();
    await _savePlaylists();

    final uid = _activeUid;
    if (uid != null && firebaseService.isAvailable) {
      unawaited(firebaseService.savePlaylist(uid, updated));
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setArtistFilter(String? artist) {
    _selectedArtist = (_selectedArtist == artist) ? null : artist;
    notifyListeners();
  }

  void setAlbumFilter(String? album) {
    _selectedAlbum = (_selectedAlbum == album) ? null : album;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedArtist = null;
    _selectedAlbum = null;
    notifyListeners();
  }

  // ------------------------- Persistence -------------------------

  Future<void> _syncUserDataFromCloud(String uid) async {
    try {
      final cloudFavorites = await firebaseService.fetchFavoriteIds(uid);
      if (cloudFavorites.isNotEmpty) {
        _favoriteIds = {..._favoriteIds, ...cloudFavorites};
        await _saveFavorites();
      }
      final cloudPlaylists = await firebaseService.fetchPlaylists(uid);
      if (cloudPlaylists.isNotEmpty) {
        final byId = {for (final p in _playlists) p.id: p};
        for (final p in cloudPlaylists) {
          byId[p.id] = p;
        }
        _playlists = byId.values.toList();
        await _savePlaylists();
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed syncing user data: $e');
    }
  }

  Future<void> _loadLocalCache() async {
    final prefs = await SharedPreferences.getInstance();

    final favList = prefs.getStringList(_prefsFavoritesKey);
    if (favList != null) {
      _favoriteIds = favList.toSet();
    }

    final rawPlaylists = prefs.getString(_prefsPlaylistsKey);
    if (rawPlaylists != null && rawPlaylists.isNotEmpty) {
      final decoded = jsonDecode(rawPlaylists) as List<dynamic>;
      _playlists = decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => Playlist.fromMap(m['id'] as String? ?? '', m))
          .toList();
    } else {
      _playlists = List<Playlist>.from(demoPlaylists);
    }

    final rawLocalSongs = prefs.getString(_prefsLocalSongsKey);
    if (rawLocalSongs != null && rawLocalSongs.isNotEmpty) {
      final decoded = jsonDecode(rawLocalSongs) as List<dynamic>;
      _localSongs = decoded
          .whereType<Map<String, dynamic>>()
          .map((m) => Song.fromMap(m['id'] as String? ?? '', m))
          .toList();
    }
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_prefsFavoritesKey, _favoriteIds.toList());
  }

  Future<void> _savePlaylists() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_playlists.map((p) => p.toMap()).toList());
    await prefs.setString(_prefsPlaylistsKey, encoded);
  }

  Future<void> _saveLocalSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_localSongs.map((s) => s.toMap()).toList());
    await prefs.setString(_prefsLocalSongsKey, encoded);
  }
}
