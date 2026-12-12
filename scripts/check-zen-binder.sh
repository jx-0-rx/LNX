#!/bin/bash
set -e
echo "==> Config del kernel linux (headers instalados):"
if [ -f /usr/lib/modules/7.3.8-arch1-1/build/.config ]; then
    grep -i 'CONFIG_ANDROID_BINDER' /usr/lib/modules/7.3.8-arch1-1/build/.config || echo "sin binder"
else
    echo "no hay .config"
fi

echo "==> Descargando headers de linux-zen"
D=/tmp/zenheaders
rm -rf "$D"
mkdir -p "$D"
pacman -Sw --noconfirm --cachedir "$D" linux-zen-headers >/dev/null

PKG=$(ls -1 "$D"/linux-zen-headers-*.pkg.tar.zst | tail -1)
echo "Paquete: $PKG"
echo "==> Config linux-zen:"
tar --force-local -xOf "$PKG" usr/lib/modules/7.3.8-zen1-1/build/.config 2>/dev/null | grep -i 'CONFIG_ANDROID_BINDER' || echo "sin binder o ruta distinta"
echo "==> Archivos binder en headers zen:"
tar --force-local -tf "$PKG" | grep -i binder | head -10 || true
