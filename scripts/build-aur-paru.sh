#!/bin/bash
# Construye paru-bin (AUR helper) y lo añade al repo local.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Ejecutar como lnx"; exit 1; fi
AUR="$HOME/aur"; REPO="$HOME/repo"
mkdir -p "$AUR" "$REPO"
cd "$AUR"
if [ ! -d paru-bin/.git ]; then
    rm -rf paru-bin
    git clone https://aur.archlinux.org/paru-bin.git
fi
cd paru-bin
makepkg -s --noconfirm --needed --cleanbuild --skippgpcheck
cp -v ./*.pkg.tar.zst "$REPO/"
repo-add "$REPO/lnx-local.db.tar.gz" "$REPO"/*.pkg.tar.zst
echo "PARU OK"
