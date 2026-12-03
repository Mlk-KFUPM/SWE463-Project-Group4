import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Firebase settings for Android and the web.
/// The values are read from env.json when the app is built
/// (flutter run --dart-define-from-file=env.json), so no key is stored in
/// git. See env.example.json and the README.
class DefaultFirebaseOptions {
  static const _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const _senderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _storageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const _androidApiKey = String.fromEnvironment(
    'FIREBASE_ANDROID_API_KEY',
  );
  static const _androidAppId = String.fromEnvironment(
    'FIREBASE_ANDROID_APP_ID',
  );
  static const _webApiKey = String.fromEnvironment('FIREBASE_WEB_API_KEY');
  static const _webAppId = String.fromEnvironment('FIREBASE_WEB_APP_ID');

  /// The options for this platform, or null when env.json was not given
  /// or the platform is not set up.
  static FirebaseOptions? get currentPlatform {
    if (kIsWeb) return _options(_webApiKey, _webAppId);
    if (defaultTargetPlatform == TargetPlatform.android) {
      return _options(_androidApiKey, _androidAppId);
    }
    return null;
  }

  static FirebaseOptions? _options(String apiKey, String appId) {
    if (_projectId.isEmpty || apiKey.isEmpty || appId.isEmpty) return null;
    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: _senderId,
      projectId: _projectId,
      storageBucket: _storageBucket,
      authDomain: kIsWeb ? '$_projectId.firebaseapp.com' : null,
    );
  }
}
