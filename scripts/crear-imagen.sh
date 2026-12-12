#!/bin/bash
# Crea y monta la imagen ext4 dedicada para LFS (equivalente a la "partición" del libro).
# Uso: bash crear-imagen.sh [tamaño]
set -euo pipefail

IMG="${LFS_IMG:-/home/$(id -un)/lfs.img}"
SIZE="${1:-25G}"
MNT=/mnt/lfs

if [ ! -f "$IMG" ]; then
    echo "==> Creando imagen dispersa: $IMG ($SIZE)"
    truncate -s "$SIZE" "$IMG"
    mkfs.ext4 -F -L LNX-LFS "$IMG"
else
    echo "==> Imagen ya existente: $IMG"
fi

sudo mkdir -pv "$MNT"
if ! mountpoint -q "$MNT"; then
    echo "==> Montando en $MNT"
    sudo mount -o loop "$IMG" "$MNT"
else
    echo "==> $MNT ya está montado"
fi

sudo mkdir -pv "$MNT/sources"
sudo chmod -v a+wt "$MNT/sources"

echo "==> Estado:"
df -h "$MNT"
