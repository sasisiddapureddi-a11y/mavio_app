import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) throw UnsupportedError('Web is not configured.');
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD4FNr2LWuLa1KQUAeDR6e2Shpc37yMyqE',
    appId: '1:550835159008:android:07d312cea622c56392f585',
    messagingSenderId: '550835159008',
    projectId: 'mavio-app',
    storageBucket: 'mavio-app.firebasestorage.app',
  );
}
