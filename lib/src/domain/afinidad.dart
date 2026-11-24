// Afín · Motor de cálculo de afinidad y fiabilidad por partido.
// Autor: Antonio Blanca Duarte

/// Motor de cálculo de afinidad. Dart puro: no depende de Flutter ni de Firebase.
///
/// Reglas (anteproyecto, apartado 3):
/// - Respuestas y posturas van de -2 a +2.
/// - Coincidencia por pregunta: `1 - |usuario - partido| / 4` (de 0 a 1).
/// - Una pregunta marcada como importante pesa el doble.
/// - Se excluyen las preguntas saltadas y las posturas "sin postura clara".
///   "Sin postura clara" es distinto de 0.
/// - Afinidad = media ponderada de las coincidencias incluidas.
library;

import 'eleccion.dart';

class Respuesta {
  const Respuesta({this.valor, this.importante = false})
    : assert(valor == null || (valor >= valorMin && valor <= valorMax));

  const Respuesta.saltada() : this();

  /// -2..+2, o `null` si el usuario saltó la pregunta.
  final int? valor;
  final bool importante;

  bool get saltada => valor == null;

  int get peso => importante ? 2 : 1;
}

double coincidencia(int usuario, int partido) {
  if (!esValorValido(usuario) || !esValorValido(partido)) {
    throw ArgumentError(
      'Valores fuera de -2..+2: usuario=$usuario, partido=$partido',
    );
  }
  return 1 - (usuario - partido).abs() / 4;
}

enum Fiabilidad { alta, media, baja }

enum MotivoExclusion { saltada, sinPosturaClara }

/// Umbrales del aviso de fiabilidad. Son una decisión metodológica, no técnica:
/// la justificación y las cifras que la apoyan están en `docs/fiabilidad.md`
/// (se reproducen con `tool/simular_fiabilidad.dart`).
class ConfigFiabilidad {
  const ConfigFiabilidad({
    this.minRespondidas = 10,
    this.minComunes = 8,
    this.ratioMedia = 0.75,
    this.ratioBaja = 0.5,
  });

  /// Por debajo, el resultado global se marca como poco fiable.
  final int minRespondidas;

  /// Por debajo de estas preguntas en común, la fiabilidad del partido es baja.
  final int minComunes;

  /// Proporción comunes/respondidas por debajo de la cual la fiabilidad es media.
  final double ratioMedia;

  /// Proporción comunes/respondidas por debajo de la cual la fiabilidad es baja.
  final double ratioBaja;
}

class DetallePregunta {
  const DetallePregunta({
    required this.preguntaId,
    required this.usuario,
    required this.partido,
    required this.peso,
    this.coincidencia,
    this.exclusion,
  });

  final String preguntaId;
  final int? usuario;
  final int? partido;
  final int peso;

  /// 0..1, o `null` si la pregunta no cuenta para este partido.
  final double? coincidencia;
  final MotivoExclusion? exclusion;
}

class ResultadoPartido {
  const ResultadoPartido({
    required this.partidoId,
    required this.afinidad,
    required this.preguntasComunes,
    required this.fiabilidad,
    required this.detalle,
  });

  final String partidoId;

  /// 0..1, o `null` si no hay ninguna pregunta en común.
  final double? afinidad;

  /// Preguntas respondidas por el usuario con postura clara del partido.
  final int preguntasComunes;
  final Fiabilidad fiabilidad;
  final List<DetallePregunta> detalle;

  int? get porcentaje => afinidad == null ? null : (afinidad! * 100).round();
}

class ResultadoAfinidad {
  const ResultadoAfinidad({
    required this.ranking,
    required this.preguntasRespondidas,
    required this.pocasRespuestas,
  });

  /// Ordenado de mayor a menor afinidad; los partidos sin preguntas en común, al final.
  final List<ResultadoPartido> ranking;
  final int preguntasRespondidas;

  /// El usuario ha respondido menos preguntas que [ConfigFiabilidad.minRespondidas].
  final bool pocasRespuestas;
}

class MotorAfinidad {
  const MotorAfinidad({this.config = const ConfigFiabilidad()});

  final ConfigFiabilidad config;

