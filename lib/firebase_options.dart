import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter_dotenv/flutter_dotenv.dart'; // මෙය අනිවාර්යයි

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
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported.');
    }
  }

  // දැන් මේවා 'static const' නොවේ, එබැවින් ඔබට අගයන් dynamic ලෙස ලබාගත හැක.
  static FirebaseOptions get web => FirebaseOptions(
    apiKey: dotenv.env['FIREBASE_WEB_API_KEY'] ?? '',
    appId: '1:1006325269955:web:b84021976a4cb7dccd2976',
    messagingSenderId: '1006325269955',
    projectId: 'job-cv-assistant-8d6e3',
    authDomain: 'job-cv-assistant-8d6e3.firebaseapp.com',
    storageBucket: 'job-cv-assistant-8d6e3.firebasestorage.app',
  );

  static FirebaseOptions get android => FirebaseOptions(
    apiKey: dotenv.env['FIREBASE_ANDROID_API_KEY'] ?? '',
    appId: '1:1006325269955:android:374bcd328650a68acd2976',
    messagingSenderId: '1006325269955',
    projectId: 'job-cv-assistant-8d6e3',
    storageBucket: 'job-cv-assistant-8d6e3.firebasestorage.app',
  );

  static FirebaseOptions get ios => FirebaseOptions(
    apiKey: dotenv.env['FIREBASE_IOS_API_KEY'] ?? '',
    appId: '1:1006325269955:ios:86786476a0c635ffcd2976',
    messagingSenderId: '1006325269955',
    projectId: 'job-cv-assistant-8d6e3',
    storageBucket: 'job-cv-assistant-8d6e3.firebasestorage.app',
    iosBundleId: 'com.example.jobCvAssistant',
  );

  static FirebaseOptions get macos => ios; // iOS එකම භාවිතා කරන්න

  static FirebaseOptions get windows => web; // Web එකම භාවිතා කරන්න
}