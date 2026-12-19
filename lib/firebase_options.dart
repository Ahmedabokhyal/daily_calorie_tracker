// Firebase configuration for project `daily-calorie-tracker-689cb`.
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
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not configured for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyABuGbm8cXVOYcfHIvflZ5RVCh9gQeuGBk',
    appId: '1:934441983175:web:f0547796e89ecb8d2732e2',
    messagingSenderId: '934441983175',
    projectId: 'daily-calorie-tracker-689cb',
    authDomain: 'daily-calorie-tracker-689cb.firebaseapp.com',
    storageBucket: 'daily-calorie-tracker-689cb.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyABuGbm8cXVOYcfHIvflZ5RVCh9gQeuGBk',
    appId: '1:934441983175:android:0b673ac3642f17352732e2',
    messagingSenderId: '934441983175',
    projectId: 'daily-calorie-tracker-689cb',
    storageBucket: 'daily-calorie-tracker-689cb.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyABuGbm8cXVOYcfHIvflZ5RVCh9gQeuGBk',
    appId: '1:934441983175:android:0b673ac3642f17352732e2',
    messagingSenderId: '934441983175',
    projectId: 'daily-calorie-tracker-689cb',
    storageBucket: 'daily-calorie-tracker-689cb.firebasestorage.app',
    iosBundleId: 'com.example.dailyCalorieTracker',
  );
}
