// Afín · Presentación de la defensa del Proyecto Integrado
// Autor: Antonio Blanca Duarte
const pptxgen = require("pptxgenjs");
const sharp = require("sharp");
const fs = require("fs");
const path = require("path");
const React = require("react");
const RDS = require("react-dom/server");
const md = require("react-icons/md");
const { applyTheme } = require("/root/.claude/skills/synced/445e9b73-5c1a-4d14-8861-bf05249438b4_dc275d5d-4280-4ca1-a16f-fd3e7fa19d5f/pptx/scripts/apply_theme.js");

const OUT = process.argv[2] || "Presentacion_Afin.pptx";
const IMG = path.join(__dirname, "img");

// Identidad del portal (docs/identidad_visual.md)
const HEX = {
  tinta: "15202B", papel: "F3F6F6", blanco: "FFFFFF", acento: "0A7C78",
  suave: "DCEFEC", aviso: "8A5A00", avisoFondo: "FBF0D9", gris: "52616B",
  acentoOsc: "5CC8BF", linea: "D5DEDF",
};
const THEME = {
  name: "Afin",
  headFontFace: "Arial",
  bodyFontFace: "Arial",
  colors: {
    dk1: HEX.tinta, lt1: HEX.blanco, dk2: "1F3A3F", lt2: HEX.papel,
    accent1: HEX.acento, accent2: HEX.suave, accent3: HEX.aviso, accent4: HEX.avisoFondo,
    accent5: HEX.gris, accent6: HEX.acentoOsc, hlink: HEX.acento, folHlink: HEX.acento,
  },
};

const pres = new pptxgen();
pres.layout = "LAYOUT_WIDE"; // 13.333 x 7.5
pres.author = "Antonio Blanca Duarte";
pres.title = "Afín · Defensa del Proyecto Integrado";
pres.subject = "Proyecto Integrado 2º DAM · I.E.S. Portada Alta";
pres.theme = { headFontFace: THEME.headFontFace, bodyFontFace: THEME.bodyFontFace };
const C = pres.SchemeColor;
const INK = C.text1, PAPER = C.background2, WHITE = C.background1, ACC = C.accent1,
  SOFT = C.accent2, WARN = C.accent3, WARNBG = C.accent4, MUTED = C.accent5, ACCDK = C.accent6;
const W = 13.333, MX = 0.6, CW = W - 2 * MX;

// ---------- recursos gráficos ----------
async function svgPng(svg, width) {
  return "image/png;base64," + (await sharp(Buffer.from(svg), { density: 300 }).resize({ width }).png().toBuffer()).toString("base64");
}
async function icono(nombre, color, px = 256) {
  const svg = RDS.renderToStaticMarkup(React.createElement(md[nombre], { color: "#" + color, size: px }));
  return svgPng(svg, px);
}
const ICONS = {};
async function ic(nombre, color) {
  const k = nombre + color;
  if (!ICONS[k]) ICONS[k] = await icono(nombre, color);
  return ICONS[k];
}
function sz(file) { // tamaño en px de una imagen
  const b = fs.readFileSync(path.join(IMG, file));
  return { w: b.readUInt32BE(16), h: b.readUInt32BE(20) };
}

// ---------- helpers de composición ----------
const sombra = () => ({ type: "outer", color: "15202B", opacity: 0.10, blur: 6, offset: 2, angle: 90 });
function tarjeta(s, x, y, w, h, opt = {}) {
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, {
    x, y, w, h, rectRadius: 0.12, fill: { color: opt.fill || WHITE },
    line: opt.line ? { color: opt.line, width: 1 } : { type: "none" },
    shadow: opt.noShadow ? undefined : sombra(), objectName: opt.name || "Tarjeta",
  });
}
async function circuloIcono(s, nombre, x, y, d, fondo, colorIcono, nombreObj) {
  s.addShape(pres.shapes.OVAL, { x, y, w: d, h: d, fill: { color: fondo.fill }, line: { type: "none" }, objectName: (nombreObj || nombre) + " fondo" });
  const p = d * 0.56;
  s.addImage({ data: await ic(nombre, colorIcono), x: x + (d - p) / 2, y: y + (d - p) / 2, w: p, h: p, altText: nombreObj || nombre, objectName: nombreObj || nombre });
}
function txt(s, text, o) {
  s.addText(text, Object.assign({ isTextBox: true, margin: 0, valign: "top", color: INK, fontSize: 14, fontFace: "Arial" }, o));
}
function telefono(s, file, x, y, h, alt) {
  const { w: pw, h: ph } = sz(file);
  const w = h * pw / ph;
  s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: x - 0.06, y: y - 0.06, w: w + 0.12, h: h + 0.12, rectRadius: 0.1, fill: { color: WHITE }, line: { color: HEX.linea, width: 1 }, shadow: sombra(), objectName: "Marco " + alt });
  s.addImage({ path: path.join(IMG, file), x, y, w, h, altText: alt, objectName: alt });
  return w;
}
function imagen(s, file, x, y, w, alt) {
  const { w: pw, h: ph } = sz(file);
  const h = w * ph / pw;
  s.addImage({ path: path.join(IMG, file), x, y, w, h, altText: alt, objectName: alt });
  return h;
}

