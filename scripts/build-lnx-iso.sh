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
rm -f "$OUT"/lnx-os-*.iso "$OUT"/lnx-os.sha256
cp -a "$RELENG" "$PROFILE"

echo "==> Aplicando overlay de LNX OS"
cp -a "$REPO/iso/lnx-os/airootfs/." "$PROFILE/airootfs/"

echo "==> GDM: quitar autologin de releng en tty1"
rm -f "$PROFILE/airootfs/etc/systemd/system/getty@tty1.service.d/autologin.conf"

echo "==> Habilitando multilib en el perfil"
if ! grep -q '^\[multilib\]' "$PROFILE/pacman.conf"; then
    printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' >> "$PROFILE/pacman.conf"
fi

echo "==> Ocultando GNOME Tour (NoExtract)"
if ! grep -q '^NoExtract.*gnome-tour' "$PROFILE/pacman.conf"; then
    sed -i '/^\[options\]/a NoExtract = usr/bin/gnome-tour usr/share/applications/org.gnome.Tour.desktop' "$PROFILE/pacman.conf"
fi

echo "==> Añadiendo paquetes"
cat "$REPO/iso/lnx-os/packages.extra" >> "$PROFILE/packages.x86_64"
cat "$REPO/iso/lnx-os/packages.phase3" >> "$PROFILE/packages.x86_64"
cat "$REPO/iso/lnx-os/packages.ui" >> "$PROFILE/packages.x86_64"
cat "$REPO/iso/lnx-os/packages.phase4" >> "$PROFILE/packages.x86_64"
cat "$REPO/iso/lnx-os/packages.phase5" >> "$PROFILE/packages.x86_64"

echo "==> Repo local AUR"
LOCALREPO=/home/lnx/repo

echo "==> Construyendo paquetes lnx-suite y lnx-meta"
bash "$REPO/scripts/build-lnx-suite-pkg.sh"

if ls "$LOCALREPO"/*.pkg.tar.zst >/dev/null 2>&1; then
    if ! grep -q '^\[lnx-local\]' "$PROFILE/pacman.conf"; then
        printf '\n[lnx-local]\nSigLevel = Optional TrustAll\nServer = http://127.0.0.1:8765\nServer = file:///opt/lnx/repo\n' >> "$PROFILE/pacman.conf"
    fi
    pkill -f "python3 -m http.server 8765" 2>/dev/null || true
    (cd "$LOCALREPO" && python3 -m http.server 8765 >/tmp/lnx-repo.log 2>&1 &)
    sleep 1
    echo "==> Repo local en http://127.0.0.1:8765"
fi

echo "==> Configurando profiledef.sh"
sed -i 's/^iso_name=.*/iso_name="lnx-os"/'           "$PROFILE/profiledef.sh"
sed -i 's/^iso_label=.*/iso_label="LNX_OS"/'         "$PROFILE/profiledef.sh"
sed -i 's/^iso_publisher=.*/iso_publisher="LNX OS"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_application=.*/iso_application="LNX OS Live"/' "$PROFILE/profiledef.sh"
sed -i 's/^iso_version=.*/iso_version="0.4"/'        "$PROFILE/profiledef.sh"
# Garantizar permiso de ejecución del parche TUI del instalador dentro del airootfs
sed -i '/^file_permissions=(/a\  ["/usr/local/bin/lnx-archinstall-branding"]="0:0:755"' "$PROFILE/profiledef.sh"
grep -q '^kernel_params_x86_64=' "$PROFILE/profiledef.sh" || echo 'kernel_params_x86_64="console=ttyS0,115200 cow_spacesize=2G"' >> "$PROFILE/profiledef.sh"
sed -i "s|^airootfs_image_tool_options=.*|airootfs_image_tool_options=('-comp' 'zstd' '-Xcompression-level' '15' '-b' '1M')|" "$PROFILE/profiledef.sh"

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
ln -sf /usr/lib/systemd/system/serial-getty@.service  "$WANTS/serial-getty@ttyS0.service"
ln -sf /etc/systemd/system/lnx-flathub.service          "$WANTS/lnx-flathub.service"
ln -sf /etc/systemd/system/lnx-archinstall-branding.service "$WANTS/lnx-archinstall-branding.service"

echo "==> Enmascarando gnome-initial-setup"
mkdir -p "$PROFILE/airootfs/etc/systemd/user"
ln -sf /dev/null "$PROFILE/airootfs/etc/systemd/user/gnome-initial-setup-first-login.service"