  /// Calcula la afinidad del usuario con cada partido de [partidoIds].
  ///
  /// [preguntaIds] fija el orden y el conjunto de preguntas. [posturas] se
  /// indexa como `[partidoId][preguntaId]`; una postura ausente se trata como
  /// "sin postura clara". Una pregunta sin respuesta en [respuestas] se trata
  /// como saltada.
  ResultadoAfinidad calcular({
    required List<String> preguntaIds,
    required List<String> partidoIds,
    required Map<String, Map<String, int?>> posturas,
    required Map<String, Respuesta> respuestas,
  }) {
    final respondidas = preguntaIds
        .where((q) => !(respuestas[q]?.saltada ?? true))
        .length;

    final resultados = [
      for (final partido in partidoIds)
        _calcularPartido(
          partido,
          preguntaIds,
          posturas[partido] ?? const {},
          respuestas,
          respondidas,
        ),
    ];

    resultados.sort((a, b) {
      if (a.afinidad == null || b.afinidad == null) {
        if (a.afinidad == b.afinidad) return a.partidoId.compareTo(b.partidoId);
        return a.afinidad == null ? 1 : -1;
      }
      final porAfinidad = b.afinidad!.compareTo(a.afinidad!);
      if (porAfinidad != 0) return porAfinidad;
      final porComunes = b.preguntasComunes.compareTo(a.preguntasComunes);
      if (porComunes != 0) return porComunes;
      return a.partidoId.compareTo(b.partidoId);
    });

    return ResultadoAfinidad(
      ranking: resultados,
      preguntasRespondidas: respondidas,
      pocasRespuestas: respondidas < config.minRespondidas,
    );
  }

  ResultadoPartido _calcularPartido(
    String partidoId,
    List<String> preguntaIds,
    Map<String, int?> posturasPartido,
    Map<String, Respuesta> respuestas,
    int respondidas,
  ) {
    var suma = 0.0;
    var pesoTotal = 0;
    var comunes = 0;
    final detalle = <DetallePregunta>[];

    for (final q in preguntaIds) {
      final r = respuestas[q] ?? const Respuesta.saltada();
      final p = posturasPartido[q];
      final peso = r.peso;

      if (r.saltada) {
        detalle.add(
          DetallePregunta(
            preguntaId: q,
            usuario: null,
            partido: p,
            peso: peso,
            exclusion: MotivoExclusion.saltada,
          ),
        );
      } else if (p == null) {
        detalle.add(
          DetallePregunta(
            preguntaId: q,
            usuario: r.valor,
            partido: null,
            peso: peso,
            exclusion: MotivoExclusion.sinPosturaClara,
          ),
        );
      } else {
        final c = coincidencia(r.valor!, p);
        suma += c * peso;
        pesoTotal += peso;
        comunes++;
        detalle.add(
          DetallePregunta(
            preguntaId: q,
            usuario: r.valor,
            partido: p,
            peso: peso,
            coincidencia: c,
          ),
        );
      }
    }

    return ResultadoPartido(
      partidoId: partidoId,
      afinidad: pesoTotal == 0 ? null : suma / pesoTotal,
      preguntasComunes: comunes,
      fiabilidad: _fiabilidad(comunes, respondidas),
      detalle: List.unmodifiable(detalle),
    );
  }

  Fiabilidad _fiabilidad(int comunes, int respondidas) {
    if (respondidas == 0 || comunes < config.minComunes) return Fiabilidad.baja;
    final ratio = comunes / respondidas;
    if (ratio < config.ratioBaja) return Fiabilidad.baja;
    if (ratio < config.ratioMedia) return Fiabilidad.media;
    return Fiabilidad.alta;
  }
}

/// Atajo para calcular directamente sobre una [Eleccion] y un subconjunto de partidos.
extension MotorAfinidadEleccion on MotorAfinidad {
  ResultadoAfinidad calcularEleccion(
    Eleccion eleccion,
    Map<String, Respuesta> respuestas, {
    Iterable<Partido>? partidos,
  }) {
    final indice = eleccion.posturasPorPartido;
    return calcular(
      preguntaIds: [for (final q in eleccion.preguntas) q.id],
      partidoIds: [for (final p in partidos ?? eleccion.partidos) p.id],
      posturas: {
        for (final e in indice.entries)
          e.key: {for (final p in e.value.entries) p.key: p.value.valor},
      },
      respuestas: respuestas,
    );
  }
}
