import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

/// إعدادات Firebase الخاصة بمشروع `music-9c115`.
///
/// ملاحظة مهمة: القيم `apiKey` و `appId` الحالية هي قيم تجريبية من ملف
/// `google-services.json` غير المكتمل.
/// استبدلها بالقيم الحقيقية من Firebase Console أو نفّذ الأمر:
/// `flutterfire configure --project=music-9c115`
class DefaultFirebaseOptions {
  static const String projectId = 'music-9c115';
  static const String messagingSenderId = '237922317579';
  static const String storageBucket = 'music-9c115.firebasestorage.app';

  static const String _androidApiKeyPlaceholder =
      'AIzaSyA3rWUTransferYourRealKeyHere';
  static const String _androidAppIdPlaceholder =
      '1:237922317579:android:4e35c9...';

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'إعدادات الويب غير مضافة بعد. نفّذ flutterfire configure لإضافتها.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'إعدادات Firebase غير مدعومة لهذه المنصة.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: _androidApiKeyPlaceholder,
    appId: _androidAppIdPlaceholder,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket,
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:237922317579:ios:YOUR_IOS_APP_ID',
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket,
    iosBundleId: 'com.example.musicapp',
  );

  /// يتحقق مما إذا كانت الإعدادات لا تزال تحتوي على قيم تجريبية/غير مكتملة.
  static bool get hasPlaceholderValues {
    final options = currentPlatform;
    return options.apiKey.contains('TransferYourRealKeyHere') ||
        options.apiKey.contains('YOUR_') ||
        options.appId.contains('...') ||
        options.appId.contains('YOUR_');
  }
}
