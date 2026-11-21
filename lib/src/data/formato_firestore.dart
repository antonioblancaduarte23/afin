// Afín · Conversión entre el JSON de una elección y sus documentos de Firestore.
// Autor: Antonio Blanca Duarte

/// Correspondencia entre el JSON de una elección y sus documentos en Firestore.
///
/// Es Dart puro (sin Flutter ni Firebase) porque lo usan las dos puntas: el
/// importador (`tool/importar_eleccion.dart`) para trocear el JSON, y la app
/// (`FuenteFirestore`) para recomponerlo y validarlo con `eleccionDesdeJson`.
///
/// Estructura en Firestore:
///
/// ```text
/// elecciones/{eleccionId}                 metadatos, circunscripciones, bloques,
///                                          metodología… y `version`
/// elecciones/{eleccionId}/preguntas/{id}  una pregunta + `orden`
/// elecciones/{eleccionId}/partidos/{id}   un partido + `orden` + `posturas`
///                                          (mapa preguntaId -> postura)
/// ```
///
/// Las posturas van dentro del documento de su partido para que cargar una
/// elección cueste ~1 + preguntas + partidos lecturas (42 en 2023) en vez de
/// una por postura (378), y porque siempre se leen juntas.
library;

const coleccionElecciones = 'elecciones';
const subcoleccionPreguntas = 'preguntas';
const subcoleccionPartidos = 'partidos';

/// Campo del documento raíz con la huella del contenido. La app la compara con
/// la de su copia local para saber si tiene que volver a descargar.
const campoVersion = 'version';
const campoOrden = 'orden';
const campoPosturas = 'posturas';

/// Documentos que forman una elección, listos para escribir en Firestore.
class DocumentosEleccion {
  const DocumentosEleccion({
    required this.id,
    required this.raiz,
    required this.preguntas,
    required this.partidos,
  });

  final String id;
  final Map<String, dynamic> raiz;

  /// Id de documento -> campos.
  final Map<String, Map<String, dynamic>> preguntas;
  final Map<String, Map<String, dynamic>> partidos;

  int get numeroDocumentos => 1 + preguntas.length + partidos.length;
}

/// Trocea el JSON de una elección (ya validado) en documentos.
///
/// Conserva todos los campos del fichero, también los que la app no usa
/// (notas de revisión, metodología…), para que Firestore sea una copia fiel.
DocumentosEleccion dividirEleccion(
  Map<String, dynamic> json, {
  required String version,
}) {
  final id = (json['eleccion'] as Map<String, dynamic>)['id'] as String;
  final raiz = <String, dynamic>{
    for (final e in json.entries)
      if (e.key != 'preguntas' && e.key != 'partidos' && e.key != 'posturas')
        e.key: e.value,
    campoVersion: version,
  };

  final preguntas = <String, Map<String, dynamic>>{};
  final listaPreguntas = (json['preguntas'] as List)
      .cast<Map<String, dynamic>>();
  for (final (i, q) in listaPreguntas.indexed) {
    preguntas[q['id'] as String] = {...q, campoOrden: i};
  }

  final posturasPorPartido = <String, Map<String, dynamic>>{};
  for (final p in (json['posturas'] as List).cast<Map<String, dynamic>>()) {
    final resto = Map<String, dynamic>.of(p)
      ..remove('partido')
      ..remove('pregunta');
    (posturasPorPartido[p['partido'] as String] ??= {})[p['pregunta']
            as String] =
        resto;
  }

  final partidos = <String, Map<String, dynamic>>{};
  final listaPartidos = (json['partidos'] as List).cast<Map<String, dynamic>>();
  for (final (i, p) in listaPartidos.indexed) {
    final pid = p['id'] as String;
    partidos[pid] = {
      ...p,
      campoOrden: i,
      campoPosturas: posturasPorPartido[pid] ?? <String, dynamic>{},
    };
  }

  return DocumentosEleccion(
    id: id,
    raiz: raiz,
    preguntas: preguntas,
    partidos: partidos,
  );
}

/// Operación inversa de [dividirEleccion]: recompone el JSON de la elección.
///
/// Ordena preguntas y partidos por `orden` (Firestore no garantiza el orden de
/// los documentos) y recorre las posturas en el orden de las preguntas, para
/// que el resultado no dependa de cómo devuelva los mapas el SDK.
Map<String, dynamic> unirEleccion({
  required Map<String, dynamic> raiz,
  required Iterable<Map<String, dynamic>> preguntas,
  required Iterable<Map<String, dynamic>> partidos,
}) {
  int porOrden(Map<String, dynamic> a, Map<String, dynamic> b) =>
      (a[campoOrden] as num).compareTo(b[campoOrden] as num);

  final qs = [...preguntas]..sort(porOrden);
  final ps = [...partidos]..sort(porOrden);

  final posturas = <Map<String, dynamic>>[];
  for (final p in ps) {
    final mapa = (p[campoPosturas] as Map?)?.cast<String, dynamic>() ?? {};
    for (final q in qs) {
      final postura = mapa[q['id']];
      if (postura == null) continue; // la validación posterior lo detecta
      posturas.add({
        'partido': p['id'],
        'pregunta': q['id'],
        ...(postura as Map).cast<String, dynamic>(),
      });
    }
  }

  return {
    for (final e in raiz.entries)
      if (e.key != campoVersion) e.key: e.value,
    'partidos': [
      for (final p in ps)
        {
          for (final e in p.entries)
            if (e.key != campoOrden && e.key != campoPosturas) e.key: e.value,
        },
    ],
    'preguntas': [
      for (final q in qs)
        {
          for (final e in q.entries)
            if (e.key != campoOrden) e.key: e.value,
        },
    ],
    'posturas': posturas,
  };
}
