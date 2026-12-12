#!/bin/bash
# Comprueba disponibilidad de paquetes y estructura del perfil releng
set -e
pacman -Sy >/dev/null 2>&1
for p in steam lutris gamemode lib32-gamemode mangohud lib32-mangohud goverlay dconf gnome-console gnome-system-monitor nautilus; do
  if pacman -Si "$p" >/dev/null 2>&1; then
    echo "$p: OK"
  else
    echo "$p: NO ENCONTRADO"
  fi
done
echo "--- syslinux:"
ls /usr/share/archiso/configs/releng/syslinux/
grep -R '^APPEND' /usr/share/archiso/configs/releng/syslinux/ | head
echo "--- grub:"
grep -R 'vmlinuz' /usr/share/archiso/configs/releng/grub/ | head
