// Afín · Punto de entrada: inicializa preferencias y Firebase y arranca la app.
// Autor: Antonio Blanca Duarte

/// Punto de entrada: prepara preferencias y Firebase y arranca la app.
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';
import 'src/app.dart';
import 'src/data/eleccion_repository.dart';
import 'src/data/eleccion_repository_cache.dart';
import 'src/data/fuente_firestore.dart';
import 'src/progreso.dart';
import 'src/providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        eleccionRepositoryProvider.overrideWithValue(await _repositorio(prefs)),
      ],
      child: const AfinApp(),
    ),
  );
}

/// Firestore con copia local si Firebase arranca; si no (sin configurar o
/// error de inicialización), solo los datos empaquetados.
Future<EleccionRepository> _repositorio(SharedPreferences prefs) async {
  final assets = AssetEleccionRepository();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return EleccionRepositoryConCache(
      remota: FuenteFirestore(FirebaseFirestore.instance),
      prefs: prefs,
      respaldo: assets,
    );
  } on Object catch (e) {
    debugPrint('Firebase no disponible, uso los datos empaquetados: $e');
    return assets;
  }
}
