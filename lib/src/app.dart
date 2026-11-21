// Afín · Aplicación raíz: tema visual y rutas de navegación (go_router).
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/cuestionario_page.dart';
import 'ui/inicio_page.dart';
import 'ui/partido_page.dart';
import 'ui/resultados_page.dart';

GoRouter crearRouter() => GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const InicioPage()),
    GoRoute(
      path: '/cuestionario',
      builder: (context, state) => const CuestionarioPage(),
    ),
    GoRoute(
      path: '/resultados',
      builder: (context, state) => const ResultadosPage(),
    ),
    GoRoute(
      path: '/partido/:id',
      builder: (context, state) =>
          PartidoPage(partidoId: state.pathParameters['id']!),
    ),
  ],
);

class AfinApp extends StatefulWidget {
  const AfinApp({super.key});

  @override
  State<AfinApp> createState() => _AfinAppState();
}

class _AfinAppState extends State<AfinApp> {
  // Un router por instancia de la app, para que las pruebas no compartan estado.
  final _router = crearRouter();

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Afín',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      routerConfig: _router,
    );
  }
}
