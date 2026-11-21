// Afín · Pantalla del cuestionario: una pregunta cada vez.
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/eleccion.dart';
import '../progreso.dart';
import '../providers.dart';
import 'etiquetas.dart';

/// Afirmaciones de una en una, con barra de progreso, escala de 5 niveles,
/// opción de saltar, marca de importante y navegación adelante/atrás. Cada
/// cambio se guarda en el dispositivo al momento.
class CuestionarioPage extends ConsumerWidget {
  const CuestionarioPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eleccion = ref.watch(eleccionActualProvider);
    return eleccion.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: Center(child: Text('$e'))),
      data: (e) => e == null ? const _SinEleccion() : _Cuestionario(e),
    );
  }
}

class _SinEleccion extends StatelessWidget {
  const _SinEleccion();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: Center(
      child: FilledButton(
        onPressed: () => context.go('/'),
        child: const Text('Elige elección y provincia'),
      ),
    ),
  );
}

class _Cuestionario extends ConsumerWidget {
  const _Cuestionario(this.eleccion);

  final Eleccion eleccion;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progreso = ref.watch(progresoProvider);
    final notifier = ref.read(progresoProvider.notifier);
    final preguntas = eleccion.preguntas;
    final total = preguntas.length;
    final i = progreso.indice.clamp(0, total - 1);
    final pregunta = preguntas[i];
    final respuesta = progreso.respuestas[pregunta.id];
    final bloque = eleccion.bloques
        .firstWhere((b) => b.id == pregunta.bloqueId)
        .nombre;
    final esUltima = i == total - 1;
    final texto = Theme.of(context).textTheme;

    void avanzar() {
      if (esUltima) {
        context.go('/resultados');
      } else {
        notifier.irA(i + 1);
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('Pregunta ${i + 1} de $total'),
        leading: IconButton(
          tooltip: 'Inicio',
          icon: const Icon(Icons.home_outlined),
          onPressed: () => context.go('/'),
        ),
        actions: [
          TextButton(
            onPressed: () => context.go('/resultados'),
            child: const Text('Resultados'),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(value: (i + 1) / total),
        ),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(bloque.toUpperCase(), style: texto.labelLarge),
              const SizedBox(height: 8),
              Text(
                pregunta.texto,
                key: const Key('texto_pregunta'),
                style: texto.titleLarge,
              ),
              const SizedBox(height: 8),
              CheckboxListTile(
                key: const Key('importante'),
                contentPadding: EdgeInsets.zero,
                value: respuesta?.importante ?? false,
                onChanged: (v) =>
                    notifier.marcarImportante(pregunta.id, v ?? false),
                title: const Text('Este tema es importante para mí'),
                subtitle: const Text('Cuenta el doble en el resultado'),
              ),
              const SizedBox(height: 16),
              for (final valor in etiquetasUsuario.keys)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Opcion(
                    key: Key('opcion_$valor'),
                    etiqueta: etiquetasUsuario[valor]!,
                    seleccionada: respuesta?.valor == valor,
                    onTap: () {
                      notifier.responder(pregunta.id, valor);
                      avanzar();
                    },
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  TextButton.icon(
                    key: const Key('atras'),
                    onPressed: i == 0 ? null : () => notifier.irA(i - 1),
                    icon: const Icon(Icons.arrow_back),
                    label: const Text('Atrás'),
                  ),
                  const Spacer(),
                  TextButton(
                    key: const Key('saltar'),
                    onPressed: () {
                      notifier.saltar(pregunta.id);
                      avanzar();
                    },
                    child: const Text('Saltar'),
                  ),
                  if (respuesta?.valor != null) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      key: const Key('siguiente'),
                      onPressed: avanzar,
                      child: Text(esUltima ? 'Ver resultados' : 'Siguiente'),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Opcion extends StatelessWidget {
  const _Opcion({
    super.key,
    required this.etiqueta,
    required this.seleccionada,
    required this.onTap,
  });

  final String etiqueta;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final estilo = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
      alignment: Alignment.centerLeft,
    );
    return seleccionada
        ? FilledButton.tonalIcon(
            style: estilo,
            onPressed: onTap,
            icon: const Icon(Icons.check),
            label: Text(etiqueta),
          )
        : OutlinedButton(
            style: estilo,
            onPressed: onTap,
            child: Text(etiqueta),
          );
  }
}
