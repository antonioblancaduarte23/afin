/*
 * Afín · portal web · js/descarga.js
 * Función: muestra la huella SHA-256 y la versión del APK publicado.
 * Lee descargas/afin.apk.sha256 (lo genera scripts/build_hosting.sh);
 * si no existe, deja el texto por defecto de la página.
 * Autor: Antonio Blanca Duarte
 */
(function () {
  'use strict';
  var huella = document.getElementById('apk-huella');
  if (!huella || !window.fetch) return;
  fetch('descargas/afin.apk.sha256', { cache: 'no-cache' })
    .then(function (r) { return r.ok ? r.text() : null; })
    .then(function (texto) {
      if (!texto) return;
      var lineas = texto.trim().split(/\r?\n/);
      var hash = (lineas[0] || '').split(/\s+/)[0];
      if (/^[0-9a-f]{64}$/i.test(hash)) huella.textContent = hash;
      var version = /^version\s*=\s*(\S+)/m.exec(texto);
      if (version) document.getElementById('apk-version').textContent = version[1];
    })
    .catch(function () { /* sin huella publicada */ });
})();
