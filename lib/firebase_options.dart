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
    appId: '1:94954428418:ios:2dca5deb205d6e9497af1b',
    messagingSenderId: '94954428418',
    projectId: 'radio-rff',
    databaseURL: 'https://radio-rff.firebaseio.com',
    storageBucket: 'radio-rff.firebasestorage.app',
    iosClientId: '94954428418-7v90h7li52v14epb82spgf2ka3m0k0t1.apps.googleusercontent.com',
    iosBundleId: 'com.radio.flf',
  );
}
