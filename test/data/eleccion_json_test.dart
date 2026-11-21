// Afín · Pruebas de la lectura y validación del JSON de elecciones.
// Autor: Antonio Blanca Duarte

import 'dart:convert';
import 'dart:io';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/domain/afinidad.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/domain/filtro_provincia.dart';
import 'package:flutter_test/flutter_test.dart';

const _ruta2023 = 'assets/elecciones/generales_2023.json';

Map<String, dynamic> _json2023() =>
    jsonDecode(File(_ruta2023).readAsStringSync()) as Map<String, dynamic>;

// Ida y vuelta por JSON para tener los mismos tipos que un fichero real.
Map<String, dynamic> _minimo() => jsonDecode(
  jsonEncode({
    'eleccion': {'id': 'x', 'nombre': 'X', 'fecha': '2023-07-23'},
    'circunscripciones': [
      {'codigo_ine': '01', 'nombre': 'Araba/Álava'},
    ],
    'bloques': [
      {'id': 'b', 'nombre': 'B'},
    ],
    'partidos': [
      {
        'id': 'p',
        'siglas': 'P',
        'nombre': 'Partido',
        'circunscripciones': ['01'],
      },
    ],
    'preguntas': [
      {'id': 'q1', 'bloque': 'b', 'texto': 'Afirmación'},
    ],
    'posturas': [
      {
        'partido': 'p',
        'pregunta': 'q1',
        'valor': 1,
        'sin_postura_clara': false,
        'fuente_tipo': 'programa_2023',
        'url': 'https://ejemplo.es/programa.pdf#page=3',
      },
    ],
  }),
) as Map<String, dynamic>;

Matcher _errorQueContiene(String texto) => throwsA(
  isA<FormatoEleccionException>().having(
    (e) => e.errores.join('\n'),
    'errores',
    contains(texto),
  ),
);

void main() {
  group('JSON 23-J 2023 (datos reales)', () {
    late Eleccion e;
    setUpAll(() => e = eleccionDesdeJson(_json2023()));

    test('se carga sin errores con 14 partidos, 27 preguntas y 52 circunscripciones', () {
      expect(e.partidos, hasLength(14));
      expect(e.preguntas, hasLength(27));
      expect(e.circunscripciones, hasLength(52));
      expect(e.posturas, hasLength(14 * 27));
    });

    test('toda postura con valor tiene fuente', () {
      for (final p in e.posturas.where((p) => !p.sinPosturaClara)) {
        expect(p.tipoFuente, isNot(TipoFuente.sinFuente));
        expect(p.url, isNotNull, reason: '${p.partidoId}/${p.preguntaId}');
      }
    });

    test('cobertura de la CUP (6) y CC (10) coincide con la revisión', () {
      int cobertura(String id) => e.posturas
          .where((p) => p.partidoId == id && !p.sinPosturaClara)
          .length;
      expect(cobertura('cup'), 6);
      expect(cobertura('cc'), 10);
    });

    test('de punta a punta: Barcelona, usuario que responde todo +2', () {
      final respuestas = {
        for (final q in e.preguntas) q.id: const Respuesta(valor: 2),
      };
      final res = const MotorAfinidad().calcularEleccion(
        e,
        respuestas,
        partidos: partidosEnProvincia(e, '08'),
      );
      expect(res.ranking, hasLength(7));
      final cup = res.ranking.firstWhere((r) => r.partidoId == 'cup');
      expect(cup.preguntasComunes, 6);
      expect(cup.fiabilidad, Fiabilidad.baja);
    });
  });

  group('validación', () {
    test('acepta un JSON mínimo correcto', () {
      expect(eleccionDesdeJson(_minimo()).posturas.single.valor, 1);
    });

    test('rechaza valores fuera de rango', () {
      final j = _minimo();
      (j['posturas'] as List).first['valor'] = 3;
      expect(() => eleccionDesdeJson(j), _errorQueContiene('fuera de -2..+2'));
    });

    test('rechaza valor null sin marcar "sin_postura_clara"', () {
      final j = _minimo();
      (j['posturas'] as List).first
        ..['valor'] = null
        ..['fuente_tipo'] = 'sin_fuente';
      expect(() => eleccionDesdeJson(j), _errorQueContiene('se contradicen'));
    });

    test('rechaza una postura con valor y sin fuente', () {
      final j = _minimo();
      (j['posturas'] as List).first.remove('url');
      expect(() => eleccionDesdeJson(j), _errorQueContiene('sin fuente'));
    });

    test('rechaza circunscripciones desconocidas en un partido', () {
      final j = _minimo();
      (j['partidos'] as List).first['circunscripciones'] = ['01', '99'];
      expect(() => eleccionDesdeJson(j), _errorQueContiene('desconocida "99"'));
    });

    test('exige una postura por partido y pregunta', () {
      final j = _minimo();
      (j['preguntas'] as List).add({
        'id': 'q2',
        'bloque': 'b',
        'texto': 'Otra',
      });
      expect(
        () => eleccionDesdeJson(j),
        _errorQueContiene('falta la postura p/q2'),
      );
    });

    test('detecta posturas duplicadas y referencias rotas', () {
      final j = _minimo();
      final p = Map<String, dynamic>.from((j['posturas'] as List).first);
      (j['posturas'] as List)
        ..add(p)
        ..add({...p, 'partido': 'fantasma'});
      expect(
        () => eleccionDesdeJson(j),
        throwsA(
          isA<FormatoEleccionException>().having(
            (e) => e.errores,
            'errores',
            containsAll([
              'postura duplicada: p/q1',
              'postura: partido desconocido "fantasma"',
            ]),
          ),
        ),
      );
    });

    test('un campo obligatorio ausente da un error legible', () {
      final j = _minimo()..remove('preguntas');
      expect(
        () => eleccionDesdeJson(j),
        _errorQueContiene('falta "preguntas"'),
      );
    });
  });
}
