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

const _ruta2026 = 'assets/elecciones/generales_2026.json';

Map<String, dynamic> _json2026() =>
    jsonDecode(File(_ruta2026).readAsStringSync()) as Map<String, dynamic>;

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

    test('enlace al programa: todos menos CC y CUP, que no tienen', () {
      final sin = {
        for (final p in e.partidos)
          if (p.programaUrl == null) p.id,
      };
      expect(sin, {'cc', 'cup'});
    });

    test('las 4 discrepancias programa/voto se leen del fichero', () {
      final con = {
        for (final p in e.posturas)
          if (p.discrepancia != null) '${p.partidoId}/${p.preguntaId}',
      };
      expect(con, {'psoe/q02', 'psoe/q14', 'pp/q09', 'junts/q02'});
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

  group('JSON 29-N 2026 (datos reales)', () {
    late Eleccion e;
    setUpAll(() => e = eleccionDesdeJson(_json2026()));

    test('se carga sin errores con 13 partidos y 27 preguntas', () {
      expect(e.partidos, hasLength(13));
      expect(e.preguntas, hasLength(27));
      expect(e.posturas, hasLength(13 * 27));
    });

    test('discrepancias programa/voto del cruce con la XV', () {
      final con = {
        for (final p in e.posturas)
          if (p.discrepancia != null) '${p.partidoId}/${p.preguntaId}',
      };
      expect(con, {'junts/q19', 'bng/q04'});
    });

    test('todos los partidos enlazan a su programa', () {
      for (final p in e.partidos) {
        expect(p.programaUrl, startsWith('https://'), reason: p.id);
      }
    });

    test('toda postura con valor tiene fuente', () {
      for (final p in e.posturas.where((p) => !p.sinPosturaClara)) {
        expect(p.tipoFuente, isNot(TipoFuente.sinFuente));
        expect(p.url, isNotNull, reason: '${p.partidoId}/${p.preguntaId}');
      }
    });

    test('candidaturas: Frente Amplio no va en Valencia y Compromís sí', () {
      Set<String> en(String c) =>
          partidosEnProvincia(e, c).map((p) => p.id).toSet();
      expect(en('46'), containsAll(['compromis', 'psoe', 'pp', 'vox']));
      expect(en('46'), isNot(contains('fa')));
      expect(en('31'), containsAll(['bildu', 'pp']));
      expect(en('31'), isNot(contains('erc')));
      expect(en('08'), containsAll(['erc', 'junts', 'fa']));
    });

    test('candidaturas: en Canarias va UPC y no FA ni Podemos', () {
      Set<String> en(String c) =>
          partidosEnProvincia(e, c).map((p) => p.id).toSet();
      for (final c in ['35', '38']) {
        expect(en(c), containsAll(['upc', 'cc', 'psoe', 'pp']));
        expect(en(c), isNot(contains('fa')));
        expect(en(c), isNot(contains('podemos')));
      }
      expect(en('28'), isNot(contains('upc')));
      expect(en('44'), isNot(contains('existe')));
    });
  });

  group('validación', () {
    test('acepta un JSON mínimo correcto', () {
      expect(eleccionDesdeJson(_minimo()).posturas.single.valor, 1);
    });

    test('acepta tipos de fuente con año o legislatura', () {
      final j = _minimo();
      final p = (j['posturas'] as List).first as Map<String, dynamic>;
      for (final t in ['programa_2026', 'votacion_congreso_xv']) {
        p['fuente_tipo'] = t;
        expect(
          eleccionDesdeJson(j).posturas.single.tipoFuente,
          isNot(TipoFuente.sinFuente),
        );
      }
      p['fuente_tipo'] = 'tuit';
      expect(() => eleccionDesdeJson(j), _errorQueContiene('desconocido'));
    });

    test('programa_url es opcional, pero si está debe ser una URL', () {
      final j = _minimo();
      expect(eleccionDesdeJson(j).partidos.single.programaUrl, isNull);
      final partido = (j['partidos'] as List).first as Map<String, dynamic>;
      partido['programa_url'] = 'https://ejemplo.es/programa.pdf';
      expect(
        eleccionDesdeJson(j).partidos.single.programaUrl,
        'https://ejemplo.es/programa.pdf',
      );
      partido['programa_url'] = 'programa.pdf';
      expect(() => eleccionDesdeJson(j), _errorQueContiene('programa_url'));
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
