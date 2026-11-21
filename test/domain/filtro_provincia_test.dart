// Afín · Pruebas del filtro por provincia.
// Autor: Antonio Blanca Duarte

import 'dart:io';

import 'package:afin/src/data/eleccion_json.dart';
import 'package:afin/src/domain/eleccion.dart';
import 'package:afin/src/domain/filtro_provincia.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Eleccion e2023;

  setUpAll(() {
    e2023 = eleccionDesdeJsonString(
      File('assets/elecciones/generales_2023.json').readAsStringSync(),
    );
  });

  List<String> ids(String codigoIne) => [
    for (final p in partidosEnProvincia(e2023, codigoIne)) p.id,
  ];

  test('Madrid: solo partidos de ámbito estatal', () {
    expect(ids('28'), ['psoe', 'pp', 'vox', 'sumar']);
  });

  test('Barcelona: añade ERC, Junts y CUP', () {
    expect(ids('08'), ['psoe', 'pp', 'vox', 'sumar', 'erc', 'junts', 'cup']);
  });

  test('Bizkaia: añade Bildu y PNV', () {
    expect(ids('48'), ['psoe', 'pp', 'vox', 'sumar', 'bildu', 'pnv']);
  });

  test('Navarra: Bildu y UPN, sin PNV', () {
    expect(ids('31'), ['psoe', 'pp', 'vox', 'sumar', 'bildu', 'upn']);
  });

  test('Santa Cruz de Tenerife: sin Vox (candidatura no proclamada)', () {
    expect(ids('38'), ['psoe', 'pp', 'sumar', 'cc', 'ncbc']);
    expect(ids('35'), contains('vox'));
  });

  test('Teruel: Existe', () {
    expect(ids('44'), ['psoe', 'pp', 'vox', 'sumar', 'existe']);
  });

  test('A Coruña: BNG', () {
    expect(ids('15'), ['psoe', 'pp', 'vox', 'sumar', 'bng']);
  });

  test(
    'todas las provincias tienen al menos los 3 partidos estatales comunes',
    () {
      for (final c in e2023.circunscripciones) {
        expect(
          ids(c.codigoIne),
          containsAll(['psoe', 'pp', 'sumar']),
          reason: c.nombre,
        );
      }
    },
  );

  test('un código mal formado falla en vez de devolver una lista vacía', () {
    expect(() => partidosEnProvincia(e2023, '8'), throwsArgumentError);
    expect(() => partidosEnProvincia(e2023, '53'), throwsArgumentError);
  });
}
