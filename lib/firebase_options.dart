// Konfigurasi Firebase untuk proyek stokku-1007 (Android).
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => android;

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCkBcgrySLHcYRjXDtExwiItmlm9gGO8Q4',
    appId: '1:657173307940:android:06f70f70210739264caeb1',
    messagingSenderId: '657173307940',
    projectId: 'stokku-1007',
    storageBucket: 'stokku-1007.firebasestorage.app',
  );
}