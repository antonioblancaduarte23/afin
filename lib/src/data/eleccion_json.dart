// Afín · Lectura y validación del JSON de una elección.
// Autor: Antonio Blanca Duarte

/// Lectura y validación del JSON de una elección (un fichero por elección).
///
/// El mismo código sirve para la app (que lo lee desde assets y, más adelante,
/// desde Firestore) y para el script de importación a Firestore.
library;

import 'dart:convert';

import '../domain/eleccion.dart';

class FormatoEleccionException implements Exception {
  FormatoEleccionException(this.errores);

  final List<String> errores;

  @override
  String toString() =>
      'JSON de elección no válido (${errores.length} errores):\n- ${errores.join('\n- ')}';
}

Eleccion eleccionDesdeJsonString(String fuente) =>
    eleccionDesdeJson(jsonDecode(fuente) as Map<String, dynamic>);

/// Convierte el JSON en una [Eleccion] y comprueba su coherencia.
///
/// Lanza [FormatoEleccionException] con todos los errores encontrados, no solo
/// el primero, para que corregir el fichero no sea un goteo.
Eleccion eleccionDesdeJson(Map<String, dynamic> json) {
  final errores = <String>[];

  T campo<T>(Map<String, dynamic> m, String clave, String contexto) {
    final v = m[clave];
    if (v is! T) {
      errores.add('$contexto: falta "$clave" o no es ${T.toString()}');
      throw _Abortar();
    }
    return v;
  }

  /// Campo opcional con una URL http(s). Si está pero no es válida, es un error.
  String? urlOpcional(Map<String, dynamic> m, String clave, String contexto) {
    final v = m[clave];
    if (v == null) return null;
    if (v is! String || !RegExp(r'^https?://').hasMatch(v)) {
      errores.add('$contexto: "$clave" no es una URL http(s)');
      return null;
    }
    return v;
  }

  List<Map<String, dynamic>> lista(String clave) =>
      campo<List<dynamic>>(json, clave, 'raíz').cast<Map<String, dynamic>>();

  try {
    final meta = campo<Map<String, dynamic>>(json, 'eleccion', 'raíz');

    final circunscripciones = [
      for (final c in lista('circunscripciones'))
        Circunscripcion(
          codigoIne: campo<String>(c, 'codigo_ine', 'circunscripción'),
          nombre: campo<String>(c, 'nombre', 'circunscripción'),
        ),
    ];
    final bloques = [
      for (final b in lista('bloques'))
        Bloque(
          id: campo<String>(b, 'id', 'bloque'),
          nombre: campo<String>(b, 'nombre', 'bloque'),
        ),
    ];
    final partidos = [
      for (final p in lista('partidos'))
        Partido(
          id: campo<String>(p, 'id', 'partido'),
          siglas: campo<String>(p, 'siglas', 'partido ${p['id']}'),
          nombre: campo<String>(p, 'nombre', 'partido ${p['id']}'),
          circunscripciones: campo<List<dynamic>>(
            p,
            'circunscripciones',
            'partido ${p['id']}',
          ).cast<String>().toSet(),
          programaUrl: urlOpcional(p, 'programa_url', 'partido ${p['id']}'),
        ),
    ];
    final preguntas = [
      for (final q in lista('preguntas'))
        Pregunta(
          id: campo<String>(q, 'id', 'pregunta'),
          bloqueId: campo<String>(q, 'bloque', 'pregunta ${q['id']}'),
          texto: campo<String>(q, 'texto', 'pregunta ${q['id']}'),
        ),
    ];
    final posturas = <Postura>[];
    for (final p in lista('posturas')) {
      final ctx = 'postura ${p['partido']}/${p['pregunta']}';
      final valor = p['valor'];
      if (valor != null && (valor is! int || !esValorValido(valor))) {
        errores.add('$ctx: valor $valor fuera de -2..+2');
        continue;
      }
      if ((valor == null) != (p['sin_postura_clara'] == true)) {
        errores.add('$ctx: "valor" y "sin_postura_clara" se contradicen');
      }
      final tipo = _tipoFuente(p['fuente_tipo']);
      if (tipo == null) {
        errores.add('$ctx: fuente_tipo desconocido "${p['fuente_tipo']}"');
        continue;
      }
      if (valor != null && (tipo == TipoFuente.sinFuente || p['url'] == null)) {
        errores.add('$ctx: postura con valor pero sin fuente');
      }
      posturas.add(
        Postura(
          partidoId: campo<String>(p, 'partido', ctx),
          preguntaId: campo<String>(p, 'pregunta', ctx),
          valor: valor as int?,
          tipoFuente: tipo,
          cita: p['cita'] as String?,
          url: p['url'] as String?,
          nota: p['nota'] as String?,
          discrepancia: p['discrepancia'] as String?,
        ),
      );
    }

    final eleccion = Eleccion(
      id: campo<String>(meta, 'id', 'eleccion'),
      nombre: campo<String>(meta, 'nombre', 'eleccion'),
      fecha: DateTime.parse(campo<String>(meta, 'fecha', 'eleccion')),
      circunscripciones: List.unmodifiable(circunscripciones),
      bloques: List.unmodifiable(bloques),
      partidos: List.unmodifiable(partidos),
      preguntas: List.unmodifiable(preguntas),
      posturas: List.unmodifiable(posturas),
    );
    errores.addAll(validarEleccion(eleccion));
    if (errores.isNotEmpty) throw FormatoEleccionException(errores);
    return eleccion;
  } on _Abortar {
    throw FormatoEleccionException(errores);
  }
}

