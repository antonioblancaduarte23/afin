// Afín · Pruebas del guardado del progreso del usuario.
// Autor: Antonio Blanca Duarte

import 'package:afin/src/domain/afinidad.dart';
import 'package:afin/src/progreso.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _contenedor([
  Map<String, Object> valores = const {},
]) async {
  SharedPreferences.setMockInitialValues(valores);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  test('el progreso sobrevive a reiniciar la app', () async {
    final c1 = await _contenedor();
    c1.read(progresoProvider.notifier)
      ..elegir('e', '28')
      ..responder('q01', -2)
      ..marcarImportante('q01', true)
      ..saltar('q02')
      ..irA(2);

    final prefs = await SharedPreferences.getInstance();
    final c2 = await _contenedor({
      ProgresoNotifier.clave: prefs.getString(ProgresoNotifier.clave)!,
    });
    final p = c2.read(progresoProvider);
    expect(p.eleccionId, 'e');
    expect(p.codigoIne, '28');
    expect(p.indice, 2);
    expect(p.respuestas['q01']!.valor, -2);
    expect(p.respuestas['q01']!.importante, isTrue);
    expect(p.respuestas['q02']!.saltada, isTrue);
  });

  test('saltar conserva la marca de importante y responder también', () async {
    final c = await _contenedor();
    final n = c.read(progresoProvider.notifier)
      ..marcarImportante('q01', true)
      ..saltar('q01');
    expect(c.read(progresoProvider).respuestas['q01'], isA<Respuesta>());
    expect(c.read(progresoProvider).respuestas['q01']!.importante, isTrue);
    n.responder('q01', 1);
    expect(c.read(progresoProvider).respuestas['q01']!.importante, isTrue);
  });

  test('cambiar de provincia conserva respuestas; de elección, no', () async {
    final c = await _contenedor();
    final n = c.read(progresoProvider.notifier)
      ..elegir('e1', '28')
      ..responder('q01', 1)
      ..elegir('e1', '08');
    expect(c.read(progresoProvider).respuestas, hasLength(1));
    n.elegir('e2', '08');
    expect(c.read(progresoProvider).respuestas, isEmpty);
  });

  test('un progreso guardado corrupto no rompe la app', () async {
    final c = await _contenedor({ProgresoNotifier.clave: '{no es json'});
    expect(c.read(progresoProvider).configurado, isFalse);
  });
}
