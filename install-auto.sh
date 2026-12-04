#!/usr/bin/env bash
# ============================================================================
# MoviVIP Network — Auto-instalador universal  (v10.1.12)
# Detecta arquitectura, descarga el instalador correcto y lo ejecuta.
# Generado por cmd/stup. No editar a mano.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/install-auto.sh \
#     | bash -s -- TU_CLAVE_DE_LICENCIA
# ============================================================================
set -euo pipefail

MV_VERSION="10.1.12"
BASE="https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/stubs"

declare -A MV_SHA=(
  [setup-linux-amd64]="b66119f7612e4b41e30cdf85c5fc23542bbca69720b5c02ea38fdf628520f8f7"
  [setup-linux-arm64]="5ab2ec5336e18f1147291a04d3b3ed56e5070c7c09b1004838aa1f0fa7474f71"
  [setup-linux-armv7]="80453f4d2b15426272d27a9219e4f15d95d3362cc3fae4e54e1f2b3b1887427b"
  [setup-linux-armv6]="00383a89532cf0c948b3189826534441dc460966ecfb95604182994f56323389"
  [setup-linux-armv5]="131ff97b8fa8d41bf19a01e26988a45cdb41205517c8abdb594cd97fce83cad3"
  [setup-linux-386]="603cea28374c752642c1ad860878544312b5f03f9e70f39f7b7da52cbda781a3"
  [setup-linux-loong64]="19fae87e41a5e8aa69e19d6d3a154950ef40d4c297c1b0b2c36be694bc2030c3"
  [setup-linux-mips]="38090553a76dfbe5393307fa910b8a62d8ca3319e61a0bef72b5d2178344eef0"
  [setup-linux-mipsle]="25b330b8a2d0a620059260c025c63d9479f0b9ed69036f67c71d04769aa357df"
  [setup-linux-mips64]="0a9131671762493bfc5a58ccac0b037d97510db376071051416dde6ab5d467bc"
  [setup-linux-mips64le]="0093a69991002a970f1655a2f961587b63ed2b6213df5db2d5b442310ad7fc43"
  [setup-linux-ppc64]="6c6bf8cc32f338b126d1d83f8e72cefd9540a25f3109a1dd3ac72867887698da"
  [setup-linux-ppc64le]="6b4480ff94626f949b5d8eae401f796aa8a3b47be3a0e80d0ca5c892182fdf48"
  [setup-linux-riscv64]="fdd37815b9d94ca0bfb6e3a52adfed20f37029101a8f09cd5f6640613f454b40"
  [setup-linux-s390x]="4459557fcc72ee2d49d448e2d10184f34bd9e12d72bd8d607ffb175bb24bee77"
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
