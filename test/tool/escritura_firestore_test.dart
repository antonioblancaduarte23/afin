// Afín · Pruebas del importador: conversión de valores y plan de escrituras.
// Autor: Antonio Blanca Duarte

import 'package:afin/src/data/formato_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/src/escritura_firestore.dart';
import '../data/formato_firestore_test.dart' show json2023;

const _base = 'projects/p/databases/(default)/documents';

void main() {
  test('los valores JSON van y vuelven sin cambios', () {
    final original = <String, Object?>{
      'texto': 'Álava',
      'entero': -2,
      'nulo': null,
      'bool': true,
      'decimal': 0.5,
      'lista': ['01', '02'],
      'mapa': {
        'q01': {'valor': 1, 'url': null},
      },
    };
    final ida = aValor(original);
    final campos = (ida['mapValue']! as Map)['fields'] as Map;
    expect(campos['entero'], {'integerValue': '-2'});
    expect(campos['nulo'], {'nullValue': null});
    expect(deValor(ida), original);
  });

  test('2023: 42 escrituras, la raíz con la versión al final', () {
    final docs = dividirEleccion(json2023(), version: 'v9');
    final plan = planEscrituras(docs, base: _base);
    expect(plan, hasLength(42));
    expect(plan.every((w) => w.containsKey('update')), isTrue);
    expect(_nombre(plan.last), '$_base/elecciones/generales-2023-07-23');
    expect(_campos(plan.last)[campoVersion], {'stringValue': 'v9'});
    expect(
      _nombre(plan.first),
      '$_base/elecciones/generales-2023-07-23/preguntas/q01',
    );
  });

  test('borra preguntas y partidos que ya no están en el JSON', () {
    final docs = dividirEleccion(json2023(), version: 'v1');
    final plan = planEscrituras(
      docs,
      base: _base,
      preguntasExistentes: {'q01', 'q28'},
      partidosExistentes: {'psoe', 'pdecat'},
    );
    final borrados = [for (final w in plan) ?w['delete']];
    expect(borrados, [
      '$_base/elecciones/generales-2023-07-23/preguntas/q28',
      '$_base/elecciones/generales-2023-07-23/partidos/pdecat',
    ]);
    expect(plan.last.containsKey('update'), isTrue);
  });

  test('el documento del partido se lee igual que se escribió', () {
    final docs = dividirEleccion(json2023(), version: 'v1');
    final plan = planEscrituras(docs, base: _base);
    final vox = plan.firstWhere((w) => _nombre(w)?.endsWith('/vox') ?? false);
    final leido = {
      for (final e in _campos(vox).entries) e.key: deValor(e.value as Map),
    };
    expect(leido, docs.partidos['vox']);
    expect(leido[campoPosturas], hasLength(27));
  });
}

String? _nombre(Map<String, Object?> w) =>
    (w['update'] as Map?)?['name'] as String?;

Map _campos(Map<String, Object?> w) => (w['update']! as Map)['fields'] as Map;
