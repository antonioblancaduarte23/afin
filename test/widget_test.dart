// Afín · Pruebas de las pantallas (recorrido completo).
// Autor: Antonio Blanca Duarte

import 'package:afin/src/domain/afinidad.dart';
import 'package:afin/src/progreso.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Progreso _todasMuyDeAcuerdo(String provincia) => Progreso(
  eleccionId: eleccion2023.id,
  codigoIne: provincia,
  indice: 25,
  respuestas: {
    for (final q in eleccion2023.preguntas) q.id: const Respuesta(valor: 2),
  },
);

void main() {
  group('Inicio', () {
    testWidgets('elegir Teruel muestra sus 5 partidos y permite empezar', (
      tester,
    ) async {
      await montarApp(tester);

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
        find.textContaining('5 partidos se presentan en tu provincia'),
        findsOneWidget,
      );
      expect(find.textContaining('Existe'), findsOneWidget);

      await tester.tap(find.byKey(const Key('empezar')));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 1 de 26'), findsOneWidget);
    });

    testWidgets('con progreso guardado ofrece continuar', (tester) async {
      await montarApp(
        tester,
        progreso: Progreso(
          eleccionId: eleccion2023.id,
          codigoIne: '28',
          indice: 4,
          respuestas: const {'q01': Respuesta(valor: 1)},
        ),
      );
      await tester.tap(find.byKey(const Key('continuar')));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 5 de 26'), findsOneWidget);
    });
  });

  group('Cuestionario', () {
    testWidgets('responder, volver, marcar importante y saltar', (
      tester,
    ) async {
      final prefs = await montarApp(
        tester,
        progreso: Progreso(eleccionId: eleccion2023.id, codigoIne: '28'),
      );
      await tester.tap(
        find.byKey(const Key('continuar')).hitTestable().evaluate().isEmpty
            ? find.byKey(const Key('empezar'))
            : find.byKey(const Key('continuar')),
      );
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 1 de 26'), findsOneWidget);

      // Marcar importante y responder: avanza a la siguiente.
      await tester.tap(find.byKey(const Key('importante')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('opcion_-1')));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 2 de 26'), findsOneWidget);

      // Saltar la segunda.
      await tester.tap(find.byKey(const Key('saltar')));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 3 de 26'), findsOneWidget);

      // Volver dos veces conserva la respuesta de la primera.
      await tester.tap(find.byKey(const Key('atras')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('atras')));
      await tester.pumpAndSettle();
      expect(find.text('Pregunta 1 de 26'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);

      final p = guardado(prefs);
      expect(p.indice, 0);
      expect(p.respuestas['q01']!.valor, -1);
      expect(p.respuestas['q01']!.importante, isTrue);
      expect(p.respuestas['q02']!.saltada, isTrue);
    });
  });

  group('Resultados y ficha', () {
    testWidgets('Barcelona: 7 partidos, CUP con fiabilidad baja', (
      tester,
    ) async {
      await montarApp(tester, progreso: _todasMuyDeAcuerdo('08'));
      await tester.tap(find.byKey(const Key('continuar')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resultados'));
      await tester.pumpAndSettle();

      expect(find.text('Tus resultados'), findsOneWidget);
      expect(find.byKey(const Key('aviso_pocas')), findsNothing);
      // La q23 del 23-J no diferencia (todos +1) y la app lo explica.
      expect(
        find.byKey(const Key('descartadas'), skipOffstage: false),
        findsOneWidget,
      );
      for (final id in ['psoe', 'pp', 'vox', 'sumar', 'erc', 'junts', 'cup']) {
        expect(find.byKey(Key('partido_$id')), findsOneWidget, reason: id);
      }
      expect(
        find.text('6 preguntas en común · Fiabilidad baja'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.byKey(const Key('partido_cup')),
        200,
      );
      await tester.tap(find.byKey(const Key('partido_cup')));
      await tester.pumpAndSettle();
      expect(find.text('CUP-PR'), findsOneWidget);
      expect(
        find.text("Candidatura d'Unitat Popular-Per la Ruptura"),
        findsOneWidget,
      );
      expect(
        find.text('Partido: Sin postura clara', skipOffstage: false),
        findsWidgets,
      );
      expect(find.byIcon(Icons.open_in_new), findsWidgets);
      // La CUP no tiene programa enlazable en el 23-J.
      expect(find.byKey(const Key('programa')), findsNothing);
      expect(find.textContaining('No publicó un programa'), findsOneWidget);
    });

    testWidgets('ficha del PSOE: enlace al programa y discrepancia', (
      tester,
    ) async {
      await montarApp(tester, progreso: _todasMuyDeAcuerdo('28'));
      await tester.tap(find.byKey(const Key('continuar')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resultados'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.byKey(const Key('partido_psoe')),
        200,
      );
      await tester.tap(find.byKey(const Key('partido_psoe')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('programa')), findsOneWidget);
      // PSOE tiene dos discrepancias en el 23-J (q02 y q14). La lista se
      // construye al desplazarse, así que se busca la segunda bajando.
      expect(find.byKey(const Key('discrepancia')), findsOneWidget);
      expect(find.textContaining('Cuenta el programa'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.textContaining('El programa 2023 (-1) contradice'),
        300,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.ancestor(
          of: find.textContaining('El programa 2023 (-1) contradice'),
          matching: find.byKey(const Key('discrepancia')),
        ),
        findsOneWidget,
      );
    });

    testWidgets('pocas respuestas muestran el aviso global', (tester) async {
      await montarApp(
        tester,
        progreso: Progreso(
          eleccionId: eleccion2023.id,
          codigoIne: '28',
          indice: 3,
          respuestas: const {
            'q01': Respuesta(valor: 2),
            'q02': Respuesta(valor: -2),
          },
        ),
      );
      await tester.tap(find.byKey(const Key('continuar')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Resultados'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aviso_pocas')), findsOneWidget);
    });
  });
}
