/*
 * Afín · portal web · js/contacto.js
 * Función: valida el formulario de contacto y guarda el mensaje en la
 * colección "contactos" de Cloud Firestore, sin servidor propio.
 * Las reglas de Firestore solo permiten crear documentos con estos campos
 * exactos (nombre, email, motivo, mensaje, creado) y nadie puede leerlos
 * desde la web. Incluye un campo trampa contra bots y un límite de un
 * envío por minuto en el navegador.
 * Autor: Antonio Blanca Duarte
 */
import { firebaseConfig } from './firebase-config.js';

const FIREBASE_VERSION = '10.14.1';
const MOTIVOS = ['postura', 'duda', 'error', 'otro'];
const ESPERA_MS = 60 * 1000;

const form = document.getElementById('form-contacto');
const estado = document.getElementById('estado');
const enviar = document.getElementById('enviar');
const mensaje = document.getElementById('mensaje');
const cuenta = document.getElementById('mensaje-cuenta');

function mostrarEstado(texto, ok) {
  estado.textContent = texto;
  estado.className = 'estado ' + (ok ? 'ok' : 'mal');
  estado.hidden = false;
}

function marcarError(campo, texto) {
  const contenedor = campo.closest('.campo') || campo.closest('.casilla');
  let aviso = contenedor.querySelector('.error');
  if (!texto) {
    campo.removeAttribute('aria-invalid');
    if (aviso) aviso.remove();
    return;
  }
  campo.setAttribute('aria-invalid', 'true');
  if (!aviso) {
    aviso = document.createElement('span');
    aviso.className = 'error';
    aviso.id = campo.id + '-error';
    campo.setAttribute('aria-describedby', aviso.id);
    contenedor.appendChild(aviso);
  }
  aviso.textContent = texto;
}

function validar(datos) {
  const errores = {};
  if (datos.nombre.length < 1 || datos.nombre.length > 100) errores.nombre = 'Escribe tu nombre (máximo 100 caracteres).';
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(datos.email) || datos.email.length > 200) errores.email = 'Revisa el correo: debe tener la forma nombre@dominio.es.';
  if (!MOTIVOS.includes(datos.motivo)) errores.motivo = 'Elige un motivo.';
  if (datos.mensaje.length < 10 || datos.mensaje.length > 3000) errores.mensaje = 'El mensaje debe tener entre 10 y 3000 caracteres.';
  if (!form.acepto.checked) errores.acepto = 'Marca la casilla para poder guardar tu mensaje.';
  return errores;
}

function leerUltimoEnvio() {
  try { return Number(localStorage.getItem('afin.contacto.ultimo')) || 0; } catch { return 0; }
}
function guardarUltimoEnvio() {
  try { localStorage.setItem('afin.contacto.ultimo', String(Date.now())); } catch { /* sin almacenamiento */ }
}

async function guardarEnFirestore(datos) {
  const base = `https://www.gstatic.com/firebasejs/${FIREBASE_VERSION}`;
  const { initializeApp } = await import(`${base}/firebase-app.js`);
  const { getFirestore, collection, addDoc, serverTimestamp } = await import(`${base}/firebase-firestore.js`);
  const db = getFirestore(initializeApp(firebaseConfig));
  await addDoc(collection(db, 'contactos'), { ...datos, creado: serverTimestamp() });
}

mensaje.addEventListener('input', () => {
  cuenta.textContent = `${mensaje.value.trim().length} de 3000 caracteres (mínimo 10).`;
});

form.addEventListener('submit', async (evento) => {
  evento.preventDefault();
  const datos = {
    nombre: form.nombre.value.trim(),
    email: form.email.value.trim(),
    motivo: form.motivo.value,
    mensaje: form.mensaje.value.trim(),
  };
  const errores = validar(datos);
  for (const campo of ['nombre', 'email', 'motivo', 'mensaje', 'acepto']) marcarError(form[campo], errores[campo]);
  const primero = Object.keys(errores)[0];
  if (primero) {
    form[primero].focus();
    return;
  }

  // Campo trampa: una persona no lo ve; si viene relleno, es un bot.
  if (form.web.value) {
    mostrarEstado('Mensaje enviado. Gracias.', true);
    form.reset();
    return;
  }
  const espera = leerUltimoEnvio() + ESPERA_MS - Date.now();
  if (espera > 0) {
    mostrarEstado(`Acabas de enviar un mensaje. Espera ${Math.ceil(espera / 1000)} segundos para enviar otro.`, false);
    return;
  }
  if (!firebaseConfig) {
    mostrarEstado('El formulario está bien rellenado, pero aún no está conectado a la base de datos, así que no se ha enviado.', false);
    return;
  }

  enviar.disabled = true;
  enviar.textContent = 'Enviando…';
  try {
    await guardarEnFirestore(datos);
    guardarUltimoEnvio();
    form.reset();
    cuenta.textContent = 'Entre 10 y 3000 caracteres.';
    mostrarEstado('Mensaje enviado. Te responderemos al correo que has indicado.', true);
  } catch (error) {
    console.error(error);
    mostrarEstado('No se ha podido enviar el mensaje. Comprueba tu conexión y vuelve a intentarlo.', false);
  } finally {
    enviar.disabled = false;
    enviar.textContent = 'Enviar mensaje';
  }
});
