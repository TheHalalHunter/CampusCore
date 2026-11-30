// Firebase options for CampusCore web app
// Project: campuscore-5658f

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => web;

  static const FirebaseOptions web = FirebaseOptions(
    apiKey:            'AIzaSyDCse7FB79lRhQFH7EOxlaY9P3UWBN_gdo',
    appId:             '1:730507191669:web:3c46732f3a8a7008679f3c',
    messagingSenderId: '730507191669',
    projectId:         'campuscore-5658f',
    storageBucket:     'campuscore-5658f.firebasestorage.app',
    authDomain:        'campuscore-5658f.firebaseapp.com',
    measurementId:     'G-YL0C7J16FW',
  );

  // VAPID key for web push notifications.
  // Obtain from: Firebase Console → Project campuscore-5658f →
  //   Project Settings → Cloud Messaging → Web Push certificates → Key pair.
  // Replace the placeholder below with the real key before deploying.
  static const String vapidKey = 'BOO4C-Ss3rYLrW8u7Xc6MJoaSqGbuWkil-exe9nhN4BTXeifWv_suo-GYseFGg5oqnzh_Den-k_Vc0fs6GktCTM';
}
