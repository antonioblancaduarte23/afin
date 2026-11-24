// Afín · Descarte de las afirmaciones en las que todos los partidos coinciden.
// Autor: Antonio Blanca Duarte

/// Criterio del anteproyecto (§7, metodología): «se descartan las afirmaciones
/// en las que todos los partidos coinciden, porque no ayudan a diferenciar».
///
/// Se aplica de forma automática a cada elección al cargarla, así que vale
/// igual para una convocatoria nueva sin tocar el código. Definición
/// operativa: una pregunta se descarta si todos los partidos con postura clara
/// tienen **el mismo valor** (misma dirección e intensidad), o si menos de dos
/// partidos tienen postura. No se descarta si solo coinciden en la dirección
/// (+1 y +2): con la fórmula `1 - |u-p|/4` esa diferencia separa a los
/// partidos 25 puntos en la coincidencia de esa pregunta.
///
/// Los partidos "sin postura clara" no cuentan para decidir: no coinciden ni
/// discrepan, y el motor ya los excluye de esa pregunta.
library;

import 'eleccion.dart';

/// Ids de las preguntas de [e] que no diferencian a los partidos, en el orden
/// del cuestionario.
List<String> preguntasSinDiferencia(Eleccion e) {
  // Por pregunta: valores distintos y número de partidos con postura clara.
  final valores = <String, Set<int>>{};
  final conPostura = <String, int>{};
  for (final p in e.posturas) {
    final v = p.valor;
    if (v == null) continue;
    (valores[p.preguntaId] ??= {}).add(v);
    conPostura[p.preguntaId] = (conPostura[p.preguntaId] ?? 0) + 1;
  }
  return [
    for (final q in e.preguntas)
      if ((conPostura[q.id] ?? 0) < 2 || valores[q.id]!.length < 2) q.id,
  ];
}

/// Copia de [e] sin las preguntas que no diferencian (ni sus posturas). Las
/// descartadas quedan en [Eleccion.preguntasDescartadas] para poder explicarlo.
Eleccion descartarPreguntasSinDiferencia(Eleccion e) {
  final fuera = preguntasSinDiferencia(e).toSet();
  if (fuera.isEmpty) return e;
  return Eleccion(
    id: e.id,
    nombre: e.nombre,
    fecha: e.fecha,
    circunscripciones: e.circunscripciones,
    bloques: e.bloques,
    partidos: e.partidos,
    preguntas: List.unmodifiable(
      e.preguntas.where((q) => !fuera.contains(q.id)),
    ),
    posturas: List.unmodifiable(
      e.posturas.where((p) => !fuera.contains(p.preguntaId)),
    ),
    preguntasDescartadas: List.unmodifiable([
      ...e.preguntasDescartadas,
      ...e.preguntas.where((q) => fuera.contains(q.id)),
    ]),
  );
}
