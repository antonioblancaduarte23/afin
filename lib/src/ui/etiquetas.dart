// Afín · Textos y colores compartidos por las pantallas.
// Autor: Antonio Blanca Duarte

import 'package:flutter/material.dart';

import '../domain/afinidad.dart';
import '../domain/eleccion.dart';

/// Escala de 5 niveles tal como la ve el usuario, de -2 a +2.
const etiquetasUsuario = {
  2: 'Muy de acuerdo',
  1: 'De acuerdo',
  0: 'Neutral',
  -1: 'En desacuerdo',
  -2: 'Muy en desacuerdo',
};

const etiquetasPartido = {
  2: 'Muy a favor',
  1: 'A favor',
  0: 'Posición intermedia',
  -1: 'En contra',
  -2: 'Muy en contra',
};

String etiquetaRespuesta(int? valor) =>
    valor == null ? 'Saltada' : etiquetasUsuario[valor]!;

String etiquetaPostura(int? valor) =>
    valor == null ? 'Sin postura clara' : etiquetasPartido[valor]!;

String etiquetaFuente(TipoFuente t) => switch (t) {
  TipoFuente.programa => 'Programa electoral',
  TipoFuente.votacionCongreso => 'Votación en el Congreso',
  TipoFuente.sinFuente => 'Sin fuente',
};

String etiquetaFiabilidad(Fiabilidad f) => switch (f) {
  Fiabilidad.alta => 'Fiabilidad alta',
  Fiabilidad.media => 'Fiabilidad media',
  Fiabilidad.baja => 'Fiabilidad baja',
};

Color colorFiabilidad(Fiabilidad f, ColorScheme c) => switch (f) {
  Fiabilidad.alta => c.primary,
  Fiabilidad.media => c.tertiary,
  Fiabilidad.baja => c.error,
};
