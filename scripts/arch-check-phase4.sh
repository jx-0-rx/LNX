#!/bin/bash
set -e
pacman -Sy >/dev/null 2>&1
for p in wine winetricks wine-mono wine-gecko msitools cabextract unzip; do
    if pacman -Si "$p" >/dev/null 2>&1; then
        v=$(pacman -Si "$p" | awk -F': ' '/^Version/{print $2; exit}')
        echo "$p: OFICIAL ($v)"
    else
        echo "$p: NO OFICIAL (AUR?)"
    fi
done
