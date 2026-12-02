#!/usr/bin/env bash
# ============================================================================
# MoviVIP Network — Auto-instalador universal  (v10.1.11)
# Detecta arquitectura, descarga el instalador correcto y lo ejecuta.
# Generado por cmd/stup. No editar a mano.
#
# Uso:
#   curl -fsSL https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/install-auto.sh \
#     | bash -s -- TU_CLAVE_DE_LICENCIA
# ============================================================================
set -euo pipefail

MV_VERSION="10.1.11"
BASE="https://raw.githubusercontent.com/studioanime977/MoviVIPNetwork/main/stubs"

declare -A MV_SHA=(
  [setup-linux-amd64]="a829fafcf6dd4531ad9b90fe0e7263e686c65140daa9378186b389bcebda1444"
  [setup-linux-arm64]="bda4a2621d959e32704647deca3434ce68a1bcb7961bee4f602d33802811776e"
  [setup-linux-armv7]="cd99842e92ad414eceb3e5084e716f9fbe671d1f85fed0e9914105a9b159b76b"
  [setup-linux-armv6]="022fa42bcc1c225a6c6e0bafd46ff417a1c5d6baef143e2e796aa2df3a667dff"
  [setup-linux-armv5]="ecbbc95179faa9c0fefa4acf1c03169629109b5780d9463ad1c2b157aec450e8"
  [setup-linux-386]="77fa5bfc9f1c80df6880b938ec182f7cccb3c7580bf9a2b43a8b58c35c121f31"
  [setup-linux-loong64]="33821e0176396975deb074a9cadd6aea023c5d8aba2dd89bb6752274bdffacad"
  [setup-linux-mips]="e52b24705fa6b52dc64cc51915a7ef2fe789d17f08076e4795bd0fa178d41e5a"
  [setup-linux-mipsle]="54371eb3b075efcc1f2b5b20417ec804b3e4995440fa9e0e59badec4e5449589"
  [setup-linux-mips64]="24cdf343dca75bad2c8afeb4f117b8d0386df4342eada8f9a1461db22ec9177a"
  [setup-linux-mips64le]="0872a9d14429a0df1751c5f9f9c4d6a44eb7c3f66d028bf4cf4a10421a9d463c"
  [setup-linux-ppc64]="b67649364a20487ea29a313a16c442a6d935baa87e805b40c89b75cf5404de27"
  [setup-linux-ppc64le]="c59a87fe30e7b2f01e9ae038de477aef24200558450665c4d9d007e9b19277df"
  [setup-linux-riscv64]="50da5a2bf2e93fb74af70ddd1d4841e617676f4b299d0f1d6cc8af84382856b1"
  [setup-linux-s390x]="b77c4fccc7bf6a2d14e7559ec6bfd6771c4e67e06fcd7a0f45f92197b4e9d7a1"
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