/// Comprobaciones de integridad referencial y de completitud.
List<String> validarEleccion(Eleccion e) {
  final errores = <String>[];

  void duplicados(String que, Iterable<String> ids) {
    final vistos = <String>{};
    for (final id in ids) {
      if (!vistos.add(id)) errores.add('$que duplicado: $id');
    }
  }

  duplicados('circunscripción', e.circunscripciones.map((c) => c.codigoIne));
  duplicados('bloque', e.bloques.map((b) => b.id));
  duplicados('partido', e.partidos.map((p) => p.id));
  duplicados('pregunta', e.preguntas.map((q) => q.id));

  final codigos = {for (final c in e.circunscripciones) c.codigoIne};
  final bloques = {for (final b in e.bloques) b.id};
  final partidos = {for (final p in e.partidos) p.id};
  final preguntas = {for (final q in e.preguntas) q.id};

  for (final p in e.partidos) {
    if (p.circunscripciones.isEmpty) {
      errores.add('partido ${p.id}: no se presenta en ninguna circunscripción');
    }
    for (final c in p.circunscripciones.difference(codigos)) {
      errores.add('partido ${p.id}: circunscripción desconocida "$c"');
    }
  }
  for (final q in e.preguntas) {
    if (!bloques.contains(q.bloqueId)) {
      errores.add('pregunta ${q.id}: bloque desconocido "${q.bloqueId}"');
    }
  }

  final pares = <String>{};
  for (final p in e.posturas) {
    if (!partidos.contains(p.partidoId)) {
      errores.add('postura: partido desconocido "${p.partidoId}"');
    }
    if (!preguntas.contains(p.preguntaId)) {
      errores.add('postura: pregunta desconocida "${p.preguntaId}"');
    }
    if (!pares.add('${p.partidoId}/${p.preguntaId}')) {
      errores.add('postura duplicada: ${p.partidoId}/${p.preguntaId}');
    }
  }
  // Cada partido debe tener una fila por pregunta, aunque sea "sin postura
  // clara": así una omisión en el JSON no pasa por una decisión metodológica.
  for (final partido in partidos) {
    for (final pregunta in preguntas) {
      if (!pares.contains('$partido/$pregunta')) {
        errores.add('falta la postura $partido/$pregunta');
      }
    }
  }
  return errores;
}

/// Acepta el tipo con o sin sufijo de año o legislatura: `programa_2026`,
/// `votacion_congreso_xv`... Así una convocatoria nueva no exige tocar código.
TipoFuente? _tipoFuente(Object? v) => switch (v) {
  'sin_fuente' => TipoFuente.sinFuente,
  final String s when RegExp(r'^programa(_\d{4})?$').hasMatch(s) =>
    TipoFuente.programa,
  final String s when RegExp(r'^votacion_congreso(_[xvil]+)?$').hasMatch(s) =>
    TipoFuente.votacionCongreso,
  _ => null,
};

class _Abortar implements Exception {}
