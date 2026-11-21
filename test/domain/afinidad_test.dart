// Afín · Pruebas del motor de afinidad.
// Autor: Antonio Blanca Duarte

import 'package:afin/src/domain/afinidad.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('coincidencia', () {
    test('es 1 con la misma posición y 0 en los extremos opuestos', () {
      expect(coincidencia(2, 2), 1);
      expect(coincidencia(-2, 2), 0);
      expect(coincidencia(2, -2), 0);
    });

    test('baja 0,25 por cada punto de distancia', () {
      expect(coincidencia(0, 1), 0.75);
      expect(coincidencia(-1, 1), 0.5);
      expect(coincidencia(-2, 1), 0.25);
    });

    test('rechaza valores fuera de -2..+2', () {
      expect(() => coincidencia(3, 0), throwsArgumentError);
      expect(() => coincidencia(0, -3), throwsArgumentError);
    });
  });

  group('MotorAfinidad', () {
    const motor = MotorAfinidad();
    const preguntas = ['q1', 'q2', 'q3', 'q4'];

    ResultadoPartido calcularUno(
      Map<String, int?> posturas,
      Map<String, Respuesta> respuestas,
    ) => motor
        .calcular(
          preguntaIds: preguntas,
          partidoIds: ['a'],
          posturas: {'a': posturas},
          respuestas: respuestas,
        )
        .ranking
        .single;

    test('media simple sin importantes', () {
      final r = calcularUno(
        {'q1': 2, 'q2': -2, 'q3': 0, 'q4': 1},
        {
          'q1': const Respuesta(valor: 2), // 1
          'q2': const Respuesta(valor: 2), // 0
          'q3': const Respuesta(valor: 1), // 0,75
          'q4': const Respuesta(valor: -1), // 0,5
        },
      );
      expect(r.afinidad, closeTo((1 + 0 + 0.75 + 0.5) / 4, 1e-12));
      expect(r.preguntasComunes, 4);
      expect(r.porcentaje, 56);
    });

    test('una pregunta importante pesa el doble', () {
      final r = calcularUno(
        {'q1': 2, 'q2': -2},
        {
          'q1': const Respuesta(valor: 2, importante: true), // 1 × 2
          'q2': const Respuesta(valor: 2), // 0 × 1
        },
      );
      expect(r.afinidad, closeTo(2 / 3, 1e-12));
    });

    test('las preguntas saltadas no cuentan, aunque estén marcadas como importantes', () {
      final r = calcularUno(
        {'q1': 2, 'q2': -2},
        {
          'q1': const Respuesta(valor: 2),
          'q2': const Respuesta(importante: true),
        },
      );
      expect(r.afinidad, 1);
      expect(r.preguntasComunes, 1);
      expect(r.detalle[1].exclusion, MotivoExclusion.saltada);
    });

    test('una pregunta sin respuesta registrada equivale a saltada', () {
      final r = calcularUno(
        {'q1': 2, 'q2': -2},
        {'q1': const Respuesta(valor: 2)},
      );
      expect(r.afinidad, 1);
    });

    test('"sin postura clara" se excluye y NO equivale a 0', () {
      final respuestas = {
        'q1': const Respuesta(valor: 2),
        'q2': const Respuesta(valor: 0),
      };
      final sinPostura = calcularUno({'q1': 2, 'q2': null}, respuestas);
      final postura0 = calcularUno({'q1': 2, 'q2': 0}, respuestas);
      final usuarioExtremo = calcularUno(
        {'q1': 2, 'q2': null},
        {...respuestas, 'q2': const Respuesta(valor: -2)},
      );

      expect(sinPostura.afinidad, 1);
      expect(sinPostura.preguntasComunes, 1);
      expect(sinPostura.detalle[1].exclusion, MotivoExclusion.sinPosturaClara);
      expect(postura0.preguntasComunes, 2);
      // Con "sin postura clara" la respuesta del usuario es irrelevante.
      expect(usuarioExtremo.afinidad, sinPostura.afinidad);
    });

    test('una postura ausente se trata como "sin postura clara"', () {
      final r = calcularUno(
        {'q1': 2},
        {'q1': const Respuesta(valor: 2), 'q2': const Respuesta(valor: 2)},
      );
      expect(r.preguntasComunes, 1);
      expect(r.detalle[1].exclusion, MotivoExclusion.sinPosturaClara);
    });

    test('sin preguntas en común la afinidad es null, no 0', () {
      final r = calcularUno({'q1': null}, {'q1': const Respuesta(valor: 2)});
      expect(r.afinidad, isNull);
      expect(r.porcentaje, isNull);
      expect(r.fiabilidad, Fiabilidad.baja);
    });

    test('el detalle cubre todas las preguntas en orden', () {
      final r = calcularUno({'q1': 1}, {'q1': const Respuesta(valor: 1)});
      expect([for (final d in r.detalle) d.preguntaId], preguntas);
    });

    test(
      'ranking: afinidad desc, empate por preguntas en común, null al final',
      () {
        final res = motor.calcular(
          preguntaIds: preguntas,
          partidoIds: ['nulo', 'b', 'a', 'c'],
          posturas: {
            'a': {'q1': 2, 'q2': 2},
            'b': {'q1': 2},
            'c': {'q1': -2, 'q2': -2},
            'nulo': {},
          },
          respuestas: {
            'q1': const Respuesta(valor: 2),
            'q2': const Respuesta(valor: 2),
          },
        );
        expect(
          [for (final r in res.ranking) r.partidoId],
          ['a', 'b', 'c', 'nulo'],
        );
      },
    );
  });

  group('fiabilidad', () {
    final preguntas = [for (var i = 1; i <= 27; i++) 'q$i'];
    final todas = {for (final q in preguntas) q: const Respuesta(valor: 1)};

    ResultadoAfinidad calcular(
      int conPostura,
      Map<String, Respuesta> respuestas,
    ) => const MotorAfinidad().calcular(
      preguntaIds: preguntas,
      partidoIds: ['p'],
      posturas: {
        'p': {
          for (var i = 0; i < 27; i++) preguntas[i]: i < conPostura ? 1 : null,
        },
      },
      respuestas: respuestas,
    );

    test('caso CUP: 6 de 27 posturas → baja', () {
      final r = calcular(6, todas);
      expect(r.ranking.single.preguntasComunes, 6);
      expect(r.ranking.single.fiabilidad, Fiabilidad.baja);
    });

    test('caso CC: 10 de 27 (37 %) → baja por proporción', () {
      expect(calcular(10, todas).ranking.single.fiabilidad, Fiabilidad.baja);
    });

    test('entre el 50 % y el 75 % → media', () {
      expect(calcular(17, todas).ranking.single.fiabilidad, Fiabilidad.media);
    });

    test('75 % o más → alta', () {
      expect(calcular(21, todas).ranking.single.fiabilidad, Fiabilidad.alta);
      expect(calcular(27, todas).ranking.single.fiabilidad, Fiabilidad.alta);
    });

    test('pocas respuestas del usuario activan el aviso global', () {
      final pocas = {
        for (final q in preguntas.take(9)) q: const Respuesta(valor: 1),
      };
      final r = calcular(27, pocas);
      expect(r.preguntasRespondidas, 9);
      expect(r.pocasRespuestas, isTrue);
      // El aviso global es independiente de la fiabilidad de cada partido.
      expect(r.ranking.single.fiabilidad, Fiabilidad.alta);
      expect(calcular(27, todas).pocasRespuestas, isFalse);
    });
  });
}
