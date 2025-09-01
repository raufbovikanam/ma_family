// File: lib/firebase_options.dart
// ignore_for_file: type=lint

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
          'DefaultFirebaseOptions not configured for iOS. Run FlutterFire CLI.',
        );
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for macOS. Run FlutterFire CLI.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for Windows. Run FlutterFire CLI.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions not configured for Linux. Run FlutterFire CLI.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  /// ✅ Android config (from google-services.json)
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDe8rsIhDMv113mqqZaB4TEi0qnhUd8_nA',
    appId: '1:1035919034314:android:d09816137cc0a087a2f133',
    messagingSenderId: '1035919034314',
    projectId: 'ma-family-ed282',
    storageBucket: 'ma-family-ed282.firebasestorage.app',
  );

  /// 🌐 Web config (⚠️ values placeholder, replace with your Firebase Console Web SDK values)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: 'YOUR_WEB_APP_ID',
    messagingSenderId: '1035919034314',
    projectId: 'ma-family-ed282',
    authDomain: 'ma-family-ed282.firebaseapp.com',
    storageBucket: 'ma-family-ed282.firebasestorage.app',
    measurementId: 'YOUR_MEASUREMENT_ID',
  );
}
