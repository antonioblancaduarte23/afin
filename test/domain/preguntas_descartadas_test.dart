// Afín · Pruebas del descarte de afirmaciones en las que todos coinciden.
// Autor: Antonio Blanca Duarte

import 'dart:io';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/domain/preguntas_descartadas.dart';
import 'package:flutter_test/flutter_test.dart';

Postura _p(String partido, String pregunta, int? valor) => Postura(
  partidoId: partido,
  preguntaId: pregunta,
  valor: valor,
  tipoFuente: valor == null ? TipoFuente.sinFuente : TipoFuente.programa,
);

/// Tres partidos y cinco preguntas, una por caso.
Eleccion _ejemplo() => Eleccion(
  id: 'x',
  nombre: 'X',
  fecha: DateTime(2026),
  circunscripciones: const [],
  bloques: const [],
  partidos: const [],
  preguntas: [
    for (final q in ['igual', 'intensidad', 'opuestas', 'una', 'ninguna'])
      Pregunta(id: q, bloqueId: 'b', texto: q),
  ],
  posturas: [
    // Todos +1 (uno sin postura): se descarta.
    _p('a', 'igual', 1), _p('b', 'igual', 1), _p('c', 'igual', null),
    // Mismo sentido, distinta intensidad: diferencia, se queda.
    _p('a', 'intensidad', 1),
    _p('b', 'intensidad', 2),
    _p('c', 'intensidad', 2),
    // Direcciones opuestas: se queda.
    _p('a', 'opuestas', -2), _p('b', 'opuestas', 2), _p('c', 'opuestas', null),
    // Un solo partido con postura: no hay con quién comparar, se descarta.
    _p('a', 'una', 2), _p('b', 'una', null), _p('c', 'una', null),
    // Nadie con postura: se descarta.
    _p('a', 'ninguna', null),
    _p('b', 'ninguna', null),
    _p('c', 'ninguna', null),
  ],
);

void main() {
  test(
    'descarta solo si todos los partidos con postura tienen el mismo valor',
    () {
      expect(preguntasSinDiferencia(_ejemplo()), ['igual', 'una', 'ninguna']);
    },
  );

  test('la copia quita preguntas y posturas y guarda las descartadas', () {
    final e = descartarPreguntasSinDiferencia(_ejemplo());
    expect(e.preguntas.map((q) => q.id), ['intensidad', 'opuestas']);
    expect(e.posturas.map((p) => p.preguntaId).toSet(), {
      'intensidad',
      'opuestas',
    });
    expect(e.preguntasDescartadas.map((q) => q.id), [
      'igual',
      'una',
      'ninguna',
    ]);
  });

  test('si no hay nada que descartar devuelve la misma elección', () {
    final e = descartarPreguntasSinDiferencia(_ejemplo());
    expect(identical(descartarPreguntasSinDiferencia(e), e), isTrue);
  });

  group('datos reales', () {
    Eleccion cargar(String f) => eleccionDesdeJsonString(
      File('assets/elecciones/$f').readAsStringSync(),
    );

    test('23-J: se descarta solo la q23 (3 partidos, todos +1)', () {
      expect(preguntasSinDiferencia(cargar('generales_2023.json')), ['q23']);
    });

    test(
      '29-N: no se descarta ninguna (como mucho coinciden en dirección)',
      () {
        expect(preguntasSinDiferencia(cargar('generales_2026.json')), isEmpty);
      },
    );
  });
}
