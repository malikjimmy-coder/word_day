// TODO: Replace this file with the output of `flutterfire configure`.
// Run: dart pub global activate flutterfire_cli && flutterfire configure
// Then replace the contents of this file with the generated firebase_options.dart.
//
// Steps:
//  1. Create a Firebase project at https://console.firebase.google.com
//  2. Enable Authentication (Anonymous sign-in)
//  3. Enable Firestore Database
//  4. Enable Firebase Analytics
//  5. Enable Cloud Messaging
//  6. Run `flutterfire configure` in this project root
//  7. Replace this file with the generated one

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
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  // TODO: Replace all placeholder values below with your real Firebase config.
  static const FirebaseOptions web = FirebaseOptions(
    apiKey:            'TODO_WEB_API_KEY',
    appId:             'TODO_WEB_APP_ID',
    messagingSenderId: 'TODO_SENDER_ID',
    projectId:         'TODO_PROJECT_ID',
    authDomain:        'TODO_PROJECT_ID.firebaseapp.com',
    storageBucket:     'TODO_PROJECT_ID.appspot.com',
    measurementId:     'TODO_MEASUREMENT_ID',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey:            'TODO_ANDROID_API_KEY',
    appId:             'TODO_ANDROID_APP_ID',
    messagingSenderId: 'TODO_SENDER_ID',
    projectId:         'TODO_PROJECT_ID',
    storageBucket:     'TODO_PROJECT_ID.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey:            'TODO_IOS_API_KEY',
    appId:             'TODO_IOS_APP_ID',
    messagingSenderId: 'TODO_SENDER_ID',
    projectId:         'TODO_PROJECT_ID',
    storageBucket:     'TODO_PROJECT_ID.appspot.com',
    iosClientId:       'TODO_IOS_CLIENT_ID',
    iosBundleId:       'TODO_IOS_BUNDLE_ID', // e.g. com.yourcompany.wordday
  );
}
