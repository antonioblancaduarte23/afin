// Afín · Pruebas de la conversión JSON <-> documentos de Firestore.
// Autor: Antonio Blanca Duarte

import 'dart:convert';
import 'dart:io';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/data/formato_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> json2023() =>
    jsonDecode(File('assets/elecciones/generales_2023.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  test('2023 se trocea en 1 + 27 preguntas + 14 partidos', () {
    final docs = dividirEleccion(json2023(), version: 'v1');
    expect(docs.id, 'generales-2023-07-23');
    expect(docs.preguntas, hasLength(27));
    expect(docs.partidos, hasLength(14));
    expect(docs.numeroDocumentos, 42);
    expect(docs.raiz[campoVersion], 'v1');
    expect(docs.raiz.containsKey('posturas'), isFalse);
    // Cada partido lleva sus 27 posturas, sin repetir partido ni pregunta.
    final psoe = docs.partidos['psoe']!;
    final posturas = psoe[campoPosturas] as Map<String, dynamic>;
    expect(posturas, hasLength(27));
    expect(posturas['q01'], isNot(contains('partido')));
    expect(posturas['q01'], isNot(contains('pregunta')));
  });

  test('ida y vuelta: unir(dividir(json)) == json, sin perder campos', () {
    final original = json2023();
    final docs = dividirEleccion(original, version: 'v1');
    final unido = unirEleccion(
      raiz: docs.raiz,
      // Desordenados a propósito: Firestore no garantiza el orden.
      preguntas: docs.preguntas.values.toList().reversed,
      partidos: docs.partidos.values.toList().reversed,
    );
    expect(jsonEncode(unido['partidos']), jsonEncode(original['partidos']));
    expect(jsonEncode(unido['preguntas']), jsonEncode(original['preguntas']));
    expect(unido['posturas'], hasLength((original['posturas'] as List).length));
    for (final clave in original.keys) {
      expect(unido.containsKey(clave), isTrue, reason: clave);
    }
    expect(unido.containsKey(campoVersion), isFalse);
    // Y lo recompuesto sigue pasando la validación completa.
    final eleccion = eleccionDesdeJson(unido);
    final referencia = eleccionDesdeJson(original);
    expect(eleccion.posturas.length, referencia.posturas.length);
    for (final (i, p) in eleccion.posturas.indexed) {
      final r = referencia.posturas.firstWhere(
        (x) => x.partidoId == p.partidoId && x.preguntaId == p.preguntaId,
        orElse: () => fail('postura $i perdida'),
      );
      expect(p.valor, r.valor);
      expect(p.url, r.url);
      expect(p.cita, r.cita);
    }
  });

  test('una postura que falta en Firestore la detecta la validación', () {
    final docs = dividirEleccion(json2023(), version: 'v1');
    (docs.partidos['vox']![campoPosturas] as Map).remove('q05');
    final unido = unirEleccion(
      raiz: docs.raiz,
      preguntas: docs.preguntas.values,
      partidos: docs.partidos.values,
    );
    expect(
      () => eleccionDesdeJson(unido),
      throwsA(
        isA<FormatoEleccionException>().having(
          (e) => e.errores,
          'errores',
          contains('falta la postura vox/q05'),
        ),
      ),
    );
  });
}
