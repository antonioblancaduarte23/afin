#!/usr/bin/env bash
# Afín · scripts/build_hosting.sh
# Función: prepara build/hosting/, la carpeta pública de Firebase Hosting.
#   /            portal web estático (carpeta portal/)
#   /app/        app Flutter web, compilada con --base-href /app/
#   /descargas/  APK de Android y su huella SHA-256, si se ha compilado
# Uso: scripts/build_hosting.sh [--apk]   (--apk compila también el APK)
# Después: firebase deploy --only hosting
# Autor: Antonio Blanca Duarte
set -euo pipefail

raiz="$(cd "$(dirname "$0")/.." && pwd)"
cd "$raiz"
salida="build/hosting"

if [[ "${1:-}" == "--apk" ]]; then
  flutter build apk --release
fi

flutter build web --release --base-href /app/

rm -rf "$salida"
mkdir -p "$salida/app" "$salida/descargas"
cp -R portal/. "$salida/"
cp -R build/web/. "$salida/app/"

apk="build/app/outputs/flutter-apk/app-release.apk"
if [[ -f "$apk" ]]; then
  cp "$apk" "$salida/descargas/afin.apk"
  version="$(grep -E '^version:' pubspec.yaml | awk '{print $2}' | cut -d+ -f1)"
  if command -v sha256sum >/dev/null; then
    huella="$(sha256sum "$salida/descargas/afin.apk" | awk '{print $1}')"
  else
    huella="$(shasum -a 256 "$salida/descargas/afin.apk" | awk '{print $1}')"
  fi
  printf '%s  afin.apk\nversion=%s\n' "$huella" "$version" > "$salida/descargas/afin.apk.sha256"
  echo "APK $version copiado ($huella)"
else
  echo "Aviso: no hay APK en $apk; la página de descarga enlazará a un fichero que no existe." >&2
  echo "       Ejecuta scripts/build_hosting.sh --apk para incluirlo." >&2
fi

echo "Listo: $salida"
