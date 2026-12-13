# 1. INTRODUCCIÓN

## 1.1. Idea del proyecto

Afín es una aplicación multiplataforma (Android y web), desarrollada en Flutter, que ayuda a los ciudadanos a descubrir qué partidos se acercan más a sus ideas antes de unas elecciones al Congreso de los Diputados. El usuario elige la elección y su provincia, responde a una serie de afirmaciones sobre temas clave en una escala de cinco niveles y puede marcar los temas que más le importan para que pesen el doble. La aplicación calcula su afinidad con cada partido incluido que se presenta en su provincia y muestra un ranking y una comparativa pregunta a pregunta en la que cada postura enlaza a su fuente: el programa electoral o una votación en el Congreso.

La aplicación está pensada como una plataforma reutilizable: las elecciones, las preguntas, los partidos y sus posturas no están en el código, sino en una base de datos remota (Cloud Firestore). Preparar una convocatoria nueva consiste en cargar un fichero JSON con un script, sin publicar otra versión de la app.

Se han cargado dos elecciones con el mismo código:

- **Generales del 23 de julio de 2023 (23-J)**: conjunto de datos completo y cerrado, que sirve para validar la herramienta.
- **Generales del 29 de noviembre de 2026 (29-N)**: caso real, con las candidaturas proclamadas en el BOE.

**Alcance: solo Congreso.** El Senado queda fuera porque se vota con listas abiertas a candidatos individuales, no a listas de partido, y no encaja en un modelo de afinidad con partidos.

## 1.2. Por qué surge la necesidad

En unas elecciones generales cada ciudadano recibe mucha información, pero poca está organizada para comparar de forma directa lo que piensa con lo que proponen los partidos. Los programas electorales son documentos largos (de decenas a cientos de páginas) y el voto real de los partidos en el Congreso está disperso en miles de votaciones. Además, en España se vota por circunscripción: un votante de Barcelona, de Bizkaia o de Teruel no puede elegir entre los mismos partidos, y muchas herramientas genéricas comparan con partidos que el usuario no puede votar.

## 1.3. Estudio de mercado

### Usuarios a los que se dirige

- Electores que dudan entre varias opciones o que quieren contrastar su intuición con datos (en España hay más de 37 millones de electores llamados a votar al Congreso).
- Votantes jóvenes o que votan por primera vez, que usan sobre todo el móvil y no suelen leer programas completos.
- Personas interesadas en comprobar de dónde sale cada postura (docentes, estudiantes, periodistas), gracias a las citas y enlaces a las fuentes.

### Competencia

Las aplicaciones de orientación del voto ya existen. En Alemania el Wahl-O-Mat se usa de forma masiva y hay plataformas internacionales como iSideWith. En España también hay oferta: los tests que publican algunos medios durante la campaña e iniciativas independientes como aquienvoto.org o la app votAndo. Afín no pretende ser la primera herramienta de este tipo, sino diferenciarse por combinar tres aspectos:

1. **Sirve para cualquier convocatoria.** Elecciones, preguntas, partidos y posturas son datos y no código. Una convocatoria nueva se prepara cargando un fichero, sin desarrollar ni publicar otra versión de la app, en lugar de construir un test nuevo cada vez.
2. **Filtra por provincia.** En las generales se vota por circunscripción y en cada una se presentan candidaturas distintas. La app solo compara al usuario con los partidos que puede votar en su provincia.
3. **Indica de dónde sale cada postura.** Cada posición de partido enlaza al programa electoral o a la votación del Congreso de la que procede, para que el usuario pueda comprobarla en lugar de fiarse solo de un porcentaje.

Como complementos, permite ponderar los temas que más importan al usuario y funciona sin registro ni envío de respuestas a ningún servidor (privacidad por diseño).

### Ventajas e inconvenientes frente a la competencia

| Aspecto | Afín | Inconveniente o límite |
|---|---|---|
| Reutilización | Una elección nueva es un JSON validado e importado con un script | Codificar las posturas de una elección sigue siendo trabajo manual (lectura de programas y votaciones) |
| Filtro por provincia | Solo compara con las candidaturas proclamadas en la circunscripción del usuario | Exige cargar las candidaturas de cada provincia desde el BOE |
| Transparencia | Cita literal y enlace en cada postura; discrepancias programa/voto visibles | Algunos partidos tienen pocas posturas con fuente (por ejemplo, CC en el 29-N), lo que se avisa con el nivel de fiabilidad |
| Privacidad | Sin cuentas; respuestas solo en el dispositivo | No se pueden obtener estadísticas de uso ni de resultados |
| Plataformas | Android y web con un único código | iOS queda como mejora futura |

### Comercialización

La aplicación es gratuita y sin publicidad para el ciudadano, porque una herramienta de orientación del voto pierde credibilidad si depende de anunciantes o de financiación partidista. La vía de ingresos realista es ofrecer la plataforma a terceros (medios de comunicación, universidades o entidades de transparencia) para que la usen con su propia marca en otras convocatorias: como cada elección es un fichero de datos, el coste de adaptarla a un cliente nuevo es la preparación de sus datos, no un desarrollo nuevo.

## 1.4. Antecedentes

La primera versión del anteproyecto se tituló «Brújula Electoral». En la revisión del equipo docente (24/10/2026) se pidió cambiar el nombre, porque ya existe una herramienta con ese nombre, reforzar la diferenciación frente a la competencia y añadir la metodología. La versión definitiva del anteproyecto (v2, entregada el 26/10/2026) ya recoge el nombre Afín, las tres diferencias anteriores y un apartado de metodología, que es el que sigue este manual.

## 1.5. Estructura del documento

El capítulo 2 fija los objetivos. El 3 recoge la planificación (Gantt y coste). El 4 describe el análisis y diseño, con el modelo de datos y las consultas. El 5 justifica la tecnología y explica la instalación, la configuración y el hardware. El 6 describe las operaciones de la app con sus capturas y el esquema de navegación. El 7 explica el código más relevante. El 8 recoge las conclusiones, el 9 los apéndices (pruebas y datos) y el 10 la bibliografía. El manual de usuario se entrega en un documento aparte.

# 2. OBJETIVOS DEL PROYECTO

## 2.1. Objetivo final

Publicar una aplicación de orientación del voto para el Congreso, disponible en Android y en la web, que calcule la afinidad del usuario con los partidos que puede votar en su provincia, muestre la fuente de cada postura y permita preparar nuevas convocatorias cargando datos, sin modificar ni volver a publicar la aplicación.

## 2.2. Objetivos principales

| Nº | Objetivo (funcionalidad) | Estado |
|---|---|---|
| O1 | El usuario puede elegir una elección de la lista que se descarga del servidor y su provincia; la app muestra qué partidos incluidos se presentan en ella. | Cumplido |
| O2 | El usuario responde a unas 25 afirmaciones (27 en este proyecto) agrupadas en 9 temas, de una en una, con barra de progreso, escala de 5 niveles, opción de saltar y marca de «tema importante». | Cumplido |
| O3 | El progreso se guarda en el dispositivo y el usuario puede continuar más tarde; la app no pide registro ni envía las respuestas a ningún servidor. | Cumplido |
| O4 | Un motor de cálculo independiente de la interfaz calcula la afinidad con la fórmula 1 − ∣usuario − partido∣ / 4, con los temas importantes al doble y excluyendo las preguntas saltadas y las posturas «sin postura clara». | Cumplido |
| O5 | La app muestra un ranking con porcentajes en barras, una comparativa pregunta a pregunta, la ficha de cada partido con la fuente de cada postura y un enlace a su programa, y avisos de fiabilidad. | Cumplido |
| O6 | Las elecciones se almacenan en Cloud Firestore con un modelo genérico; cada elección se define en un JSON documentado y se importa con un script en Dart; la app guarda una copia para funcionar sin conexión. | Cumplido |
| O7 | Se cargan dos elecciones (23-J de 2023 y 29-N de 2026) con el mismo código. | Cumplido |
| O8 | Pruebas unitarias del motor y del importador y pruebas de widgets de las pantallas principales. | Cumplido (82 pruebas) |
| O9 | APK de Android y versión web publicada en Firebase Hosting, con un portal web con logo, «quiénes somos», «qué ofrecemos», contacto y descarga. | Cumplido |
| O10 | Objetivo no obligatorio: web publicada con los datos del 29-N antes de las elecciones. | Cumplido (publicada el 23/11/2026) |

