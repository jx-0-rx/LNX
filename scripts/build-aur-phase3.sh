#!/bin/bash
# Construye los paquetes AUR necesarios para LNX OS y crea el repo local.
# Ejecutar como usuario lnx (no root):
#   wsl -d LNX-Arch -u lnx -- bash /mnt/c/.../scripts/build-aur-phase3.sh
set -euo pipefail

if [ "$(id -u)" -eq 0 ]; then
    echo "ERROR: ejecutar como usuario lnx, no root"
    exit 1
fi

AUR="$HOME/aur"
REPO="$HOME/repo"
mkdir -p "$AUR" "$REPO"

build_pkg() {
    local pkg="$1"
    cd "$AUR"
    if [ ! -d "$pkg/.git" ]; then
        rm -rf "$pkg"
        git clone "https://aur.archlinux.org/$pkg.git"
    fi
    cd "$pkg"
    makepkg -s --noconfirm --needed --cleanbuild --skippgpcheck
    cp -v ./*.pkg.tar.zst "$REPO/"
}

echo "==> binder_linux-dkms"
build_pkg binder_linux-dkms

echo "==> gnome-shell-extension-gsconnect"
build_pkg gnome-shell-extension-gsconnect

echo "==> Creando repo local"
repo-add "$REPO/lnx-local.db.tar.gz" "$REPO"/*.pkg.tar.zst
ls -lh "$REPO"
echo "AUR PHASE3 OK"
