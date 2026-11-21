// Afín · Pantalla de inicio: elección de convocatoria y provincia.
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../progreso.dart';
import '../providers.dart';

/// Bienvenida y selección de elección y provincia.
class InicioPage extends ConsumerStatefulWidget {
  const InicioPage({super.key});

  @override
  ConsumerState<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends ConsumerState<InicioPage> {
  String? _eleccionId;
  String? _codigoIne;

  @override
  void initState() {
    super.initState();
    final p = ref.read(progresoProvider);
    _eleccionId = p.eleccionId;
    _codigoIne = p.codigoIne;
  }

  void _empezar({required bool continuar}) {
    final notifier = ref.read(progresoProvider.notifier);
    notifier.elegir(_eleccionId!, _codigoIne!);
    if (!continuar) notifier.reiniciar();
    context.go('/cuestionario');
  }

  @override
  Widget build(BuildContext context) {
    final disponibles = ref.watch(eleccionesDisponiblesProvider);
    final progreso = ref.watch(progresoProvider);
    final texto = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Afín')),
      body: disponibles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('No se pudieron cargar los datos: $e')),
        data: (elecciones) {
          final eleccionId = _eleccionId ?? elecciones.first.id;
          final eleccion = ref.watch(eleccionProvider(eleccionId)).value;
          final puedeContinuar =
              progreso.empezado && progreso.eleccionId == eleccionId;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    '¿Con qué partido coincides más?',
                    style: texto.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Responde a una serie de afirmaciones y compara tus '
                    'respuestas con las posturas de los partidos que se '
                    'presentan en tu provincia. Cada postura enlaza a su '
                    'fuente: el programa electoral o una votación en el '
                    'Congreso.',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Es orientativo: no te dice a quién votar. Solo cubre el '
                    'Congreso, no el Senado. Tus respuestas se quedan en este '
                    'dispositivo.',
                    style: texto.bodySmall,
                  ),
                  const SizedBox(height: 24),
                  DropdownButtonFormField<String>(
                    key: const Key('eleccion'),
                    isExpanded: true,
                    initialValue: eleccionId,
                    decoration: const InputDecoration(labelText: 'Elección'),
                    items: [
                      for (final e in elecciones)
                        DropdownMenuItem(value: e.id, child: Text(e.nombre)),
                    ],
                    onChanged: (id) => setState(() {
                      _eleccionId = id;
                      _codigoIne = null;
                    }),
                  ),
                  const SizedBox(height: 16),
                  if (eleccion != null)
                    DropdownButtonFormField<String>(
                      key: const Key('provincia'),
                      isExpanded: true,
                      initialValue: _codigoIne,
                      decoration: const InputDecoration(labelText: 'Provincia'),
                      items: [
                        for (final c in [
                          ...eleccion.circunscripciones,
                        ]..sort((a, b) => a.nombre.compareTo(b.nombre)))
                          DropdownMenuItem(
                            value: c.codigoIne,
                            child: Text(c.nombre),
                          ),
                      ],
                      onChanged: (c) => setState(() {
                        _eleccionId = eleccionId;
                        _codigoIne = c;
                      }),
                    ),
                  if (_codigoIne != null) ...[
                    const SizedBox(height: 16),
                    _PartidosEnProvincia(eleccionId, _codigoIne!),
                    const SizedBox(height: 24),
                    if (puedeContinuar) ...[
                      FilledButton(
                        key: const Key('continuar'),
                        onPressed: () => _empezar(continuar: true),
                        child: const Text('Continuar donde lo dejé'),
                      ),
                      const SizedBox(height: 8),
                      OutlinedButton(
                        key: const Key('empezar'),
                        onPressed: () => _empezar(continuar: false),
                        child: const Text('Empezar de nuevo'),
                      ),
                    ] else
                      FilledButton(
                        key: const Key('empezar'),
                        onPressed: () => _empezar(continuar: false),
                        child: const Text('Empezar'),
                      ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _PartidosEnProvincia extends ConsumerWidget {
  const _PartidosEnProvincia(this.eleccionId, this.codigoIne);

  final String eleccionId;
  final String codigoIne;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final partidos = ref.watch(
      partidosEnProvinciaProvider(EleccionProvincia(eleccionId, codigoIne)),
    );
    return partidos.when(
      loading: () => const LinearProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (lista) => Text(
        '${lista.length} partidos se presentan en tu provincia: '
        '${lista.map((p) => p.siglas).join(', ')}.',
      ),
    );
  }
}
