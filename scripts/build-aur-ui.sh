#!/bin/bash
# Compila extensiones AUR para la capa de escritorio LNX (Windows/macOS presets).
# Ejecutar como usuario lnx.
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

for p in \
    gnome-shell-extension-dash-to-dock \
    gnome-shell-extension-unite \
    gnome-shell-extension-blur-my-shell \
    gnome-shell-extension-just-perfection-desktop
do
    echo "==> $p"
    build_pkg "$p"
done

echo "==> Actualizando repo local"
repo-add "$REPO/lnx-local.db.tar.gz" "$REPO"/*.pkg.tar.zst
ls -lh "$REPO"
echo "AUR UI OK"
