import 'dart:io';

import 'package:afin/src/app.dart';
import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/data/eleccion_repository.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RepoFichero implements EleccionRepository {
  final Eleccion e = eleccionDesdeJsonString(
    File('assets/elecciones/generales_2023.json').readAsStringSync(),
  );

  @override
  Future<List<EleccionDisponible>> disponibles() async => [
    EleccionDisponible(id: e.id, nombre: e.nombre),
  ];

  @override
  Future<Eleccion> cargar(String id) async => e;
}

void main() {
  testWidgets('elegir Teruel muestra sus 5 partidos', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          eleccionRepositoryProvider.overrideWithValue(_RepoFichero()),
        ],
        child: const AfinApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('provincia')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Teruel'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Teruel'));
    await tester.pumpAndSettle();

    expect(
      find.text('5 partidos se presentan en tu provincia'),
      findsOneWidget,
    );
    expect(find.text('Existe'), findsOneWidget);
    expect(find.text('ERC'), findsNothing);
  });
}
