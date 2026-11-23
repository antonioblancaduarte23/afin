// Afín · Configuración de Firebase por plataforma (proyecto afin-c5da7).
// Autor: Antonio Blanca Duarte
//
// Equivale a lo que genera `flutterfire configure`. Estos valores identifican
// el proyecto ante Google y son públicos por diseño: lo que protege los datos
// son las reglas de seguridad de Firestore (firestore.rules).
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      // iOS es mejora futura (anteproyecto): sin app registrada todavía.
      _ => throw UnsupportedError(
        'Firebase no está configurado para $defaultTargetPlatform',
      ),
    };
  }

  static const web = FirebaseOptions(
    apiKey: 'AIzaSyAO6Oj7liwY8VmCQ14iGB-zDJh0q-TOLHY',
    appId: '1:78853392211:web:7bf48a72b20b0735c303a6',
    messagingSenderId: '78853392211',
    projectId: 'afin-c5da7',
    authDomain: 'afin-c5da7.firebaseapp.com',
    storageBucket: 'afin-c5da7.firebasestorage.app',
  );

  static const android = FirebaseOptions(
    apiKey: 'AIzaSyBZ_YNDVK3vwZgAX1IvyZhsWJGmELtkz4Q',
    appId: '1:78853392211:android:e421fb1c6f3da9edc303a6',
    messagingSenderId: '78853392211',
    projectId: 'afin-c5da7',
    storageBucket: 'afin-c5da7.firebasestorage.app',
  );
}
