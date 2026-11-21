// Afín · Repositorio Firestore con copia local y respaldo en assets (modo offline).
// Autor: Antonio Blanca Duarte

/// Repositorio de elecciones con tres niveles: Firestore, copia local y datos
/// empaquetados en la app.
///
/// 1. Si hay conexión, pregunta a Firestore la versión publicada (1 lectura).
///    Si coincide con la copia local, usa la copia; si no, descarga la
///    elección completa y la guarda.
/// 2. Sin conexión (o si Firestore falla o tarda más de [espera]), usa la
///    última copia guardada en el dispositivo.
/// 3. Si nunca se ha descargado, usa los JSON empaquetados en assets.
///
/// Así la app funciona offline desde el primer arranque y una corrección de
/// datos publicada con el importador llega sin publicar otra versión de la app.
///
/// La copia se guarda en shared_preferences (localStorage en la web) en vez de
/// depender de la persistencia del SDK de Firestore, que en la web viene
/// desactivada y no permite saber si un dato viene del servidor o de la caché.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/eleccion.dart';
import 'eleccion_json.dart';
import 'eleccion_repository.dart';
import 'fuente_firestore.dart';

class EleccionRepositoryConCache implements EleccionRepository {
  EleccionRepositoryConCache({
    required this.remota,
    required this.prefs,
    required this.respaldo,
    this.espera = const Duration(seconds: 8),
  });

  final FuenteRemotaElecciones remota;
  final SharedPreferences prefs;
  final EleccionRepository respaldo;
  final Duration espera;

  /// Elecciones ya cargadas en esta ejecución: no se vuelve a preguntar.
  final _memoria = <String, Eleccion>{};

  static const claveIndice = 'cache.indice';
  static String claveJson(String id) => 'cache.eleccion.$id.json';
  static String claveVersion(String id) => 'cache.eleccion.$id.version';

  @override
  Future<List<EleccionDisponible>> disponibles() async {
    try {
      final indice = await remota.indice().timeout(espera);
      if (indice.isNotEmpty) {
        final lista =
            [
              for (final r in indice)
                EleccionDisponible(id: r.id, nombre: r.nombre),
            ]..sort(
              (a, b) => b.id.compareTo(a.id),
            ); // ids con fecha: recientes primero
        await prefs.setString(
          claveIndice,
          jsonEncode([
            for (final e in lista) {'id': e.id, 'nombre': e.nombre},
          ]),
        );
        return lista;
      }
    } on Object catch (e) {
      debugPrint('Índice remoto no disponible, uso la copia local: $e');
    }
    final guardado = prefs.getString(claveIndice);
    if (guardado != null) {
      return [
        for (final e in (jsonDecode(guardado) as List).cast<Map>())
          EleccionDisponible(
            id: e['id'] as String,
            nombre: e['nombre'] as String,
          ),
      ];
    }
    return respaldo.disponibles();
  }

  @override
  Future<Eleccion> cargar(String id) async {
    final enMemoria = _memoria[id];
    if (enMemoria != null) return enMemoria;
    return _memoria[id] = await _cargarSinMemoria(id);
  }

  Future<Eleccion> _cargarSinMemoria(String id) async {
    final local = _copiaLocal(id);
    try {
      final version = await remota.version(id).timeout(espera);
      if (local != null && prefs.getString(claveVersion(id)) == version) {
        return local;
      }
      final json = await remota.descargar(id).timeout(espera);
      // Se valida antes de guardar: un documento roto en Firestore no debe
      // sustituir a una copia local buena.
      final eleccion = eleccionDesdeJson(json);
      await prefs.setString(claveJson(id), jsonEncode(json));
      await prefs.setString(claveVersion(id), version);
      return eleccion;
    } on Object catch (e) {
      debugPrint('Elección $id no disponible en Firestore: $e');
      return local ?? await respaldo.cargar(id);
    }
  }

  Eleccion? _copiaLocal(String id) {
    final texto = prefs.getString(claveJson(id));
    if (texto == null) return null;
    try {
      return eleccionDesdeJsonString(texto);
    } on Object catch (e) {
      debugPrint('Copia local de $id corrupta, se descarta: $e');
      return null;
    }
  }
}
