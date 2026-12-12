#!/bin/bash
set -e
echo "==> Actualizando file DBs"
pacman -Fy >/dev/null 2>&1 || true

for p in linux linux-zen linux-lts; do
    echo "########## $p"
    if pacman -Si "$p" >/dev/null 2>&1; then
        echo "disponible: $(pacman -Si "$p" | awk -F': ' '/^Version/{print $2; exit}')"
        pacman -Fl "$p" 2>/dev/null | grep -i binder | head -10 || echo "(sin binder en la lista de archivos)"
    else
        echo "no disponible"
    fi
done

echo "==> Config linux-zen (remoto):"
curl -sL --max-time 30 "https://gitlab.archlinux.org/archlinux/packaging/packages/linux-zen/-/raw/main/config" | grep -iE 'CONFIG_ANDROID_BINDER' || echo "no se pudo leer o no hay binder"

echo "==> Config linux (remoto):"
curl -sL --max-time 30 "https://gitlab.archlinux.org/archlinux/packaging/packages/linux/-/raw/main/config" | grep -iE 'CONFIG_ANDROID_BINDER' || echo "no se pudo leer o no hay binder"
