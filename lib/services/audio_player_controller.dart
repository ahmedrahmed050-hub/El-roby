import 'dart:async';
import 'dart:math';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import '../models/song.dart';
import 'firebase_service.dart';

enum RepeatModeOption {
  off,
  all,
  one,
}

class AudioPlayerController extends ChangeNotifier {
  AudioPlayerController({required this.firebaseService}) {
    _init();
  }

  final FirebaseService firebaseService;
  final AudioPlayer _player = AudioPlayer();
  final Random _random = Random();

  final List<StreamSubscription<dynamic>> _subscriptions = [];

  List<Song> _queue = [];
  int _currentIndex = -1;
  bool _isPlaying = false;
  bool _isLoading = false;
  bool _isShuffleEnabled = false;
  RepeatModeOption _repeatMode = RepeatModeOption.off;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  String? _errorMessage;

  List<Song> get queue => List.unmodifiable(_queue);
  int get currentIndex => _currentIndex;
  Song? get currentSong =>
      (_currentIndex >= 0 && _currentIndex < _queue.length)
          ? _queue[_currentIndex]
          : null;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffleEnabled => _isShuffleEnabled;
  RepeatModeOption get repeatMode => _repeatMode;
  Duration get position => _position;
  Duration get duration =>
      _duration.inMilliseconds > 0 ? _duration : (currentSong?.duration ?? Duration.zero);
  String? get errorMessage => _errorMessage;

  Future<void> _init() async {
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    } catch (e) {
      debugPrint('AudioSession configure skipped: $e');
    }

    _subscriptions.addAll([
      _player.playingStream.listen((playing) {
        _isPlaying = playing;
        notifyListeners();
      }),
      _player.positionStream.listen((pos) {
        _position = pos;
        notifyListeners();
      }),
      _player.durationStream.listen((dur) {
        if (dur != null) {
          _duration = dur;
          notifyListeners();
        }
      }),
      _player.processingStateStream.listen((state) {
        _isLoading =
            state == ProcessingState.loading || state == ProcessingState.buffering;
        if (state == ProcessingState.completed) {
          _handleSongCompleted();
        } else {
          notifyListeners();
        }
      }),
    ]);
  }

  Future<void> playSong(Song song, {List<Song>? queue}) async {
    if (queue != null && queue.isNotEmpty) {
      _queue = List<Song>.from(queue);
      final idx = _queue.indexWhere((s) => s.id == song.id);
      _currentIndex = idx >= 0 ? idx : 0;
    } else {
      final idx = _queue.indexWhere((s) => s.id == song.id);
      if (idx >= 0) {
        _currentIndex = idx;
      } else {
        _queue = [..._queue, song];
        _currentIndex = _queue.length - 1;
      }
    }
    await _loadAndPlayCurrent();
  }

  Future<void> playAtIndex(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _currentIndex = index;
    await _loadAndPlayCurrent();
  }

  Future<void> _loadAndPlayCurrent() async {
    final song = currentSong;
    if (song == null) return;

    _errorMessage = null;
    _isLoading = true;
    _position = Duration.zero;
    _duration = song.duration;
    notifyListeners();

    try {
      if (song.isLocal) {
        await _player.setFilePath(song.audioUrl);
      } else {
        await _player.setUrl(song.audioUrl);
      }
      await _player.play();
      unawaited(
        firebaseService.logEvent(
          'song_played',
          parameters: {
            'song_id': song.id,
            'source': song.source.name,
            'artist': song.artist,
          },
        ),
      );
    } catch (e) {
      _isLoading = false;
      _isPlaying = false;
      _errorMessage = 'تعذر تشغيل هذا المقطع. تأكد من الاتصال بالإنترنت أو صلاحية الملف.';
      debugPrint('Playback error for ${song.title}: $e');
      notifyListeners();
    }
  }

  Future<void> togglePlayPause() async {
    if (currentSong == null) return;
    try {
      if (_isPlaying) {
        await _player.pause();
      } else {
        await _player.play();
      }
    } catch (e) {
      _errorMessage = 'تعذر تحديث حالة التشغيل.';
      notifyListeners();
    }
  }

  Future<void> seek(Duration target) async {
    final maxDur = duration;
    final clamped = Duration(
      milliseconds: target.inMilliseconds.clamp(0, maxDur.inMilliseconds),
    );
    try {
      await _player.seek(clamped);
    } catch (e) {
      debugPrint('Seek error: $e');
    }
  }

  Future<void> playNext() async {
    if (_queue.isEmpty) return;

    if (_isShuffleEnabled && _queue.length > 1) {
      int nextIndex = _currentIndex;
      while (nextIndex == _currentIndex) {
        nextIndex = _random.nextInt(_queue.length);
      }
      _currentIndex = nextIndex;
      await _loadAndPlayCurrent();
      return;
    }

    if (_currentIndex < _queue.length - 1) {
      _currentIndex++;
      await _loadAndPlayCurrent();
    } else if (_repeatMode == RepeatModeOption.all) {
      _currentIndex = 0;
      await _loadAndPlayCurrent();
    } else {
      await _player.seek(Duration.zero);
      await _player.pause();
    }
  }

  Future<void> playPrevious() async {
    if (_queue.isEmpty) return;
    if (_position.inSeconds > 3) {
      await seek(Duration.zero);
      return;
    }
    if (_currentIndex > 0) {
      _currentIndex--;
      await _loadAndPlayCurrent();
    } else if (_repeatMode == RepeatModeOption.all) {
      _currentIndex = _queue.length - 1;
      await _loadAndPlayCurrent();
    } else {
      await seek(Duration.zero);
    }
  }

  void toggleShuffle() {
    _isShuffleEnabled = !_isShuffleEnabled;
    notifyListeners();
  }

  void cycleRepeatMode() {
    _repeatMode = switch (_repeatMode) {
      RepeatModeOption.off => RepeatModeOption.all,
      RepeatModeOption.all => RepeatModeOption.one,
      RepeatModeOption.one => RepeatModeOption.off,
    };
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _handleSongCompleted() async {
    if (_repeatMode == RepeatModeOption.one) {
      await seek(Duration.zero);
      await _player.play();
      return;
    }
    await playNext();
  }

  @override
  void dispose() {
    for (final sub in _subscriptions) {
      sub.cancel();
    }
    _player.dispose();
    super.dispose();
  }
}
