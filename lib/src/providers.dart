import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'data/eleccion_repository.dart';
import 'domain/eleccion.dart';
import 'domain/filtro_provincia.dart';

final eleccionRepositoryProvider = Provider<EleccionRepository>(
  (ref) => AssetEleccionRepository(),
);

final eleccionesDisponiblesProvider = FutureProvider<List<EleccionDisponible>>(
  (ref) => ref.watch(eleccionRepositoryProvider).disponibles(),
);

final eleccionProvider = FutureProvider.family<Eleccion, String>(
  (ref, id) => ref.watch(eleccionRepositoryProvider).cargar(id),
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