echo "==> Permisos"
chmod 440 "$PROFILE/airootfs/etc/sudoers.d/10-lnx"
chmod 644 "$PROFILE/airootfs/etc/os-release" "$PROFILE/airootfs/etc/issue" "$PROFILE/airootfs/etc/hostname"
chmod 644 "$PROFILE/airootfs/etc/sysusers.d/10-lnx.conf" "$PROFILE/airootfs/etc/tmpfiles.d/10-lnx.conf"
chmod 644 "$PROFILE/airootfs/etc/gdm/custom.conf"
chmod 644 "$PROFILE/airootfs/etc/xdg/mimeapps.list"
chmod 644 "$PROFILE/airootfs/usr/share/backgrounds/lnx/lnx-wallpaper.svg"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-android-setup"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-look"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-look-gui"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-cmd"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-msstore"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-store"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-migrate"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-install"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-branding-apply"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-archinstall-branding"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-apk"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-drivers"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-game"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-wheels"
chmod 755 "$PROFILE/airootfs/usr/local/bin/lnx-security"
chmod 755 "$PROFILE/airootfs/usr/local/bin/gnome-tour"
chmod 644 "$PROFILE/airootfs/etc/gamemode.ini"
find "$PROFILE/airootfs/usr/share/icons" -type f -exec chmod 644 {} + 2>/dev/null || true
find "$PROFILE/airootfs/usr/share/plymouth/themes/lnx" -type f -exec chmod 644 {} + 2>/dev/null || true
chmod 644 "$PROFILE/airootfs/usr/share/pixmaps/"lnx-* 2>/dev/null || true
chmod 644 "$PROFILE/airootfs/usr/share/backgrounds/lnx/"* 2>/dev/null || true
chmod 644 "$PROFILE/airootfs/usr/share/lnx/"* 2>/dev/null || true
chmod 644 "$PROFILE/airootfs/etc/dconf/db/gdm.d/00-lnx" "$PROFILE/airootfs/etc/dconf/profile/gdm" "$PROFILE/airootfs/etc/pacman.d/hooks/90-lnx-branding.hook"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-android-setup.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-look.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-cmd.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-msstore.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-shell.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/os.lnx.Store.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-migrate.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-install.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-apk.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-apk-handler.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/applications/lnx-msstore-handler.desktop"
chmod 644 "$PROFILE/airootfs/usr/share/mime/packages/lnx-android.xml"
chmod 644 "$PROFILE/airootfs/usr/share/mime/packages/lnx-windows.xml"

echo "==> Incluyendo repo local en la ISO"
mkdir -p "$PROFILE/airootfs/opt/lnx/repo"
cp -a /home/lnx/repo/*.pkg.tar.zst /home/lnx/repo/lnx-local.db /home/lnx/repo/lnx-local.db.tar.gz /home/lnx/repo/lnx-local.files /home/lnx/repo/lnx-local.files.tar.gz "$PROFILE/airootfs/opt/lnx/repo/"
chmod 755 "$PROFILE/airootfs/opt/lnx/lnx-postinstall.sh"
chmod 644 "$PROFILE/airootfs/opt/lnx/repo/"*

echo "==> Compilando base dconf del sistema"
pacman -S --needed --noconfirm dconf >/dev/null
mkdir -p "$PROFILE/airootfs/etc/dconf/db"
dconf compile "$PROFILE/airootfs/etc/dconf/db/local" "$PROFILE/airootfs/etc/dconf/db/local.d"
dconf compile "$PROFILE/airootfs/etc/dconf/db/gdm" "$PROFILE/airootfs/etc/dconf/db/gdm.d"
chmod 644 "$PROFILE/airootfs/etc/dconf/db/local" "$PROFILE/airootfs/etc/dconf/db/gdm" "$PROFILE/airootfs/etc/dconf/profile/user" "$PROFILE/airootfs/etc/dconf/profile/gdm"

echo "==> mkarchiso"
mkarchiso -v -w "$WORK" -o "$OUT" "$PROFILE"

echo "==> Copiando ISO al workspace"
mkdir -p "$REPO/build/iso"
if ! cp -v "$OUT"/lnx-os-*.iso "$REPO/build/iso/"; then
    rm -f "$REPO/build/iso"/lnx-os-*.iso
    echo "AVISO: copia 9p falló; la ISO queda en $OUT (copiar por UNC desde Windows)."
fi
(cd "$OUT" && sha256sum lnx-os-*.iso) | tee "$REPO/build/iso/lnx-os.sha256" || true

echo "==> Limpieza"
pkill -f "python3 -m http.server 8765" 2>/dev/null || true
rm -rf "$WORK"
ls -lh "$OUT"
echo "LNX ISO OK"
