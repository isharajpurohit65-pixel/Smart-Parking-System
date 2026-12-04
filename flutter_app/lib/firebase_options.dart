import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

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
        throw UnsupportedError('Platform not supported');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCFFAsS5DAv-GVMRIoRcmRuhxig-PWzz8g',
    appId: '1:263322348639:web:5f0f86517ade4f1911ffea',
    messagingSenderId: '263322348639',
    projectId: 'smart-parking-bdc1a',
    authDomain: 'smart-parking-bdc1a.firebaseapp.com',
    databaseURL: 'https://smart-parking-bdc1a-default-rtdb.firebaseio.com',
    storageBucket: 'smart-parking-bdc1a.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCFFAsS5DAv-GVMRIoRcmRuhxig-PWzz8g',
    appId: '1:263322348639:android:YOUR_ANDROID_APP_ID',
    messagingSenderId: '263322348639',
    projectId: 'smart-parking-bdc1a',
    databaseURL: 'https://smart-parking-bdc1a-default-rtdb.firebaseio.com',
    storageBucket: 'smart-parking-bdc1a.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCFFAsS5DAv-GVMRIoRcmRuhxig-PWzz8g',
    appId: '1:263322348639:ios:YOUR_IOS_APP_ID',
    messagingSenderId: '263322348639',
    projectId: 'smart-parking-bdc1a',
    databaseURL: 'https://smart-parking-bdc1a-default-rtdb.firebaseio.com',
    storageBucket: 'smart-parking-bdc1a.firebasestorage.app',
  );
}