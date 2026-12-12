#!/bin/bash
# Construye binder_linux-dkms-git y lo añade al repo local.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Ejecutar como lnx"; exit 1; fi

AUR="$HOME/aur"
REPO="$HOME/repo"
mkdir -p "$AUR" "$REPO"

cd "$AUR"
if [ ! -d binder_linux-dkms-git/.git ]; then
    rm -rf binder_linux-dkms-git
    git clone https://aur.archlinux.org/binder_linux-dkms-git.git
fi
cd binder_linux-dkms-git
makepkg -s --noconfirm --needed --cleanbuild --skippgpcheck
cp -v ./*.pkg.tar.zst "$REPO/"
repo-add "$REPO/lnx-local.db.tar.gz" "$REPO"/*.pkg.tar.zst
ls -lh "$REPO"
echo "BINDER GIT OK"
