#!/bin/bash
# Prepara la distro de build: multilib + verificación de paquetes de gaming + info de kernel params
set -e

if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
    sed -i '/^#\[multilib\]/{s/^#//;n;s/^#//}' /etc/pacman.conf
fi
echo "--- multilib en host:"
grep -A1 '^\[multilib\]' /etc/pacman.conf

pacman -Sy >/dev/null 2>&1

echo "--- paquetes:"
for p in steam lib32-gamemode lib32-mangohud lib32-vulkan-radeon lib32-mesa lib32-libpipewire; do
    if pacman -Si "$p" >/dev/null 2>&1; then echo "$p: OK"; else echo "$p: FALTA"; fi
done

echo "--- profiledef.sh:"
cat /usr/share/archiso/configs/releng/profiledef.sh

echo "--- KERNEL_PARAMS:"
grep -R "KERNEL_PARAMS\|kernel_params" /usr/bin/mkarchiso /usr/share/archiso 2>/dev/null | head -20
