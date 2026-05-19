import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for ios.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // ✅ WEB CONFIGURATION - Firebase Console থেকে
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyD0uDjlrfO-qx2-SwhVB4LdpaIDMJLbENE',
    appId: '1:503288951481:web:ffc23b70ee9c98d028a168',
    messagingSenderId: '503288951481',
    projectId: 'shanti-app-1fa8b',
    authDomain: 'shanti-app-1fa8b.firebaseapp.com',
    storageBucket: 'shanti-app-1fa8b.firebasestorage.app',
  );

  // ✅ ANDROID CONFIGURATION
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCGK40w__SbT4Y9T-pA0gamX1ZANPHWVLE',
    appId: '1:503288951481:android:adfc10c8c001cd9b28a168',
    messagingSenderId: '503288951481',
    projectId: 'shanti-app-1fa8b',
    storageBucket: 'shanti-app-1fa8b.firebasestorage.app',
  );
}