# 3. PLANIFICACIÓN DEL PROYECTO

## 3.1. Recursos

El proyecto es individual: todas las tareas las realiza y es responsable de ellas **Antonio Blanca Duarte**, en los roles de analista, desarrollador, responsable de datos y probador.

## 3.2. Tareas, resultados y fechas

Las fechas de las tareas ya terminadas salen del historial del repositorio (fecha de cada commit y de cada pull request fusionada) y de las fechas de entrega del anteproyecto. Las horas son una estimación a posteriori, porque no se llevó un registro de horas durante el proyecto; las de las tareas 11 a 14 son las planificadas.

| Nº | Tarea y subtareas | Inicio | Fin | Horas | Resultado |
|---|---|---|---|---|---|
| 1 | Anteproyecto: idea, competencia, tecnología; revisión y v2 | 22/10 | 26/10 | 8 | Anteproyecto v2 aceptado |
| 2 | Metodología y datos del 23-J: 27 preguntas, 14 partidos, posturas con cita (programas 2023 y votaciones de la XIV) | 23/10 | 27/10 | 24 | generales_2023.json |
| 3 | Motor de afinidad, modelo de datos, validación del JSON, filtro por provincia y pruebas | 27/10 | 27/10 | 10 | lib/src/domain, primeras pruebas, CI |
| 4 | Pantallas: inicio, cuestionario, resultados y ficha | 27/10 | 27/10 | 10 | App navegable con los datos del 23-J |
| 5 | Espera a las candidaturas del 29-N (BOE del 3/11) y a los programas | 28/10 | 20/11 | 0 | Espera: sin trabajo en el proyecto hasta tener las candidaturas oficiales y los programas |
| 6 | Datos del 29-N: posturas de programas 2026 y votaciones del Pleno de la XV | 21/11 | 23/11 | 16 | generales_2026.json (13 partidos) |
| 7 | Portal web: identidad visual, logo, páginas y formulario | 21/11 | 21/11 | 8 | portal/ |
| 8 | Firebase: Firestore con caché local, importador, reglas, Hosting | 21/11 | 23/11 | 12 | Proyecto afin-c5da7 publicado |
| 9 | Auditoría frente al anteproyecto y correcciones (enlace al programa, discrepancias, descarte de afirmaciones, fiabilidad) | 21/11 | 24/11 | 8 | Informe de auditoría y PR #9 y #10 |
| 10 | APK de Android y capturas | 30/11 | 30/11 | 4 | afin.apk publicado en /descarga.html |
| 11 | Diseño de la interfaz en Figma | 03/12 | 09/12 | 8 | Prototipo de las pantallas |
| 12 | Manual del proyecto y manual de usuario | 03/12 | 10/12 | 16 | Estos documentos |
| 13 | Presentación y ensayo de la defensa | 10/12 | 13/12 | 8 | Presentación |
| 14 | Margen, revisión final y entrega | 14/12 | 16/12 | 4 | Entrega en Moodle |

## 3.3. Diagrama de Gantt

![Figura 1. Diagrama de Gantt del proyecto. En verde, tareas terminadas con su fecha real; en gris, tareas planificadas.](img/gantt.png){w=17}


## 3.4. Resultados esperados de cada fase

- **Análisis (tareas 1 y 2):** anteproyecto aceptado, metodología cerrada y una elección completa (23-J) con la que validar el motor.
- **Desarrollo (tareas 3, 4, 7 y 8):** app funcional en Android y web, motor probado, datos en Firestore con funcionamiento sin conexión y portal publicado.
- **Datos del caso real (tareas 5 y 6):** el 29-N cargado con las candidaturas oficiales y con fuente en cada postura.
- **Calidad y despliegue (tareas 9 y 10):** cumplimiento del anteproyecto comprobado punto por punto, APK y web publicados.
- **Documentación y defensa (tareas 11 a 14):** diseño en Figma, manuales, presentación y entrega.

## 3.5. Coste del proyecto

El coste se calcula como horas de cada tarea por el coste de la hora del recurso, más los costes de infraestructura.

| Concepto | Cálculo | Importe |
|---|---|---|
| Desarrollo (una persona, perfil de desarrollador junior DAM) | 136 h × 16 €/h | 2.176 € |
| Firebase (plan Blaze, pago por uso) | Lecturas de Firestore y tráfico de Hosting dentro de la cuota gratuita | 0 € |
| Dominio | Se usa el subdominio gratuito afin-c5da7.web.app | 0 € |
| Software | Flutter, Dart, Android SDK, VS Code / Android Studio, Git, GitHub (repositorio privado gratuito), Figma (plan gratuito) | 0 € |
| Equipo de desarrollo | MacBook Pro propio; se imputa la parte de su amortización (unos 2.000 € a 4 años) correspondiente a los dos meses del proyecto | 83 € |
| **Total** | | **2.259 €** |

**Coste por hora.** Los 16 €/h salen de un salario bruto de unos 22.000 € al año para un desarrollador junior, más un 30 % de cotizaciones a cargo de la empresa (unos 28.600 €), repartidos entre unas 1.760 horas de trabajo al año.

**Análisis del coste.** El coste es casi todo mano de obra: la infraestructura es gratuita gracias a las cuotas de Firebase, a que no hay servidor propio y a que todo el software es libre o gratuito. Dentro de la mano de obra, la parte más costosa no es la programación sino la preparación de los datos (leer programas y votaciones y codificar cada postura con su cita), que además se repite en cada convocatoria. Por eso el diseño reutilizable (tarea 8 y el importador) es lo que abarata cada elección nueva.

# 4. ANÁLISIS Y DISEÑO DEL SISTEMA

## 4.1. Requisitos

**Funcionales:** elegir elección y provincia; responder, saltar y marcar como importante cada afirmación; navegar adelante y atrás; guardar el progreso; calcular la afinidad; ver ranking, comparativa, fuentes, enlace al programa y avisos de fiabilidad; importar una elección nueva desde un JSON.

**No funcionales:** sin registro y sin enviar respuestas a ningún servidor; funcionamiento sin conexión una vez descargados los datos; neutralidad (mismo trato a todos los partidos y criterios publicados); trazabilidad de cada postura; un único código para Android y web; motor probado de forma independiente de la interfaz.

## 4.2. Modelo conceptual (entidad-relación)

![Figura 2. Modelo conceptual de los datos de una elección.](img/er.png){w=17}

- Una **elección** tiene varias **circunscripciones** (las 52 provincias y ciudades autónomas, identificadas por su código INE), varios **bloques** temáticos (9), varias **preguntas** (27) y varios **partidos** (14 en el 23-J y 13 en el 29-N).
- Un **partido** se presenta en una o varias circunscripciones (relación N:M, que permite el filtro por provincia).
- Cada **pregunta** pertenece a un bloque.
- Cada **postura** relaciona un partido con una pregunta y guarda el valor (de −2 a +2, o `null` si el partido no tiene postura clara), el tipo de fuente (programa o votación), la cita, el enlace y, si las hay, la discrepancia entre programa y voto y una nota de codificación. Hay exactamente una postura por cada par partido × pregunta.
- No hay entidad **usuario**: la app no tiene registro. El **progreso** del usuario (elección, provincia, pregunta actual y sus respuestas con la marca de importante) solo existe en el dispositivo.

