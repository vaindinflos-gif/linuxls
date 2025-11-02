#!/usr/bin/env bash
set -euo pipefail
# Descarga segura y resiliente de la ISO virtio-win
# Uso:
#   sudo bash /workspaces/pc/setup-virtio-iso.sh             # descarga a /workspaces/pc/virtio-win-latest.iso
#   sudo bash /workspaces/pc/setup-virtio-iso.sh --out PATH --url URL --force
# Si se exporta CHECKSUM (sha256) se verificará después de la descarga.

OUT_DEFAULT="/workspaces/pc/virtio-win-latest.iso"
URL_DEFAULT="https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso"
FALLBACK_URLS=(
  "https://download.fedoraproject.org/pub/epel/virtio-win/virtio-win.iso"
  "https://people.redhat.com/ralko/virtio-win/virtio-win.iso"
)

out="$OUT_DEFAULT"
url="$URL_DEFAULT"
force=false

usage() {
  cat <<EOF
setup-virtio-iso.sh - Descargar virtio-win ISO (robusto)

Opciones:
  --out PATH     Archivo de salida (default: $OUT_DEFAULT)
  --url URL      URL primaria a descargar
  --force        Forzar descarga aun si el archivo existe
  --help         Mostrar este mensaje
EOF
  exit 0
}

while [ $# -gt 0 ]; do
  case "$1" in
    --out) out="$2"; shift 2 ;;
    --url) url="$2"; shift 2 ;;
    --force) force=true; shift ;;
    --help) usage ;;
    *) echo "Argumento desconocido: $1" >&2; usage ;;
  esac
done

tmp="$(mktemp --suffix=.iso)"
trap 'rm -f "$tmp"' EXIT

mkdir -p "$(dirname "$out")"

if [ -f "$out" ] && [ "$force" = false ]; then
  size=$(stat -c%s "$out" 2>/dev/null || echo 0)
  if [ "$size" -gt 1048576 ]; then
    echo "Archivo ya existe y parece válido: $out (size=${size} bytes). Use --force para volver a descargar."
    exit 0
  else
    echo "Archivo existente inválido o muy pequeño, se reemplazará."
  fi
fi

download_with_curl() {
  echo "Intentando descargar con curl desde: $1"
  curl --fail --location --retry 5 --retry-delay 2 --connect-timeout 15 --continue-at - -o "$tmp" "$1"
}

download_with_wget() {
  echo "Fallback: intentando wget desde: $1"
  wget -c -O "$tmp" "$1"
}

echo "Descargando ISO virtio..."
# intentar URL primaria y luego fallbacks
tried=0
success=false
urls=( "$url" "${FALLBACK_URLS[@]}" )
for u in "${urls[@]}"; do
  tried=$((tried+1))
  if command -v curl >/dev/null 2>&1; then
    if download_with_curl "$u"; then success=true; fi
  fi
  if [ "$success" = false ] && command -v wget >/dev/null 2>&1; then
    if download_with_wget "$u"; then success=true; fi
  fi
  if [ "$success" = true ]; then
    echo "Descarga completada desde: $u"
    break
  else
    echo "No se pudo descargar desde: $u"
  fi
done

if [ "$success" = false ]; then
  echo "ERROR: no se pudo descargar la ISO desde las URLs probadas." >&2
  exit 2
fi

# comprobar tamaño mínimo razonable (>10 MiB)
min_size=$((10 * 1024 * 1024))
actual_size=$(stat -c%s "$tmp" 2>/dev/null || echo 0)
if [ "$actual_size" -lt "$min_size" ]; then
  echo "ERROR: el archivo descargado es demasiado pequeño (${actual_size} bytes). Abortando." >&2
  exit 3
fi

# checksum opcional
if [ -n "${CHECKSUM:-}" ]; then
  echo "Verificando SHA256..."
  echo "${CHECKSUM}  $tmp" | sha256sum -c - || { echo "ERROR: checksum no coincide"; exit 4; }
fi

