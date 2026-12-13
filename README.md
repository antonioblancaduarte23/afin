# Afín

Herramienta de orientación del voto para las elecciones al Congreso de los Diputados. El usuario elige elección y provincia, responde a unas 27 afirmaciones (26 en el 23-J, tras descartar una que no diferencia) en una escala de 5 puntos (puede saltar las que quiera y marcar las que le importan más) y obtiene su afinidad con cada partido que se presenta en su circunscripción, con la fuente de cada postura y un aviso de fiabilidad. No requiere registro.

Proyecto Integrado del ciclo de Desarrollo de Aplicaciones Multiplataforma (DAM), IES Portada Alta. Caso real: elecciones generales del 29-N de 2026. Elección de ejemplo y validación: generales del 23-J de 2023.

## Para el tribunal

| Qué | Dónde |
|---|---|
| App web (sin instalar nada) | https://afin-c5da7.web.app/app/ |
| APK para Android (1.0.0) | https://afin-c5da7.web.app/descarga.html ([descarga directa](https://afin-c5da7.web.app/descargas/afin.apk), SHA-256 en `afin.apk.sha256`) |
| Portal web del proyecto | https://afin-c5da7.web.app |
| Manual del proyecto y manual de usuario | [docs/entrega/manuales/](docs/entrega/manuales/) (PDF y Word) |
| Presentación de la defensa | [docs/entrega/presentacion/](docs/entrega/presentacion/) |
| Diagramas (arquitectura, modelo de datos, navegación, Gantt) | [docs/entrega/diagramas/](docs/entrega/diagramas/) |
| Capturas de la app y del portal | [docs/entrega/capturas/](docs/entrega/capturas/) |
| Diseño en Figma | https://www.figma.com/design/ACZZcef1t2gEfY4qTBxPtv (pantallas exportadas en [docs/entrega/capturas/figma/](docs/entrega/capturas/figma/)) |
| Datos de trabajo (revisión de posturas, votaciones) | [docs/datos/](docs/datos/) |

El índice completo de la documentación está en [docs/entrega/README.md](docs/entrega/README.md).

## Estado

Todas las partes del anteproyecto están hechas: motor de afinidad con pruebas, pantallas, datos del 23-J y del 29-N, Firebase (Firestore + Hosting) con importador JSON → Firestore, portal web, APK, diseño en Figma, manuales y presentación.

| Elección | Partidos | Preguntas | Posturas con fuente |
|---|---|---|---|
| 23-J 2023 (ejemplo y validación) | 14 | 27 (26 tras descartar la q23) | 231 / 378 |
| 29-N 2026 (caso real) | 13 | 27 | 247 / 351 |

La app lee las elecciones de Firestore y guarda una copia local por versión; si no hay conexión ni copia, usa los JSON empaquetados en `assets/elecciones/`. El APK publicado está firmado con el certificado de depuración (la firma de publicación queda como mejora futura).

## Stack

Flutter/Dart (Android y web), Riverpod, go_router, shared_preferences, Firebase (Cloud Firestore y Hosting), flutter_test. Diseño en Figma. Control de versiones con Git/GitHub. iOS queda como mejora futura.

## Versiones

| Herramienta | Versión |
|---|---|
| Flutter | 3.47.8 (canal stable) |
| Dart | 3.13.7 (incluido en Flutter 3.47.8) |

`pubspec.yaml` exige Dart ≥ 3.13.7 y < 4.0, y Flutter ≥ 3.47.8. La CI usa exactamente Flutter 3.47.8. Con una versión anterior, `flutter pub get` falla; con una posterior dentro de Dart 3.x debería funcionar, aunque no está probado.

## Instalar y ejecutar

