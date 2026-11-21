/*
 * Afín · portal web · js/calculo.js
 * Función: ejemplo interactivo de la portada. Calcula la coincidencia en
 * una pregunta con la misma fórmula que el motor de la app:
 * coincidencia = 1 − |usuario − partido| / 4, en la escala −2..+2.
 * Autor: Antonio Blanca Duarte
 */
(function () {
  'use strict';
  var POSTURA_PARTIDO = 1;
  var grupo = document.getElementById('escala-usuario');
  if (!grupo) return;
  var formula = document.getElementById('formula');
  var porcentaje = document.getElementById('porcentaje');
  var barra = document.getElementById('barra');

  function coincidencia(usuario, partido) {
    return 1 - Math.abs(usuario - partido) / 4;
  }

  function signo(n) {
    return n < 0 ? '−' + Math.abs(n) : String(n);
  }

  function mostrar(usuario) {
    var c = coincidencia(usuario, POSTURA_PARTIDO);
    var pct = Math.round(c * 100);
    formula.textContent = '1 − |' + signo(usuario) + ' − ' + signo(POSTURA_PARTIDO) + '| / 4';
    porcentaje.textContent = pct + ' %';
    barra.style.width = pct + '%';
    grupo.querySelectorAll('button').forEach(function (b) {
      b.setAttribute('aria-pressed', String(Number(b.dataset.v) === usuario));
    });
  }

  grupo.addEventListener('click', function (e) {
    var b = e.target.closest('button[data-v]');
    if (b) mostrar(Number(b.dataset.v));
  });
  mostrar(2);
})();