(async () => {
  const logoBlanco = await svgPng(fs.readFileSync(path.join(IMG, "logo-blanco.svg"), "utf8"), 1400);
  const logo = await svgPng(fs.readFileSync(path.join(IMG, "logo.svg"), "utf8"), 1400);
  const isotipo = await svgPng(fs.readFileSync(path.join(IMG, "isotipo.svg"), "utf8"), 300);
  const isoBlanco = await svgPng(fs.readFileSync(path.join(IMG, "isotipo.svg"), "utf8").replace("#15202B", "#FFFFFF").replace(/#0A7C78/g, "#5CC8BF"), 300);

  // ---------- layouts ----------
  pres.defineSlideMaster({
    title: "OSCURO",
    background: { color: INK },
    objects: [
      { placeholder: { options: { name: "title", type: "title", x: MX, y: 1.85, w: 7.9, h: 1.95, fontSize: 42, bold: true, color: WHITE, valign: "top", align: "left", margin: 0 }, text: "" } },
      { placeholder: { options: { name: "body", type: "body", x: MX, y: 4.2, w: 7.9, h: 0.7, fontSize: 24, color: ACCDK, valign: "top", align: "left", margin: 0 }, text: "" } },
    ],
  });
  pres.defineSlideMaster({
    title: "CONTENIDO",
    background: { color: PAPER },
    margin: [0.5, 0.6, 0.7, 0.6],
    objects: [
      { placeholder: { options: { name: "title", type: "title", x: MX, y: 0.42, w: CW - 0.7, h: 0.8, fontSize: 32, bold: true, color: INK, valign: "middle", align: "left", margin: 0 }, text: "" } },
      { image: { data: isotipo, x: W - MX - 0.5, y: 0.55, w: 0.5, h: 0.5 } },
      { text: { text: "Afín · Antonio Blanca Duarte · Proyecto Integrado 2º DAM", options: { x: MX, y: 7.02, w: 7, h: 0.3, fontSize: 10, color: MUTED, margin: 0, valign: "middle" } } },
    ],
    slideNumber: { x: W - MX - 0.6, y: 7.02, w: 0.6, h: 0.3, fontSize: 10, color: MUTED, align: "right", margin: 0 },
  });

  const nueva = (sec, master = "CONTENIDO") => pres.addSlide({ masterName: master, sectionTitle: sec });
  const titulo = (s, t) => s.addText(t, { placeholder: "title", align: "left" });

  // =====================================================================
  pres.addSection({ title: "Presentación" });
  // 1. Portada
  {
    const s = nueva("Presentación", "OSCURO");
    s.addImage({ data: logoBlanco, x: MX, y: 0.75, w: 3.3, h: 3.3 * 860 / 3146, altText: "Logotipo de Afín", objectName: "Logo" });
    s.addText("App multiplataforma de orientación del voto para el Congreso", { placeholder: "title", align: "left" });
    s.addText("Defensa del Proyecto Integrado", { placeholder: "body", align: "left" });
    txt(s, [
      { text: "Antonio Blanca Duarte", options: { bold: true, breakLine: true, color: WHITE } },
      { text: "Proyecto Integrado · 2º DAM · Curso 2026/2027", options: { breakLine: true, color: "C9D3D6" } },
      { text: "I.E.S. Portada Alta · 16 de diciembre de 2026", options: { color: "C9D3D6" } },
    ], { x: MX, y: 5.3, w: 7.2, h: 1.2, fontSize: 18, paraSpaceAfter: 4, objectName: "Autor y centro" });
    const h = 6.2, y = 0.65;
    const w = h * 780 / 1688;
    s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: 9.7 - 0.08, y: y - 0.08, w: w + 0.16, h: h + 0.16, rectRadius: 0.15, fill: { color: "2A3743" }, line: { type: "none" }, objectName: "Marco móvil" });
    s.addImage({ path: path.join(IMG, "06_resultados.png"), x: 9.7, y, w, h, altText: "Pantalla de resultados de Afín", objectName: "Captura resultados" });
    s.addNotes(`[0:00–0:30 · 30 s]
Buenos días. Soy Antonio Blanca Duarte, de 2º de DAM, y os presento mi Proyecto Integrado: Afín, una app multiplataforma, para Android y web, que ayuda a cada ciudadano a ver qué partidos se acercan más a sus ideas en unas elecciones al Congreso.
La he probado con dos elecciones reales: las generales del 23-J de 2023 y las del 29-N de 2026.
(Antes de empezar: tener abiertas en pestañas la app web, el portal y el móvil con el APK instalado.)`);
  }

  // 2. Problema
  {
    const s = nueva("Presentación");
    titulo(s, "Comparar ideas con propuestas cuesta mucho");
    const cards = [
      ["MdMenuBook", "Decenas", "o cientos de páginas tiene cada programa electoral. Casi nadie los lee enteros."],
      ["MdGavel", "Miles", "de votaciones en el Pleno: el voto real de cada partido está disperso."],
      ["MdMap", "52", "circunscripciones: en cada provincia se presentan candidaturas distintas."],
    ];
    const cw = (CW - 2 * 0.4) / 3, y = 1.7, h = 3.6;
    for (let i = 0; i < 3; i++) {
      const x = MX + i * (cw + 0.4);
      tarjeta(s, x, y, cw, h, { name: "Tarjeta problema " + (i + 1) });
      await circuloIcono(s, cards[i][0], x + 0.4, y + 0.4, 0.8, { fill: SOFT }, HEX.acento);
      txt(s, cards[i][1], { x: x + 0.4, y: y + 1.45, w: cw - 0.8, h: 0.8, fontSize: 34, bold: true, color: ACC, valign: "middle", objectName: "Cifra " + (i + 1) });
      txt(s, cards[i][2], { x: x + 0.4, y: y + 2.3, w: cw - 0.8, h: 1.1, fontSize: 16, objectName: "Texto " + (i + 1) });
    }
    tarjeta(s, MX, 5.65, CW, 1.0, { fill: INK, noShadow: true, name: "Banda conclusión" });
    txt(s, [
      { text: "Más de 37 millones de electores ", options: { bold: true, color: WHITE } },
      { text: "y muchos tests genéricos te comparan con partidos que ni siquiera puedes votar en tu provincia.", options: { color: "C9D3D6" } },
    ], { x: MX + 0.4, y: 5.65, w: CW - 0.8, h: 1.0, fontSize: 17, valign: "middle", objectName: "Conclusión problema" });
    s.addNotes(`[0:30–1:30 · 1 min]
¿Por qué surge? En unas generales hay mucha información, pero poca está organizada para comparar directamente lo que pienso con lo que proponen los partidos.
Los programas tienen decenas o cientos de páginas. El voto real de los partidos está repartido en miles de votaciones del Congreso.
Y un detalle que muchas herramientas olvidan: en España se vota por circunscripción. Un votante de Bizkaia, de Barcelona o de Teruel no puede elegir entre los mismos partidos.
Afín ataca esos tres problemas.`);
  }

  // 3. Competencia
  {
    const s = nueva("Presentación");
    titulo(s, "No es el primer test: se diferencia en tres cosas");
    tarjeta(s, MX, 1.6, 3.5, 4.95, { fill: WHITE, name: "Competencia" });
    txt(s, "Ya existen", { x: MX + 0.35, y: 1.85, w: 2.9, h: 0.4, fontSize: 18, bold: true, color: MUTED });
    txt(s, [
      { text: "Wahl-O-Mat", options: { bold: true, breakLine: true } }, { text: "Alemania, uso masivo", options: { color: MUTED, fontSize: 13, breakLine: true } },
      { text: "iSideWith", options: { bold: true, breakLine: true } }, { text: "plataforma internacional", options: { color: MUTED, fontSize: 13, breakLine: true } },
      { text: "Tests de medios", options: { bold: true, breakLine: true } }, { text: "solo durante la campaña", options: { color: MUTED, fontSize: 13, breakLine: true } },
      { text: "aquienvoto.org · votAndo", options: { bold: true, breakLine: true } }, { text: "iniciativas independientes en España", options: { color: MUTED, fontSize: 13 } },
    ], { x: MX + 0.35, y: 2.4, w: 2.9, h: 4.0, fontSize: 16, paraSpaceAfter: 5, objectName: "Lista competencia" });
    const dif = [
      ["MdAutorenew", "Sirve para cualquier convocatoria", "Elecciones, preguntas, partidos y posturas son datos, no código. Una elección nueva es un fichero JSON que se importa, sin publicar otra versión de la app."],
      ["MdMap", "Filtra por provincia", "Solo te compara con los partidos que puedes votar en tu circunscripción, según las candidaturas proclamadas."],
      ["MdLink", "Dice de dónde sale cada postura", "Cada posición enlaza al programa electoral (con cita) o a la votación del Congreso, para comprobarla en vez de fiarse de un porcentaje."],
    ];
    const x0 = MX + 3.9, w0 = CW - 3.9, h0 = 1.5;
    for (let i = 0; i < 3; i++) {
      const y = 1.6 + i * (h0 + 0.225);
      tarjeta(s, x0, y, w0, h0, { name: "Diferencia " + (i + 1) });
      await circuloIcono(s, dif[i][0], x0 + 0.3, y + 0.35, 0.8, { fill: ACC }, "FFFFFF");
      txt(s, (i + 1) + ". " + dif[i][1], { x: x0 + 1.35, y: y + 0.2, w: w0 - 1.6, h: 0.42, fontSize: 19, bold: true, color: ACC, valign: "middle" });
      txt(s, dif[i][2], { x: x0 + 1.35, y: y + 0.65, w: w0 - 1.6, h: 0.75, fontSize: 14 });
    }
    s.addNotes(`[1:30–3:00 · 1 min 30 s]
No pretendo ser el primero. En Alemania el Wahl-O-Mat lo usa muchísima gente, iSideWith es internacional, y en España hay tests de medios en campaña, aquienvoto.org o la app votAndo.
Afín se diferencia por combinar tres cosas:
1. Sirve para cualquier convocatoria: la app no sabe nada de ninguna elección concreta. Todo son datos. Una elección nueva es un JSON que importo con un script; no hay que publicar otra versión.
2. Filtra por provincia: solo te compara con los partidos que puedes votar en tu circunscripción.
3. Cada postura dice de dónde sale: el programa, con la cita literal y la página, o la votación del Congreso.
Además, puedes marcar los temas que más te importan, y no hay registro: tus respuestas nunca salen del dispositivo.
(Esto fue lo que pidió reforzar la revisión del anteproyecto: por eso cambió el nombre de «Brújula Electoral» a Afín.)`);
  }

  // 4. Usuarios y comercialización
  {
    const s = nueva("Presentación");
    titulo(s, "Para quién es y cómo se sostiene");
    const us = [
      ["MdPeople", "Electores indecisos", "Quieren contrastar su intuición con datos."],
      ["MdSmartphone", "Jóvenes y primeros votantes", "Usan sobre todo el móvil y no leen programas completos."],
      ["MdSchool", "Docentes, estudiantes y periodistas", "Les interesa comprobar la fuente de cada postura."],
    ];
    txt(s, "Usuarios", { x: MX, y: 1.6, w: 6, h: 0.4, fontSize: 18, bold: true, color: MUTED });
    for (let i = 0; i < 3; i++) {
      const y = 2.15 + i * 1.5;
      await circuloIcono(s, us[i][0], MX, y, 0.85, { fill: SOFT }, HEX.acento);
      txt(s, us[i][1], { x: MX + 1.1, y: y + 0.02, w: 5.2, h: 0.4, fontSize: 18, bold: true });
      txt(s, us[i][2], { x: MX + 1.1, y: y + 0.45, w: 5.2, h: 0.6, fontSize: 15, color: MUTED });
    }
    const x = 7.2, w = W - MX - x;
    tarjeta(s, x, 1.6, w, 5.0, { fill: INK, noShadow: true, name: "Modelo de negocio" });
    await circuloIcono(s, "MdEuro", x + 0.4, 1.95, 0.8, { fill: "2A3743" }, HEX.acentoOsc);
    txt(s, "Comercialización", { x: x + 1.4, y: 2.05, w: w - 1.8, h: 0.6, fontSize: 22, bold: true, color: WHITE, valign: "middle" });
    txt(s, [
      { text: "Gratis y sin publicidad para el ciudadano.", options: { bold: true, color: WHITE, breakLine: true } },
      { text: "Un test de voto pierde credibilidad si depende de anunciantes o de financiación partidista.", options: { color: "C9D3D6", breakLine: true } },
      { text: " ", options: { fontSize: 8, breakLine: true } },
      { text: "Licencia de la plataforma a terceros.", options: { bold: true, color: WHITE, breakLine: true } },
      { text: "Medios, universidades o entidades de transparencia, con su marca. Como cada elección es un fichero de datos, un cliente nuevo cuesta preparar sus datos, no un desarrollo nuevo.", options: { color: "C9D3D6" } },
    ], { x: x + 0.4, y: 3.05, w: w - 0.8, h: 3.4, fontSize: 16, paraSpaceAfter: 6, objectName: "Texto comercialización" });
    s.addNotes(`[3:00–3:45 · 45 s]
¿Para quién? Para quien duda entre varias opciones, para votantes jóvenes que viven en el móvil y para gente que quiere comprobar de dónde sale cada postura: docentes, estudiantes o periodistas.
¿Cómo se sostendría? La app es gratis y sin publicidad para el ciudadano, porque si dependiera de anunciantes o de partidos perdería credibilidad.
La vía de ingresos realista es licenciar la plataforma a medios o universidades para que la usen con su marca. Y aquí está la gracia del diseño: como cada elección es un fichero de datos, un cliente nuevo no exige desarrollo, solo preparar sus datos.`);
  }

  // 5. Objetivos
  {
    const s = nueva("Presentación");
    titulo(s, "Objetivos: 10 de 10 cumplidos");
    const obj = [
      ["O1", "Elección (lista del servidor) y provincia"],
      ["O2", "27 afirmaciones en 9 temas, escala de 5, saltar e «importante»"],
      ["O3", "Progreso guardado en el dispositivo, sin registro"],
      ["O4", "Motor independiente: 1 − |u − p| / 4, importantes ×2"],
      ["O5", "Ranking, comparativa, fuentes, programa y fiabilidad"],
      ["O6", "Firestore, JSON documentado, importador en Dart y caché sin conexión"],
      ["O7", "Dos elecciones (23-J y 29-N) con el mismo código"],
      ["O8", "82 pruebas: motor, importador y pantallas"],
      ["O9", "APK, web en Firebase Hosting y portal web"],
      ["O10", "Opcional: web con el 29-N publicada antes de votar (23/11)"],
    ];
    const cw = (CW - 0.3) / 2, ch = 0.88, gap = 0.17;
    for (let i = 0; i < 10; i++) {
      const col = i < 5 ? 0 : 1, row = i % 5;
      const x = MX + col * (cw + 0.3), y = 1.55 + row * (ch + gap);
      tarjeta(s, x, y, cw, ch, { name: "Objetivo " + obj[i][0] });
      s.addImage({ data: await ic("MdCheckCircle", HEX.acento), x: x + 0.22, y: y + (ch - 0.42) / 2, w: 0.42, h: 0.42, altText: "Cumplido", objectName: "Cumplido " + obj[i][0] });
      txt(s, obj[i][0], { x: x + 0.78, y, w: 0.65, h: ch, fontSize: 16, bold: true, color: ACC, valign: "middle" });
      txt(s, obj[i][1], { x: x + 1.4, y, w: cw - 1.6, h: ch, fontSize: 15, valign: "middle" });
    }
    s.addNotes(`[3:45–4:45 · 1 min]
Estos son los objetivos del anteproyecto, y los diez están cumplidos.
Destaco tres: el O4, el motor de cálculo, separado de la interfaz y probado; el O6, que es lo que hace la app reutilizable: Firestore, un JSON documentado y un importador; y el O7, la prueba de que funciona: dos elecciones con el mismo código.
El O10 no era obligatorio: tener la web con los datos del 29-N antes de las elecciones. Se publicó el 23 de noviembre, seis días antes.
Ahora os lo enseño funcionando.`);
  }

  // 6. Demo
  {
    const s = nueva("Presentación");
    titulo(s, "Demostración en directo");
    txt(s, [
      { text: "afin-c5da7.web.app/app/", options: { bold: true, color: ACC } },
      { text: "  ·  APK instalado en el móvil", options: { color: MUTED } },
    ], { x: MX, y: 1.3, w: CW, h: 0.4, fontSize: 16, objectName: "Enlace demo" });
    const caps = [
      ["03_provincia_elegida.png", "1. Elección y provincia"],
      ["05_pregunta_importante.png", "2. Afirmación «importante»"],
      ["06_resultados.png", "3. Ranking con fiabilidad"],
      ["08_ficha_partido.png", "4. Ficha con fuentes"],
    ];
    const h = 4.55, w = h * 780 / 1688, gap = (CW - 4 * w) / 3;
    for (let i = 0; i < 4; i++) {
      const x = MX + i * (w + gap);
      telefono(s, caps[i][0], x, 1.95, h, "Captura " + caps[i][1]);
      txt(s, caps[i][1], { x: x - 0.3, y: 6.6, w: w + 0.6, h: 0.35, fontSize: 14, bold: true, align: "center" });
    }
    s.addNotes(`[4:45–8:15 · 3 min 30 s] DEMO (guion completo en Guion_demo_y_preguntas)
Si la red o el proyector fallan, hablar sobre estas cuatro capturas, que son el mismo recorrido.
1. Inicio: elijo «Generales 29-N 2026» y la provincia Barcelona. La app dice cuántos partidos se presentan allí y cuáles.
2. Respondo 4 o 5 afirmaciones. En una marco «Este tema es importante para mí»: cuenta el doble. Salto otra. Vuelvo atrás con la flecha.
3. Recargo la página (o cierro la app): «Continuar donde lo dejé». El progreso está en el dispositivo, sin cuentas.
4. Pulso «Resultados»: ranking en barras, preguntas en común y fiabilidad. Con pocas respuestas sale el aviso global.
5. Toco Junts: enlace a su programa, comparativa pregunta a pregunta con la cita y el enlace, un aviso de discrepancia programa/voto y una postura tomada de una votación del Congreso. Abro una fuente.
6. Vuelvo al inicio, cambio a la elección del 23-J y a Teruel: otros partidos (sale Teruel Existe), mismo código.
7. Si da tiempo: el mismo recorrido en el móvil con el APK, en modo avión (funciona con la copia local).`);
  }

  // =====================================================================
  pres.addSection({ title: "Planificación" });
  // 7. Gantt
  {
    const s = nueva("Planificación");
    titulo(s, "Planificación: 136 horas en dos bloques");
    tarjeta(s, MX, 1.55, 9.3, 5.25, { name: "Marco Gantt" });
    imagen(s, "gantt.png", MX + 0.12, 1.6 + (5.15 - 9.06 * 1300 / 2352) / 2, 9.06, "Diagrama de Gantt del proyecto");
    const x = MX + 9.65, w = W - MX - x;
    const st = [["136 h", "estimadas en 14 tareas"], ["27/10 y 21–24/11", "los dos bloques de desarrollo"], ["28/10–20/11", "espera al BOE (3/11) y a los programas del 29-N"]];
    for (let i = 0; i < 3; i++) {
      const y = 1.55 + i * 1.78;
      tarjeta(s, x, y, w, 1.6, { fill: i === 0 ? INK : WHITE, noShadow: i === 0, name: "Dato planificación " + (i + 1) });
      txt(s, st[i][0], { x: x + 0.25, y: y + 0.18, w: w - 0.5, h: 0.6, fontSize: i === 0 ? 34 : 20, bold: true, color: i === 0 ? WHITE : ACC, valign: "middle", fit: "shrink" });
      txt(s, st[i][1], { x: x + 0.25, y: y + 0.85, w: w - 0.5, h: 0.65, fontSize: 13, color: i === 0 ? "C9D3D6" : MUTED });
    }
    s.addNotes(`[8:15–9:15 · 1 min]
La planificación. Es un proyecto individual: he hecho de analista, desarrollador, responsable de datos y probador.
En verde, lo real, sacado de las fechas de los commits y de las PR; en gris, lo que queda.
Hay dos bloques de desarrollo: el 27 de octubre (motor, modelo y pantallas con los datos del 23-J) y del 21 al 24 de noviembre (datos del 29-N, Firebase, portal y auditoría).
Entre medias, la franja rayada: tuve que esperar a que el BOE proclamara las candidaturas el 3 de noviembre y a que los partidos publicaran sus programas. Sin eso no podía codificar el 29-N.
Las horas son una estimación a posteriori (no llevé registro horario): unas 136.`);
  }

  // 8. Coste
  {
    const s = nueva("Planificación");
    titulo(s, "Coste: 2.259 €, casi todo mano de obra");
    tarjeta(s, MX, 1.55, 6.6, 5.25, { name: "Desglose coste" });
    txt(s, "2.259 €", { x: MX + 0.4, y: 1.8, w: 5.8, h: 1.0, fontSize: 60, bold: true, color: ACC, valign: "middle" });
    const filas = [
      ["Desarrollo · 136 h × 16 €/h", "2.176 €"],
      ["Equipo · MacBook Pro, 2 meses de amortización", "83 €"],
      ["Firebase Blaze · dentro de la cuota gratuita", "0 €"],
      ["Dominio · subdominio afin-c5da7.web.app", "0 €"],
      ["Software · libre o gratuito", "0 €"],
    ];
    for (let i = 0; i < filas.length; i++) {
      const y = 3.05 + i * 0.7;
      txt(s, filas[i][0], { x: MX + 0.4, y, w: 4.6, h: 0.55, fontSize: 15, valign: "middle" });
      txt(s, filas[i][1], { x: MX + 5.0, y, w: 1.2, h: 0.55, fontSize: 15, bold: true, align: "right", valign: "middle" });
      if (i < filas.length - 1) s.addShape(pres.shapes.LINE, { x: MX + 0.4, y: y + 0.62, w: 5.8, h: 0, line: { color: HEX.linea, width: 0.75 }, objectName: "Separador " + (i + 1) });
    }
    const x = MX + 7.0, w = W - MX - x;
    tarjeta(s, x, 1.55, w, 2.45, { fill: SOFT, noShadow: true, name: "Coste hora" });
    txt(s, [
      { text: "¿Por qué 16 €/h?", options: { bold: true, breakLine: true, fontSize: 18 } },
      { text: "22.000 € brutos de un desarrollador junior + 30 % de cotizaciones de empresa ≈ 28.600 €, entre 1.760 horas al año.", options: { fontSize: 15 } },
    ], { x: x + 0.35, y: 1.8, w: w - 0.7, h: 2.0, paraSpaceAfter: 6 });
    tarjeta(s, x, 4.35, w, 2.45, { fill: INK, noShadow: true, name: "Análisis coste" });
    txt(s, [
      { text: "Lo caro son los datos", options: { bold: true, breakLine: true, fontSize: 18, color: WHITE } },
      { text: "Leer programas y votaciones y codificar cada postura con su cita se repite en cada convocatoria. El importador hace que una elección nueva no cueste programación.", options: { fontSize: 15, color: "C9D3D6" } },
    ], { x: x + 0.35, y: 4.6, w: w - 0.7, h: 2.0, paraSpaceAfter: 6 });
    s.addNotes(`[9:15–10:00 · 45 s]
El coste total sale en 2.259 euros, y es casi todo mano de obra: 136 horas a 16 euros la hora.
Los 16 €/h salen de un sueldo bruto de junior de unos 22.000 € más las cotizaciones de empresa, repartido entre las horas de un año.
La infraestructura cuesta cero: Firebase está dentro de la cuota gratuita, uso el subdominio gratuito y todo el software es libre o gratuito. Solo imputo 83 € de amortización del portátil.
La conclusión: lo caro no es programar, es preparar los datos de cada elección. Por eso el diseño reutilizable es lo que abarata cada convocatoria nueva.`);
  }

  // =====================================================================
  pres.addSection({ title: "Diseño técnico" });
  // 9. Tecnología
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Tecnología: la que fija el anteproyecto");
    const t = [
      ["MdPhoneAndroid", "Flutter y Dart", "Flutter 3.47, Dart 3.13: Android y web con un único código"],
      ["MdTune", "Riverpod 3", "Estado reactivo: el resultado se recalcula solo"],
      ["MdLink", "go_router 18", "Rutas con URL: /partido/:id"],
      ["MdStorage", "shared_preferences", "Progreso y copia local de las elecciones"],
      ["MdCloud", "Cloud Firestore", "Elecciones en la nube (Madrid)"],
      ["MdPublic", "Firebase Hosting", "Portal, app web y APK con HTTPS"],
      ["MdBugReport", "flutter_test", "82 pruebas; fake_cloud_firestore"],
      ["MdAutorenew", "Importador en Dart", "googleapis_auth, http, crypto"],
      ["MdHistory", "Git, GitHub, Actions", "Pull requests e integración continua"],
      ["MdPalette", "Figma", "Diseño de las pantallas"],
    ];
    const cols = 5, cw = (CW - (cols - 1) * 0.25) / cols, ch = 2.45;
    for (let i = 0; i < t.length; i++) {
      const col = i % cols, row = Math.floor(i / cols);
      const x = MX + col * (cw + 0.25), y = 1.6 + row * (ch + 0.25);
      tarjeta(s, x, y, cw, ch, { name: "Tecnología " + t[i][1] });
      await circuloIcono(s, t[i][0], x + 0.25, y + 0.25, 0.7, { fill: SOFT }, HEX.acento);
      txt(s, t[i][1], { x: x + 0.25, y: y + 1.05, w: cw - 0.4, h: 0.55, fontSize: 13, bold: true, valign: "middle" });
      txt(s, t[i][2], { x: x + 0.25, y: y + 1.6, w: cw - 0.4, h: 0.75, fontSize: 13, color: MUTED });
    }
    s.addNotes(`[10:00–11:00 · 1 min]
La tecnología es exactamente la del anteproyecto.
Flutter y Dart, porque con un único código saco Android y web. Riverpod para el estado: cada vez que respondes, el resultado se recalcula solo. go_router para que cada pantalla tenga su URL, imprescindible en la web: se puede recargar o compartir. shared_preferences para el progreso y la copia local.
En el servidor, Firebase: Firestore para los datos de las elecciones y Hosting para la web, el portal y el APK. No hay servidor propio.
Para las pruebas, flutter_test, y fake_cloud_firestore para probar la caché sin conectarme a Firebase. El importador usa googleapis_auth, http y crypto.
Git y GitHub con integración continua, y Figma para el diseño.`);
  }

  // 10. Arquitectura
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Arquitectura por capas");
    tarjeta(s, MX, 1.55, CW, 5.25, { name: "Marco arquitectura" });
    { const iw = 10.4, ih = iw * 942 / 1912; imagen(s, "arq.png", MX + (CW - iw) / 2, 1.55 + (5.25 - ih) / 2, iw, "Diagrama de capas de la aplicación y servicios externos"); }
    s.addNotes(`[11:00–12:00 · 1 min]
El código está separado en capas.
Abajo, el dominio, en lib/src/domain: modelo, motor, filtro por provincia y descarte de preguntas. Es Dart puro, sin Flutter ni Firebase, así que lo pruebo aislado y el importador lo reutiliza para validar.
La capa de datos decide de dónde salen las elecciones: Firestore, la copia en el dispositivo o los JSON empaquetados.
El estado, con Riverpod, une datos, motor y progreso. Y la interfaz solo pinta.
A la derecha, lo externo: Firebase, el importador, el portal y GitHub.`);
  }

  // 11. Modelo conceptual
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Base de datos: modelo conceptual");
    const iw = 8.15, ih = iw * 1320 / 2112;
    tarjeta(s, MX, 1.55, iw + 0.3, 5.25, { name: "Marco entidad-relación" });
    imagen(s, "er.png", MX + 0.15, 1.55 + (5.25 - ih) / 2, iw, "Modelo entidad-relación de una elección");
    const x = MX + iw + 0.65, w = W - MX - x;
    txt(s, [
      { text: "Elección", options: { bold: true } }, { text: " con 52 circunscripciones, 9 bloques, 27 preguntas y 13–14 partidos.", options: { breakLine: true } },
      { text: "Partido N:M circunscripción", options: { bold: true } }, { text: ": es lo que permite el filtro por provincia.", options: { breakLine: true } },
      { text: "Postura", options: { bold: true } }, { text: " = partido × pregunta: valor −2..+2 o null, fuente, cita, enlace y discrepancia.", options: { breakLine: true } },
      { text: "Sin entidad usuario", options: { bold: true } }, { text: ": el progreso solo existe en el dispositivo.", options: {} },
    ], { x, y: 1.7, w, h: 5.0, fontSize: 16, paraSpaceAfter: 14, bullet: false, objectName: "Explicación entidad-relación" });
    s.addNotes(`[12:00–12:45 · 45 s]
La base de datos. Modelo conceptual: una elección tiene sus 52 circunscripciones, 9 bloques temáticos, 27 preguntas y sus partidos.
Partido y circunscripción es una relación muchos a muchos, y es justo lo que hace posible el filtro por provincia.
La postura es la relación entre partido y pregunta: un valor de −2 a +2, o null si no tiene postura clara, más la fuente, la cita, el enlace y, si la hay, la discrepancia entre programa y voto.
Fijaos en que no hay entidad usuario: no hay registro, y el progreso vive solo en el móvil o el navegador.`);
  }

  // 12. Firestore
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Base de datos: modelo lógico en Firestore");
    const iw = 8.2, ih = iw * 994 / 1752;
    tarjeta(s, MX, 1.55, iw + 0.3, 5.25, { name: "Marco Firestore" });
    imagen(s, "fs.png", MX + 0.15, 1.55 + (5.25 - ih) / 2, iw, "Colecciones y documentos en Cloud Firestore");
    const x = MX + iw + 0.65, w = W - MX - x;
    tarjeta(s, x, 1.55, w, 2.9, { fill: INK, noShadow: true, name: "Dato lecturas" });
    txt(s, "42", { x: x + 0.3, y: 1.7, w: w - 0.6, h: 1.1, fontSize: 66, bold: true, color: ACCDK, valign: "middle" });
    txt(s, "lecturas para cargar el 23-J, en lugar de 378 (una por postura)", { x: x + 0.3, y: 2.85, w: w - 0.6, h: 1.4, fontSize: 15, color: WHITE });
    txt(s, [
      { text: "Decisión de diseño", options: { bold: true, breakLine: true } },
      { text: "Posturas dentro de cada partido y circunscripciones dentro de la elección: Firestore cobra por documento leído y siempre se usan juntas.", options: { fontSize: 14, color: MUTED } },
    ], { x, y: 4.7, w, h: 2.1, fontSize: 16, paraSpaceAfter: 4 });
    s.addNotes(`[12:45–13:30 · 45 s]
Y así queda en Firestore, que es NoSQL de documentos, así que no aplica la tercera forma normal: he diseñado pensando en las lecturas.
Una colección elecciones; cada elección tiene dos subcolecciones, preguntas y partidos. Las posturas van dentro del documento de cada partido.
¿Por qué? Firestore factura por documento leído. Si cada postura fuera un documento, cargar el 23-J costaría 378 lecturas; así cuesta 42. Y las posturas de un partido siempre se usan juntas.
El campo version es el SHA-256 del JSON: la app solo vuelve a descargar si cambia.
La colección contactos es la del formulario del portal: solo se puede crear, nunca leer desde fuera.`);
  }

  // 13. Metodología
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Metodología: la neutralidad está en los datos");
    const m = [
      ["MdHowToVote", "Partidos", "Con diputados en la legislatura anterior (Mixto incluido) o coaliciones nuevas que los integran. El 29-N se cierra con las candidaturas del BOE."],
      ["MdQuestionAnswer", "Preguntas", "27 afirmaciones en 9 bloques, redacción neutral. La app descarta sola las que no diferencian."],
      ["MdFormatQuote", "Fuentes", "1.º programa de esa elección (cita y página); 2.º voto en el Pleno (máx. ±1). Si chocan, manda el programa y se avisa."],
      ["MdRule", "Codificación", "±2 compromiso explícito · ±1 parcial · 0 intermedio explícito · null sin postura clara (no es 0)."],
    ];
    const lw = 8.1;
    for (let i = 0; i < 4; i++) {
      const y = 1.55 + i * 1.33;
      tarjeta(s, MX, y, lw, 1.18, { name: "Metodología " + m[i][1] });
      await circuloIcono(s, m[i][0], MX + 0.25, y + 0.24, 0.7, { fill: SOFT }, HEX.acento);
      txt(s, m[i][1], { x: MX + 1.15, y: y + 0.1, w: 1.6, h: 0.98, fontSize: 16, bold: true, valign: "middle" });
      txt(s, m[i][2], { x: MX + 2.7, y: y + 0.1, w: lw - 2.95, h: 0.98, fontSize: 14, valign: "middle" });
    }
    const x = MX + lw + 0.35, w = W - MX - x;
    const st = [["29-N 2026", "13 partidos", "247 de 351 posturas con fuente", "210 de programa · 37 de votaciones"], ["23-J 2023", "14 partidos", "231 de 378 posturas con fuente", "171 de programa · 60 de votaciones"]];
    for (let i = 0; i < 2; i++) {
      const y = 1.55 + i * 2.66;
      tarjeta(s, x, y, w, 2.45, { fill: i === 0 ? INK : WHITE, noShadow: i === 0, name: "Datos " + st[i][0] });
      const c1 = i === 0 ? WHITE : INK, c2 = i === 0 ? "C9D3D6" : MUTED;
      txt(s, st[i][0] + " · " + st[i][1], { x: x + 0.3, y: y + 0.2, w: w - 0.6, h: 0.4, fontSize: 15, bold: true, color: i === 0 ? ACCDK : ACC });
      txt(s, st[i][2], { x: x + 0.3, y: y + 0.7, w: w - 0.6, h: 0.95, fontSize: 20, bold: true, color: c1 });
      txt(s, st[i][3], { x: x + 0.3, y: y + 1.7, w: w - 0.6, h: 0.55, fontSize: 13, color: c2 });
    }
    s.addNotes(`[13:30–14:45 · 1 min 15 s]
En una app así, la neutralidad depende tanto de los datos como del código, por eso el anteproyecto tiene un apartado de metodología.
Partidos: los que tuvieron diputados en la legislatura anterior y se presentan, o coaliciones nuevas que los integran. Para el 29-N cerré la lista con las candidaturas proclamadas en el BOE.
Preguntas: 27 afirmaciones en 9 bloques. Si en una todos los partidos dicen exactamente lo mismo, no sirve para diferenciar y la app la descarta sola al cargar: pasa con la q23 del 23-J.
Fuentes: primero el programa de esa elección, con cita y página; si no dice nada, el voto en el Congreso, como mucho ±1. Si se contradicen, manda el programa y la ficha muestra la discrepancia.
Y algo importante: «sin postura clara» no es un 0. El 0 es una posición intermedia explícita. Si el partido no se pronuncia, esa pregunta no cuenta.
En total, casi 500 posturas con su fuente entre las dos elecciones.`);
  }

  // 14. Motor
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Motor de afinidad");
    tarjeta(s, MX, 1.55, 7.3, 2.6, { fill: INK, noShadow: true, name: "Fórmula" });
    txt(s, "Coincidencia en cada pregunta", { x: MX + 0.4, y: 1.75, w: 6.5, h: 0.4, fontSize: 15, color: ACCDK, bold: true });
    txt(s, "1 − |usuario − partido| / 4", { x: MX + 0.4, y: 2.2, w: 6.5, h: 0.9, fontSize: 38, bold: true, color: WHITE, valign: "middle", fontFace: "Cambria" });
    txt(s, "Escala de −2 a +2: cada punto de distancia resta un 25 %.", { x: MX + 0.4, y: 3.2, w: 6.5, h: 0.7, fontSize: 15, color: "C9D3D6" });
    // escala visual
    const ex = MX, ey = 4.45, ew = 7.3;
    tarjeta(s, ex, ey, ew, 2.35, { name: "Ejemplo escala" });
    const vals = [-2, -1, 0, 1, 2], step = (ew - 1.6) / 4;
    s.addShape(pres.shapes.LINE, { x: ex + 0.8, y: ey + 1.05, w: ew - 1.6, h: 0, line: { color: HEX.linea, width: 2 }, objectName: "Eje escala" });
    for (let i = 0; i < 5; i++) {
      const cx = ex + 0.8 + i * step;
      const esU = vals[i] === 1, esP = vals[i] === 2;
      const d = esU || esP ? 0.42 : 0.24;
      s.addShape(pres.shapes.OVAL, { x: cx - d / 2, y: ey + 1.05 - d / 2, w: d, h: d, fill: { color: esP ? ACC : esU ? INK : WHITE }, line: { color: esU || esP ? (esP ? HEX.acento : HEX.tinta) : "9AA6AB", width: 1.5 }, objectName: "Punto " + vals[i] });
      txt(s, (vals[i] > 0 ? "+" : vals[i] < 0 ? "−" : "") + Math.abs(vals[i]), { x: cx - 0.4, y: ey + 1.4, w: 0.8, h: 0.3, fontSize: 13, color: MUTED, align: "center" });
      if (esU) txt(s, "Tú", { x: cx - 0.6, y: ey + 0.3, w: 1.2, h: 0.35, fontSize: 14, bold: true, align: "center" });
      if (esP) txt(s, "Partido", { x: cx - 0.6, y: ey + 0.3, w: 1.2, h: 0.35, fontSize: 14, bold: true, color: ACC, align: "center" });
    }
    txt(s, "Distancia 1  →  1 − 1/4 = 75 % de coincidencia", { x: ex + 0.4, y: ey + 1.8, w: ew - 0.8, h: 0.4, fontSize: 15, bold: true, align: "center" });
    const x = MX + 7.65, w = W - MX - x;
    const r = [
      ["MdBalance", "Media ponderada", "Afinidad = media de coincidencias; un tema «importante» pesa 2."],
      ["MdCloudOff", "No cuentan", "Preguntas saltadas ni posturas «sin postura clara»."],
      ["MdInsights", "Sin datos ≠ 0 %", "Sin preguntas en común la afinidad es null y el partido va al final."],
    ];
    for (let i = 0; i < 3; i++) {
      const y = 1.55 + i * 1.78;
      tarjeta(s, x, y, w, 1.6, { name: "Regla motor " + (i + 1) });
      await circuloIcono(s, r[i][0], x + 0.25, y + 0.42, 0.75, { fill: SOFT }, HEX.acento);
      txt(s, [{ text: r[i][1], options: { bold: true, breakLine: true, fontSize: 16 } }, { text: r[i][2], options: { fontSize: 14, color: MUTED } }],
        { x: x + 1.2, y: y + 0.18, w: w - 1.4, h: 1.3, paraSpaceAfter: 3, valign: "middle" });
    }
    s.addNotes(`[14:45–16:15 · 1 min 30 s]
El corazón de la app es el motor, en lib/src/domain/afinidad.dart.
Usuario y partido se codifican de −2 a +2. La coincidencia en una pregunta es 1 menos la distancia entre los dos, dividida entre 4. Si estamos en el mismo punto, 100 %; en los extremos opuestos, 0; y cada punto de distancia resta un 25 %. En el ejemplo, yo +1 y el partido +2: 75 %.
La afinidad con un partido es la media ponderada: los temas que marco como importantes pesan el doble.
No cuentan las preguntas que salto ni aquellas en las que el partido no tiene postura clara.
Y un detalle de diseño: si no hay ninguna pregunta en común, la afinidad es null, no 0. Presentar «0 % de afinidad» sería mentir: no es que no coincidas, es que no hay datos. Ese partido va al final del ranking.
El motor no sabe nada de Flutter: tiene 17 pruebas propias.`);
  }

  // 15. Fiabilidad
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Aviso de fiabilidad: umbrales razonados");
    const lw = 5.3;
    tarjeta(s, MX, 1.55, lw, 1.45, { fill: WARNBG, noShadow: true, name: "Aviso global" });
    txt(s, [{ text: "Aviso global", options: { bold: true, breakLine: true, color: WARN } }, { text: "Menos de 10 preguntas respondidas.", options: { fontSize: 15 } }],
      { x: MX + 0.3, y: 1.72, w: lw - 0.6, h: 1.15, fontSize: 17, paraSpaceAfter: 4 });
    tarjeta(s, MX, 3.2, lw, 3.6, { name: "Fiabilidad por partido" });
    txt(s, "Por partido", { x: MX + 0.3, y: 3.4, w: lw - 0.6, h: 0.4, fontSize: 17, bold: true });
    const niv = [["Baja", "menos de 8 preguntas en común o menos del 50 % de tus respuestas", WARN], ["Media", "entre el 50 % y el 75 %", WARN], ["Alta", "el resto", ACC]];
    for (let i = 0; i < 3; i++) {
      const y = 3.95 + i * 0.9;
      s.addShape(pres.shapes.ROUNDED_RECTANGLE, { x: MX + 0.3, y, w: 1.0, h: 0.42, rectRadius: 0.21, fill: { color: i === 2 ? SOFT : WARNBG }, line: { type: "none" }, objectName: "Etiqueta " + niv[i][0] });
      txt(s, niv[i][0], { x: MX + 0.3, y, w: 1.0, h: 0.42, fontSize: 14, bold: true, color: niv[i][2], align: "center", valign: "middle" });
      txt(s, niv[i][1], { x: MX + 1.5, y: y - 0.05, w: lw - 1.8, h: 0.75, fontSize: 14 });
    }
    const x = MX + lw + 0.35, w = W - MX - x;
    tarjeta(s, x, 1.55, w, 5.25, { name: "Gráfico simulación" });
    s.addChart(pres.charts.LINE, [
      { name: "Error p90 (puntos)", labels: ["5", "8", "10", "15", "20"], values: [25.0, 18.0, 15.3, 10.3, 6.7] },
      { name: "Error medio (puntos)", labels: ["5", "8", "10", "15", "20"], values: [11.7, 8.6, 7.2, 4.9, 3.2] },
    ], {
      x: x + 0.2, y: 1.7, w: w - 0.4, h: 4.0, objectName: "Error según respuestas",
      showTitle: true, title: "Error frente al test completo según preguntas respondidas", titleFontSize: 14, titleColor: HEX.tinta, titleFontFace: "+mn-lt",
      chartColors: [HEX.aviso, HEX.acento], lineSize: 3, lineDataSymbol: "circle", lineDataSymbolSize: 8,
      showValue: false,
      catAxisLabelColor: HEX.gris, valAxisLabelColor: HEX.gris, catAxisLabelFontSize: 12, valAxisLabelFontSize: 11, catAxisLabelFontFace: "+mn-lt", valAxisLabelFontFace: "+mn-lt",
      showCatAxisTitle: true, catAxisTitle: "Preguntas respondidas", catAxisTitleColor: HEX.gris, catAxisTitleFontSize: 12,
      valGridLine: { color: "E3E8E9", size: 0.75 }, catGridLine: { style: "none" }, valAxisMinVal: 0, valAxisMaxVal: 30,
      showLegend: true, legendPos: "b", legendFontSize: 12, legendColor: HEX.tinta, legendFontFace: "+mn-lt",
    });
    txt(s, "Simulación con 3.000 usuarios sobre los datos reales del 29-N (tool/simular_fiabilidad.dart). Razonados, no calibrados con usuarios reales: la app no recoge datos de uso.",
      { x: x + 0.3, y: 5.85, w: w - 0.6, h: 0.8, fontSize: 12, color: MUTED, objectName: "Nota simulación" });
    s.addNotes(`[16:15–17:15 · 1 min]
El anteproyecto promete un aviso de fiabilidad, pero no fija cifras. Las he fijado así: aviso global con menos de 10 respuestas; por partido, fiabilidad baja con menos de 8 preguntas en común o menos de la mitad de tus respuestas, media hasta el 75 %, y alta por encima.
¿De dónde salen? Hice una simulación con 3.000 usuarios sobre los datos reales: la mitad responde al azar y la otra mitad copia a un partido con algo de ruido. Mido cuánto se aleja el porcentaje del que saldría con el test completo.
Con 10 respuestas, uno de cada diez resultados se desvía más de 15 puntos; con 5, hasta 25. No hay un corte natural: la curva baja de forma continua.
Por eso lo digo claro: son umbrales razonados, no calibrados con usuarios reales, porque por diseño la app no recoge datos de uso. Están en un único objeto, ConfigFiabilidad, y se cambian sin tocar el motor.`);
  }

  // 16. Código relevante
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Código relevante: funciona sin conexión");
    const cw = 7.6;
    tarjeta(s, MX, 1.55, cw, 5.25, { fill: "1B2733", noShadow: true, name: "Bloque de código" });
    txt(s, "lib/src/data/eleccion_repository_cache.dart", { x: MX + 0.3, y: 1.72, w: cw - 0.6, h: 0.35, fontSize: 12, color: ACCDK, fontFace: "Courier New" });
    const codigo = [
      ["final local = _copiaLocal(id);", ""],
      ["try {", ""],
      ["  final version = await remota.version(id)", ""],
      ["      .timeout(espera);", "  // 1 lectura"],
      ["  if (local != null &&", ""],
      ["      prefs.getString(claveVersion(id)) == version) {", ""],
      ["    return local;", "  // nada nuevo"],
      ["  }", ""],
      ["  final json = await remota.descargar(id).timeout(espera);", ""],
      ["  final eleccion = eleccionDesdeJson(json);", "  // valida"],
      ["  await prefs.setString(claveJson(id), jsonEncode(json));", ""],
      ["  await prefs.setString(claveVersion(id), version);", ""],
      ["  return eleccion;", ""],
      ["} on Object {", ""],
      ["  return local ?? await respaldo.cargar(id);", "  // sin red"],
      ["}", ""],
    ];
    const runs = [];
    codigo.forEach(([c, com], i) => {
      const last = i === codigo.length - 1;
      runs.push({ text: c, options: { color: "E6EDEF", breakLine: !com && !last } });
      if (com) runs.push({ text: com, options: { color: "7FD1C9", breakLine: !last } });
    });
    txt(s, runs, { x: MX + 0.3, y: 2.15, w: cw - 0.5, h: 4.5, fontSize: 12, fontFace: "Courier New", lineSpacingMultiple: 1.05, objectName: "Código caché" });
    const x = MX + cw + 0.35, w = W - MX - x;
    const p = [
      ["Tres niveles", "Firestore → copia en el dispositivo → JSON empaquetado. La app siempre arranca."],
      ["Solo descarga si hay cambios", "Compara la versión (SHA-256): una sola lectura."],
      ["Valida antes de guardar", "Un documento roto en el servidor no pisa una copia buena."],
      ["Importador atómico", "Escribe todo en un único commit: nunca queda a medias."],
    ];
    for (let i = 0; i < 4; i++) {
      const y = 1.55 + i * 1.33;
      tarjeta(s, x, y, w, 1.18, { name: "Idea código " + (i + 1) });
      txt(s, [{ text: p[i][0], options: { bold: true, breakLine: true, fontSize: 15 } }, { text: p[i][1], options: { fontSize: 13, color: MUTED } }],
        { x: x + 0.25, y: y + 0.12, w: w - 0.5, h: 0.95, paraSpaceAfter: 2, valign: "middle" });
    }
    s.addNotes(`[17:15–18:30 · 1 min 15 s]
De todo el código, enseño este fragmento porque resume cómo se cumple «funciona sin conexión».
Primero toma la copia local. Pide a Firestore solo la versión de la elección: una lectura. Si coincide con la que tengo, no descargo nada.
Si ha cambiado, descargo la elección, y antes de guardarla la valido con las mismas reglas que el importador: así un documento roto en el servidor nunca sustituye a una copia buena.
Si cualquier cosa falla, sin red, Firebase caído o un timeout, devuelvo la copia local o, si no hay, los JSON empaquetados en la app.
Y el otro extremo, el importador, escribe todos los documentos en un único commit atómico: o se publica la elección entera o no se publica nada.
(Si piden más código: el motor en afinidad.dart, el descarte en preguntas_descartadas.dart, el troceado en formato_firestore.dart.)`);
  }

  // 17. Portal
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Portal web: requisito del Proyecto Integrado");
    const iw = 7.9, ih = iw * 1200 / 1920; // 4.94
    tarjeta(s, MX, 1.55, iw + 0.2, ih + 0.2, { name: "Marco portal" });
    imagen(s, "portal_index.png", MX + 0.1, 1.65, iw, "Página de inicio del portal web");
    const x = MX + iw + 0.55, w = W - MX - x;
    const it = ["Logo e identidad propios", "Quiénes somos", "Qué ofrecemos", "Contacto: formulario → Firestore", "Descarga del APK con huella SHA-256", "HTML, CSS y JS sin dependencias"];
    for (let i = 0; i < it.length; i++) {
      const y = 1.6 + i * 0.75;
      s.addImage({ data: await ic("MdCheckCircle", HEX.acento), x, y: y + 0.08, w: 0.38, h: 0.38, altText: "Incluido", objectName: "Check portal " + (i + 1) });
      txt(s, it[i], { x: x + 0.55, y, w: w - 0.55, h: 0.55, fontSize: 16, valign: "middle" });
    }
    txt(s, "afin-c5da7.web.app", { x, y: 6.35, w, h: 0.4, fontSize: 17, bold: true, color: ACC });
    s.addNotes(`[18:30–19:15 · 45 s]
La normativa exige un portal web con logo, quiénes somos, qué ofrecemos, contacto y descarga. Está publicado en Firebase Hosting, en el mismo proyecto: el portal en la raíz, la app web en /app/ y el APK en /descargas.
El formulario de contacto guarda los mensajes en Firestore; las reglas solo permiten crear, con campos y tamaños fijos, y nadie puede leerlos desde fuera.
La página de descarga muestra la huella SHA-256 del APK para comprobar que no se ha alterado.
El logo son dos círculos que se superponen, tú y un partido; la zona común es la afinidad. Los colores evitan a propósito los de los grandes partidos.`);
  }

  // 18. Seguridad
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Seguridad y privacidad");
    const c = [
      ["MdLock", "Tus respuestas no salen del dispositivo", "Sin registro y sin ninguna escritura en Firestore desde la app."],
      ["MdHttps", "Todo por HTTPS", "TLS usa criptografía asimétrica para autenticar al servidor y acordar la clave de sesión."],
      ["MdSecurity", "Reglas de Firestore", "Elecciones de solo lectura; contactos solo crear, con campos y tamaños fijos y sin lectura pública."],
      ["MdKey", "Secretos fuera del repositorio", "La clave del importador solo está en el equipo del autor; el APK publica su huella SHA-256."],
    ];
    const cw = (CW - 0.35) / 2, ch = 2.15;
    for (let i = 0; i < 4; i++) {
      const x = MX + (i % 2) * (cw + 0.35), y = 1.55 + Math.floor(i / 2) * (ch + 0.3);
      tarjeta(s, x, y, cw, ch, { name: "Seguridad " + (i + 1) });
      await circuloIcono(s, c[i][0], x + 0.35, y + 0.35, 0.85, { fill: SOFT }, HEX.acento);
      txt(s, c[i][1], { x: x + 1.45, y: y + 0.35, w: cw - 1.75, h: 0.5, fontSize: 18, bold: true, valign: "middle" });
      txt(s, c[i][2], { x: x + 1.45, y: y + 0.95, w: cw - 1.75, h: 1.05, fontSize: 15, color: MUTED });
    }
    txt(s, "Mejora futura (no está en el anteproyecto): cifrar cada mensaje de contacto con una clave pública propia del proyecto.",
      { x: MX, y: 6.4, w: CW, h: 0.4, fontSize: 13, italic: true, color: MUTED, objectName: "Nota cifrado" });
    s.addNotes(`[19:15–20:00 · 45 s]
Seguridad y privacidad. La más importante: tus respuestas no salen nunca del dispositivo. La app no escribe nada en Firestore.
Todo el tráfico va por HTTPS. TLS ya usa criptografía de clave asimétrica para autenticar el servidor y acordar la clave de la sesión.
Las reglas de Firestore dejan las elecciones en solo lectura y el formulario solo puede crear mensajes, con campos fijos.
La clave de la cuenta de servicio del importador nunca ha estado en el repositorio.
Cifrar además cada mensaje del formulario con una clave pública propia no estaba en el anteproyecto, así que lo dejo como mejora futura.`);
  }

  // 19. Pruebas
  {
    const s = nueva("Diseño técnico");
    titulo(s, "Pruebas: 82 automáticas en cada cambio");
    const lw = 7.6;
    tarjeta(s, MX, 1.55, lw, 5.25, { name: "Gráfico pruebas" });
    const filas = [["Lectura y validación del JSON", 22], ["Motor de afinidad", 17], ["Caché y modo sin conexión", 12], ["Filtro por provincia", 9], ["Pantallas (widgets)", 6], ["Descarte de afirmaciones", 5], ["Plan de escrituras del importador", 4], ["Progreso guardado", 4], ["Formato Firestore (ida y vuelta)", 3]].reverse();
    s.addChart(pres.charts.BAR, [{ name: "Pruebas", labels: filas.map(f => f[0]), values: filas.map(f => f[1]) }], {
      x: MX + 0.2, y: 1.7, w: lw - 0.4, h: 4.95, barDir: "bar", objectName: "Pruebas por fichero",
      showTitle: true, title: "Pruebas por área (flutter_test)", titleFontSize: 14, titleColor: HEX.tinta, titleFontFace: "+mn-lt",
      chartColors: [HEX.acento], showLegend: false, barGapWidthPct: 45,
      showValue: true, dataLabelPosition: "outEnd", dataLabelFontSize: 12, dataLabelColor: HEX.tinta, dataLabelFontFace: "+mn-lt",
      catAxisLabelColor: HEX.tinta, catAxisLabelFontSize: 12, catAxisLabelFontFace: "+mn-lt", valAxisHidden: true,
      valGridLine: { style: "none" }, catGridLine: { style: "none" }, catAxisLineShow: false,
    });
    const x = MX + lw + 0.35, w = W - MX - x;
    tarjeta(s, x, 1.55, w, 3.25, { fill: INK, noShadow: true, name: "Integración continua" });
    txt(s, "GitHub Actions en cada cambio", { x: x + 0.3, y: 1.75, w: w - 0.6, h: 0.4, fontSize: 16, bold: true, color: WHITE });
    const pasos = ["dart format", "flutter analyze", "flutter test (82)", "importación simulada del 23-J"];
    for (let i = 0; i < pasos.length; i++) {
      const y = 2.35 + i * 0.58;
      s.addShape(pres.shapes.OVAL, { x: x + 0.3, y: y + 0.06, w: 0.34, h: 0.34, fill: { color: ACC }, line: { type: "none" }, objectName: "Paso CI " + (i + 1) });
      txt(s, String(i + 1), { x: x + 0.3, y: y + 0.06, w: 0.34, h: 0.34, fontSize: 12, bold: true, color: WHITE, align: "center", valign: "middle" });
      txt(s, pasos[i], { x: x + 0.8, y, w: w - 1.1, h: 0.46, fontSize: 15, color: WHITE, valign: "middle", fontFace: "Courier New" });
    }
    tarjeta(s, x, 5.0, w, 1.8, { name: "Pruebas manuales" });
    txt(s, [{ text: "Pruebas manuales", options: { bold: true, breakLine: true, fontSize: 16 } },
      { text: "Web: ", options: { bold: true, fontSize: 12, color: MUTED } }, { text: "recorrido completo (29-N y 23-J), recarga a mitad y fuentes.", options: { fontSize: 12, color: MUTED, breakLine: true } },
      { text: "Android: ", options: { bold: true, fontSize: 12, color: MUTED } }, { text: "OnePlus Nord N10 5G (Android 11), también en modo avión: solo los programas necesitan conexión.", options: { fontSize: 12, color: MUTED } }],
      { x: x + 0.3, y: 5.15, w: w - 0.6, h: 1.55, paraSpaceAfter: 3 });
    s.addNotes(`[20:00–21:00 · 1 min]
La normativa pide que el código esté libre de errores y que haya una batería de pruebas. Hay 82 pruebas automáticas con flutter_test.
Las que más: la validación del JSON, 22, porque si los datos están mal todo lo demás da igual; y el motor, 17: la fórmula, el peso doble, que «sin postura» no cuente como 0, la afinidad nula y los niveles de fiabilidad.
La caché tiene 12: descarga, misma versión, versión nueva, sin conexión, Firestore colgado, datos inválidos y copia corrupta.
Y hay pruebas de widgets de las pantallas principales.
En cada cambio, GitHub Actions pasa el formato, el análisis estático, todas las pruebas y una importación simulada. La última ejecución en main terminó sin errores. Además, lo he probado a mano: el recorrido completo en la web publicada y el APK instalado en un móvil real, un OnePlus Nord N10 5G con Android 11, también en modo avión: funciona con la copia local, y lo único que necesita internet son los programas electorales, porque son enlaces externos.
(Si da tiempo y lo piden: lanzar flutter test en directo, tarda menos de un minuto.)`);
  }

  // =====================================================================
  pres.addSection({ title: "Cierre" });
  // 20. Conclusiones
  {
    const s = nueva("Cierre");
    titulo(s, "Conclusiones");
    const cols = [
      ["Cumplido", SOFT, ACC, ["Los 10 objetivos del anteproyecto", "Android y web con un único código", "Dos elecciones con el mismo código", "Web del 29-N publicada el 23/11, antes de votar"]],
      ["Cambios justificados", WHITE, INK, ["27 afirmaciones en vez de «unas 25»", "Posturas dentro del partido en Firestore (42 lecturas)", "Comparativa dentro de la ficha de cada partido", "29-N: Frente Amplio y UPC; Teruel Existe fuera (sin diputados en la XV)"]],
      ["Limitaciones", WARNBG, WARN, ["Pocas posturas con fuente en algunos partidos (CC: 10 de 27)", "Codificación manual, aunque citada y revisada", "APK con firma de depuración", "La app aún no usa la identidad del portal"]],
    ];
    const cw = (CW - 2 * 0.3) / 3;
    for (let i = 0; i < 3; i++) {
      const x = MX + i * (cw + 0.3);
      tarjeta(s, x, 1.55, cw, 4.25, { fill: cols[i][1], noShadow: i !== 1, name: "Conclusión " + cols[i][0] });
      txt(s, cols[i][0], { x: x + 0.3, y: 1.75, w: cw - 0.6, h: 0.45, fontSize: 19, bold: true, color: cols[i][2] });
      txt(s, cols[i][3].map((t, j) => ({ text: t, options: { bullet: { indent: 15 }, breakLine: j < cols[i][3].length - 1 } })),
        { x: x + 0.3, y: 2.35, w: cw - 0.6, h: 3.3, fontSize: 14, paraSpaceAfter: 9 });
    }
    tarjeta(s, MX, 6.0, CW, 0.8, { fill: INK, noShadow: true, name: "Lección" });
    txt(s, [{ text: "Lo más costoso no fue programar: ", options: { bold: true, color: WHITE } }, { text: "fue preparar casi 500 posturas, cada una con su cita o su votación.", options: { color: "C9D3D6" } }],
      { x: MX + 0.35, y: 6.0, w: CW - 0.7, h: 0.8, fontSize: 16, valign: "middle" });
    s.addNotes(`[21:00–22:00 · 1 min]
Para terminar. Se han cumplido todos los objetivos del anteproyecto, y el opcional también.
Hay cambios, todos justificados y documentados en el manual: uso 27 afirmaciones en lugar de «unas 25»; en Firestore las posturas van dentro del partido por el ahorro de lecturas; la comparativa está en la ficha de cada partido; y en el 29-N los partidos salen de aplicar el criterio a las candidaturas del BOE: Sumar no se presenta y su sucesor es Frente Amplio, entra la coalición UPC y Teruel Existe no, porque no tuvo diputados en la XV.
Y soy honesto con las limitaciones: algunos partidos tienen pocas posturas con fuente, y la app lo avisa con la fiabilidad; la codificación es manual; el APK va firmado con la clave de depuración; y la app todavía no usa los colores del portal.
Lo que más he aprendido: en un proyecto de datos, lo caro no es el código, son los datos.`);
  }

  // 21. Mejoras futuras
  {
    const s = nueva("Cierre");
    titulo(s, "Mejoras futuras");
    const m = [
      ["MdHowToVote", "Otras convocatorias", "Autonómicas, municipales y europeas, cargando sus datos"],
      ["MdCompareArrows", "Resultados reales", "Comparar tu afinidad con lo que votó tu provincia"],
      ["MdCalendarMonth", "Información práctica", "Calendario, voto por correo y recordatorios"],
      ["MdShare", "Historial y compartir", "Resultados anteriores y tarjeta para redes"],
      ["MdTranslate", "iOS e idiomas", "iOS; catalán, gallego y euskera; panel web de administración"],
      ["MdVerified", "Del propio desarrollo", "Firma de publicación y Google Play; identidad visual en la app; cifrado de los mensajes"],
    ];
    const cols = 3, cw = (CW - 2 * 0.3) / cols, ch = 2.4;
    for (let i = 0; i < m.length; i++) {
      const x = MX + (i % cols) * (cw + 0.3), y = 1.55 + Math.floor(i / cols) * (ch + 0.3);
      tarjeta(s, x, y, cw, ch, { fill: i === 5 ? SOFT : WHITE, noShadow: i === 5, name: "Mejora " + (i + 1) });
      await circuloIcono(s, m[i][0], x + 0.3, y + 0.3, 0.75, { fill: i === 5 ? WHITE : SOFT }, HEX.acento);
      txt(s, m[i][1], { x: x + 0.3, y: y + 1.2, w: cw - 0.6, h: 0.4, fontSize: 17, bold: true });
      txt(s, m[i][2], { x: x + 0.3, y: y + 1.62, w: cw - 0.6, h: 0.7, fontSize: 14, color: MUTED });
    }
    s.addNotes(`[22:00–22:30 · 30 s]
Las mejoras futuras son las que ya marcaba el anteproyecto como fuera de alcance: otras convocatorias, que gracias al diseño son solo datos; comparar con los resultados reales; información práctica; historial y compartir; e iOS, más idiomas y un panel de administración.
Y tres que han salido del propio desarrollo: firmar el APK para publicarlo en Google Play, llevar la identidad visual del portal a la app y cifrar los mensajes de contacto con clave pública.`);
  }

  // 22. Gracias
  {
    const s = nueva("Cierre", "OSCURO");
    s.addImage({ data: logoBlanco, x: MX, y: 0.75, w: 3.3, h: 3.3 * 860 / 3146, altText: "Logotipo de Afín", objectName: "Logo" });
    s.addText("Gracias", { placeholder: "title", align: "left" });
    s.addText("¿Preguntas?", { placeholder: "body", align: "left" });
    txt(s, [
      { text: "Portal  ", options: { color: "C9D3D6" } }, { text: "afin-c5da7.web.app", options: { bold: true, color: WHITE, breakLine: true } },
      { text: "App web  ", options: { color: "C9D3D6" } }, { text: "afin-c5da7.web.app/app/", options: { bold: true, color: WHITE, breakLine: true } },
      { text: "APK  ", options: { color: "C9D3D6" } }, { text: "afin-c5da7.web.app/descarga.html", options: { bold: true, color: WHITE } },
    ], { x: MX, y: 5.0, w: 7.5, h: 1.5, fontSize: 18, paraSpaceAfter: 6, objectName: "Enlaces" });
    s.addImage({ data: isoBlanco, x: 8.9, y: 1.6, w: 3.9, h: 3.9, altText: "Isotipo de Afín", objectName: "Isotipo grande" });
    s.addNotes(`[22:30–22:45 · 15 s] (quedan unos 2 minutos de margen antes de las preguntas)
Esto es Afín. Muchas gracias. Quedo a vuestra disposición para preguntas; si queréis, puedo enseñar cualquier parte del código o hacer un cambio en directo.
(Respuestas preparadas en Guion_demo_y_preguntas. Las diapositivas de anexo vienen después de esta.)`);
  }

  // =====================================================================
  pres.addSection({ title: "Anexo" });
  {
    const s = nueva("Anexo");
    titulo(s, "Anexo: avisos y fuentes en la app");
    const caps = [["09_fuente_votacion.png", "Postura de una votación"], ["10_discrepancia.png", "Discrepancia programa/voto"], ["13_pocas_respuestas.png", "Aviso por pocas respuestas"], ["12_eleccion_2023.png", "Misma app, elección 23-J"]];
    const h = 4.75, w = h * 780 / 1688, gap = (CW - 4 * w) / 3;
    for (let i = 0; i < 4; i++) {
      const x = MX + i * (w + gap);
      telefono(s, caps[i][0], x, 1.6, h, "Captura " + caps[i][1]);
      txt(s, caps[i][1], { x: x - 0.3, y: 6.5, w: w + 0.6, h: 0.35, fontSize: 14, bold: true, align: "center" });
    }
    s.addNotes(`Diapositiva de respaldo para preguntas (no se presenta). Úsala si preguntan por las discrepancias, por el aviso de fiabilidad o por la reutilización con el 23-J, o si la demo en directo falla.`);
  }
  {
    const s = nueva("Anexo");
    titulo(s, "Anexo: navegación entre pantallas");
    const iw = 10.2, ih = iw * 860 / 2072;
    tarjeta(s, MX, 1.55, CW, ih + 0.3, { name: "Marco navegación" });
    imagen(s, "nav.png", MX + (CW - iw) / 2, 1.7, iw, "Esquema de navegación de la aplicación");
    txt(s, "Cuatro pantallas con URL propia (/, /cuestionario, /resultados, /partido/:id): en la web se puede recargar o compartir cualquier pantalla y vuelve al mismo punto.",
      { x: MX, y: 1.55 + ih + 0.5, w: CW, h: 0.7, fontSize: 15, color: MUTED });
    s.addNotes(`Diapositiva de respaldo para preguntas (no se presenta): esquema de navegación con go_router.`);
  }

  await pres.writeFile({ fileName: OUT });
  await applyTheme(OUT, THEME);
  console.log("ok", OUT);
})().catch(e => { console.error(e); process.exit(1); });
