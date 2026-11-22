#!/usr/bin/env bash
# ============================================================================
# MoviVIP Network — Auto-instalador universal  (v10.1.10)
# Detecta arquitectura, descarga el instalador correcto y lo ejecuta.
# Generado por cmd/stup. No editar a mano.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/install-auto.sh \
#     | bash -s -- TU_CLAVE_DE_LICENCIA
# ============================================================================
set -euo pipefail

MV_VERSION="10.1.10"
BASE="https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/stubs"

declare -A MV_SHA=(
  [setup-linux-amd64]="ce49183c9d550e88355252091bd768f4d21c1f6df22001afa96b838c8fd50547"
  [setup-linux-arm64]="16a2cf6508074d79523c84d42678ce9cb593f993942fbb627094e3e85820d733"
  [setup-linux-armv7]="5a701c8f8444cc9037cefe5841cada50eec464b2239b97fd33052cb0a0e81042"
  [setup-linux-armv6]="88534d67bdfe35048f2ed4764631146f15ea3ea70bdfc3ee0fd7da7045396809"
  [setup-linux-armv5]="1fc4ab664c06129603faa4df57330d21fc6cfc80b5d68fb77a1abf1acd392920"
  [setup-linux-386]="2aea0301c1ce94d4d6652a5ba65f60b11649f8498d71d80b739893507fe813d8"
  [setup-linux-loong64]="96fbdbb435306b1dcb88a6293bd2768b09509d996a73d6c71632a8b036b8b01e"
  [setup-linux-mips]="7cbbd79b25e1f83cae9aa1f00857f4e39bdce91b55f295913546d46388378340"
  [setup-linux-mipsle]="650aa386080c5d4ab4e3c10ff898d1b6192f23ef0d50a164098ad621d723b2ff"
  [setup-linux-mips64]="522d5387c9c4275915d151626a70250eca28a5db7275908ad4c8b5aa5beae830"
  [setup-linux-mips64le]="29c8f377e4dcdc4ef5e6b40e10e376699ecad9f863c4131ade8fdde3e903c75c"
  [setup-linux-ppc64]="1fbe4c9da279b98b551c3543d14e5533952a330f92bf18fa27e42d337a05e702"
  [setup-linux-ppc64le]="2656fae4d57a227990b46c95d6475396e6b9ce7970fc1771266fd32782ca86d7"
  [setup-linux-riscv64]="3420b78409a3fa4a5ff1ad7b91c258050df9d0a70ab0550797a31c38c5a159cc"
  [setup-linux-s390x]="ff0ad6d3b013d024f3e72792505583ef242bcb2b228ee4ae48e72751b40ec8df"
)

if ! command -v curl >/dev/null 2>&1; then
    apt-get update -y >/dev/null 2>&1
    apt-get install -y curl >/dev/null 2>&1
fi
command -v sha256sum >/dev/null 2>&1 || { echo "[ERROR] sha256sum no disponible" >&2; exit 1; }

KEY="${1:-}"
ARCH="$(uname -m)"
case "$ARCH" in
    x86_64|amd64)     FILE="setup-linux-amd64" ;;
    aarch64|arm64)    FILE="setup-linux-arm64" ;;
    armv7l|armhf|armv7) FILE="setup-linux-armv7" ;;
    armv8l)           FILE="setup-linux-armv7" ;;
    armv6l)           FILE="setup-linux-armv6" ;;
    armv5l)           FILE="setup-linux-armv5" ;;
    i386|i686)        FILE="setup-linux-386" ;;
    loongarch64)      FILE="setup-linux-loong64" ;;
    mips64el|mips64le) FILE="setup-linux-mips64le" ;;
    mips64)           FILE="setup-linux-mips64" ;;
    mipsel)           FILE="setup-linux-mipsle" ;;
    mips)             FILE="setup-linux-mips" ;;
    ppc64le)          FILE="setup-linux-ppc64le" ;;
    ppc64)            FILE="setup-linux-ppc64" ;;
    riscv64)          FILE="setup-linux-riscv64" ;;
    s390x)            FILE="setup-linux-s390x" ;;
    *) echo "[ERROR] Arquitectura desconocida: $ARCH" >&2; exit 1 ;;
esac

(( EUID == 0 )) || { echo "[ERROR] Ejecutar como root" >&2; exit 1; }

EXPECT="${MV_SHA[$FILE]:-}"
[[ -n "$EXPECT" ]] || { echo "[ERROR] Sin hash registrado para ${FILE}" >&2; exit 1; }

TMP="$(mktemp "/tmp/${FILE}.XXXXXX")" || { echo "[ERROR] No se pudo crear un archivo temporal" >&2; exit 1; }
trap 'rm -f -- "$TMP"' EXIT
URL="${BASE}/${FILE}?h=${EXPECT}"
curl -fL --progress-bar -o "$TMP" "$URL" || { echo "[ERROR] Descarga fallida" >&2; exit 1; }
chmod +x "$TMP"

ACTUAL="$(sha256sum "$TMP" | awk '{ print $1 }')"
if [[ "$EXPECT" != "$ACTUAL" ]]; then
    echo "[ERROR] SHA256 no coincide (descarga corrupta o manipulada)" >&2
    echo "  esperado: ${EXPECT}" >&2
    echo "  obtenido: ${ACTUAL}" >&2
    exit 1
fi

if [[ -n "$KEY" ]]; then
    "$TMP" "$KEY"
else
    "$TMP"
fi
