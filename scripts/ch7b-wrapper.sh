#!/bin/bash
# LFS 13.1-systemd — Capítulo 7 (parte B, orquestador):
# ejecuta ch7b-dentro-chroot.sh dentro del chroot y desmonta al terminar.
# Ejecutar como xt con sudo:
#   bash /mnt/c/Users/naira/Downloads/LNX/scripts/ch7b-wrapper.sh
set -euo pipefail

export LFS=/mnt/lfs
SCRIPT=/mnt/c/Users/naira/Downloads/LNX/scripts/ch7b-dentro-chroot.sh

echo "==> Copiando script al chroot"
sudo cp -v "$SCRIPT" "$LFS/root/ch7b.sh"
sudo chmod +x "$LFS/root/ch7b.sh"

echo "==> Entrando en el chroot"
sudo chroot "$LFS" /usr/bin/env -i \
    HOME=/root \
    TERM="${TERM:-xterm}" \
    PATH=/usr/bin:/usr/sbin \
    MAKEFLAGS="-j${JOBS:-8}" \
    JOBS="${JOBS:-8}" \
    /bin/bash /root/ch7b.sh

echo "==> Limpiando script temporal"
sudo rm -f "$LFS/root/ch7b.sh"

echo "==> Desmontando sistemas virtuales"
sudo mountpoint -q "$LFS/dev/shm" && sudo umount "$LFS/dev/shm" || true
sudo umount "$LFS/dev/pts" 2>/dev/null || true
sudo umount "$LFS/sys" 2>/dev/null || true
sudo umount "$LFS/proc" 2>/dev/null || true
sudo umount "$LFS/run" 2>/dev/null || true
sudo umount "$LFS/dev" 2>/dev/null || true

echo "==> Estado final del capítulo 7:"
sudo chroot "$LFS" /usr/bin/env -i PATH=/usr/bin:/usr/sbin /bin/bash -c 'echo "chroot OK"; ls /tools 2>/dev/null || echo "/tools eliminado"'
