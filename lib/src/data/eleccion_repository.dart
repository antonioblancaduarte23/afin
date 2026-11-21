import 'package:flutter/services.dart';

import '../domain/eleccion.dart';
import 'eleccion_json.dart';

/// Resumen para la lista de elecciones disponibles.
class EleccionDisponible {
  const EleccionDisponible({required this.id, required this.nombre});

  final String id;
  final String nombre;
}

/// Origen de los datos electorales. Hoy, los JSON empaquetados en assets;
/// cuando exista el proyecto de Firebase, una implementación con Firestore
/// (y caché local) sustituirá a esta sin tocar la interfaz.
abstract interface class EleccionRepository {
  Future<List<EleccionDisponible>> disponibles();
  Future<Eleccion> cargar(String id);
}

class AssetEleccionRepository implements EleccionRepository {
  AssetEleccionRepository({AssetBundle? bundle})
    : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const _ficheros = {
    'generales-2026-11-29': 'assets/elecciones/generales_2026.json',
    'generales-2023-07-23': 'assets/elecciones/generales_2023.json',
  };

  final _cache = <String, Eleccion>{};

  @override
  Future<List<EleccionDisponible>> disponibles() async => [
    for (final id in _ficheros.keys)
      EleccionDisponible(id: id, nombre: (await cargar(id)).nombre),
  ];

  @override
  Future<Eleccion> cargar(String id) async {
    final cacheada = _cache[id];
    if (cacheada != null) return cacheada;
    final ruta = _ficheros[id];
    if (ruta == null) {
      throw ArgumentError.value(id, 'id', 'Elección desconocida');
    }
    return _cache[id] = eleccionDesdeJsonString(await _bundle.loadString(ruta));
  }
}
