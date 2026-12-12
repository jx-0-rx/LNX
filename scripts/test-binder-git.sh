#!/bin/bash
# Prueba de compilación del módulo binder (AUR git) contra linux-headers 7.3.8.
set -e

echo "==> Instalando linux-headers"
pacman -S --needed --noconfirm linux-headers >/dev/null

PKG=$(ls -1 /home/lnx/repo/binder_linux-dkms-git-*.pkg.tar.zst | tail -1)
echo "Paquete: $PKG"

D=/tmp/binder-git
rm -rf "$D"
mkdir -p "$D"
tar --force-local -xf "$PKG" -C "$D"

echo "==> dkms.conf:"
find "$D/usr/src" -name dkms.conf -exec cat {} \;

SRC=$(dirname "$(find "$D/usr/src" -name dkms.conf | head -1)")
echo "==> Fuente: $SRC"
ls "$SRC" | head -20

echo "==> Headers:"
ls -l /usr/lib/modules/7.3.8-arch1-1/build

echo "==> Compilando módulo"
make -C /usr/lib/modules/7.3.8-arch1-1/build M="$SRC" modules -j8

echo "BINDER COMPILE OK"