## 4.3. Modelo lógico de datos

La persistencia usa dos formatos: el **JSON por elección**, que es la fuente de verdad y está documentado en `docs/formato_json.md`, y su copia en **Cloud Firestore**, una base de datos NoSQL de documentos, de la que lee la app. Al no ser una base de datos relacional, no se aplica la tercera forma normal; el diseño se ha hecho pensando en las lecturas que hace la app.

![Figura 3. Estructura de colecciones y documentos en Cloud Firestore.](img/fs.png){w=16}

**Decisión de diseño.** El anteproyecto describe el modelo como «elecciones > circunscripciones, partidos, preguntas y posturas». En la implementación, las circunscripciones van dentro del documento de la elección y las posturas dentro del documento de cada partido, en lugar de ser colecciones propias. Así, cargar una elección cuesta 1 + 27 + 14 = 42 lecturas en lugar de 378 (una por postura); como Firestore factura por documento leído y las posturas de un partido siempre se usan juntas, es la opción más barata y rápida, y el modelo conceptual no cambia.

Campos principales del JSON (resumen de `docs/formato_json.md`):

| Clave | Contenido |
|---|---|
| `eleccion` | `id`, `nombre`, `fecha` (ISO 8601), cámara y legislatura de referencia |
| `circunscripciones` | `codigo_ine` ("01".."52") y `nombre` |
| `bloques` | `id` y `nombre` del tema |
| `partidos` | `id`, `siglas`, `nombre`, `circunscripciones` (códigos INE) y `programa_url` |
| `preguntas` | `id`, `bloque`, `texto` |
| `posturas` | `partido`, `pregunta`, `valor` (−2..+2 o `null`), `sin_postura_clara`, `fuente_tipo`, `url`, `cita`, `discrepancia`, `nota` |
| `excluidos`, `metodologia` | Partidos no incluidos con su motivo y criterios de codificación, para que queden documentados |

Reglas de validación (las aplican igual la app y el importador): identificadores únicos, sin referencias rotas, una postura por partido y pregunta, valores dentro de −2..+2, `sin_postura_clara` verdadero si y solo si `valor` es `null`, y ninguna postura con valor sin enlace a su fuente. Un JSON que no las cumple no se carga ni se importa.

## 4.4. Creación de la base de datos y consultas principales

Firestore no usa scripts de creación de tablas: las colecciones se crean al escribir el primer documento. La «creación de la base de datos y de los datos maestros» es la importación de cada elección con el script `tool/importar_eleccion.dart`, que valida el JSON, calcula su versión (SHA-256) y escribe todos los documentos en un único commit atómico:

```
# Validar y ver qué se escribiría, sin credenciales
dart run tool/importar_eleccion.dart assets/elecciones/generales_2023.json --simular

# Importar con la clave de la cuenta de servicio (siempre fuera del repositorio)
dart run tool/importar_eleccion.dart assets/elecciones/generales_2026.json \
  --credenciales "/ruta/fuera/del/repo/clave.json"
```

Datos cargados para la presentación:

| Elección | Partidos | Preguntas | Posturas con fuente | De programa | De votaciones |
|---|---|---|---|---|---|
| 23-J 2023 | 14 | 27 (26 en uso) | 231 de 378 | 171 (programas 2023) | 60 (XIV legislatura) |
| 29-N 2026 | 13 | 27 | 247 de 351 | 210 (programas 2026) | 37 (XV legislatura) |

Consultas que hace la app (`lib/src/data/fuente_firestore.dart`):

| Consulta | Operación en Firestore | Lecturas |
|---|---|---|
| Lista de elecciones disponibles | `collection('elecciones').get()` | una por elección |
| ¿Hay datos nuevos? | `doc('elecciones/{id}').get()` y comparación del campo `version` con la copia local | 1 |
| Descargar una elección | documento raíz + subcolecciones `preguntas` y `partidos`, las tres en paralelo | 1 + preguntas + partidos (42 en el 23-J) |
| Enviar un mensaje del portal | `collection('contactos').add({...})` (solo creación) | 0 (una escritura) |

Las reglas de seguridad (`firestore.rules`) hacen que las elecciones sean de solo lectura pública y que `contactos` solo admita crear documentos con los campos y tamaños previstos; nadie puede leerlos desde fuera. El importador usa una cuenta de servicio, que no pasa por estas reglas.

## 4.5. Metodología de los datos

La neutralidad de la herramienta depende tanto de los datos como del código, así que la metodología del anteproyecto (apartado 7) se aplica así:

- **Partidos incluidos:** los que tuvieron representación en el Congreso en la legislatura anterior a cada elección (incluido el Grupo Mixto) y concurren a ella, o las coaliciones nuevas que integran a alguno. Incluye los de ámbito autonómico. Para el 29-N la lista se cierra con las candidaturas proclamadas (BOE-A-2026-23103). Los excluidos y su motivo constan en la clave `excluidos` de cada JSON (por ejemplo, Teruel Existe entra en el 23-J porque tuvo diputado en la XIV, y no en el 29-N porque no lo tuvo en la XV).
- **Preguntas:** 27 afirmaciones repartidas entre 9 bloques (2 a 4 por bloque), con redacción neutral y equilibrio entre afirmaciones a favor y en contra de cada tendencia. Las preguntas son las mismas en las dos elecciones salvo la q19, reformulada en el 29-N porque la regularización extraordinaria de inmigrantes ya se aprobó en 2026.
- **Afirmaciones en las que todos coinciden:** la app las descarta sola al cargar cada elección si todos los partidos con postura tienen exactamente el mismo valor o si menos de dos tienen postura. Con los datos actuales se descarta la q23 del 23-J; en el 29-N, ninguna.
- **Posturas y fuentes:** primero el programa electoral de esa elección (con cita literal y página); si no se pronuncia, el voto mayoritario del partido en el Pleno de la legislatura anterior (con un valor máximo de ±1). Si programa y voto se contradicen, prevalece el programa y la ficha muestra la discrepancia (4 casos en el 23-J y 2 en el 29-N).
- **Codificación:** ±2 compromiso explícito; ±1 apoyo o rechazo parcial, condicionado o implícito; 0 posición intermedia explícita; `null` cuando el partido no se pronuncia o es ambiguo. «Sin postura clara» no equivale a 0 y no cuenta en el cálculo.

## 4.6. Diseño de la interfaz

