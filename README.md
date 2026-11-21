# Afín

Herramienta de orientación del voto para las elecciones al Congreso de los Diputados. El usuario elige elección y provincia, responde a unas 25 afirmaciones en una escala de 5 puntos y obtiene su afinidad con cada partido que se presenta en su circunscripción, con la fuente de cada postura.

Trabajo Fin de Grado. Elección de validación: generales del 23-J de 2023. Caso real: generales del 29-N de 2026.

## Stack

Flutter/Dart (Android y web), Riverpod, go_router, shared_preferences, Firebase (Cloud Firestore y Hosting), flutter_test. Diseño en Figma.

## Estructura

```
lib/
  main.dart
  src/
    domain/             Dart puro, sin Flutter ni Firebase
      eleccion.dart       modelo: elección, circunscripciones, partidos, preguntas, posturas
      afinidad.dart       motor de cálculo y aviso de fiabilidad
      filtro_provincia.dart
    data/
      eleccion_json.dart  lectura y validación del JSON de una elección
      eleccion_repository.dart  origen de datos (hoy assets; después Firestore)
    providers.dart      providers de Riverpod
    app.dart            MaterialApp + go_router
    progreso.dart       estado del usuario, guardado con shared_preferences
    ui/                 pantallas: inicio, cuestionario, resultados, ficha de partido
assets/elecciones/      un JSON por elección
test/                   pruebas unitarias y de widgets
docs/formato_json.md    formato del JSON por elección
docs/identidad_visual.md  logotipo, colores y tipografía
portal/                 portal web estático (inicio, qué ofrecemos, quiénes somos, contacto, descarga)
scripts/build_hosting.sh  junta portal y app web en build/hosting/ para Firebase Hosting
```

## Versiones

| Herramienta | Versión |
|---|---|
| Flutter | 3.47.8 (canal stable) |
| Dart | 3.13.7 (incluido en Flutter 3.47.8) |

`pubspec.yaml` exige Dart ≥ 3.13.7 y < 4.0, y Flutter ≥ 3.47.8. La CI usa exactamente Flutter 3.47.8. Con una versión anterior, `flutter pub get` falla; con una posterior dentro de Dart 3.x debería funcionar, aunque no está probado.

## Ejecutar en local

1. Instala Flutter 3.47.8 ([instrucciones](https://docs.flutter.dev/get-started/install); versiones anteriores en [archivo de versiones](https://docs.flutter.dev/release/archive)) y comprueba con `flutter --version` que muestra Flutter 3.47.8 y Dart 3.13.7.
2. Ejecuta `flutter doctor`. Para la web basta con Chrome. Para Android hace falta Android Studio con el SDK de Android y un emulador o un móvil con la depuración USB activada.
3. En la carpeta del repositorio:

```bash
flutter pub get            # descarga las dependencias
flutter test               # pruebas unitarias y de widgets
flutter run -d chrome      # abre la app en Chrome
flutter run                # abre la app en el emulador o móvil Android conectado
flutter build apk          # genera build/app/outputs/flutter-apk/app-release.apk
flutter build web          # genera la versión web en build/web
```

La CI de GitHub Actions ejecuta formato, análisis y pruebas en cada PR.

## Motor de afinidad

- Respuestas y posturas de -2 (muy en contra) a +2 (muy a favor).
- Coincidencia por pregunta: `1 - |usuario - partido| / 4`.
- Una pregunta marcada como importante pesa el doble.
- Se excluyen las preguntas saltadas y las posturas «sin postura clara» (`null`), que no equivalen a 0.
- Afinidad = media ponderada. Si no hay ninguna pregunta en común, la afinidad es `null` y el partido va al final del ranking.

Aviso de fiabilidad (umbrales en `ConfigFiabilidad`, pendientes de justificar en la memoria):

| Nivel | Condición |
|---|---|
| Baja | menos de 8 preguntas en común, o menos del 50 % de las respondidas |
| Media | entre el 50 % y el 75 % de las respondidas |
| Alta | 75 % o más |

Además, si el usuario responde menos de 10 preguntas se marca el resultado global como poco fiable.

## Datos

Cada elección es un JSON autocontenido (formato en [docs/formato_json.md](docs/formato_json.md)). El cargador valida la integridad: referencias, rango de valores, una postura por partido y pregunta, y fuente obligatoria para toda postura con valor. Un JSON que no pasa la validación no se carga.

## Estado

- [x] Esqueleto, motor de afinidad, modelo de datos y filtro por provincia, con pruebas.
- [ ] Firebase (Firestore + Hosting) e importador a Firestore: requiere crear el proyecto con la cuenta de Google del autor.
- [x] Pantallas: inicio (elección y provincia), cuestionario, resultados y ficha de partido, con progreso guardado en el dispositivo.
- [ ] Datos del 29-N de 2026.

## Portal web y Firebase Hosting

El portal es HTML, CSS y JavaScript sin dependencias ni paso de compilación. Se publica en la raíz del sitio y la app web en `/app/`:

```bash
scripts/build_hosting.sh --apk   # compila APK y web y prepara build/hosting/
firebase deploy --only hosting
```

Para verlo en local sin Firebase: `cd portal && python3 -m http.server`. El formulario de contacto guarda los mensajes en la colección `contactos` de Firestore; se activa al rellenar `portal/js/firebase-config.js`.
