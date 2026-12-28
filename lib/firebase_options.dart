import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web - '
        'you can reconfigure this by running the FlutterFire CLI again.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for macos - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.windows:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for windows - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCwcyxZDJ7ETUwAKWCs0SeGwkQTzLxf-LM',
    appId: '1:94954428418:android:785cfd1377260b0897af1b',
    messagingSenderId: '94954428418',
    projectId: 'radio-rff',
    databaseURL: 'https://radio-rff.firebaseio.com',
    storageBucket: 'radio-rff.appspot.com',
    authDomain: 'radio-rff.firebaseapp.com',
  );

  // Mêmes valeurs que ios/Runner/GoogleService-Info.plist.
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAkMwMQuHS3su0QroWpodFrJWARBTYaJeA',
    appId: '1:94954428418:ios:2aa3391b9778b96a97af1b',
    messagingSenderId: '94954428418',
    projectId: 'radio-rff',
    databaseURL: 'https://radio-rff.firebaseio.com',
    storageBucket: 'radio-rff.firebasestorage.app',
    iosClientId: '94954428418-n4j7k4j7n6nfcnudqojje5djktnqccs6.apps.googleusercontent.com',
    iosBundleId: 'org.flmrff.radio',
  );
}
