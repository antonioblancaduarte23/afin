# Aviso de fiabilidad: umbrales y por qué

El anteproyecto (§4) promete un «aviso de fiabilidad cuando se han respondido pocas preguntas o un partido tiene muchas posturas sin definir», pero no fija cifras. Estas son las que usa la app (`ConfigFiabilidad` en `lib/src/domain/afinidad.dart`) y de dónde salen.

| Aviso | Regla | Valor |
|---|---|---|
| Global: «has respondido pocas preguntas» | respondidas < `minRespondidas` | 10 |
| Partido con fiabilidad **baja** | en común < `minComunes` **o** en común / respondidas < `ratioBaja` | 8 · 50 % |
| Partido con fiabilidad **media** | en común / respondidas < `ratioMedia` | 75 % |
| Partido con fiabilidad **alta** | el resto | — |

«En común» son las preguntas que el usuario ha respondido y en las que el partido tiene postura clara: las únicas que entran en su porcentaje.

## Cómo se han comprobado

`tool/simular_fiabilidad.dart` usa el motor y los datos reales de cada elección con 3.000 usuarios simulados (la mitad responde al azar; la otra mitad copia a un partido con ±1 punto de ruido) y mide cuánto se aleja el resultado del que se obtendría con más información. Se puede repetir con:

```sh
dart run tool/simular_fiabilidad.dart assets/elecciones/generales_2026.json
```

### 1. Aviso global (pocas respuestas)

Afinidad calculada respondiendo solo *k* preguntas frente a responderlas todas (29-N; el 23-J da cifras casi iguales):

| Respondidas | Error medio | Error p90 | Mismo partido en 1.er lugar |
|---:|---:|---:|---:|
| 5 | 11,7 pts | 25,0 pts | 32 % |
| 8 | 8,6 pts | 18,0 pts | 40 % |
| **10** | **7,2 pts** | **15,3 pts** | **45 %** |
| 15 | 4,9 pts | 10,3 pts | 58 % |
| 20 | 3,2 pts | 6,7 pts | 69 % |

Con menos de 10 respuestas (algo más de un tercio del test), uno de cada diez porcentajes se desvía más de 15 puntos de su valor con el test completo. Por eso, por debajo de 10 el aviso pide responder más.

### 2. Fiabilidad por partido (pocas preguntas en común)

Afinidad con un partido calculada sobre *n* de sus posturas frente a todas las que tiene (29-N):

| En común | Error medio | Error p90 | Una pregunta más puede mover |
|---:|---:|---:|---:|
| 4 | 10,4 pts | 21,9 pts | 20,0 pts |
| 6 | 8,0 pts | 16,9 pts | 14,3 pts |
| **8** | **6,1 pts** | **12,9 pts** | **11,1 pts** |
| 12 | 4,0 pts | 8,9 pts | 7,7 pts |
| 16 | 2,7 pts | 5,8 pts | 5,9 pts |

La última columna no es simulada: con *n* preguntas del mismo peso, una más cambia la media como mucho 100 / (*n* + 1) puntos. Por debajo de 8 una sola pregunta ya puede mover el porcentaje más de 11 puntos, así que el partido se marca con fiabilidad baja.

### 3. Proporción en común / respondidas (50 % y 75 %)

No se apoya en la simulación sino en lo que significa: si un partido tiene postura en menos de la mitad de lo que el usuario ha respondido, su porcentaje se calcula con una minoría de sus respuestas y no se puede comparar en igualdad con el de un partido que se pronuncia sobre casi todo. Entre el 50 y el 75 % se avisa con fiabilidad media. Afecta sobre todo a partidos con programas cortos o centrados en su territorio (en el 29-N, CC tiene postura en 10 de 27 preguntas; en el 23-J, la CUP en 6).

## Límites (para decirlo en la defensa)

- Los umbrales son una **decisión razonada, no una calibración**: los errores bajan de forma continua y no hay un punto de corte natural. Se eligieron para que el error típico quede por debajo de unos 7 puntos (global) y una sola pregunta no mueva más de unos 11 (por partido).
- Los usuarios son simulados; no hay datos de usuarios reales (la app no los recoge por diseño).
- Aun respondiendo 20 preguntas, el primer partido coincide con el del test completo solo en un 69 % de los casos simulados, porque los partidos cercanos quedan a pocos puntos. Por eso la app presenta el resultado como orientativo y muestra el porcentaje de todos los partidos, no solo el primero.
- Los cuatro valores están en un único objeto (`ConfigFiabilidad`) y se pueden cambiar sin tocar el motor.
