// Afín · Filtro de partidos que se presentan en la provincia del usuario.
// Autor: Antonio Blanca Duarte

import 'eleccion.dart';

/// Partidos incluidos que el usuario puede votar en su provincia, en el orden
/// del JSON.
///
/// Lanza [ArgumentError] si [codigoIne] no es una circunscripción de la elección,
/// para no devolver en silencio una lista vacía por un código mal formado
/// (p. ej. "1" en vez de "01").
List<Partido> partidosEnProvincia(Eleccion eleccion, String codigoIne) {
  final existe = eleccion.circunscripciones.any(
    (c) => c.codigoIne == codigoIne,
  );
  if (!existe) {
    throw ArgumentError.value(
      codigoIne,
      'codigoIne',
      'No es una circunscripción de ${eleccion.id}',
    );
  }
  return [
    for (final p in eleccion.partidos)
      if (p.sePresentaEn(codigoIne)) p,
  ];
}
