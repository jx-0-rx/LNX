#!/bin/bash
# Construye la ISO de LNX OS (Fase 1: GNOME + live user + branding básico).
# Ejecutar como root en la distro LNX-Arch.
set -euo pipefail

REPO=/mnt/c/Users/naira/Downloads/LNX
RELENG=/usr/share/archiso/configs/releng
PROFILE=/home/lnx/profiles/lnx-os
WORK=/home/lnx/work
OUT=/home/lnx/iso-out

echo "==> Preparando perfil desde releng"
mkdir -p /home/lnx/profiles
rm -rf "$PROFILE" "$WORK"
mkdir -p "$OUT"
cp -a "$RELENG" "$PROFILE"

echo "==> Aplicando overlay de LNX OS"
cp -a "$REPO/iso/lnx-os/airootfs/." "$PROFILE/airootfs/"

echo "==> Añadiendo paquetes"
cat "$REPO/iso/lnx-os/packages.extra" >> "$PROFILE/packages.x86_64"

echo "==> Configurando profiledef.sh"
sed -i 's/^iso_name=.*/iso_name="lnx-os"/'           "$PROFILE/profiledef.sh"
sed -i 's/^iso_label=.*/iso_label="LNX_OS"/'         "$PROFILE/profiledef.sh"
sed -i 's/^iso_publisher=.*/iso_publisher="LNX OS"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="LNX OS Live"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_version=.*/iso_version="0.1"/'        "$PROFILE/profiledef.sh"

echo "==> Habilitando servicios"
WANTS="$PROFILE/airootfs/etc/systemd/system/multi-user.target.wants"
mkdir -p "$WANTS"
# Quitar red de releng y usar NetworkManager
rm -f "$WANTS"/systemd-networkd.service "$WANTS"/systemd-resolved.service
find "$PROFILE/airootfs/etc/systemd" -name 'systemd-networkd*' -delete 2>/dev/null || true
ln -sf /usr/lib/systemd/system/gdm.service            "$WANTS/gdm.service"
ln -sf /usr/lib/systemd/system/NetworkManager.service "$WANTS/NetworkManager.service"
ln -sf /usr/lib/systemd/system/bluetooth.service      "$WANTS/bluetooth.service"
ln -sf /usr/lib/systemd/system/systemd-timesyncd.service "$WANTS/systemd-timesyncd.service"

echo "==> Enmascarando gnome-initial-setup"
mkdir -p "$PROFILE/airootfs/etc/systemd/user"
ln -sf /dev/null "$PROFILE/airootfs/etc/systemd/user/gnome-initial-setup-first-login.service"

echo "==> Permisos"
chmod 440 "$PROFILE/airootfs/etc/sudoers.d/10-lnx"
chmod 644 "$PROFILE/airootfs/etc/os-release" "$PROFILE/airootfs/etc/issue" "$PROFILE/airootfs/etc/hostname"
chmod 644 "$PROFILE/airootfs/etc/sysusers.d/10-lnx.conf" "$PROFILE/airootfs/etc/tmpfiles.d/10-lnx.conf"
chmod 644 "$PROFILE/airootfs/etc/gdm/custom.conf"

echo "==> mkarchiso"
mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"

echo "==> Copiando ISO al workspace"
mkdir -p "$REPO/build/iso"
cp -v "$OUT"/lnx-os-*.iso "$REPO/build/iso/"
sha256sum "$OUT"/lnx-os-*.iso | tee "$REPO/build/iso/lnx-os.sha256"

echo "==> Limpieza"
rm -rf "$WORK"
ls -lh "$OUT"
echo "LNX ISO OK"
