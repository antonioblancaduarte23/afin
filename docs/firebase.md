# Firebase en Afín

## Qué hay en Firebase

| Servicio | Uso |
|---|---|
| Cloud Firestore | Elecciones, preguntas, partidos y posturas (solo lectura para la app). Mensajes del formulario de contacto del portal (`contactos`, solo creación). |
| Firebase Hosting | Portal web en `/` y la app Flutter web en `/app/`. |

No hay Firebase Auth: la app no tiene registro y las respuestas del usuario no salen del dispositivo (se guardan con shared_preferences).

## Modelo de datos en Firestore

```text
elecciones/{eleccionId}                  metadatos, circunscripciones, bloques, metodología, version
elecciones/{eleccionId}/preguntas/{id}   texto, bloque, orden…
elecciones/{eleccionId}/partidos/{id}    siglas, nombre, circunscripciones, orden,
                                         posturas: { q01: {valor, fuente_tipo, cita, url…}, … }
```

Las posturas van dentro del documento de su partido: cargar la elección de 2023 cuesta 42 lecturas en vez de 378, y siempre se usan juntas. El troceado y la recomposición están en `lib/src/data/formato_firestore.dart` y tienen una prueba de ida y vuelta (`unir(dividir(json)) == json`).

## Cómo carga los datos la app

`EleccionRepositoryConCache` (`lib/src/data/eleccion_repository_cache.dart`):

1. Pide a Firestore la `version` publicada (1 lectura). Si coincide con la copia guardada en el dispositivo, usa la copia; si no, descarga la elección, la **valida** y la guarda.
2. Sin conexión, o si Firestore tarda más de 8 s, usa la copia guardada.
3. Si nunca se ha descargado, usa el JSON empaquetado en `assets/`.

Si Firebase no está configurado (`lib/firebase_options.dart` es el marcador), `main.dart` usa solo los assets.

## Importar una elección

```sh
# Validar y ver qué se escribiría, sin credenciales:
dart run tool/importar_eleccion.dart assets/elecciones/generales_2023.json --simular

# Importar (la clave de la cuenta de servicio, SIEMPRE fuera del repositorio):
dart run tool/importar_eleccion.dart assets/elecciones/generales_2023.json \
  --credenciales "/ruta/fuera/del/repo/clave.json"
```

El importador valida con las mismas reglas que la app, calcula la versión (SHA-256 del fichero), escribe todo en un único commit atómico y borra preguntas o partidos que ya no estén en el JSON. Volver a importar el mismo fichero no cambia nada.

## Reglas de seguridad

`firestore.rules`: elecciones de solo lectura pública; `contactos` solo admite crear documentos con los campos `nombre`, `email`, `motivo`, `mensaje` y `creado`, con tamaños acotados; todo lo demás cerrado. La cuenta de servicio del importador no pasa por las reglas.

## Qué es secreto y qué no

- **Secreto:** la clave de la cuenta de servicio (`*firebase-adminsdk*.json`). Nunca en el repositorio ni en el chat; `.gitignore` la excluye.
- **No secreto:** `lib/firebase_options.dart` (apiKey, appId, projectId). Identifica el proyecto ante Google y va en el código de cualquier app; lo que protege los datos son las reglas de seguridad.

> Nota: `flutterfire configure` sobrescribe `lib/firebase_options.dart`; hay que volver a poner la cabecera de autor después.