La interfaz sigue Material 3 y tiene cuatro pantallas (inicio, cuestionario, resultados y ficha de partido), pensadas primero para el móvil y limitadas a 640 píxeles de ancho en pantallas grandes para que el texto se lea bien. La identidad visual (logo de dos círculos superpuestos cuya zona común representa la afinidad, verde petróleo #0A7C78 y tinta #15202B, tipografías Bricolage Grotesque y Atkinson Hyperlegible) evita a propósito los colores asociados a los grandes partidos.

El diseño de la interfaz está recogido en Figma (https://www.figma.com/design/ACZZcef1t2gEfY4qTBxPtv). El fichero tiene tres páginas: una **guía de estilo** con la paleta de Material 3 de la app (generada a partir del color índigo) y los estilos de texto en Roboto; una **biblioteca de componentes** (barras superiores, botones, desplegable, interruptor de «tema importante», fila de resultado y bloque de postura), y las **nueve pantallas** del recorrido a tamaño de móvil (390 × 844 píxeles). La app usa ese tema de Material 3; la identidad en verde petróleo se reserva para el logo y el portal web.

![Figura 4. Prototipo en Figma (1): inicio, selector de provincia, provincia elegida y cuestionario, con y sin la marca de tema importante.](img/figma_a.png){w=17}

![Figura 5. Prototipo en Figma (2): resultados, resultados con un partido pulsado, comparativa con un partido y fuentes de cada postura.](img/figma_b.png){w=17}

# 5. ESPECIFICACIONES DEL SISTEMA

## 5.1. Justificación de la tecnología y el software empleado

| Tecnología | Uso | Por qué |
|---|---|---|
| Dart y Flutter 3.47.8 | Lenguaje y framework de la app | Un único código para Android y web, interfaz compilada y rendimiento nativo; es la tecnología multiplataforma vista en el ciclo |
| Riverpod (flutter_riverpod 3) | Gestión de estado | Separa el estado de la interfaz, recalcula el resultado de forma reactiva al cambiar una respuesta y facilita las pruebas sustituyendo proveedores |
| go_router 18 | Navegación | Rutas declarativas con URL propias (/cuestionario, /resultados, /partido/:id), imprescindible en la versión web |
| shared_preferences | Persistencia local | Guarda el progreso y la copia de las elecciones sin cuentas ni servidor; en la web usa localStorage |
| Cloud Firestore | Base de datos remota | NoSQL de documentos gestionada, sin servidor propio, con reglas de seguridad declarativas y SDK oficial para Flutter |
| Firebase Hosting | Publicación de la web y el portal | HTTPS y CDN gratuitos, despliegue con un comando y mismo proyecto que Firestore |
| url_launcher | Abrir programas y votaciones | Necesario para enlazar cada postura con su fuente |
| flutter_test, fake_cloud_firestore | Pruebas | Pruebas unitarias y de widgets, y pruebas de la caché sin conectar con Firebase |
| googleapis_auth, http, crypto | Importador | Autenticación con cuenta de servicio, llamadas a la API REST de Firestore y versión SHA-256 del JSON |
| HTML, CSS y JavaScript | Portal web | Páginas estáticas sin dependencias ni paso de compilación |
| Git, GitHub y GitHub Actions | Versiones e integración continua | Historial, pull requests y comprobación automática (formato, análisis, pruebas e importación simulada) en cada cambio |
| Figma | Diseño de la interfaz | Herramienta de prototipado indicada en el anteproyecto |

## 5.2. Instalación y configuración de la aplicación

### Usuario final

- **Android:** descargar `afin.apk` desde https://afin-c5da7.web.app/descarga.html, permitir la instalación de aplicaciones de origen desconocido e instalarlo. La página muestra la huella SHA-256 del fichero para comprobar que no se ha alterado.
- **Web:** abrir https://afin-c5da7.web.app/app/ en un navegador actualizado. No requiere instalación.

### Entorno de desarrollo

1. Instalar Flutter 3.47.8 (incluye Dart 3.13.7) y comprobarlo con `flutter --version`.
2. Ejecutar `flutter doctor`. Para la web basta con Chrome; para Android hace falta el SDK de Android y un emulador o un móvil con la depuración USB activada.
3. Clonar el repositorio y, en su carpeta:

```
flutter pub get            # descarga las dependencias
flutter run -d chrome      # app en Chrome
flutter run                # app en el emulador o móvil Android
flutter test               # las 82 pruebas
flutter build apk          # APK en build/app/outputs/flutter-apk/
```

### Configuración de Firebase (servidor)

No hay servidor propio (ni Apache, DNS o FTP): todo el backend es Firebase, en el proyecto **afin-c5da7**.

- **Cloud Firestore** en modo estándar, región europe-southwest1 (Madrid), con las reglas de `firestore.rules`.
- **Firebase Hosting** con `firebase.json`: el portal en `/`, la app web en `/app/` (compilada con `--base-href /app/`) y el APK en `/descargas/`. Una regla de reescritura envía cualquier ruta `/app/**` a la app para que funcionen las URL de go_router, y las cabeceras de caché impiden que el navegador se quede con una versión vieja de la app.
- **Apps registradas:** web y Android (`es.afin.afin`); su configuración pública está en `lib/firebase_options.dart`. No es secreta: lo que protege los datos son las reglas.
- **Clave de la cuenta de servicio** del importador: solo en el ordenador del autor, fuera del repositorio (`.gitignore` la excluye).
- **Plan Blaze** (pago por uso): necesario para servir el APK desde Hosting; el consumo actual está dentro de la cuota gratuita.

Para publicar:

```
scripts/build_hosting.sh --apk   # compila APK y web y prepara build/hosting/
firebase deploy --only hosting
```

Si Firebase no se puede inicializar, la app arranca igualmente con los datos empaquetados en `assets/elecciones/`.

## 5.3. Especificaciones hardware

| Equipo | Requisitos |
|---|---|
| Móvil Android (cliente) | Android 7.0 (API 24) o superior; compilado para Android 16 (API 36). Unos 55 MB de espacio para el APK. Conexión a Internet solo la primera vez (después funciona sin conexión). |
| Navegador (cliente web) | Versión actual de Chrome, Firefox, Safari o Edge, en ordenador o móvil. |
| Servidor | No hay servidor propio: Firestore y Hosting son servicios gestionados por Google. |
| Red | Cualquier conexión móvil o WiFi; todo el tráfico va cifrado por HTTPS. Una elección completa ocupa unos 200 KB. |
| Equipo de desarrollo | MacBook Pro con chip Apple M5, 16 GB de memoria unificada y 512 GB de almacenamiento SSD. Mínimo recomendado para reproducir el entorno: 8 GB de RAM y unos 15 GB libres para Flutter, el SDK de Android y el emulador. |

# 6. ESPECIFICACIONES DEL SOFTWARE

## 6.1. Descripción de las operaciones

Los actores son el **usuario** (cualquier persona, sin registro) y el **administrador de datos** (el autor, que importa las elecciones). Cada fichero de código del proyecto empieza con un comentario que indica su función y su autor (`Afín · <función>` y `Autor: Antonio Blanca Duarte`).

### OP-01. Elegir elección y provincia

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | El usuario elige una elección de la lista y su provincia. La app muestra cuántos partidos incluidos se presentan en ella y cuáles. |
| Parámetros | Identificador de la elección; código INE de la provincia |
| Precondición | Ninguna. La lista de elecciones se descarga de Firestore o, sin conexión, se toma de la última copia o de los datos empaquetados. |
| Postcondición | La elección y la provincia quedan guardadas en el dispositivo. |
| Resultado | Texto «N partidos se presentan en tu provincia: …» y botón Empezar. |
| Excepciones | Si los datos no se pueden cargar, se muestra «No se pudieron cargar los datos». Cambiar de elección borra las respuestas; cambiar solo de provincia las conserva. |

![Figura 6. Pantalla de inicio sin provincia y con Barcelona elegida.](img/p_01_inicio.png){w=13}

### OP-02. Responder una afirmación

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | El usuario lee la afirmación (con su tema y el contador «Pregunta n de N») y elige uno de los cinco niveles. La app pasa a la siguiente. |
| Parámetros | Identificador de la pregunta; valor de −2 (muy en desacuerdo) a +2 (muy de acuerdo) |
| Precondición | Elección y provincia elegidas. |
| Postcondición | La respuesta queda guardada en el dispositivo y el resultado se recalcula. |
| Resultado | Siguiente pregunta; tras la última, la pantalla de resultados. |
| Excepciones | Ninguna: cualquier valor de la escala es válido. |

### OP-03. Marcar un tema como importante

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | Activa la casilla «Este tema es importante para mí» para que la pregunta cuente el doble. |
| Parámetros | Identificador de la pregunta; importante (sí o no) |
| Precondición | Estar en el cuestionario. |
| Postcondición | La marca se guarda y se conserva aunque luego se salte o cambie la respuesta. |
| Resultado | La pregunta pesa 2 en la media; en la comparativa aparece «(importante)». |
| Excepciones | Si la pregunta se salta, la marca no tiene efecto en el cálculo. |

![Figura 7. Cuestionario: una afirmación y la misma con la marca de tema importante.](img/p_04_pregunta.png){w=13}

### OP-04. Saltar una afirmación y volver atrás

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | «Saltar» deja la pregunta sin respuesta y avanza; «Atrás» vuelve a la anterior para cambiarla. |
| Parámetros | Identificador de la pregunta |
| Precondición | Estar en el cuestionario. |
| Postcondición | La pregunta saltada queda registrada como tal y no cuenta para ningún partido. |
| Resultado | Siguiente o anterior pregunta. |
| Excepciones | Ninguna. |

### OP-05. Continuar más tarde

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | Si el usuario cierra la app o vuelve al inicio, al volver se le ofrece «Continuar donde lo dejé» o «Empezar de nuevo». |
| Parámetros | Ninguno |
| Precondición | Haber respondido o saltado al menos una pregunta. |
| Postcondición | Se recupera la pregunta en la que estaba y todas sus respuestas. |
| Resultado | El cuestionario se reanuda. |
| Excepciones | Si el progreso guardado está dañado, se descarta y la app empieza de cero sin fallar. |

![Figura 8. Inicio con progreso guardado y cuestionario reanudado tras recargar la página.](img/p_11_continuar.png){w=13}

### OP-06. Ver resultados

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | El motor calcula la afinidad con cada partido de la provincia y la app muestra el ranking en barras, el número de preguntas en común y el nivel de fiabilidad de cada uno. |
| Parámetros | Respuestas del usuario; posturas de los partidos de su provincia |
| Precondición | Elección y provincia elegidas (se puede consultar en cualquier momento con el botón Resultados). |
| Postcondición | Ninguna: el cálculo no modifica datos. |
| Resultado | Ranking ordenado de mayor a menor afinidad; los partidos sin preguntas en común van al final. |
| Excepciones | Con menos de 10 respuestas aparece el aviso global «Has respondido pocas preguntas». Si se ha descartado alguna afirmación, se explica al final. |

![Figura 9. Resultados con 24 respuestas (29-N, Barcelona) y con solo 6 (23-J, Teruel), con el aviso global y fiabilidad baja.](img/p_06_resultados.png){w=13}

### OP-07. Consultar la ficha de un partido y sus fuentes

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | Al tocar un partido se abre su ficha: nombre, enlace a su programa, afinidad, fiabilidad y la comparativa pregunta a pregunta («Tú» frente a «Partido», coincidencia, cita y enlace a la fuente). |
| Parámetros | Identificador del partido |
| Precondición | Estar en resultados. |
| Postcondición | Ninguna. |
| Resultado | Ficha del partido. Las preguntas que no cuentan lo indican («No cuenta: pregunta saltada» o «el partido no tiene postura clara»). Si programa y voto se contradicen, aparece un aviso con la discrepancia. |
| Excepciones | Si el partido no publicó un programa enlazable, se indica que sus posturas salen solo de votaciones. Un identificador inexistente muestra «Partido no disponible». |

![Figura 10. Ficha de Junts: enlace al programa, fiabilidad media, citas, aviso de discrepancia programa/voto y postura tomada de una votación en el Congreso.](img/p_08_ficha_partido.png){w=13}

### OP-08. Abrir la fuente de una postura

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | Los enlaces «Programa electoral», «Votación en el Congreso» y «Ver su programa electoral» abren el documento original en el navegador (en el caso de los programas, en la página de la cita). |
| Parámetros | URL de la fuente |
| Precondición | Conexión a Internet. |
| Postcondición | Ninguna. |
| Resultado | El documento original se abre fuera de la app. |
| Excepciones | Sin conexión el navegador no puede abrir la página. |

### OP-09. Empezar de nuevo

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | Borra las respuestas y vuelve al inicio. |
| Parámetros | Ninguno |
| Precondición | Estar en inicio (con progreso) o en resultados. |
| Postcondición | Las respuestas se borran del dispositivo. |
| Resultado | Pantalla de inicio. |
| Excepciones | Ninguna. |

### OP-10. Importar una elección (administrador)

| Campo | Descripción |
|---|---|
| Actor | Administrador de datos |
| Descripción | Publica una elección nueva o corrige una existente con `tool/importar_eleccion.dart`. |
| Parámetros | Ruta del JSON; clave de la cuenta de servicio; opción `--simular` |
| Precondición | JSON con el formato documentado; clave de la cuenta de servicio. |
| Postcondición | Firestore contiene exactamente lo que dice el JSON, con una versión nueva. Las apps descargan los datos nuevos en su siguiente arranque, sin publicar otra versión. |
| Resultado | Mensaje con el número de preguntas, partidos, documentos y la versión. |
| Excepciones | Si el JSON no es válido, se muestra el error y no se escribe nada. Si falla la escritura, el commit atómico garantiza que no queda a medias. |

### OP-11. Portal web: información, contacto y descarga

| Campo | Descripción |
|---|---|
| Actor | Usuario |
| Descripción | El portal (requisito de la normativa del PI) presenta el proyecto («Qué ofrecemos», «Quiénes somos»), permite enviar un mensaje y descargar la app. |
| Parámetros | Formulario: nombre, correo, motivo (postura, duda, error u otro) y mensaje |
| Precondición | Ninguna. |
| Postcondición | El mensaje se guarda en la colección `contactos` de Firestore. |
| Resultado | Confirmación del envío; en Descarga, el APK con su versión y huella SHA-256 y el acceso a la versión web. |
| Excepciones | El formulario valida los campos antes de enviar; las reglas de Firestore rechazan campos de más o tamaños fuera de rango. |

![Figura 11. Portal web: página de inicio.](img/portal_index.png){w=16}

![Figura 12. Portal web: página de descarga con el APK y su huella SHA-256.](img/portal_descarga.png){w=16}

## 6.2. Interfaz y navegación

![Figura 13. Esquema de navegación de la aplicación.](img/nav.png){w=17}

| Pantalla | Ruta | Desde | Hacia |
|---|---|---|---|
| Inicio | `/` | Arranque, icono de inicio, Empezar de nuevo | Cuestionario (Empezar o Continuar) |
| Cuestionario | `/cuestionario` | Inicio, flecha atrás de Resultados | Resultados (al terminar o con el botón Resultados), Inicio (icono) |
| Resultados | `/resultados` | Cuestionario, flecha atrás de la ficha | Ficha de partido (tocar un partido), Inicio (Empezar de nuevo) |
| Ficha de partido | `/partido/:id` | Resultados | Resultados (atrás), programa o votación en el navegador |

Como las rutas son URL, en la versión web se puede recargar o compartir la dirección de cualquier pantalla y la app vuelve al mismo punto con el progreso guardado.

## 6.3. Librerías de terceros

| Librería | Versión | Uso en el proyecto |
|---|---|---|
| flutter_riverpod | ^3.4.3 | Proveedores de la elección, partidos de la provincia, resultado y progreso (`lib/src/providers.dart`, `lib/src/progreso.dart`) |
| go_router | ^18.1.1 | Rutas de las cuatro pantallas (`lib/src/app.dart`) |
| shared_preferences | ^2.5.6 | Progreso del usuario y copia local de las elecciones |
| url_launcher | ^6.3.3 | Abrir programas y votaciones |
| firebase_core, cloud_firestore | ^5.2.0, ^7.2.0 | Conexión con Firebase y lectura de elecciones |
| fake_cloud_firestore | ^4.5.0 (pruebas) | Firestore en memoria para probar la caché |
| googleapis_auth, http, crypto | (importador) | Autenticación, API REST de Firestore y SHA-256 |

Gráficos: el logo y los iconos del portal son SVG hechos a mano; los diagramas de este manual se han generado a partir del propio código y datos del proyecto. Los iconos de la app y del prototipo de Figma son los de Material Design que incluye Flutter.

# 7. CÓDIGO FUENTE RELEVANTE

## 7.1. Arquitectura

![Figura 14. Capas de la aplicación y servicios externos.](img/arq.png){w=17}

El código está separado en capas. El **dominio** (`lib/src/domain/`) es Dart puro, sin Flutter ni Firebase: modelo, motor, filtro por provincia y descarte de afirmaciones. Eso permite probarlo de forma aislada y reutilizarlo en el importador. La capa de **datos** decide de dónde salen las elecciones, el **estado** (Riverpod) une datos, motor y progreso, y la **interfaz** solo pinta.

## 7.2. Motor de afinidad

`lib/src/domain/afinidad.dart` implementa el apartado 3 del anteproyecto. La coincidencia de una pregunta es 1 cuando usuario y partido están en la misma posición y baja 0,25 por cada punto de distancia:

```
double coincidencia(int usuario, int partido) {
  if (!esValorValido(usuario) || !esValorValido(partido)) {
    throw ArgumentError('Valores fuera de -2..+2: usuario=$usuario, partido=$partido');
  }
  return 1 - (usuario - partido).abs() / 4;
}
```

Para cada partido se recorren todas las preguntas; las saltadas y las «sin postura clara» se registran en el detalle (para la comparativa) pero no suman. La afinidad es la media ponderada, y si no hay ninguna pregunta en común es `null`, no 0, para no presentar como «0 % de afinidad» lo que en realidad es falta de datos:

```
for (final q in preguntaIds) {
  final r = respuestas[q] ?? const Respuesta.saltada();
  final p = posturasPartido[q];
  if (r.saltada) {
    detalle.add(DetallePregunta(..., exclusion: MotivoExclusion.saltada));
  } else if (p == null) {
    detalle.add(DetallePregunta(..., exclusion: MotivoExclusion.sinPosturaClara));
  } else {
    final c = coincidencia(r.valor!, p);
    suma += c * r.peso;          // peso 2 si es importante
    pesoTotal += r.peso;
    comunes++;
    detalle.add(DetallePregunta(..., coincidencia: c));
  }
}
afinidad: pesoTotal == 0 ? null : suma / pesoTotal,
```

El nivel de fiabilidad sale de las preguntas en común y de su proporción sobre las respondidas. Los cuatro umbrales están en un único objeto (`ConfigFiabilidad`) y su justificación, con una simulación de 3.000 usuarios sobre los datos reales, está en el apéndice 9.3:

```
Fiabilidad _fiabilidad(int comunes, int respondidas) {
  if (respondidas == 0 || comunes < config.minComunes) return Fiabilidad.baja;  // < 8
  final ratio = comunes / respondidas;
  if (ratio < config.ratioBaja) return Fiabilidad.baja;    // < 50 %
  if (ratio < config.ratioMedia) return Fiabilidad.media;  // < 75 %
  return Fiabilidad.alta;
}
```

## 7.3. Conectividad con el servidor y funcionamiento sin conexión

La app no tiene usuarios ni sesiones; la conectividad consiste en leer las elecciones de Firestore sin depender de la red. `EleccionRepositoryConCache` (`lib/src/data/eleccion_repository_cache.dart`) usa tres niveles: Firestore, la copia guardada en el dispositivo y los JSON empaquetados en la app. Solo vuelve a descargar si la versión publicada ha cambiado, y valida los datos antes de guardarlos para que un documento roto en el servidor no sustituya a una copia buena:

```
Future<Eleccion> _cargarSinMemoria(String id) async {
  final local = _copiaLocal(id);
  try {
    final version = await remota.version(id).timeout(espera);       // 1 lectura
    if (local != null && prefs.getString(claveVersion(id)) == version) {
      return local;                                                 // nada nuevo
    }
    final json = await remota.descargar(id).timeout(espera);
    final eleccion = eleccionDesdeJson(json);                       // valida antes de guardar
    await prefs.setString(claveJson(id), jsonEncode(json));
    await prefs.setString(claveVersion(id), version);
    return eleccion;
  } on Object catch (e) {
    return local ?? await respaldo.cargar(id);                      // sin conexión
  }
}
```

La descarga lee el documento raíz y las dos subcolecciones en paralelo con la sintaxis de registros de Dart 3, lo que se nota con mala cobertura:

```
final (raiz, preguntas, partidos) = await (
  ref.get(),
  ref.collection(subcoleccionPreguntas).get(),
  ref.collection(subcoleccionPartidos).get(),
).wait;
```

En `main.dart`, si Firebase no se puede inicializar, la app usa solo los datos empaquetados, de modo que siempre arranca.

## 7.4. Importador y formato en Firestore

`lib/src/data/formato_firestore.dart` trocea el JSON en documentos (importador) y lo recompone (app). Lo usan las dos puntas, así que una prueba de ida y vuelta (`unir(dividir(json)) == json`) garantiza que lo que se importa es lo que la app lee. El importador escribe un plan en un único commit atómico, borra preguntas o partidos que ya no están en el JSON y escribe el documento raíz (con la versión nueva) el último:

```
return [
  for (final e in docs.preguntas.entries)
    poner('$raiz/$subcoleccionPreguntas/${e.key}', e.value),
  for (final id in preguntasExistentes.difference(docs.preguntas.keys.toSet()))
    borrar('$raiz/$subcoleccionPreguntas/$id'),
  for (final e in docs.partidos.entries)
    poner('$raiz/$subcoleccionPartidos/${e.key}', e.value),
  for (final id in partidosExistentes.difference(docs.partidos.keys.toSet()))
    borrar('$raiz/$subcoleccionPartidos/$id'),
  poner(raiz, docs.raiz),
];
```

## 7.5. Descarte de afirmaciones que no diferencian

El anteproyecto descarta las afirmaciones en las que todos los partidos coinciden. En lugar de hacerlo a mano en cada elección, la app lo aplica al cargarla, así que vale también para una convocatoria nueva:

```
List<String> preguntasSinDiferencia(Eleccion e) {
  final valores = <String, Set<int>>{};
  final conPostura = <String, int>{};
  for (final p in e.posturas) {
    final v = p.valor;
    if (v == null) continue;
    (valores[p.preguntaId] ??= {}).add(v);
    conPostura[p.preguntaId] = (conPostura[p.preguntaId] ?? 0) + 1;
  }
  return [
    for (final q in e.preguntas)
      if ((conPostura[q.id] ?? 0) < 2 || valores[q.id]!.length < 2) q.id,
  ];
}
```

Coincidir solo en la dirección (+1 frente a +2) no basta para descartar una pregunta, porque esa diferencia ya separa 25 puntos en la coincidencia.

## 7.6. Estado reactivo con Riverpod

El resultado es un proveedor que depende del progreso y de la elección. Cada vez que el usuario responde, Riverpod lo recalcula y la pantalla de resultados se actualiza sola:

```
final resultadoProvider = FutureProvider<ResultadoAfinidad?>((ref) async {
  final progreso = ref.watch(progresoProvider);
  final eleccion = await ref.watch(eleccionActualProvider.future);
  if (eleccion == null || progreso.codigoIne == null) return null;
  return const MotorAfinidad().calcularEleccion(
    eleccion,
    progreso.respuestas,
    partidos: partidosEnProvincia(eleccion, progreso.codigoIne!),
  );
});
```

## 7.7. Seguridad

- Las respuestas del usuario nunca salen del dispositivo (no hay ninguna escritura en Firestore desde la app).
- Todas las comunicaciones van por HTTPS (Firestore y Hosting).
- Las reglas de Firestore dejan las elecciones en solo lectura y limitan el formulario de contacto a crear mensajes con campos y tamaños fijos, sin lectura pública:

```
match /contactos/{contactoId} {
  allow read, update, delete: if false;
  allow create: if esContactoValido(request.resource.data);
}
```

- La clave de la cuenta de servicio no está en el repositorio; la configuración pública de Firebase sí, porque no da acceso a nada que las reglas no permitan.
- El APK publicado va acompañado de su huella SHA-256 para comprobar su integridad.

Los únicos datos personales que viajan por la red son el nombre y el correo del formulario de contacto, y lo hacen por HTTPS: TLS usa criptografía de clave asimétrica para autenticar el servidor y acordar la clave de la sesión. Cifrar además el contenido de cada mensaje con una clave pública propia del proyecto no está en el anteproyecto y queda como mejora futura.

# 8. CONCLUSIONES DEL PROYECTO

## 8.1. Grado de cumplimiento

Se han cumplido todos los objetivos del anteproyecto: la app funciona en Android y en la web con un único código, carga las elecciones desde Firestore con copia para funcionar sin conexión, filtra por provincia, muestra la fuente de cada postura y el enlace al programa, avisa de la fiabilidad y tiene dos elecciones cargadas con el mismo código. La web con los datos del 29-N, que era un objetivo y no un requisito, se publicó el 23/11/2026, antes de las elecciones.

## 8.2. Cambios respecto al anteproyecto

- **Número de preguntas:** el anteproyecto habla de «unas 25»; se usan 27 (2 a 4 por bloque). En el 23-J la app descarta una (q23) porque todos los partidos con postura tienen el mismo valor, así que el usuario responde 26.
- **Modelo en Firestore:** las posturas van dentro del documento de cada partido y las circunscripciones dentro del de la elección, por el ahorro de lecturas explicado en 4.3.
- **Comparativa:** la comparativa pregunta a pregunta se muestra dentro de la ficha de cada partido, no en una vista conjunta.
- **Partidos del 29-N:** Sumar no se presenta y su sucesor es Frente Amplio; se incluye Unidad del Pueblo Canario (UPC) como coalición nueva que integra a partidos con diputados en la XV, y Teruel Existe no entra porque no tuvo diputados en la XV.
- **Umbrales de fiabilidad:** el anteproyecto promete el aviso sin fijar cifras; los umbrales (10 respuestas; 8 preguntas en común; 50 % y 75 %) se han justificado con una simulación, pero son una decisión razonada, no una calibración con usuarios reales (la app no recoge datos de uso por diseño).

## 8.3. Temporalización estimada y real

Se dedicaron unas 136 horas (estimación a posteriori; no se llevó registro horario). Por fechas, el desarrollo de la app se concentró en dos bloques (27/10 y 21–24/11), separados por la espera a la proclamación oficial de candidaturas (BOE del 3/11) y a la publicación de los programas del 29-N. La preparación de los datos ha llevado más tiempo que la programación, porque cada una de las casi 500 posturas con fuente exige localizar la cita o la votación y codificarla.

## 8.4. Limitaciones conocidas

- Algunos partidos tienen pocas posturas con fuente (en el 29-N, CC 10 de 27, EAJ-PNV 14 y Junts 16; en el 23-J, la CUP 6), lo que la app señala con fiabilidad baja o media.
- La codificación de posturas es manual; aunque cada una tiene su cita y está revisada, otra persona podría codificar alguna de forma distinta.
- Sin conexión, la app funciona con la copia local, pero los enlaces a las fuentes (programas electorales y votaciones del Congreso) abren páginas externas y necesitan internet. Las citas sí se ven, porque van en los datos.
- El APK se firma con la clave de depuración, suficiente para instalarlo desde el portal pero no para publicarlo en Google Play.
- La app usa la paleta de colores de Material por defecto; la identidad visual del portal no se ha trasladado todavía a la app.

## 8.5. Futuras versiones

- Ampliar a otras convocatorias (autonómicas, municipales, europeas) cargando sus datos.
- Comparar la afinidad del usuario con los resultados reales tras la votación.
- Información electoral práctica (calendario, voto por correo) y recordatorios.
- Historial de resultados y tarjeta para compartir en redes.
- Versión para iOS, más idiomas (catalán, gallego, euskera) y panel web de administración.

## 8.6. Opinión personal

Me ha parecido una app interesante y me he divertido mucho haciéndola.

# 9. APÉNDICES

## 9.1. Pruebas realizadas

El proyecto tiene **82 pruebas automáticas** con flutter_test. La integración continua de GitHub Actions ejecuta en cada cambio el formato (`dart format`), el análisis estático (`flutter analyze`), todas las pruebas y una importación simulada de la elección del 23-J; la última ejecución en `main` (24/11/2026) terminó sin errores.

| Fichero | Pruebas | Qué comprueba |
|---|---|---|
| `test/domain/afinidad_test.dart` | 17 | Fórmula de coincidencia, peso doble, exclusión de saltadas y «sin postura clara» (que no equivale a 0), afinidad nula sin preguntas en común, niveles de fiabilidad y aviso global |
| `test/domain/filtro_provincia_test.dart` | 9 | Partidos por provincia: Madrid, Barcelona, Bizkaia, Navarra, Santa Cruz de Tenerife, Teruel, A Coruña y código mal formado |
| `test/domain/preguntas_descartadas_test.dart` | 5 | Descarte de afirmaciones sin diferencia (en el 23-J, solo la q23) |
| `test/data/eleccion_json_test.dart` | 22 | Lectura y validación del JSON; los dos ficheros reales (partidos, cobertura, enlaces al programa, discrepancias, candidaturas) |
| `test/data/eleccion_repository_cache_test.dart` | 12 | Caché: descarga, misma versión, versión nueva, sin conexión, Firestore colgado, datos remotos inválidos, copia corrupta |
| `test/data/formato_firestore_test.dart` | 3 | Troceado y recomposición de la elección (ida y vuelta) |
| `test/tool/escritura_firestore_test.dart` | 4 | Plan de escrituras del importador (42 escrituras en el 23-J, borrado de documentos sobrantes) |
| `test/progreso_test.dart` | 4 | Progreso tras reiniciar, marca de importante, cambio de provincia o elección, progreso corrupto |
| `test/widget_test.dart` | 6 | Pantallas: inicio (Teruel), continuar, cuestionario (responder, volver, importante, saltar), resultados (Barcelona), ficha del PSOE (programa y discrepancia), aviso global |

Ejemplos de casos de prueba del motor:

| Caso | Entrada | Resultado esperado | Resultado |
|---|---|---|---|
| Misma posición | usuario +2, partido +2 | coincidencia 1 | Correcto |
| Extremos opuestos | usuario +2, partido −2 | coincidencia 0 | Correcto |
| Un punto de distancia | usuario +1, partido +2 | coincidencia 0,75 | Correcto |
| Pregunta importante | dos preguntas, una importante | la importante pesa el doble en la media | Correcto |
| Sin postura clara | partido `null` | la pregunta no cuenta (no se trata como 0) | Correcto |
| Sin preguntas en común | ninguna respuesta coincide con una postura | afinidad `null`, partido al final | Correcto |
| CUP 23-J | 6 de 27 posturas | fiabilidad baja | Correcto |

Pruebas manuales: recorrido completo en la web publicada (29-N en Barcelona y 23-J en Teruel), recarga a mitad del cuestionario, apertura de las fuentes y comprobación de los avisos (son las capturas de este manual). El APK 1.0.0 se ha probado en un móvil real, un OnePlus Nord N10 5G con Android 11, también en modo avión: todo funciona con la copia local salvo los programas electorales, que son enlaces externos (apartado 8.4).

## 9.2. Afirmaciones del cuestionario (29-N)

| Id | Tema | Afirmación |
|---|---|---|
| q01 | Vivienda | Las administraciones deberían poder limitar el precio del alquiler en las zonas de mercado tensionado. |
| q02 | Vivienda | Debe existir un procedimiento judicial rápido para desalojar viviendas ocupadas ilegalmente en menos de 48 horas. |
| q03 | Vivienda | Los grandes propietarios de viviendas vacías deberían pagar más impuestos por mantenerlas desocupadas. |
| q04 | Economía y fiscalidad | Habría que bajar el IRPF a todos los tramos, aunque eso reduzca la recaudación. |
| q05 | Economía y fiscalidad | Los impuestos extraordinarios a la banca y a las grandes energéticas deberían mantenerse de forma permanente. |
| q06 | Economía y fiscalidad | El Impuesto sobre el Patrimonio y el de grandes fortunas deberían suprimirse. |
| q07 | Trabajo y pensiones | La jornada laboral máxima debería reducirse por ley a 37,5 horas semanales sin reducción de sueldo. |
| q08 | Trabajo y pensiones | La reforma laboral de 2021 debería derogarse. |
| q09 | Trabajo y pensiones | Las pensiones deben revalorizarse cada año según el IPC aunque haya que subir las cotizaciones. |
| q10 | Sanidad | La sanidad pública debería reducir la gestión privada de hospitales y centros de salud. |
| q11 | Sanidad | Los pacientes deberían poder elegir ser atendidos en un centro privado pagado por la sanidad pública cuando la lista de espera supere un plazo máximo. |
| q12 | Sanidad | La atención sanitaria pública debe cubrir a todas las personas residentes, también a las que están en situación irregular. |
| q13 | Educación | Las familias deberían poder elegir que el castellano sea lengua vehicular de la enseñanza de sus hijos en todo el territorio. |
| q14 | Educación | Los colegios concertados deberían dejar de recibir fondos públicos nuevos en favor de la escuela pública. |
| q15 | Educación | La educación de 0 a 3 años debería ser universal y gratuita. |
| q16 | Modelo territorial | Cataluña debería poder celebrar un referéndum de autodeterminación pactado con el Estado. |
| q17 | Modelo territorial | Las comunidades autónomas deberían asumir más competencias, incluida una mayor autonomía fiscal. |
| q18 | Modelo territorial | El Estado debería recuperar competencias autonómicas como la educación o la sanidad. |
| q19 | Inmigración | La regularización extraordinaria de inmigrantes aprobada en 2026 fue una medida acertada. |
| q20 | Inmigración | Los inmigrantes en situación irregular deberían ser expulsados en todos los casos. |
| q21 | Medio ambiente y energía | Debería alargarse la vida de las centrales nucleares más allá del calendario de cierre previsto (2027-2035). |
| q22 | Medio ambiente y energía | La lucha contra el cambio climático no debe justificar subir impuestos ni prohibir vehículos de combustión. |
| q23 | Medio ambiente y energía | Debería limitarse la ganadería intensiva y las macrogranjas. |
| q24 | Derechos y libertades | La ley de eutanasia debe mantenerse. |
| q25 | Derechos y libertades | Las personas mayores de 16 años deberían poder cambiar de sexo en el Registro Civil sin informes médicos. |
| q26 | Derechos y libertades | Las menores de 16 y 17 años deberían necesitar el consentimiento de sus padres para abortar. |
| q27 | Derechos y libertades | La Ley de Memoria Democrática debería derogarse. |

## 9.3. Justificación de los umbrales de fiabilidad

`tool/simular_fiabilidad.dart` usa el motor y los datos reales con 3.000 usuarios simulados (la mitad responde al azar y la otra mitad copia a un partido con ±1 punto de ruido) y mide cuánto se aleja el resultado del que se obtendría con más información (datos del 29-N; el 23-J da cifras casi iguales).

| Respondidas | Error medio | Error p90 | Mismo partido en 1.er lugar |
|---|---|---|---|
| 5 | 11,7 pts | 25,0 pts | 32 % |
| 8 | 8,6 pts | 18,0 pts | 40 % |
| **10** | **7,2 pts** | **15,3 pts** | **45 %** |
| 15 | 4,9 pts | 10,3 pts | 58 % |
| 20 | 3,2 pts | 6,7 pts | 69 % |

| En común con un partido | Error medio | Error p90 | Una pregunta más puede mover |
|---|---|---|---|
| 4 | 10,4 pts | 21,9 pts | 20,0 pts |
| 6 | 8,0 pts | 16,9 pts | 14,3 pts |
| **8** | **6,1 pts** | **12,9 pts** | **11,1 pts** |
| 12 | 4,0 pts | 8,9 pts | 7,7 pts |
| 16 | 2,7 pts | 5,8 pts | 5,9 pts |

Por debajo de 10 respuestas, uno de cada diez porcentajes se desvía más de 15 puntos del que daría el test completo, y por debajo de 8 preguntas en común una sola pregunta puede mover el porcentaje más de 11 puntos. Los errores bajan de forma continua y no hay un corte natural: los umbrales son una decisión razonada que se puede cambiar en `ConfigFiabilidad` sin tocar el motor.

## 9.4. Repositorio y enlaces

- Código fuente completo: se entrega en el soporte digital, como exige la normativa. Repositorio en GitHub: github.com/antonioblancaduarte23/afin.
- Portal web: https://afin-c5da7.web.app
- Aplicación web: https://afin-c5da7.web.app/app/
- APK: https://afin-c5da7.web.app/descarga.html
- Documentación técnica en el repositorio: `README.md`, `docs/formato_json.md`, `docs/fiabilidad.md`, `docs/firebase.md`, `docs/identidad_visual.md`.

# 10. BIBLIOGRAFÍA

Todas las direcciones se consultaron entre octubre y diciembre de 2026.

**Tecnología**

- Flutter. Documentación oficial. https://docs.flutter.dev
- Dart. Documentación del lenguaje. https://dart.dev/guides
- Riverpod. Documentación oficial. https://riverpod.dev
- go_router. Paquete y documentación. https://pub.dev/packages/go_router
- shared_preferences. https://pub.dev/packages/shared_preferences
- url_launcher. https://pub.dev/packages/url_launcher
- Firebase. Cloud Firestore: modelo de datos, consultas y reglas de seguridad. https://firebase.google.com/docs/firestore
- Firebase. Hosting. https://firebase.google.com/docs/hosting
- Firebase. FlutterFire (Firebase para Flutter). https://firebase.flutter.dev
- Google. API REST de Cloud Firestore. https://firebase.google.com/docs/firestore/reference/rest
- Flutter. Pruebas unitarias y de widgets. https://docs.flutter.dev/testing/overview
- Material Design 3. https://m3.material.io
- W3C. Pautas de accesibilidad WCAG 2.1. https://www.w3.org/TR/WCAG21/
- Braille Institute. Atkinson Hyperlegible. https://www.brailleinstitute.org/freefont/
- Bricolage Grotesque (Google Fonts). https://fonts.google.com/specimen/Bricolage+Grotesque

**Datos electorales**

- Boletín Oficial del Estado. Real Decreto 806/2026 de convocatoria de elecciones (BOE de 6/10/2026) y candidaturas proclamadas, BOE-A-2026-23103 (3/11/2026). https://www.boe.es
- Congreso de los Diputados. Datos abiertos: votaciones del Pleno (XIV y XV legislaturas). https://www.congreso.es
- Ministerio del Interior. Infoelectoral, resultados de las elecciones generales de 2023. https://infoelectoral.interior.gob.es
- INE. Relación de códigos de provincias. https://www.ine.es
- Programas electorales de los partidos incluidos para el 23-J de 2023 y el 29-N de 2026 (enlace a cada uno en la ficha de la app y en los ficheros JSON).
- Recopilación de programas del 29-N: github.com/jynus/programas-electorales-29n-generales-2026

**Competencia**

- Wahl-O-Mat (Bundeszentrale für politische Bildung). https://www.wahl-o-mat.de
- iSideWith. https://www.isidewith.com
- aquienvoto.org. https://aquienvoto.org
- votAndo (aplicación móvil).

**Normativa del proyecto**

- IES Portada Alta. Criterios y documentación del Proyecto Integrado (PI).
- Antonio Blanca Duarte. Anteproyecto «Afín: app multiplataforma de orientación del voto para el Congreso», v2 (26/10/2026).
