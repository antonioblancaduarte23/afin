// Afín · Estado del cuestionario del usuario y su guardado en el dispositivo.
// Autor: Antonio Blanca Duarte

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'domain/afinidad.dart';

/// Se sobrescribe en `main` con la instancia ya cargada, para que el
/// progreso esté disponible de forma síncrona desde el primer frame.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Sobrescribir en main()'),
);

/// Estado del usuario: elección y provincia elegidas, respuestas y la
/// pregunta en la que se quedó. Solo se guarda en el dispositivo.
class Progreso {
  const Progreso({
    this.eleccionId,
    this.codigoIne,
    this.respuestas = const {},
    this.indice = 0,
  });

  final String? eleccionId;
  final String? codigoIne;

  /// Por id de pregunta. Una pregunta ausente aún no se ha visto; una
  /// [Respuesta] con `valor == null` se ha saltado. El motor trata ambas igual.
  final Map<String, Respuesta> respuestas;

  /// Pregunta actual del cuestionario (0..n-1).
  final int indice;

  bool get configurado => eleccionId != null && codigoIne != null;

  bool get empezado => respuestas.isNotEmpty || indice > 0;

  Progreso copyWith({
    String? eleccionId,
    String? codigoIne,
    Map<String, Respuesta>? respuestas,
    int? indice,
  }) => Progreso(
    eleccionId: eleccionId ?? this.eleccionId,
    codigoIne: codigoIne ?? this.codigoIne,
    respuestas: respuestas ?? this.respuestas,
    indice: indice ?? this.indice,
  );

  Map<String, dynamic> toJson() => {
    'eleccion': eleccionId,
    'provincia': codigoIne,
    'indice': indice,
    'respuestas': {
      for (final e in respuestas.entries)
        e.key: {'v': e.value.valor, 'i': e.value.importante},
    },
  };

  static Progreso fromJson(Map<String, dynamic> j) => Progreso(
    eleccionId: j['eleccion'] as String?,
    codigoIne: j['provincia'] as String?,
    indice: (j['indice'] as int?) ?? 0,
    respuestas: {
      for (final e in ((j['respuestas'] as Map?) ?? {}).entries)
        e.key as String: Respuesta(
          valor: (e.value as Map)['v'] as int?,
          importante: (e.value as Map)['i'] == true,
        ),
    },
  );
}

class ProgresoNotifier extends Notifier<Progreso> {
  static const clave = 'afin.progreso.v1';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  Progreso build() {
    final guardado = _prefs.getString(clave);
    if (guardado == null) return const Progreso();
    try {
      return Progreso.fromJson(jsonDecode(guardado) as Map<String, dynamic>);
    } on Object {
      // Un progreso corrupto no debe impedir usar la app.
      return const Progreso();
    }
  }

  void _guardar(Progreso p) {
    state = p;
    _prefs.setString(clave, jsonEncode(p.toJson()));
  }

  /// Cambiar de elección borra las respuestas (las preguntas son otras).
  /// Cambiar solo de provincia las conserva.
  void elegir(String eleccionId, String codigoIne) {
    if (eleccionId != state.eleccionId) {
      _guardar(Progreso(eleccionId: eleccionId, codigoIne: codigoIne));
    } else {
      _guardar(state.copyWith(codigoIne: codigoIne));
    }
  }

  void responder(String preguntaId, int valor) {
    final previa = state.respuestas[preguntaId];
    _guardar(
      state.copyWith(
        respuestas: {
          ...state.respuestas,
          preguntaId: Respuesta(
            valor: valor,
            importante: previa?.importante ?? false,
          ),
        },
      ),
    );
  }

  void saltar(String preguntaId) {
    final previa = state.respuestas[preguntaId];
    _guardar(
      state.copyWith(
        respuestas: {
          ...state.respuestas,
          preguntaId: Respuesta(importante: previa?.importante ?? false),
        },
      ),
    );
  }

  void marcarImportante(String preguntaId, bool importante) {
    final previa = state.respuestas[preguntaId];
    _guardar(
      state.copyWith(
        respuestas: {
          ...state.respuestas,
          preguntaId: Respuesta(valor: previa?.valor, importante: importante),
        },
      ),
    );
  }

  void irA(int indice) => _guardar(state.copyWith(indice: indice));

  /// Borra las respuestas, pero conserva elección y provincia.
  void reiniciar() => _guardar(
    Progreso(eleccionId: state.eleccionId, codigoIne: state.codigoIne),
  );
}

final progresoProvider = NotifierProvider<ProgresoNotifier, Progreso>(
  ProgresoNotifier.new,
);
