import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
///
/// Example:
/// ```dart
/// import 'firebase_options.dart';
/// // ...
/// await Firebase.initializeApp(
///   options: DefaultFirebaseOptions.currentPlatform,
/// );
/// ```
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
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux - '
          'you can reconfigure this by running the FlutterFire CLI again.',
        );
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyA9o2-i16JrnuhUudcdT40b9tK2C5VV2fs',
    appId: '1:991325931413:android:6a36c2917c66ade564189c',
    messagingSenderId: '991325931413',
    projectId: 'omex-exam-admin',
    databaseURL: 'https://omex-exam-admin-default-rtdb.firebaseio.com',
    storageBucket: 'omex-exam-admin.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyBpIsEJYhWepxThn6drAk7YsqiJPNIgtn0',
    appId: '1:991325931413:ios:ddca676ac6748aa064189c',
    messagingSenderId: '991325931413',
    projectId: 'omex-exam-admin',
    databaseURL: 'https://omex-exam-admin-default-rtdb.firebaseio.com',
    storageBucket: 'omex-exam-admin.firebasestorage.app',
    iosBundleId: 'com.example.omexAdminExam',
  );

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDU4l41gonM4h9glx6IN128W0543fS5oRY',
    appId: '1:991325931413:web:d4f0c776239732e264189c',
    messagingSenderId: '991325931413',
    projectId: 'omex-exam-admin',
    authDomain: 'omex-exam-admin.firebaseapp.com',
    databaseURL: 'https://omex-exam-admin-default-rtdb.firebaseio.com',
    storageBucket: 'omex-exam-admin.firebasestorage.app',
    measurementId: 'G-LTES7CQRZ8',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyBpIsEJYhWepxThn6drAk7YsqiJPNIgtn0',
    appId: '1:991325931413:ios:ddca676ac6748aa064189c',
    messagingSenderId: '991325931413',
    projectId: 'omex-exam-admin',
    databaseURL: 'https://omex-exam-admin-default-rtdb.firebaseio.com',
    storageBucket: 'omex-exam-admin.firebasestorage.app',
    iosBundleId: 'com.example.omexAdminExam',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDU4l41gonM4h9glx6IN128W0543fS5oRY',
    appId: '1:991325931413:web:c2d48ccbaaa20e1264189c',
    messagingSenderId: '991325931413',
    projectId: 'omex-exam-admin',
    authDomain: 'omex-exam-admin.firebaseapp.com',
    databaseURL: 'https://omex-exam-admin-default-rtdb.firebaseio.com',
    storageBucket: 'omex-exam-admin.firebasestorage.app',
    measurementId: 'G-BM5951NTQP',
  );
}
