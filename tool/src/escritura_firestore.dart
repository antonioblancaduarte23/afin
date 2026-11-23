// Afín · Importador: valores de la API REST de Firestore y plan de escrituras.
// Autor: Antonio Blanca Duarte

/// Piezas del importador que no necesitan red: conversión de valores JSON al
/// formato de la API REST de Firestore y plan de escrituras.
///
/// Se trabaja con mapas JSON tal cual los define la API REST
/// (https://firebase.google.com/docs/firestore/reference/rest), sin clases
/// generadas: así no dependemos de un paquete más.
library;

import 'package:afin/src/data/formato_firestore.dart';

/// Convierte un valor JSON (lo que da `jsonDecode`) en un `Value` de Firestore.
Map<String, Object?> aValor(Object? v) => switch (v) {
  null => {'nullValue': null},
  bool b => {'booleanValue': b},
  int i => {'integerValue': '$i'}, // la API lo quiere como texto (int64)
  double d => {'doubleValue': d},
  String s => {'stringValue': s},
  List l => {
    'arrayValue': {
      'values': [for (final e in l) aValor(e)],
    },
  },
  Map m => {
    'mapValue': {'fields': aCampos(m.cast<String, Object?>())},
  },
  _ => throw ArgumentError('Tipo no admitido en Firestore: ${v.runtimeType}'),
};

/// Un valor de la API REST de Firestore (`{"stringValue": "..."}`, etc.).
typedef Valor = Map<String, Object?>;

/// Una escritura de un commit: `{"update": {...}}` o `{"delete": "..."}`.
typedef Escritura = Map<String, Object?>;

Map<String, Valor> aCampos(Map<String, Object?> m) => {
  for (final e in m.entries) e.key: aValor(e.value),
};

/// Inverso de [aValor], para las pruebas.
Object? deValor(Map v) {
  final MapEntry(:key, :value) = v.entries.single;
  return switch (key) {
    'nullValue' => null,
    'booleanValue' || 'doubleValue' || 'stringValue' => value,
    'integerValue' => int.parse(value as String),
    'arrayValue' => [
      for (final e in ((value as Map)['values'] as List? ?? []))
        deValor(e as Map),
    ],
    'mapValue' => {
      for (final e in ((value as Map)['fields'] as Map? ?? {}).entries)
        e.key as String: deValor(e.value as Map),
    },
    _ => throw ArgumentError('Valor de Firestore no admitido: $v'),
  };
}

/// Escrituras que dejan Firestore exactamente igual que [docs]:
///
/// - sobrescribe preguntas y partidos (sin fusionar campos viejos);
/// - borra los que ya no están en el JSON (`existentes` son los ids que hay
///   hoy en cada subcolección);
/// - escribe el documento raíz (con la versión nueva) el último.
///
/// [base] es `projects/<proyecto>/databases/(default)/documents`.
List<Escritura> planEscrituras(
  DocumentosEleccion docs, {
  required String base,
  Set<String> preguntasExistentes = const {},
  Set<String> partidosExistentes = const {},
}) {
  final raiz = '$base/$coleccionElecciones/${docs.id}';
  Escritura poner(String nombre, Map<String, dynamic> campos) => {
    'update': {'name': nombre, 'fields': aCampos(campos)},
  };
  Escritura borrar(String nombre) => {'delete': nombre};

  return [
    for (final e in docs.preguntas.entries)
      poner('$raiz/$subcoleccionPreguntas/${e.key}', e.value),
    for (final id in preguntasExistentes.difference(
      docs.preguntas.keys.toSet(),
    ))
      borrar('$raiz/$subcoleccionPreguntas/$id'),
    for (final e in docs.partidos.entries)
      poner('$raiz/$subcoleccionPartidos/${e.key}', e.value),
    for (final id in partidosExistentes.difference(docs.partidos.keys.toSet()))
      borrar('$raiz/$subcoleccionPartidos/$id'),
    poner(raiz, docs.raiz),
  ];
}
