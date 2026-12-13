#!/bin/bash
# Construye los paquetes lnx-suite y lnx-meta y actualiza el repo local.
# Ejecutar como root en la distro LNX-Arch.
set -euo pipefail

REPO=/mnt/c/Users/naira/Downloads/LNX
OVERLAY="$REPO/iso/lnx-os/airootfs"
BUILD=/home/lnx/build/lnx-pkgs
OUT=/home/lnx/repo
VER=0.4
REL=1

if [ "$(id -u)" -ne 0 ]; then
    echo "Ejecutar como root."
    exit 1
fi

if ! command -v fakeroot >/dev/null 2>&1; then
    pacman -S --needed --noconfirm fakeroot >/dev/null
fi

rm -rf "$BUILD"
mkdir -p "$BUILD" "$OUT"
F="$BUILD/lnx-suite/files"

echo "==> Copiando archivos de lnx-suite"
for bin in lnx lnx-store lnx-migrate lnx-look lnx-look-gui lnx-android-setup lnx-cmd lnx-msstore lnx-branding-apply gnome-tour lnx-apk lnx-drivers lnx-game lnx-wheels lnx-security; do
    install -Dm755 "$OVERLAY/usr/local/bin/$bin" "$F/usr/local/bin/$bin"
done
for desk in lnx-shell os.lnx.Store lnx-migrate lnx-look lnx-cmd lnx-msstore lnx-msstore-handler lnx-android-setup lnx-apk lnx-apk-handler; do
    install -Dm644 "$OVERLAY/usr/share/applications/$desk.desktop" "$F/usr/share/applications/$desk.desktop"
done
mkdir -p "$F/usr/share/icons" "$F/usr/share/pixmaps" "$F/usr/share/backgrounds/lnx" "$F/usr/share/plymouth/themes" "$F/usr/share/lnx" "$F/usr/share/mime"
cp -a "$OVERLAY/usr/share/icons/." "$F/usr/share/icons/"
cp -a "$OVERLAY/usr/share/pixmaps/"lnx-* "$F/usr/share/pixmaps/"
cp -a "$OVERLAY/usr/share/backgrounds/lnx/." "$F/usr/share/backgrounds/lnx/"
cp -a "$OVERLAY/usr/share/lnx/." "$F/usr/share/lnx/"
cp -a "$OVERLAY/usr/share/mime/." "$F/usr/share/mime/"
cp -a "$OVERLAY/usr/share/plymouth/themes/lnx" "$F/usr/share/plymouth/themes/"
install -Dm644 "$OVERLAY/etc/gamemode.ini" "$F/etc/gamemode.ini"
install -Dm644 "$OVERLAY/etc/dconf/profile/gdm" "$F/etc/dconf/profile/gdm"
install -Dm644 "$OVERLAY/etc/dconf/db/gdm.d/00-lnx" "$F/etc/dconf/db/gdm.d/00-lnx"
install -Dm644 "$OVERLAY/etc/pacman.d/hooks/90-lnx-branding.hook" "$F/etc/pacman.d/hooks/90-lnx-branding.hook"
install -Dm644 "$OVERLAY/etc/lnx-release" "$F/etc/lnx-release"
install -Dm644 "$OVERLAY/etc/dconf/db/local.d/00-lnx" "$F/etc/dconf/db/local.d/00-lnx"
install -Dm644 "$OVERLAY/etc/dconf/profile/user" "$F/etc/dconf/profile/user"
install -Dm644 "$OVERLAY/etc/systemd/system/lnx-flathub.service" "$F/etc/systemd/system/lnx-flathub.service"
install -Dm644 "$OVERLAY/etc/systemd/system/waydroid-container.service.d/binder.conf" "$F/etc/systemd/system/waydroid-container.service.d/binder.conf"
install -Dm644 "$OVERLAY/etc/xdg/mimeapps.list" "$F/etc/xdg/mimeapps.list"

chown -R lnx:lnx "$F"
find "$F" -type d -exec chmod 755 {} + 2>/dev/null || true

chmod 644 "$F/etc/lnx-release"
chmod 644 "$F/etc/dconf/db/local.d/00-lnx" "$F/etc/dconf/db/gdm.d/00-lnx" \
    "$F/etc/dconf/profile/user" "$F/etc/dconf/profile/gdm" \
    "$F/etc/pacman.d/hooks/90-lnx-branding.hook"
find "$F/usr/share/icons" -type f -exec chmod 644 {} + 2>/dev/null || true
find "$F/usr/share/plymouth/themes/lnx" -type f -exec chmod 644 {} + 2>/dev/null || true
chmod 644 "$F/usr/share/pixmaps/"* "$F/usr/share/backgrounds/lnx/"* "$F/usr/share/lnx/"* 2>/dev/null || true

mkdir -p "$F/etc/tmpfiles.d"
cat > "$F/etc/tmpfiles.d/10-lnx-suite.conf" <<'EOF'
z /usr/local/bin/lnx 0755 root root -
z /usr/local/bin/lnx-store 0755 root root -
z /usr/local/bin/lnx-migrate 0755 root root -
z /usr/local/bin/lnx-look 0755 root root -
z /usr/local/bin/lnx-look-gui 0755 root root -
z /usr/local/bin/lnx-android-setup 0755 root root -
z /usr/local/bin/lnx-cmd 0755 root root -
z /usr/local/bin/lnx-msstore 0755 root root -
z /usr/local/bin/lnx-apk 0755 root root -
z /usr/local/bin/lnx-drivers 0755 root root -
z /usr/local/bin/lnx-game 0755 root root -
z /usr/local/bin/lnx-wheels 0755 root root -
z /usr/local/bin/lnx-security 0755 root root -
z /usr/local/bin/lnx-branding-apply 0755 root root -
z /usr/local/bin/gnome-tour 0755 root root -
L+ /usr/bin/gnome-tour - - - - /usr/local/bin/gnome-tour
EOF
chmod 644 "$F/etc/tmpfiles.d/10-lnx-suite.conf"

