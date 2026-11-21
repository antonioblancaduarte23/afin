// Afín · Pruebas de la lectura desde Firestore y de la caché local.
// Autor: Antonio Blanca Duarte

import 'dart:async';
import 'dart:convert';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/data/eleccion_repository.dart';
import 'package:afin/src/data/eleccion_repository_cache.dart';
import 'package:afin/src/data/formato_firestore.dart';
import 'package:afin/src/data/fuente_firestore.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';
import 'formato_firestore_test.dart' show json2023;

const _id = 'generales-2023-07-23';

/// Publica el JSON en un Firestore falso igual que lo haría el importador.
Future<FakeFirebaseFirestore> _publicado(String version) async {
  final db = FakeFirebaseFirestore();
  final docs = dividirEleccion(json2023(), version: version);
  final ref = db.collection(coleccionElecciones).doc(docs.id);
  await ref.set(docs.raiz);
  for (final e in docs.preguntas.entries) {
    await ref.collection(subcoleccionPreguntas).doc(e.key).set(e.value);
  }
  for (final e in docs.partidos.entries) {
    await ref.collection(subcoleccionPartidos).doc(e.key).set(e.value);
  }
  return db;
}

/// Fuente remota controlable: cuenta descargas y puede fallar o colgarse.
class FuenteFalsa implements FuenteRemotaElecciones {
  FuenteFalsa({this.publicada = 'v1'});

  String publicada;
  bool caida = false;
  bool colgada = false;
  int descargas = 0;

  Future<T> _responder<T>(T Function() valor) {
    if (colgada) return Completer<T>().future; // nunca responde
    if (caida) return Future.error(Exception('sin conexión'));
    return Future.value(valor());
  }

  @override
  Future<List<ResumenRemoto>> indice() => _responder(
    () => [ResumenRemoto(id: _id, nombre: 'Remota', version: publicada)],
  );

  @override
  Future<String> version(String id) => _responder(() => publicada);

  @override
  Future<Map<String, dynamic>> descargar(String id) => _responder(() {
    descargas++;
    return json2023();
  });
}

class RespaldoFalso implements EleccionRepository {
  int usos = 0;

  @override
  Future<List<EleccionDisponible>> disponibles() async {
    usos++;
    return [const EleccionDisponible(id: _id, nombre: 'Assets')];
  }

  @override
  Future<Eleccion> cargar(String id) async {
    usos++;
    return eleccion2023;
  }
}

void main() {
  group('FuenteFirestore', () {
    test('recompone la elección publicada y pasa la validación', () async {
      final fuente = FuenteFirestore(await _publicado('abc'));
      expect(await fuente.version(_id), 'abc');
      final indice = await fuente.indice();
      expect(indice.single.id, _id);
      expect(indice.single.version, 'abc');
      final eleccion = eleccionDesdeJson(await fuente.descargar(_id));
      expect(eleccion.partidos, hasLength(14));
      expect(eleccion.preguntas.map((q) => q.id).first, 'q01');
      expect(eleccion.posturas, hasLength(14 * 27));
    });

    test('una elección no publicada es un error', () async {
      final fuente = FuenteFirestore(FakeFirebaseFirestore());
      expect(fuente.version('nada'), throwsStateError);
      expect(fuente.descargar('nada'), throwsStateError);
    });
  });

  group('EleccionRepositoryConCache', () {
    late SharedPreferences prefs;
    late FuenteFalsa remota;
    late RespaldoFalso respaldo;

    EleccionRepositoryConCache repo() => EleccionRepositoryConCache(
      remota: remota,
      prefs: prefs,
      respaldo: respaldo,
      espera: const Duration(milliseconds: 50),
    );

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      prefs = await SharedPreferences.getInstance();
      remota = FuenteFalsa();
      respaldo = RespaldoFalso();
    });

    test('con conexión descarga y guarda copia local', () async {
      final e = await repo().cargar(_id);
      expect(e.partidos, hasLength(14));
      expect(remota.descargas, 1);
      expect(
        prefs.getString(EleccionRepositoryConCache.claveVersion(_id)),
        'v1',
      );
      expect(respaldo.usos, 0);
    });

    test('misma versión: no vuelve a descargar', () async {
      await repo().cargar(_id);
      await repo().cargar(_id); // otra ejecución de la app
      expect(remota.descargas, 1);
    });

    test('versión nueva publicada: descarga otra vez', () async {
      await repo().cargar(_id);
      remota.publicada = 'v2';
      await repo().cargar(_id);
      expect(remota.descargas, 2);
      expect(
        prefs.getString(EleccionRepositoryConCache.claveVersion(_id)),
        'v2',
      );
    });

    test('sin conexión usa la copia local', () async {
      await repo().cargar(_id);
      remota.caida = true;
      final e = await repo().cargar(_id);
      expect(e.partidos, hasLength(14));
      expect(respaldo.usos, 0);
    });

    test('Firestore colgado: tras la espera usa la copia local', () async {
      await repo().cargar(_id);
      remota.colgada = true;
      final e = await repo().cargar(_id);
      expect(e.partidos, hasLength(14));
      expect(respaldo.usos, 0);
    });

    test('sin conexión y sin copia: datos empaquetados', () async {
      remota.caida = true;
      await repo().cargar(_id);
      expect(respaldo.usos, 1);
    });

    test('datos remotos inválidos no pisan la copia local buena', () async {
      await repo().cargar(_id);
      final buena = prefs.getString(EleccionRepositoryConCache.claveJson(_id));
      remota.publicada = 'v2';
      final rota = FuenteRota();
      final e = await EleccionRepositoryConCache(
        remota: rota,
        prefs: prefs,
        respaldo: respaldo,
      ).cargar(_id);
      expect(e.partidos, hasLength(14));
      expect(prefs.getString(EleccionRepositoryConCache.claveJson(_id)), buena);
      expect(
        prefs.getString(EleccionRepositoryConCache.claveVersion(_id)),
        'v1',
      );
    });

    test('copia local corrupta: se ignora y se descarga', () async {
      SharedPreferences.setMockInitialValues({
        EleccionRepositoryConCache.claveJson(_id): '{roto',
        EleccionRepositoryConCache.claveVersion(_id): 'v1',
      });
      prefs = await SharedPreferences.getInstance();
      await repo().cargar(_id);
      expect(remota.descargas, 1);
    });

    test('índice: remoto, y sin conexión el último guardado', () async {
      expect((await repo().disponibles()).single.nombre, 'Remota');
      remota.caida = true;
      expect((await repo().disponibles()).single.nombre, 'Remota');
      expect(respaldo.usos, 0);
    });

    test('índice sin conexión ni copia: el de assets', () async {
      remota.caida = true;
      expect((await repo().disponibles()).single.nombre, 'Assets');
    });
  });
}

/// Publica una versión nueva cuyo contenido no supera la validación.
class FuenteRota extends FuenteFalsa {
  FuenteRota() : super(publicada: 'v2');

  @override
  Future<Map<String, dynamic>> descargar(String id) async =>
      jsonDecode(jsonEncode(json2023()..remove('posturas')))
          as Map<String, dynamic>;
}
