#!/bin/bash
# LFS 13.1-systemd — Capítulo 2 (variable $LFS) y Capítulo 4 (usuario lfs y estructura)
# Ejecutar como usuario con sudo desde Ubuntu (host WSL).
set -euo pipefail

export LFS=/mnt/lfs

echo "==> Comprobando montaje de $LFS"
if ! mountpoint -q "$LFS"; then
    echo "ERROR: $LFS no está montado. Ejecuta antes scripts/crear-imagen.sh"
    exit 1
fi

echo "==> Exportando \$LFS para el usuario del host"
if ! grep -qs '^export LFS=/mnt/lfs$' ~/.bashrc; then
    echo 'export LFS=/mnt/lfs' >> ~/.bashrc
fi

echo "==> Creando grupo y usuario lfs (cap. 4.2)"
sudo groupadd -f lfs
if ! id lfs >/dev/null 2>&1; then
    sudo useradd -s /bin/bash -g lfs -m -k /dev/null lfs
fi

echo "==> Creando estructura de directorios (cap. 4.3)"
sudo mkdir -pv "$LFS"/{etc,var} "$LFS"/usr/{bin,lib,sbin}
for i in bin lib sbin; do
    sudo ln -sfv "usr/$i" "$LFS/$i"
done
if [ "$(uname -m)" = "x86_64" ]; then
    sudo mkdir -pv "$LFS/lib64"
fi
sudo mkdir -pv "$LFS/tools"
sudo chown -v lfs "$LFS"/{usr{,/*},lib,var,etc,bin,sbin,tools}
if [ "$(uname -m)" = "x86_64" ]; then
    sudo chown -v lfs "$LFS/lib64"
fi

echo "==> Configurando entorno del usuario lfs (cap. 4.4)"
sudo tee /home/lfs/.bash_profile >/dev/null <<'EOF'
exec env -i HOME=$HOME TERM=$TERM PS1='\u:\w\$ ' /bin/bash
EOF

sudo tee /home/lfs/.bashrc >/dev/null <<'EOF'
set +h
umask 022
LFS=/mnt/lfs
LC_ALL=POSIX
LFS_TGT=$(uname -m)-lfs-linux-gnu
PATH=/usr/bin
if [ ! -L /bin ]; then PATH=/bin:$PATH; fi
PATH=$LFS/tools/bin:$PATH
CONFIG_SITE=$LFS/usr/share/config.site
export LFS LC_ALL LFS_TGT PATH CONFIG_SITE
EOF

sudo chown lfs:lfs /home/lfs/.bash_profile /home/lfs/.bashrc

echo "==> Verificación del entorno lfs"
sudo -u lfs bash -c 'source ~/.bashrc; echo "USER=$USER LFS=$LFS LFS_TGT=$LFS_TGT"; command -v gcc'
