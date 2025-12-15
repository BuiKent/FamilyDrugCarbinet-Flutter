// GENERATED CONFIG: minimal manual setup from google-services.json for Android only.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError(
          'FirebaseOptions have not been configured for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCAzzEmzzDp8cw8xCMQkwZJC4km_qb3HZQ',
    appId: '1:139549260174:android:cd21c636e71597c3628cdf',
    messagingSenderId: '139549260174',
    projectId: 'templateapp-f0618',
    storageBucket: 'templateapp-f0618.firebasestorage.app',
  );
}
