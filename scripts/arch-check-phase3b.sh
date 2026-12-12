#!/bin/bash
# Comprueba paquetes extra para Fase 3
set -e
pacman -Sy >/dev/null 2>&1
for p in waydroid-image waydroid-image-gapps android-udev zenity; do
    if pacman -Si "$p" >/dev/null 2>&1; then
        v=$(pacman -Si "$p" | awk -F': ' '/^Version/{print $2; exit}')
        echo "$p: OFICIAL ($v)"
    else
        echo "$p: NO OFICIAL (AUR?)"
    fi
done
