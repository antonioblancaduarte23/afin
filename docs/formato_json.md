# Formato del JSON por elección

Un fichero por elección en `assets/elecciones/`. Lo valida `eleccionDesdeJson` (`lib/src/data/eleccion_json.dart`); los campos no listados aquí se conservan en el fichero como documentación pero la app no los usa.

| Clave | Tipo | Uso |
|---|---|---|
| `eleccion` | objeto | `id`, `nombre`, `fecha` (ISO 8601) |
| `circunscripciones` | lista | `codigo_ine` (dos dígitos, "01".."52"), `nombre` |
| `bloques` | lista | `id`, `nombre` (tema de las preguntas) |
| `partidos` | lista | `id`, `siglas`, `nombre`, `circunscripciones` (códigos INE donde se presenta) y `programa_url` (opcional: URL del programa de esa elección; `null` si el partido no publicó uno enlazable) |
| `preguntas` | lista | `id`, `bloque` (id de bloque), `texto` |
| `posturas` | lista | una fila por partido y pregunta (ver abajo) |

## Postura

| Campo | Tipo | Regla |
|---|---|---|
| `partido`, `pregunta` | string | deben existir |
| `valor` | int o null | -2..+2; `null` = sin postura clara |
| `sin_postura_clara` | bool | `true` si y solo si `valor` es `null` |
| `fuente_tipo` | string | `programa` o `votacion_congreso`, con sufijo opcional de año o legislatura (`programa_2026`, `votacion_congreso_xv`...), o `sin_fuente` |
| `url` | string | obligatoria si hay `valor` |
| `cita` | string o null | se muestra en la ficha del partido, con el enlace de `url` |
| `discrepancia` | string o null | si el programa y el voto en el Congreso se contradicen: prevalece el programa (`valor`) y la ficha muestra este texto como aviso |
| `nota` | string o null | nota interna de codificación o revisión; **no** se muestra en la app |

Reglas de validación: ids únicos, sin referencias rotas, todas las combinaciones partido × pregunta presentes y ninguna postura con valor sin fuente; `programa_url`, si está, debe empezar por `http://` o `https://`.
