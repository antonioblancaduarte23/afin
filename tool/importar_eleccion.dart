// Afín · Importador del JSON de una elección a Cloud Firestore.
// Autor: Antonio Blanca Duarte

/// Importa a Cloud Firestore el JSON de una elección.
///
/// Uso:
///
/// ```sh
/// # Solo valida y muestra qué se escribiría (no necesita credenciales):
/// dart run tool/importar_eleccion.dart assets/elecciones/generales_2023.json --simular
///
/// # Importa de verdad con la clave de la cuenta de servicio:
/// dart run tool/importar_eleccion.dart assets/elecciones/generales_2023.json \
///   --credenciales "/ruta/fuera/del/repo/clave.json"
/// ```
///
/// Pasos: valida el JSON con las mismas reglas que la app (si hay errores, no
/// escribe nada), calcula su versión (SHA-256 del fichero), lo trocea en
/// documentos y lo escribe en un único commit atómico: o se escribe todo, o
/// nada. La app ve la versión nueva y descarga los datos en el siguiente
/// arranque.
///
/// Usa la API REST de Firestore porque `cloud_firestore`
/// necesita Flutter y este script corre con `dart run`. La cuenta de servicio
/// se salta las reglas de seguridad: las reglas solo dejan leer a la app.
library;

import 'dart:convert';
import 'dart:io';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/data/formato_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import 'src/escritura_firestore.dart';

/// Límite de escrituras de un commit de Firestore.
const _maxEscrituras = 500;

Future<void> main(List<String> args) async {
  final simular = args.contains('--simular');
  String? opcion(String nombre) {
    final i = args.indexOf(nombre);
    return i >= 0 && i + 1 < args.length ? args[i + 1] : null;
  }

  final posicionales = <String>[];
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--credenciales' || args[i] == '--proyecto') {
      i++;
    } else if (!args[i].startsWith('--')) {
      posicionales.add(args[i]);
    }
  }
  if (posicionales.length != 1) {
    stderr.writeln(
      'Uso: dart run tool/importar_eleccion.dart <eleccion.json> '
      '[--simular] [--credenciales <clave.json>] [--proyecto <id>]',
    );
    exit(64);
  }

  final bytes = File(posicionales.single).readAsBytesSync();
  final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
  try {
    eleccionDesdeJson(json);
  } on FormatoEleccionException catch (e) {
    stderr.writeln(e);
    exit(65);
  }
  final version = sha256.convert(bytes).toString().substring(0, 16);
  final docs = dividirEleccion(json, version: version);
  stdout.writeln(
    'JSON válido: ${docs.id}, ${docs.preguntas.length} preguntas, '
    '${docs.partidos.length} partidos, versión $version '
    '(${docs.numeroDocumentos} documentos).',
  );
  if (simular) {
    final plan = planEscrituras(
      docs,
      base: 'projects/<proyecto>/databases/(default)/documents',
    );
    for (final w in plan) {
      stdout.writeln('  escribir ${(w['update']! as Map)['name']}');
    }
    stdout.writeln('Simulación: no se ha escrito nada.');
    return;
  }

  final rutaClave =
      opcion('--credenciales') ??
      Platform.environment['GOOGLE_APPLICATION_CREDENTIALS'];
  if (rutaClave == null) {
    stderr.writeln('Falta --credenciales <clave.json> (o --simular).');
    exit(64);
  }
  final clave = jsonDecode(File(rutaClave).readAsStringSync()) as Map;
  final proyecto = opcion('--proyecto') ?? clave['project_id'] as String;

  final cliente = await clientViaServiceAccount(
    ServiceAccountCredentials.fromJson(clave),
    ['https://www.googleapis.com/auth/datastore'],
  );
  try {
    final bd = 'projects/$proyecto/databases/(default)';
    final raiz = '$bd/documents/$coleccionElecciones/${docs.id}';
    final api = Uri.parse('https://firestore.googleapis.com/v1/');

    Future<Map<String, dynamic>> llamar(Future<http.Response> peticion) async {
      final r = await peticion;
      if (r.statusCode != 200) {
        throw ErrorFirestore(r.statusCode, r.body);
      }
      return jsonDecode(r.body) as Map<String, dynamic>;
    }

    Future<Set<String>> existentes(String sub) async {
      final ids = <String>{};
      String? pagina;
      do {
        final r = await llamar(
          cliente.get(
            api
                .resolve('$raiz/$sub')
                .replace(
                  queryParameters: {
                    'mask.fieldPaths': campoOrden,
                    'pageToken': ?pagina,
                  },
                ),
          ),
        );
        for (final d in (r['documents'] as List? ?? []).cast<Map>()) {
          ids.add((d['name'] as String).split('/').last);
        }
        pagina = r['nextPageToken'] as String?;
      } while (pagina != null);
      return ids;
    }

    final plan = planEscrituras(
      docs,
      base: '$bd/documents',
      preguntasExistentes: await existentes(subcoleccionPreguntas),
      partidosExistentes: await existentes(subcoleccionPartidos),
    );
    // Con menos de 500 escrituras (2023: 42) es un solo commit atómico. Si
    // algún día hay más, se trocea y la raíz (con la versión) va la última,
    // así la app nunca ve una versión nueva con datos a medias.
    for (var i = 0; i < plan.length; i += _maxEscrituras) {
      final tramo = plan.sublist(i, (i + _maxEscrituras).clamp(0, plan.length));
      await llamar(
        cliente.post(
          api.resolve('$bd/documents:commit'),
          headers: {'content-type': 'application/json'},
          body: jsonEncode({'writes': tramo}),
        ),
      );
    }
    final borrados = plan.where((w) => w.containsKey('delete')).length;
    stdout.writeln(
      'Importado en $proyecto: ${plan.length - borrados} documentos escritos, '
      '$borrados borrados.',
    );
  } on ErrorFirestore catch (e) {
    stderr.writeln('Firestore rechazó la importación: $e');
    exit(1);
  } finally {
    cliente.close();
  }
}

class ErrorFirestore implements Exception {
  ErrorFirestore(this.estado, this.cuerpo);

  final int estado;
  final String cuerpo;

  @override
  String toString() => 'HTTP $estado: $cuerpo';
}
