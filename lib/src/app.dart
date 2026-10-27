import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'ui/inicio_page.dart';

final router = GoRouter(
  routes: [GoRoute(path: '/', builder: (context, state) => const InicioPage())],
);

class AfinApp extends StatelessWidget {
  const AfinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Afín',
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      routerConfig: router,
    );
  }
}
