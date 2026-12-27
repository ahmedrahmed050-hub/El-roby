import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';
import '../models/playlist.dart';
import '../models/song.dart';

/// خدمة موحدة للتعامل مع خدمات Firebase:
/// - Cloud Firestore (الأغاني وقوائم التشغيل والمفضلة)
/// - Firebase Storage (روابط ملفات الصوت وأغلفة الألبومات)
/// - Firebase Authentication (البريد الإلكتروني/كلمة المرور والدخول كزائر)
/// - Firebase Analytics (إحصائيات التشغيل والبحث)
///
/// تعمل الخدمة بأمان حتى لو لم يتم استبدال ملف `google-services.json` التجريبي بعد.
class FirebaseService {
  bool _initialized = false;
  bool _isAvailable = false;
  String? _statusMessage;

  bool get isInitialized => _initialized;
  bool get isAvailable => _isAvailable;
  String? get statusMessage => _statusMessage;

  FirebaseAuth? get auth => _isAvailable ? FirebaseAuth.instance : null;
  FirebaseFirestore? get firestore =>
      _isAvailable ? FirebaseFirestore.instance : null;
  FirebaseStorage? get storage =>
      _isAvailable ? FirebaseStorage.instance : null;
  FirebaseAnalytics? get analytics =>
      _isAvailable ? FirebaseAnalytics.instance : null;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;

    try {
      final app = defaultTargetPlatform == TargetPlatform.android
          ? await Firebase.initializeApp()
          : await Firebase.initializeApp(
              options: DefaultFirebaseOptions.currentPlatform,
            );
      if (_containsPlaceholderValues(app.options.apiKey, app.options.appId)) {
        _isAvailable = false;
        _statusMessage =
            'إعداد Firebase غير مكتمل. نزّل google-services.json الحقيقي لتطبيق Android ثم أعد بناء التطبيق.';
        return;
      }

      _isAvailable = true;
      _statusMessage = null;
      await logEvent('app_ready');
    } catch (e) {
      _isAvailable = false;
      _statusMessage = 'تعذر الاتصال بـ Firebase حالياً: $e';
      debugPrint('Firebase initialization skipped: $e');
    }
  }

  bool _containsPlaceholderValues(String apiKey, String appId) {
    return apiKey.contains('TransferYourRealKeyHere') ||
        apiKey.contains('YOUR_') ||
        appId.contains('...') ||
        appId.contains('YOUR_');
  }

  // ------------------------- Auth -------------------------

  User? get currentUser => auth?.currentUser;

  Stream<User?> authStateChanges() {
    final instance = auth;
    if (instance == null) {
      return const Stream<User?>.empty();
    }
    return instance.authStateChanges();
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final instance = _requireAuth();
    final cred = await instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await logEvent('login', parameters: {'method': 'email'});
    return cred;
  }

  Future<UserCredential> registerWithEmail({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final instance = _requireAuth();
    final cred = await instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    if (displayName != null && displayName.trim().isNotEmpty) {
      await cred.user?.updateDisplayName(displayName.trim());
    }
    await logEvent('sign_up', parameters: {'method': 'email'});
    return cred;
  }

  Future<UserCredential> signInAnonymously() async {
    final instance = _requireAuth();
    final cred = await instance.signInAnonymously();
    await logEvent('login', parameters: {'method': 'anonymous'});
    return cred;
  }

  Future<void> sendPasswordReset(String email) async {
    final instance = _requireAuth();
    await instance.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() async {
    final instance = auth;
    if (instance == null) return;
    await instance.signOut();
    await logEvent('logout');
  }

  FirebaseAuth _requireAuth() {
    final instance = auth;
    if (instance == null) {
      throw StateError(
        'Firebase غير مفعّل بعد. استبدل google-services.json بالملف الحقيقي أولاً.',
      );
    }
    return instance;
  }

  // ------------------------- Firestore & Storage -------------------------

  Future<List<Song>> fetchCloudSongs() async {
    final db = firestore;
    if (db == null) return const [];

    final snapshot = await db
        .collection('songs')
        .orderBy('createdAt', descending: true)
        .get();

    final songs = <Song>[];
    for (final doc in snapshot.docs) {
      var song = Song.fromMap(doc.id, doc.data());
      if (song.audioUrl.isEmpty &&
          song.storagePath != null &&
          song.storagePath!.isNotEmpty) {
        final resolvedUrl = await resolveStorageUrl(song.storagePath!);
        if (resolvedUrl != null) {
          song = song.copyWith(audioUrl: resolvedUrl);
        }
      }
      if (song.audioUrl.isNotEmpty) {
        songs.add(song);
      }
    }
    return songs;
  }

  Future<String?> resolveStorageUrl(String storagePath) async {
    final bucket = storage;
    if (bucket == null) return null;
    try {
      return await bucket.ref(storagePath).getDownloadURL();
    } catch (e) {
      debugPrint('Failed to resolve storage path $storagePath: $e');
      return null;
    }
  }

  Future<Set<String>> fetchFavoriteIds(String uid) async {
    final db = firestore;
    if (db == null) return <String>{};
    final doc = await db.collection('users').doc(uid).get();
    final data = doc.data();
    if (data == null) return <String>{};
    final raw = data['favoriteSongIds'];
    if (raw is List) {
      return raw.map((e) => e.toString()).toSet();
    }
    return <String>{};
  }

  Future<void> saveFavoriteIds(String uid, Set<String> favoriteIds) async {
    final db = firestore;
    if (db == null) return;
    await db.collection('users').doc(uid).set(
      {'favoriteSongIds': favoriteIds.toList()},
      SetOptions(merge: true),
    );
  }

  Future<List<Playlist>> fetchPlaylists(String uid) async {
    final db = firestore;
    if (db == null) return const [];
    final snapshot = await db
        .collection('users')
        .doc(uid)
        .collection('playlists')
        .orderBy('createdAt', descending: false)
        .get();
    return snapshot.docs
        .map((doc) => Playlist.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> savePlaylist(String uid, Playlist playlist) async {
    final db = firestore;
    if (db == null) return;
    await db
        .collection('users')
        .doc(uid)
        .collection('playlists')
        .doc(playlist.id)
        .set(playlist.toMap(), SetOptions(merge: true));
  }

  Future<void> deletePlaylist(String uid, String playlistId) async {
    final db = firestore;
    if (db == null) return;
    await db
        .collection('users')
        .doc(uid)
        .collection('playlists')
        .doc(playlistId)
        .delete();
  }

  // ------------------------- Analytics -------------------------

  Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) async {
    final instance = analytics;
    if (instance == null) return;
    try {
      await instance.logEvent(name: name, parameters: parameters);
    } catch (e) {
      debugPrint('Analytics event failed ($name): $e');
    }
  }
}
