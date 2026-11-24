// Afín · Pantalla de resultados: ranking de afinidad con avisos de fiabilidad.
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/afinidad.dart';
import '../progreso.dart';
import '../providers.dart';
import 'etiquetas.dart';

/// Ranking de partidos de la provincia con su afinidad en barras.
class ResultadosPage extends ConsumerWidget {
  const ResultadosPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultado = ref.watch(resultadoProvider);
    final eleccion = ref.watch(eleccionActualProvider).value;
    final progreso = ref.watch(progresoProvider);
    final texto = Theme.of(context).textTheme;
    final colores = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tus resultados'),
        leading: IconButton(
          tooltip: 'Volver al cuestionario',
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/cuestionario'),
        ),
      ),
      body: resultado.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (r) {
          if (r == null || eleccion == null) {
            return Center(
              child: FilledButton(
                onPressed: () => context.go('/'),
                child: const Text('Elige elección y provincia'),
              ),
            );
          }
          final provincia = eleccion.circunscripciones
              .firstWhere((c) => c.codigoIne == progreso.codigoIne)
              .nombre;
          final partidos = {for (final p in eleccion.partidos) p.id: p};

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '${eleccion.nombre} · $provincia',
                    style: texto.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Has respondido ${r.preguntasRespondidas} de '
                    '${eleccion.preguntas.length} preguntas.',
                  ),
                  if (r.pocasRespuestas) ...[
                    const SizedBox(height: 12),
                    Card(
                      key: const Key('aviso_pocas'),
                      color: colores.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          'Has respondido pocas preguntas: el resultado es '
                          'poco fiable. Responde más para afinarlo.',
                          style: TextStyle(color: colores.onErrorContainer),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  for (final rp in r.ranking)
                    _FilaPartido(
                      siglas: partidos[rp.partidoId]!.siglas,
                      resultado: rp,
                      onTap: () => context.go('/partido/${rp.partidoId}'),
                    ),
                  const SizedBox(height: 16),
                  Text(
                    'La afinidad es la media de tu coincidencia con cada '
                    'postura (las preguntas importantes cuentan el doble). '
                    'No cuentan las preguntas que saltaste ni aquellas en las '
                    'que el partido no tiene una postura clara. Toca un '
                    'partido para ver la comparativa y las fuentes.',
                    style: texto.bodySmall,
                  ),
                  if (eleccion.preguntasDescartadas.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      key: const Key('descartadas'),
                      _textoDescartadas(eleccion.preguntasDescartadas.length),
                      style: texto.bodySmall,
                    ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      ref.read(progresoProvider.notifier).reiniciar();
                      context.go('/');
                    },
                    child: const Text('Empezar de nuevo'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FilaPartido extends StatelessWidget {
  const _FilaPartido({
    required this.siglas,
    required this.resultado,
    required this.onTap,
  });

  final String siglas;
  final ResultadoPartido resultado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colores = Theme.of(context).colorScheme;
    final texto = Theme.of(context).textTheme;
    final pct = resultado.porcentaje;

    return InkWell(
      key: Key('partido_${resultado.partidoId}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(siglas, style: texto.titleMedium)),
                Text(pct == null ? '—' : '$pct %', style: texto.titleMedium),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: resultado.afinidad ?? 0,
                minHeight: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${resultado.preguntasComunes} preguntas en común · '
              '${etiquetaFiabilidad(resultado.fiabilidad)}',
              style: texto.bodySmall?.copyWith(
                color: resultado.fiabilidad == Fiabilidad.alta
                    ? null
                    : colorFiabilidad(resultado.fiabilidad, colores),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _textoDescartadas(int n) => n == 1
    ? 'Se ha quitado 1 afirmación del cuestionario porque todos los '
          'partidos con postura opinaban exactamente lo mismo, así que no '
          'ayudaba a diferenciarlos.'
    : 'Se han quitado $n afirmaciones del cuestionario porque todos los '
          'partidos con postura opinaban exactamente lo mismo, así que no '
          'ayudaban a diferenciarlos.';
