#!/bin/bash
# Comprueba disponibilidad de paquetes oficiales para la Fase 3 (Android/Waydroid)
set -e
pacman -Sy >/dev/null 2>&1
for p in waydroid binder_linux-dkms python-gbinder libgbinder libglibutil scrcpy android-tools gnome-shell-extension-gsconnect lxc dnsmasq linux-headers dkms; do
    if pacman -Si "$p" >/dev/null 2>&1; then
        v=$(pacman -Si "$p" | awk -F': ' '/^Version/{print $2; exit}')
        echo "$p: OFICIAL ($v)"
    else
        echo "$p: NO OFICIAL (AUR?)"
    fi
done
