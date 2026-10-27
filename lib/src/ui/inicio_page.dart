import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';

/// Pantalla provisional: elige elección y provincia y lista los partidos que
/// se presentan en ella. Sirve para comprobar el filtro de punta a punta hasta
/// que estén los diseños de Figma.
class InicioPage extends ConsumerStatefulWidget {
  const InicioPage({super.key});

  @override
  ConsumerState<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends ConsumerState<InicioPage> {
  String? _eleccionId;
  String? _codigoIne;

  @override
  Widget build(BuildContext context) {
    final disponibles = ref.watch(eleccionesDisponiblesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Afín')),
      body: disponibles.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) =>
            Center(child: Text('No se pudieron cargar los datos: $e')),
        data: (elecciones) {
          final eleccionId = _eleccionId ?? elecciones.first.id;
          final eleccion = ref.watch(eleccionProvider(eleccionId)).value;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              DropdownButtonFormField<String>(
                key: const Key('eleccion'),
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
                  onChanged: (c) => setState(() => _codigoIne = c),
                ),
              const SizedBox(height: 24),
              if (_codigoIne != null)
                _PartidosEnProvincia(eleccionId, _codigoIne!),
            ],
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
      data: (lista) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${lista.length} partidos se presentan en tu provincia',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final p in lista)
            ListTile(title: Text(p.siglas), subtitle: Text(p.nombre)),
        ],
      ),
    );
  }
}
