#!/bin/bash
# Configuración inicial de la distro WSL "LNX-Arch" (ejecutar como root dentro de ella)
set -euo pipefail

echo "==> Configurando WSL"
cat > /etc/wsl.conf << 'EOF'
[boot]
systemd=true

[user]
default=lnx

[network]
generateResolvConf=true
EOF

echo "==> Configurando mirrorlist"
mkdir -p /etc/pacman.d
cat > /etc/pacman.d/mirrorlist << 'EOF'
Server = https://geo.mirror.pkgbuild.com/$repo/os/$arch
Server = https://mirrors.kernel.org/archlinux/$repo/os/$arch
Server = https://mirror.rackspace.com/archlinux/$repo/os/$arch
EOF

echo "==> Comprobando DNS"
if ! getent hosts archlinux.org >/dev/null 2>&1; then
    echo "nameserver 1.1.1.1" > /etc/resolv.conf
fi

echo "==> Inicializando keyring de pacman"
pacman-key --init
pacman-key --populate archlinux

echo "==> Actualizando el sistema"
pacman -Syu --noconfirm

echo "==> Instalando base y herramientas de build"
pacman -S --needed --noconfirm \
    base base-devel archiso squashfs-tools libisoburn dosfstools mtools \
    git zstd python sudo nano

echo "==> Creando usuario lnx"
if ! id lnx >/dev/null 2>&1; then
    useradd -m -G wheel -s /bin/bash lnx
fi
echo 'lnx ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/10-lnx
chmod 440 /etc/sudoers.d/10-lnx
passwd -d lnx || true

echo "==> Verificación"
. /etc/os-release
echo "$PRETTY_NAME"
uname -r
pacman -Q archiso
echo "ARCH SETUP OK"