mv -f "$tmp" "$out"
chmod 644 "$out"
echo "ISO guardada en: $out (size=${actual_size} bytes)"
exit 0
``` 

Comandos rápidos:
- Hacer ejecutable: sudo chmod +x /workspaces/pc/setup-virtio-iso.sh
- Ejecutar: sudo /workspaces/pc/setup-virtio-iso.sh
- Forzar descarga: sudo /workspaces/pc/setup-virtio-iso.sh --force
- Verificar con checksum: export CHECKSUM="<sha256>" && sudo /workspaces/pc/setup-virtio-iso.sh --force// filepath: /workspaces/pc/setup-virtio-iso.sh
#!/usr/bin/env bash
set -euo pipefail
# Descarga segura y resiliente de la ISO virtio-win
# Uso:
#   sudo bash /workspaces/pc/setup-virtio-iso.sh             # descarga a /workspaces/pc/virtio-win-latest.iso
#   sudo bash /workspaces/pc/setup-virtio-iso.sh --out PATH --url URL --force
# Si se exporta CHECKSUM (sha256) se verificará después de la descarga.

OUT_DEFAULT="/workspaces/pc/virtio-win-latest.iso"
URL_DEFAULT="https://fedorapeople.org/groups/virt/virtio-win/direct-downloads/stable-virtio/virtio-win.iso"
FALLBACK_URLS=(
  "https://download.fedoraproject.org/pub/epel/virtio-win/virtio-win.iso"
  "https://people.redhat.com/ralko/virtio-win/virtio-win.iso"
)

out="$OUT_DEFAULT"
url="$URL_DEFAULT"
force=false

usage() {
  cat <<EOF
setup-virtio-iso.sh - Descargar virtio-win ISO (robusto)

Opciones:
  --out PATH     Archivo de salida (default: $OUT_DEFAULT)
  --url URL      URL primaria a descargar
  --force        Forzar descarga aun si el archivo existe
  --help         Mostrar este mensaje
EOF
  exit 0
}

while [ $# -gt 0 ]; do
  case "$1" in
    --out) out="$2"; shift 2 ;;
    --url) url="$2"; shift 2 ;;
    --force) force=true; shift ;;
    --help) usage ;;
    *) echo "Argumento desconocido: $1" >&2; usage ;;
  esac
done

tmp="$(mktemp --suffix=.iso)"
trap 'rm -f "$tmp"' EXIT

mkdir -p "$(dirname "$out")"

if [ -f "$out" ] && [ "$force" = false ]; then
  size=$(stat -c%s "$out" 2>/dev/null || echo 0)
  if [ "$size" -gt 1048576 ]; then
    echo "Archivo ya existe y parece válido: $out (size=${size} bytes). Use --force para volver a descargar."
    exit 0
  else
    echo "Archivo existente inválido o muy pequeño, se reemplazará."
  fi
fi

download_with_curl() {
  echo "Intentando descargar con curl desde: $1"
  curl --fail --location --retry 5 --retry-delay 2 --connect-timeout 15 --continue-at - -o "$tmp" "$1"
}

download_with_wget() {
  echo "Fallback: intentando wget desde: $1"
  wget -c -O "$tmp" "$1"
}

echo "Descargando ISO virtio..."
# intentar URL primaria y luego fallbacks
tried=0
success=false
urls=( "$url" "${FALLBACK_URLS[@]}" )
for u in "${urls[@]}"; do
  tried=$((tried+1))
  if command -v curl >/dev/null 2>&1; then
    if download_with_curl "$u"; then success=true; fi
  fi
  if [ "$success" = false ] && command -v wget >/dev/null 2>&1; then
    if download_with_wget "$u"; then success=true; fi
  fi
  if [ "$success" = true ]; then
    echo "Descarga completada desde: $u"
    break
  else
    echo "No se pudo descargar desde: $u"
  fi
done

if [ "$success" = false ]; then
  echo "ERROR: no se pudo descargar la ISO desde las URLs probadas." >&2
  exit 2
fi

# comprobar tamaño mínimo razonable (>10 MiB)
min_size=$((10 * 1024 * 1024))
actual_size=$(stat -c%s "$tmp" 2>/dev/null || echo 0)
if [ "$actual_size" -lt "$min_size" ]; then
  echo "ERROR: el archivo descargado es demasiado pequeño (${actual_size} bytes). Abortando." >&2
  exit 3
fi

# checksum opcional
if [ -n "${CHECKSUM:-}" ]; then
  echo "Verificando SHA256..."
  echo "${CHECKSUM}  $tmp" | sha256sum -c - || { echo "ERROR: checksum no coincide"; exit 4; }
fi

mv -f "$tmp" "$out"
chmod 644 "$out"
echo "ISO guardada en: $out (size=${actual_size} bytes)"
exit 0
``` 

Comandos rápidos:
- Hacer ejecutable: sudo chmod +x /workspaces/pc/setup-virtio-iso.sh
- Ejecutar: sudo /workspaces/pc/setup-virtio-iso.sh
- Forzar descarga: sudo /workspaces/pc/setup-virtio-iso.sh --force
- Verificar con checksum: export CHECKSUM="<sha256>" && sudo /workspaces/pc/setup-virtio-iso.sh --force