1. Instala Flutter 3.47.8 ([instrucciones](https://docs.flutter.dev/get-started/install); versiones anteriores en el [archivo de versiones](https://docs.flutter.dev/release/archive)) y comprueba con `flutter --version` que muestra Flutter 3.47.8 y Dart 3.13.7.
2. Ejecuta `flutter doctor`. Para la web basta con Chrome. Para Android hace falta Android Studio con el SDK de Android y un emulador o un móvil con la depuración USB activada.
3. En la carpeta del repositorio:

```bash
flutter pub get            # descarga las dependencias
flutter run -d chrome      # abre la app en Chrome
flutter run                # abre la app en el emulador o móvil Android conectado
flutter build apk          # genera build/app/outputs/flutter-apk/app-release.apk
flutter build web          # genera la versión web en build/web
```

No hace falta configurar nada más: la app se conecta al proyecto de Firebase público (`lib/firebase_options.dart`) y, si no puede, usa los datos empaquetados.

## Pruebas

```bash
flutter test                                    # todas las pruebas
flutter test test/domain/afinidad_test.dart     # solo el motor de afinidad
dart format --output=none --set-exit-if-changed lib test
flutter analyze
```

| Fichero | Qué prueba |
|---|---|
| `test/domain/afinidad_test.dart` | motor de afinidad y niveles de fiabilidad |
| `test/domain/filtro_provincia_test.dart` | partidos que se presentan en cada provincia |
| `test/domain/preguntas_descartadas_test.dart` | descarte de las afirmaciones en las que todos los partidos coinciden |
| `test/data/eleccion_json_test.dart` | lectura y validación del JSON, incluidos los dos ficheros reales |
| `test/progreso_test.dart` | guardado y recuperación del progreso del usuario |
| `test/widget_test.dart` | pantallas: inicio, cuestionario (saltar, importante), resultados, ficha y aviso global |

La CI de GitHub Actions (`.github/workflows/ci.yml`) ejecuta formato, análisis y pruebas en cada push a `main` y en cada PR.

## Estructura del repositorio

```
lib/
  main.dart               arranque: shared_preferences + ProviderScope
  src/
    domain/               Dart puro, sin Flutter ni Firebase
      eleccion.dart         modelo: elección, circunscripciones, partidos, preguntas, posturas
      afinidad.dart         motor de cálculo y aviso de fiabilidad
      filtro_provincia.dart partidos que se presentan en una provincia
      preguntas_descartadas.dart  descarte de afirmaciones que no diferencian
    data/
      eleccion_json.dart    lectura y validación del JSON de una elección
      eleccion_repository.dart  origen de datos desde los assets
      eleccion_repository_cache.dart  Firestore → copia local por versión → assets
      fuente_firestore.dart, formato_firestore.dart  lectura y formato en Firestore
    providers.dart        providers de Riverpod
    progreso.dart         estado del usuario, guardado con shared_preferences
    app.dart              MaterialApp + rutas de go_router
    ui/                   pantallas: inicio, cuestionario, resultados, ficha de partido
assets/elecciones/
  generales_2023.json     23-J 2023 (ejemplo)
  generales_2026.json     29-N 2026
test/                     pruebas unitarias y de widgets
docs/
  entrega/                manuales, presentación, diagramas y capturas (ver su README)
  datos/                  datos de trabajo: revisión de posturas y votaciones clave
  firebase.md             puesta en marcha de Firebase e importación
  formato_json.md         formato del JSON por elección
  fiabilidad.md           umbrales del aviso de fiabilidad y su justificación
  identidad_visual.md     logotipo, colores y tipografía
portal/                   portal web estático
tool/importar_eleccion.dart  importador JSON → Firestore (cuenta de servicio, nunca en el repo)
tool/simular_fiabilidad.dart  simulación que respalda los umbrales de fiabilidad
scripts/build_hosting.sh  junta portal y app web en build/hosting/ para Firebase Hosting
android/, web/            proyectos de plataforma generados por Flutter
```

## Motor de afinidad

- Respuestas y posturas de -2 (muy en contra) a +2 (muy a favor).
- Coincidencia por pregunta: `1 - |usuario - partido| / 4`, entre 0 y 1.
- Una pregunta marcada como importante pesa el doble.
- Se excluyen las preguntas saltadas y las posturas «sin postura clara» (`null`), que no equivalen a 0.
- Afinidad = media ponderada de las coincidencias incluidas. Si no hay ninguna pregunta en común, la afinidad es `null` y el partido va al final del ranking.

Aviso de fiabilidad por partido (umbrales en `ConfigFiabilidad`, `lib/src/domain/afinidad.dart`):

| Nivel | Condición |
|---|---|
| Baja | menos de 8 preguntas en común, o menos del 50 % de las respondidas |
| Media | entre el 50 % y el 75 % de las respondidas |
| Alta | 75 % o más |

Además, si el usuario responde menos de 10 preguntas, el resultado global se marca como poco fiable. La justificación de estas cifras, con una simulación sobre los datos reales, está en [docs/fiabilidad.md](docs/fiabilidad.md).

## Datos y metodología

Cada elección es un JSON autocontenido (formato en [docs/formato_json.md](docs/formato_json.md)) que incluye su propia metodología en la clave `metodologia`. El cargador valida la integridad: ids únicos, referencias, rango de valores, una postura por partido y pregunta, y fuente obligatoria para toda postura con valor. Un JSON que no pasa la validación no se carga.

**Partidos.** Los que tuvieron diputados en la legislatura anterior (incluido el Grupo Mixto) y concurren a la elección, o sus sucesores directos. Las candidaturas salen del BOE. Los excluidos y el motivo de cada exclusión constan en la clave `excluidos` del JSON.

**Posturas.** Por orden de prioridad:

1. Programa electoral de la elección, con cita literal y página del PDF. En el 29-N, todas las citas se comprobaron automáticamente contra el texto del PDF.
2. Si el programa no se pronuncia, voto mayoritario de los diputados del partido en el Pleno del Congreso de la legislatura anterior (datos abiertos de congreso.es), con un valor máximo de ±1. La abstención o el voto dividido cuentan como sin postura.
3. Si no hay ninguna de las dos, la postura queda como «sin postura clara» y no entra en el cálculo.

Si programa y voto se contradicen, prevalece el programa, la contradicción se anota en el campo `discrepancia` y la ficha del partido la muestra. La ficha enlaza también al programa completo (`programa_url`); en el 23-J, CC y la CUP no tienen programa enlazable y sus posturas salen solo de votaciones.

**Afirmaciones que no diferencian.** El anteproyecto descarta las afirmaciones en las que todos los partidos coinciden. La app lo aplica sola al cargar cada elección (`preguntas_descartadas.dart`): se quita una pregunta si todos los partidos con postura clara tienen exactamente el mismo valor, o si menos de dos tienen postura. Coincidir solo en la dirección (+1 frente a +2) no basta para quitarla, porque esa diferencia ya separa 25 puntos en la coincidencia. Con los datos actuales se descarta la q23 del 23-J (tres partidos, todos +1) y ninguna del 29-N. Los ficheros conservan las 27 para que la decisión quede documentada.

Coaliciones nuevas: Unidad del Pueblo Canario (UPC: NC-BC, Podemos, IU y Sumar) entra en el 29-N porque integra a partidos con diputados en la XV. Como no tuvo grupo propio, su voto se toma de sus socios con escaño (diputados de Podemos y Grupo Sumar) y solo cuando coinciden. Teruel Existe no entra en el 29-N: no tuvo diputados en la XV (sí en la XIV, por eso está en el 23-J).

Codificación: ±2 compromiso explícito; ±1 apoyo o rechazo parcial, condicionado o implícito; 0 posición intermedia explícita; `null` no se pronuncia o es ambiguo.

| Elección | Partidos | Posturas con fuente | De programa | De votaciones |
|---|---|---|---|---|
| 23-J 2023 | 14 | 231 / 378 | 171 (programas 2023) | 60 (XIV legislatura) |
| 29-N 2026 | 13 | 247 / 351 | 210 (programas 2026) | 37 (XV legislatura) |

Las 27 preguntas son las mismas en las dos elecciones salvo la q19 (regularización de inmigrantes), que en el 29-N se reformuló porque la regularización extraordinaria ya se aprobó en 2026.

Cobertura baja: con 27 preguntas, los partidos con pocas posturas con fuente tendrán a menudo fiabilidad baja. En el 29-N son CC (10), EAJ-PNV (14) y Junts (16); en el 23-J, CUP-PR (6) y CC (10).

## Portal web y Firebase Hosting

El portal es HTML, CSS y JavaScript sin dependencias ni paso de compilación. Para verlo en local:

```bash
cd portal && python3 -m http.server
```

Está publicado en https://afin-c5da7.web.app, con la app web en `/app/` y el APK en `/descargas/`:

```bash
scripts/build_hosting.sh --apk   # compila APK y web y prepara build/hosting/
firebase deploy --only hosting
```

El formulario de contacto guarda los mensajes en la colección `contactos` de Firestore; las reglas (`firestore.rules`) solo permiten crear documentos con los campos esperados, nunca leerlos. La configuración web de Firebase (`apiKey` incluida) es pública por diseño: la protección está en las reglas. La clave de la cuenta de servicio del importador no está en el repositorio (ver [docs/firebase.md](docs/firebase.md)).

## Autor

Antonio Blanca Duarte. Proyecto Integrado del ciclo de DAM, IES Portada Alta.
