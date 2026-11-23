// Afín · Utilidades comunes de las pruebas.
// Autor: Antonio Blanca Duarte

import 'dart:convert';
import 'dart:io';

import 'package:afin/src/app.dart';
import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/data/eleccion_repository.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/progreso.dart';
import 'package:afin/src/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final eleccion2023 = eleccionDesdeJsonString(
  File('assets/elecciones/generales_2023.json').readAsStringSync(),
);

/// Lee el JSON con dart:io: en las pruebas de widgets cargar assets reales
/// con rootBundle es lento y depende del bundle de pruebas.
class RepoFichero implements EleccionRepository {
  @override
  Future<List<EleccionDisponible>> disponibles() async => [
    EleccionDisponible(id: eleccion2023.id, nombre: eleccion2023.nombre),
  ];

  @override
  Future<Eleccion> cargar(String id) async => eleccion2023;
}

/// Monta la app con un progreso guardado inicial y devuelve las preferencias.
Future<SharedPreferences> montarApp(
  WidgetTester tester, {
  Progreso? progreso,
}) async {
  SharedPreferences.setMockInitialValues({
    if (progreso != null) ProgresoNotifier.clave: jsonEncode(progreso.toJson()),
  });
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        eleccionRepositoryProvider.overrideWithValue(RepoFichero()),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const AfinApp(),
    ),
  );
  await tester.pumpAndSettle();
  return prefs;
}

Progreso guardado(SharedPreferences prefs) => Progreso.fromJson(
  jsonDecode(prefs.getString(ProgresoNotifier.clave)!) as Map<String, dynamic>,
);
