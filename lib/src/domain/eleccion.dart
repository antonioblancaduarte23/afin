// Afín · Modelo de datos de una elección (partidos, preguntas, posturas).
// Autor: Antonio Blanca Duarte

/// Modelo de datos de una elección, independiente de Flutter y de Firebase.
///
/// Refleja el formato del JSON por elección (ver `docs/formato_json.md`).
library;

/// Valores válidos de respuesta y de postura: -2 (muy en contra) .. +2 (muy a favor).
const int valorMin = -2;
const int valorMax = 2;

bool esValorValido(int v) => v >= valorMin && v <= valorMax;

class Eleccion {
  const Eleccion({
    required this.id,
    required this.nombre,
    required this.fecha,
    required this.circunscripciones,
    required this.bloques,
    required this.partidos,
    required this.preguntas,
    required this.posturas,
    this.preguntasDescartadas = const [],
  });

  final String id;
  final String nombre;
  final DateTime fecha;
  final List<Circunscripcion> circunscripciones;
  final List<Bloque> bloques;
  final List<Partido> partidos;
  final List<Pregunta> preguntas;
  final List<Postura> posturas;

  /// Preguntas del fichero que no se usan porque no diferencian a los partidos
  /// (ver `preguntas_descartadas.dart`). No están en [preguntas].
  final List<Pregunta> preguntasDescartadas;

  /// Posturas indexadas por partido y pregunta: `[partidoId][preguntaId]`.
  Map<String, Map<String, Postura>> get posturasPorPartido {
    final mapa = <String, Map<String, Postura>>{};
    for (final p in posturas) {
      (mapa[p.partidoId] ??= {})[p.preguntaId] = p;
    }
    return mapa;
  }
}

class Circunscripcion {
  const Circunscripcion({required this.codigoIne, required this.nombre});

  /// Código INE de provincia, con dos dígitos ("01".."52").
  final String codigoIne;
  final String nombre;
}

class Bloque {
  const Bloque({required this.id, required this.nombre});

  final String id;
  final String nombre;
}

class Partido {
  const Partido({
    required this.id,
    required this.siglas,
    required this.nombre,
    required this.circunscripciones,
    this.programaUrl,
  });

  final String id;
  final String siglas;
  final String nombre;

  /// Enlace al programa electoral de esta elección, o `null` si el partido no
  /// publicó uno que se pueda enlazar (sus posturas salen entonces solo de
  /// votaciones en el Congreso).
  final String? programaUrl;

  /// Códigos INE de las circunscripciones donde se presenta.
  final Set<String> circunscripciones;

  bool sePresentaEn(String codigoIne) => circunscripciones.contains(codigoIne);
}

class Pregunta {
  const Pregunta({
    required this.id,
    required this.bloqueId,
    required this.texto,
  });

  final String id;
  final String bloqueId;
  final String texto;
}

enum TipoFuente { programa, votacionCongreso, sinFuente }

class Postura {
  const Postura({
    required this.partidoId,
    required this.preguntaId,
    required this.valor,
    required this.tipoFuente,
    this.cita,
    this.url,
    this.nota,
    this.discrepancia,
  }) : assert(valor == null || (valor >= valorMin && valor <= valorMax));

  final String partidoId;
  final String preguntaId;

  /// -2..+2, o `null` si el partido no tiene postura clara.
  ///
  /// `null` NO equivale a 0: 0 es una posición intermedia explícita y cuenta en
  /// el cálculo; `null` se excluye.
  final int? valor;
  final TipoFuente tipoFuente;
  final String? cita;
  final String? url;
  final String? nota;
  final String? discrepancia;

  bool get sinPosturaClara => valor == null;
}
