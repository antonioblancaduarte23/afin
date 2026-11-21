// Afín · Configuración de Firebase por plataforma (la genera flutterfire configure).
// Autor: Antonio Blanca Duarte

// Marcador hasta ejecutar `flutterfire configure`, que sobrescribe este
// fichero con la configuración real del proyecto de Firebase.
//
// Mientras sea el marcador, `main.dart` captura el error y la app usa los
// datos empaquetados en assets.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform =>
      throw UnsupportedError('Firebase aún no está configurado');
}