cat > "$BUILD/lnx-suite/lnx-suite.install" <<'EOF'
post_install() {
    dconf update 2>/dev/null || true
    /usr/local/bin/lnx-branding-apply --quiet 2>/dev/null || true
    systemctl enable lnx-flathub.service 2>/dev/null || true
    update-desktop-database -q /usr/share/applications 2>/dev/null || true
    update-mime-database /usr/share/mime 2>/dev/null || true
    ln -sf /usr/local/bin/gnome-tour /usr/bin/gnome-tour 2>/dev/null || true
}
post_upgrade() { post_install; }
EOF

cat > "$BUILD/lnx-suite/PKGBUILD" <<EOF
pkgname=lnx-suite
pkgver=$VER
pkgrel=$REL
pkgdesc="LNX OS suite: Shell, Store, Migrate, branding and desktop defaults"
arch=('any')
url="https://lnx.os"
license=('GPL-3.0-only')
depends=('bash' 'coreutils' 'python' 'python-gobject' 'gtk4' 'libadwaita' 'flatpak' 'dconf' 'zenity' 'sudo' 'polkit' 'gnome-console' 'xdg-utils' 'shared-mime-info' 'desktop-file-utils' 'plymouth' 'inter-font')
optdepends=('paru-bin: proveedor de la comunidad' 'gnome-shell: escritorio GNOME' 'waydroid: Android' 'wine: aplicaciones Windows')
install=lnx-suite.install
backup=('etc/dconf/db/local.d/00-lnx' 'etc/dconf/db/gdm.d/00-lnx' 'etc/lnx-release')
source=()
package() {
    cp -a "\$startdir/files/." "\$pkgdir/"
}
EOF

echo "==> Creando lnx-meta"
mkdir -p "$BUILD/lnx-meta"
cat > "$BUILD/lnx-meta/PKGBUILD" <<EOF
pkgname=lnx-meta
pkgver=$VER
pkgrel=$REL
pkgdesc="LNX OS full experience: GNOME, gaming, Android, Windows and community"
arch=('any')
url="https://lnx.os"
license=('GPL-3.0-only')
depends=(
    'lnx-suite'
    'gnome-shell'
    'gnome-shell-extension-dash-to-panel'
    'gnome-shell-extension-arc-menu'
    'gnome-shell-extension-dash-to-dock'
    'gnome-shell-extension-appindicator'
    'gnome-shell-extension-just-perfection-desktop'
    'gnome-shell-extension-unite'
    'gnome-shell-extension-gsconnect'
    'gnome-shell-extension-desktop-icons-ng'
    'paru-bin'
    'flatpak'
    'gnome-console'
    'gnome-tweaks'
    'gnome-system-monitor'
    'nautilus'
    'firefox'
    'papirus-icon-theme'
    'pipewire'
    'pipewire-pulse'
    'pipewire-alsa'
    'wireplumber'
    'alsa-ucm-conf'
    'sof-firmware'
    'linux-firmware'
    'networkmanager'
    'bluez'
    'bluez-utils'
    'cups'
    'fwupd'
    'power-profiles-daemon'
    'vulkan-radeon'
    'vulkan-intel'
    'lib32-vulkan-radeon'
    'lib32-vulkan-intel'
    'switcheroo-control'
    'fprintd'
    'joyutils'
    'evtest'
    'firewalld'
    'arch-audit'
    'pciutils'
    'usbutils'
    'lm_sensors'
    'steam'
    'lutris'
    'gamemode'
    'lib32-gamemode'
    'mangohud'
    'lib32-mangohud'
    'goverlay'
    'wine'
    'wine-mono'
    'wine-gecko'
    'winetricks'
    'msitools'
    'waydroid'
    'binder_linux-dkms-git'
    'scrcpy'
    'android-tools'
    'android-udev'
    'linux-headers'
    'git'
    'inter-font'
    'otf-atkinsonhyperlegiblemono-nerd'
)
source=()
package() {
    install -d "\$pkgdir/usr/share/lnx"
    echo "LNX OS 0.4 meta package" > "\$pkgdir/usr/share/lnx/lnx-meta.txt"
}
EOF

chown -R lnx:lnx "$BUILD"

echo "==> Compilando lnx-suite"
runuser -u lnx -- bash -lc "cd '$BUILD/lnx-suite' && makepkg -f --nodeps --noconfirm"

echo "==> Compilando lnx-meta"
runuser -u lnx -- bash -lc "cd '$BUILD/lnx-meta' && makepkg -f --nodeps --noconfirm"

echo "==> Publicando en \$OUT"
cp -f "$BUILD"/lnx-suite/*.pkg.tar.zst "$BUILD"/lnx-meta/*.pkg.tar.zst "$OUT/"
repo-add "$OUT/lnx-local.db.tar.gz" "$OUT/lnx-suite-$VER-$REL-any.pkg.tar.zst" "$OUT/lnx-meta-$VER-$REL-any.pkg.tar.zst" >/dev/null
chown -R lnx:lnx "$OUT"
ls -lh "$OUT"/lnx-suite-*.pkg.tar.zst "$OUT"/lnx-meta-*.pkg.tar.zst
echo "LNX PKGS OK"
