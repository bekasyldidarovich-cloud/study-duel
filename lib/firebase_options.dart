import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase web options are not configured yet.');
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError('Firebase options are not configured yet.');
    }
  }

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAojMIcuq2goZiF5vMoL6ZiPIEwaPfOk-E',
    appId: '1:828998934516:ios:945142ce12986b917823a1',
    messagingSenderId: '828998934516',
    projectId: 'studyduel-9389a',
    storageBucket: 'studyduel-9389a.firebasestorage.app',
    iosBundleId: 'com.example.studyduel',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyARmJvt4ir_jwG4wc3oW6x2SGvYqjcYFYM',
    appId: '1:828998934516:android:338d89d5cd511c227823a1',
    messagingSenderId: '828998934516',
    projectId: 'studyduel-9389a',
    storageBucket: 'studyduel-9389a.firebasestorage.app',
  );
}
