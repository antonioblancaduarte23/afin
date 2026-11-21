// Afín · Descarga de elecciones desde Cloud Firestore.
// Autor: Antonio Blanca Duarte

/// Lectura de elecciones desde Cloud Firestore.
///
/// Solo descarga y recompone el JSON; la validación la hace
/// `eleccionDesdeJson`, igual que con los ficheros de assets, y la caché local
/// la gestiona `EleccionRepositoryConCache`.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'formato_firestore.dart';

/// Lo que la app sabe de una elección sin descargarla entera.
class ResumenRemoto {
  const ResumenRemoto({
    required this.id,
    required this.nombre,
    required this.version,
  });

  final String id;
  final String nombre;
  final String version;
}

/// Origen remoto de elecciones. Interfaz propia para poder probar la caché
/// sin Firebase.
abstract interface class FuenteRemotaElecciones {
  /// Una lectura por elección publicada.
  Future<List<ResumenRemoto>> indice();

  /// Versión publicada de una elección (una lectura).
  Future<String> version(String id);

  /// JSON completo de la elección, en el formato de `docs/formato_json.md`.
  Future<Map<String, dynamic>> descargar(String id);
}

class FuenteFirestore implements FuenteRemotaElecciones {
  FuenteFirestore(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _elecciones =>
      _db.collection(coleccionElecciones);

  @override
  Future<List<ResumenRemoto>> indice() async {
    final consulta = await _elecciones.get();
    return [for (final doc in consulta.docs) _resumen(doc.id, doc.data())];
  }

  @override
  Future<String> version(String id) async {
    final doc = await _elecciones.doc(id).get();
    final datos = doc.data();
    if (datos == null) throw StateError('La elección $id no está publicada');
    return datos[campoVersion] as String;
  }

  @override
  Future<Map<String, dynamic>> descargar(String id) async {
    final ref = _elecciones.doc(id);
    // Las tres lecturas en paralelo: con mala cobertura se nota.
    final (raiz, preguntas, partidos) = await (
      ref.get(),
      ref.collection(subcoleccionPreguntas).get(),
      ref.collection(subcoleccionPartidos).get(),
    ).wait;
    final datosRaiz = raiz.data();
    if (datosRaiz == null) {
      throw StateError('La elección $id no está publicada');
    }
    return unirEleccion(
      raiz: datosRaiz,
      preguntas: preguntas.docs.map((d) => d.data()),
      partidos: partidos.docs.map((d) => d.data()),
    );
  }

  ResumenRemoto _resumen(String id, Map<String, dynamic> datos) =>
      ResumenRemoto(
        id: id,
        nombre: (datos['eleccion'] as Map)['nombre'] as String,
        version: datos[campoVersion] as String,
      );
}
