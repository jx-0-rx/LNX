#!/bin/bash
# LFS 13.1-systemd — Capítulo 7 (parte A, fuera del chroot):
# cambio de propietario y sistemas de archivos virtuales del kernel.
# Ejecutar como xt con sudo:
#   bash /mnt/c/Users/naira/Downloads/LNX/scripts/ch7a-kernfs.sh
set -euo pipefail

export LFS=/mnt/lfs

if ! mountpoint -q "$LFS"; then
    echo "ERROR: $LFS no está montado. Ejecuta scripts/crear-imagen.sh"
    exit 1
fi

echo "==> 7.2 Cambiando la propiedad de los directorios"
sudo chown --from lfs -R root:root $LFS/{usr,var,etc,tools}
case $(uname -m) in
  x86_64) sudo chown --from lfs -R root:root $LFS/lib64 ;;
esac

echo "==> 7.3 Preparando sistemas de archivos virtuales del kernel"
sudo mkdir -pv $LFS/{dev,proc,sys,run}

sudo mount -v --bind /dev $LFS/dev

sudo mount -vt devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
sudo mount -vt proc proc $LFS/proc
sudo mount -vt sysfs sysfs $LFS/sys
sudo mount -vt tmpfs tmpfs $LFS/run

if [ -h $LFS/dev/shm ]; then
  sudo install -v -d -m 1777 $LFS$(realpath /dev/shm)
else
  sudo mount -vt tmpfs -o nosuid,nodev tmpfs $LFS/dev/shm
fi

echo "==> Montajes listos:"
mount | grep "$LFS"
