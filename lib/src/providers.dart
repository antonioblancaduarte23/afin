// Afín · Proveedores de Riverpod que conectan datos, motor y pantallas.
// Autor: Antonio Blanca Duarte

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/eleccion_repository.dart';
import 'domain/afinidad.dart';
import 'domain/eleccion.dart';
import 'domain/filtro_provincia.dart';
import 'domain/preguntas_descartadas.dart';
import 'progreso.dart';

final eleccionRepositoryProvider = Provider<EleccionRepository>(
  (ref) => AssetEleccionRepository(),
);

final eleccionesDisponiblesProvider = FutureProvider<List<EleccionDisponible>>(
  (ref) => ref.watch(eleccionRepositoryProvider).disponibles(),
);

/// Elección lista para el cuestionario: se descartan las preguntas en las que
/// todos los partidos coinciden (anteproyecto, §7). El fichero y Firestore
/// conservan todas, para que la decisión quede documentada.
final eleccionProvider = FutureProvider.family<Eleccion, String>(
  (ref, id) async => descartarPreguntasSinDiferencia(
    await ref.watch(eleccionRepositoryProvider).cargar(id),
  ),
);

/// Partidos de la elección [EleccionProvincia.eleccionId] que se presentan en
/// la provincia [EleccionProvincia.codigoIne].
final partidosEnProvinciaProvider =
    FutureProvider.family<List<Partido>, EleccionProvincia>((ref, arg) async {
      final eleccion = await ref.watch(eleccionProvider(arg.eleccionId).future);
      return partidosEnProvincia(eleccion, arg.codigoIne);
    });

class EleccionProvincia {
  const EleccionProvincia(this.eleccionId, this.codigoIne);

  final String eleccionId;
  final String codigoIne;

  @override
  bool operator ==(Object other) =>
      other is EleccionProvincia &&
      other.eleccionId == eleccionId &&
      other.codigoIne == codigoIne;

  @override
  int get hashCode => Object.hash(eleccionId, codigoIne);
}

/// Elección elegida por el usuario, o `null` si aún no ha elegido.
final eleccionActualProvider = FutureProvider<Eleccion?>((ref) async {
  final id = ref.watch(progresoProvider.select((p) => p.eleccionId));
  if (id == null) return null;
  return ref.watch(eleccionProvider(id).future);
});

/// Resultado del motor para la elección, la provincia y las respuestas
/// actuales. Se recalcula al cambiar cualquiera de ellas.
final resultadoProvider = FutureProvider<ResultadoAfinidad?>((ref) async {
  final progreso = ref.watch(progresoProvider);
  final eleccion = await ref.watch(eleccionActualProvider.future);
  if (eleccion == null || progreso.codigoIne == null) return null;
  return const MotorAfinidad().calcularEleccion(
    eleccion,
    progreso.respuestas,
    partidos: partidosEnProvincia(eleccion, progreso.codigoIne!),
  );
});
