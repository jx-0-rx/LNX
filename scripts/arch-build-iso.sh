#!/bin/bash
# Construye una ISO Arch releng de prueba para validar archiso dentro de WSL.
# Ejecutar como root en la distro LNX-Arch.
set -euo pipefail

echo "==> Loop devices"
losetup -f

echo "==> Preparando perfil releng"
rm -rf /home/lnx/lnx-iso /home/lnx/iso-work /home/lnx/iso-out
cp -r /usr/share/archiso/configs/releng /home/lnx/lnx-iso
mkdir -p /home/lnx/iso-work /home/lnx/iso-out
cd /home/lnx

echo "==> mkarchiso"
mkarchiso -v -w /home/lnx/iso-work -o /home/lnx/iso-out /home/lnx/lnx-iso

echo "==> Resultado"
ls -lh /home/lnx/iso-out
echo "ISO OK"
