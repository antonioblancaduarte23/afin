// Afín · Simulación que justifica los umbrales del aviso de fiabilidad.
// Autor: Antonio Blanca Duarte

/// Mide, con el motor real y los datos reales, cuánto se aleja el resultado
/// cuando se responden pocas preguntas o un partido tiene pocas posturas. Sus
/// cifras son las que cita `docs/fiabilidad.md`.
///
/// Uso:
///
/// ```sh
/// dart run tool/simular_fiabilidad.dart assets/elecciones/generales_2026.json
/// ```
///
/// Usuarios simulados (semilla fija, resultados reproducibles): la mitad
/// responde al azar y la otra mitad copia a un partido al azar con ruido de
/// ±1 punto, para que haya perfiles cercanos a algún partido.
library;

import 'dart:io';
import 'dart:math';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/domain/afinidad.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/domain/preguntas_descartadas.dart';

const _usuarios = 3000;
const _motor = MotorAfinidad();

void main(List<String> args) {
  if (args.isEmpty) {
    stderr.writeln(
      'Uso: dart run tool/simular_fiabilidad.dart <eleccion.json>',
    );
    exit(64);
  }
  final e = descartarPreguntasSinDiferencia(
    eleccionDesdeJsonString(File(args.first).readAsStringSync()),
  );
  final rnd = Random(29);
  final preguntas = [for (final q in e.preguntas) q.id];
  final posturas = e.posturasPorPartido;

  Map<String, Respuesta> usuario() {
    final copia = rnd.nextBool()
        ? posturas[e.partidos[rnd.nextInt(e.partidos.length)].id]
        : null;
    return {
      for (final q in preguntas)
        q: Respuesta(
          valor: switch (copia?[q]?.valor) {
            null => rnd.nextInt(5) - 2,
            final v => (v + rnd.nextInt(3) - 1).clamp(valorMin, valorMax),
          },
        ),
    };
  }

  stdout.writeln(
    '${e.nombre}: ${preguntas.length} preguntas, '
    '${e.partidos.length} partidos, $_usuarios usuarios simulados.\n',
  );

  // 1) Aviso global: responder solo k preguntas frente a responderlas todas.
  stdout.writeln('Respondidas | Mismo 1.º | Error medio | Error p90');
  for (final k in [3, 5, 8, 10, 12, 15, 20]) {
    var mismoPrimero = 0;
    final errores = <double>[];
    for (var i = 0; i < _usuarios; i++) {
      final r = usuario();
      final todas = _motor.calcularEleccion(e, r);
      final elegidas = (List.of(preguntas)..shuffle(rnd)).take(k).toSet();
      final pocas = _motor.calcularEleccion(e, {
        for (final q in elegidas) q: r[q]!,
      });
      if (todas.ranking.first.partidoId == pocas.ranking.first.partidoId) {
        mismoPrimero++;
      }
      final completo = {for (final p in todas.ranking) p.partidoId: p};
      for (final p in pocas.ranking) {
        if (p.afinidad == null) continue;
        errores.add((p.afinidad! - completo[p.partidoId]!.afinidad!).abs());
      }
    }
    stdout.writeln(
      '${_c(k)} | ${_pct(mismoPrimero / _usuarios)} | '
      '${_pts(_media(errores))} | ${_pts(_p90(errores))}',
    );
  }

  // 2) Fiabilidad por partido: afinidad calculada con n posturas del partido
  //    frente a la calculada con todas las que tiene.
  stdout.writeln(
    '\nEn común | Error medio | Error p90 | Una pregunta más mueve hasta',
  );
  for (final n in [4, 6, 8, 10, 12, 16]) {
    final errores = <double>[];
    for (var i = 0; i < _usuarios; i++) {
      final r = usuario();
      final partido = e.partidos[rnd.nextInt(e.partidos.length)].id;
      final conPostura = [
        for (final q in preguntas)
          if (posturas[partido]![q]!.valor != null) q,
      ];
      if (conPostura.length < n + 2) continue;
      double afinidad(Iterable<String> qs) => _motor
          .calcular(
            preguntaIds: qs.toList(),
            partidoIds: [partido],
            posturas: {
              partido: {for (final q in qs) q: posturas[partido]![q]!.valor},
            },
            respuestas: r,
          )
          .ranking
          .single
          .afinidad!;
      final sub = (List.of(conPostura)..shuffle(rnd)).take(n);
      errores.add((afinidad(sub) - afinidad(conPostura)).abs());
    }
    if (errores.isEmpty) continue;
    stdout.writeln(
      '${_c(n)} | ${_pts(_media(errores))} | ${_pts(_p90(errores))} | '
      '${_pts(1 / (n + 1))}',
    );
  }
}

double _media(List<double> x) => x.reduce((a, b) => a + b) / x.length;
double _p90(List<double> x) => (List.of(x)..sort())[(x.length * 0.9).floor()];
String _c(int n) => n.toString().padLeft(11);
String _pct(double x) => '${(x * 100).toStringAsFixed(0).padLeft(7)} %';
String _pts(double x) => '${(x * 100).toStringAsFixed(1).padLeft(7)} pts';
