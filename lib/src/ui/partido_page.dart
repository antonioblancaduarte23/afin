// Afín · Ficha de partido: comparación pregunta a pregunta con fuentes.
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../domain/afinidad.dart';
import '../domain/eleccion.dart';
import '../providers.dart';
import 'etiquetas.dart';

/// Ficha de un partido: afinidad, comparativa pregunta a pregunta y la fuente
/// de cada postura.
class PartidoPage extends ConsumerWidget {
  const PartidoPage({super.key, required this.partidoId});

  final String partidoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eleccion = ref.watch(eleccionActualProvider).value;
    final resultado = ref.watch(resultadoProvider).value;
    final partido = eleccion?.partidos
        .where((p) => p.id == partidoId)
        .firstOrNull;
    final rp = resultado?.ranking
        .where((r) => r.partidoId == partidoId)
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        title: Text(partido?.siglas ?? 'Partido'),
        leading: IconButton(
          tooltip: 'Volver a resultados',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/resultados'),
        ),
      ),
      body: eleccion == null || partido == null || rp == null
          ? const Center(child: Text('Partido no disponible'))
          : _Ficha(eleccion: eleccion, partido: partido, resultado: rp),
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha({
    required this.eleccion,
    required this.partido,
    required this.resultado,
  });

  final Eleccion eleccion;
  final Partido partido;
  final ResultadoPartido resultado;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;
    final posturas = eleccion.posturasPorPartido[partido.id] ?? const {};
    final preguntas = {for (final q in eleccion.preguntas) q.id: q};
    final pct = resultado.porcentaje;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(partido.nombre, style: texto.titleLarge),
            _EnlacePrograma(url: partido.programaUrl),
            const SizedBox(height: 8),
            Text(
              pct == null
                  ? 'Sin preguntas en común: no se puede calcular la afinidad.'
                  : 'Afinidad: $pct %',
              style: texto.headlineSmall,
            ),
            Text(
              '${resultado.preguntasComunes} preguntas en común · '
              '${etiquetaFiabilidad(resultado.fiabilidad)}',
              style: TextStyle(
                color: colorFiabilidad(resultado.fiabilidad, colores),
              ),
            ),
            if (resultado.fiabilidad != Fiabilidad.alta)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  'Este partido no tiene postura clara en muchas de las '
                  'preguntas que has respondido, así que su porcentaje se '
                  'apoya en pocas comparaciones.',
                  style: texto.bodySmall,
                ),
              ),
            const Divider(height: 32),
            for (final d in resultado.detalle)
              _Comparacion(
                pregunta: preguntas[d.preguntaId]!,
                detalle: d,
                postura: posturas[d.preguntaId],
              ),
          ],
        ),
      ),
    );
  }
}

class _Comparacion extends StatelessWidget {
  const _Comparacion({
    required this.pregunta,
    required this.detalle,
    required this.postura,
  });

  final Pregunta pregunta;
  final DetallePregunta detalle;
  final Postura? postura;

  @override
  Widget build(BuildContext context) {
    final texto = Theme.of(context).textTheme;
    final c = detalle.coincidencia;
    final url = postura?.url;

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(pregunta.texto, style: texto.titleSmall),
          const SizedBox(height: 4),
          Text(
            'Tú: ${etiquetaRespuesta(detalle.usuario)}'
            '${detalle.peso == 2 ? ' (importante)' : ''}',
          ),
          Text('Partido: ${etiquetaPostura(detalle.partido)}'),
          Text(switch (detalle.exclusion) {
            MotivoExclusion.saltada => 'No cuenta: pregunta saltada',
            MotivoExclusion.sinPosturaClara =>
              'No cuenta: el partido no tiene postura clara',
            null => 'Coincidencia: ${(c! * 100).round()} %',
          }, style: texto.bodySmall),
          if (postura != null && postura!.tipoFuente != TipoFuente.sinFuente)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (postura!.cita != null)
                    Text(
                      '«${postura!.cita}»',
                      style: texto.bodySmall?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  if (postura!.discrepancia != null)
                    _AvisoDiscrepancia(texto: postura!.discrepancia!),
                  if (url != null)
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () => launchUrl(Uri.parse(url)),
                      icon: const Icon(Icons.open_in_new, size: 16),
                      label: Text(etiquetaFuente(postura!.tipoFuente)),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Enlace al programa electoral completo del partido (anteproyecto, §4).
class _EnlacePrograma extends StatelessWidget {
  const _EnlacePrograma({required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    if (url == null) {
      return Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'No publicó un programa que se pueda enlazar: sus posturas salen '
          'de sus votaciones en el Congreso.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        key: const Key('programa'),
        style: TextButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: () => launchUrl(Uri.parse(url)),
        icon: const Icon(Icons.description_outlined, size: 18),
        label: const Text('Ver su programa electoral'),
      ),
    );
  }
}

/// Aviso de que el programa y el voto del partido en el Congreso se
/// contradicen. La postura que cuenta es la del programa (anteproyecto, §7).
class _AvisoDiscrepancia extends StatelessWidget {
  const _AvisoDiscrepancia({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    return Container(
      key: const Key('discrepancia'),
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: colores.tertiaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.compare_arrows,
            size: 18,
            color: colores.onTertiaryContainer,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Su programa y su voto en el Congreso no coinciden. Cuenta el '
              'programa. $texto',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: colores.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
