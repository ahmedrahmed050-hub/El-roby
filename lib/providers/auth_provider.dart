import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../services/firebase_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.firebaseService}) {
    _user = firebaseService.currentUser;
    _sub = firebaseService.authStateChanges().listen((user) {
      _user = user;
      notifyListeners();
    });
  }

  final FirebaseService firebaseService;
  StreamSubscription<User?>? _sub;

  User? _user;
  bool _isBusy = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isSignedIn => _user != null;
  bool get isAnonymous => _user?.isAnonymous ?? false;
  bool get isFirebaseAvailable => firebaseService.isAvailable;
  bool get isBusy => _isBusy;
  String? get errorMessage => _errorMessage;

  String get displayName {
    final user = _user;
    if (user == null) return 'وضع غير متصل';
    if (user.isAnonymous) return 'زائر';
    if (user.displayName != null && user.displayName!.trim().isNotEmpty) {
      return user.displayName!.trim();
    }
    return user.email ?? 'مستخدم';
  }

  Future<bool> signInWithEmail(String email, String password) async {
    return _run(() async {
      await firebaseService.signInWithEmail(email: email, password: password);
    });
  }

  Future<bool> registerWithEmail({
    required String email,
    required String password,
    required String name,
  }) async {
    return _run(() async {
      await firebaseService.registerWithEmail(
        email: email,
        password: password,
        displayName: name,
      );
    });
  }

  Future<bool> signInAnonymously() async {
    return _run(() async {
      await firebaseService.signInAnonymously();
    });
  }

  Future<bool> sendPasswordReset(String email) async {
    return _run(() async {
      await firebaseService.sendPasswordReset(email);
    });
  }

  Future<void> signOut() async {
    await _run(() async {
      await firebaseService.signOut();
    });
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() action) async {
    _isBusy = true;
    _errorMessage = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _mapAuthError(e.code);
      return false;
    } catch (e) {
      _errorMessage = e.toString().replaceFirst('Bad state: ', '');
      return false;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  String _mapAuthError(String code) {
    return switch (code) {
      'user-not-found' => 'لا يوجد حساب مسجل بهذا البريد الإلكتروني.',
      'wrong-password' || 'invalid-credential' =>
        'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
      'email-already-in-use' => 'هذا البريد الإلكتروني مستخدم بالفعل.',
      'weak-password' => 'كلمة المرور ضعيفة، استخدم 6 أحرف على الأقل.',
      'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة.',
      'network-request-failed' => 'تحقق من اتصالك بالإنترنت وحاول مجدداً.',
      'operation-not-allowed' =>
        'طريقة تسجيل الدخول هذه غير مفعّلة في Firebase Console.',
      _ => 'حدث خطأ أثناء المصادقة ($code).',
    };
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}
