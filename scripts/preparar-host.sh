#!/bin/bash
# Preparación del host Ubuntu 24.04 (WSL2) para construir LFS 13.1-systemd.
# Uso: bash preparar-host.sh
set -euo pipefail

ROOT=/mnt/c/Users/naira/Downloads/LNX
export DEBIAN_FRONTEND=noninteractive

echo "==> Actualizando índices de apt"
sudo apt-get update

echo "==> Instalando dependencias del host LFS y utilidades"
sudo apt-get install -y --no-install-recommends \
    build-essential bison m4 texinfo gawk python3 perl \
    xz-utils wget git patch bc time file

echo "==> Ajustando alternativas"
# awk debe ser gawk
if [ "$(readlink -f /usr/bin/awk 2>/dev/null)" != "$(readlink -f /usr/bin/gawk)" ]; then
    sudo update-alternatives --set awk /usr/bin/gawk || sudo ln -sf /usr/bin/gawk /usr/bin/awk
fi
# yacc debe ser bison
if ! command -v yacc >/dev/null 2>&1; then
    sudo ln -sf /usr/bin/bison /usr/bin/yacc
fi
# /bin/sh debe ser bash (requisito del libro LFS)
if [ "$(readlink -f /bin/sh)" != "$(readlink -f /bin/bash)" ]; then
    sudo ln -sfn bash /bin/sh
fi

echo "==> Ejecutando version-check.sh del libro LFS"
mkdir -p "$ROOT/docs/entorno"
bash "$ROOT/scripts/lfs-version-check.sh" 2>&1 | tee "$ROOT/docs/entorno/version-check.txt"

echo "==> Listo. Revisa docs/entorno/version-check.txt"
