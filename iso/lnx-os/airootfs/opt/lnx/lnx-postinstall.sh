#!/bin/bash
# LNX OS post-instalación: aplica la capa LNX sobre el sistema recién instalado.
# Se ejecuta dentro del chroot del sistema instalado por archinstall.
set -euo pipefail

LOG=/var/log/lnx-postinstall.log
mkdir -p /var/log
exec > >(tee -a "$LOG") 2>&1

echo "==> LNX post-install $(date -u +%FT%TZ)"

# Quitar cualquier bloque [lnx-local] heredado del live
awk '
    /^\[lnx-local\]/ {skip=1; next}
    skip && /^\[/ {skip=0}
    skip {next}
    {print}
' /etc/pacman.conf > /tmp/pacman.conf
mv /tmp/pacman.conf /etc/pacman.conf

# multilib (Steam/Wine/32-bit)
if ! grep -q '^\[multilib\]' /etc/pacman.conf; then
    printf '\n[multilib]\nInclude = /etc/pacman.d/mirrorlist\n' >> /etc/pacman.conf
fi

# Repo local servido por el live durante la instalación
cat >> /etc/pacman.conf <<'EOF'

[lnx-local]
SigLevel = Optional TrustAll
Server = http://127.0.0.1:8765/repo
EOF

echo "==> Inicializando keyring"
pacman-key --init >/dev/null 2>&1 || true
pacman-key --populate archlinux >/dev/null 2>&1 || true

echo "==> Sincronizando repos"
pacman -Sy --noconfirm

echo "==> Herramientas de compilación (paru)"
pacman -S --needed --noconfirm base-devel

echo "==> Paquetes LNX del repo local"
pacman -S --needed --noconfirm \
    paru-bin \
    binder_linux-dkms-git \
    gnome-shell-extension-dash-to-dock \
    gnome-shell-extension-gsconnect \
    gnome-shell-extension-just-perfection-desktop \
    gnome-shell-extension-unite

echo "==> Instalando lnx-meta (GNOME, gaming, Android, Windows)"
pacman -S --needed --noconfirm lnx-meta

echo "==> Aplicando branding LNX y arranque"
/usr/local/bin/lnx-branding-apply --boot

# Quitar el instalador de la distro base del sistema final (no es necesario)
if pacman -Q archinstall >/dev/null 2>&1; then
    pacman -Rns --noconfirm archinstall 2>/dev/null || true
fi

echo "==> Configurando dconf y servicios"
dconf update 2>/dev/null || true
systemctl enable gdm NetworkManager bluetooth fstrim.timer lnx-flathub.service 2>/dev/null || true
systemctl set-default graphical.target 2>/dev/null || true

# Firewall por defecto: entrada bloqueada, salida permitida.
if command -v firewall-offline-cmd >/dev/null 2>&1; then
    systemctl enable firewalld 2>/dev/null || true
    firewall-offline-cmd --set-default-zone=public 2>/dev/null || true
fi

# Grupos del usuario principal para vídeo/audio/input/Android
PRIMARY_USER=$(awk -F: '$3 >= 1000 && $3 < 65534 {print $1; exit}' /etc/passwd || true)
if [ -n "${PRIMARY_USER:-}" ]; then
    usermod -aG wheel,video,audio,input,render,rfkill "$PRIMARY_USER" 2>/dev/null || true
    for grp in adbusers games; do
        if getent group "$grp" >/dev/null 2>&1; then
            usermod -aG "$grp" "$PRIMARY_USER" 2>/dev/null || true
        fi
    done
    if [ -f /usr/share/pixmaps/lnx-avatar.png ]; then
        mkdir -p /var/lib/AccountsService/users
        AF=/var/lib/AccountsService/users/$PRIMARY_USER
        [ -f "$AF" ] || printf '[User]\n' > "$AF"
        sed -i '/^Icon=/d' "$AF"
        echo 'Icon=/usr/share/pixmaps/lnx-avatar.png' >> "$AF"
    fi
fi

# Quitar el repo efímero para no romper futuras actualizaciones
awk '
    /^\[lnx-local\]/ {skip=1; next}
    skip && /^\[/ {skip=0}
    skip {next}
    {print}
' /etc/pacman.conf > /tmp/pacman.conf
mv /tmp/pacman.conf /etc/pacman.conf

# Verificación mínima
test -x /usr/local/bin/lnx
test -f /etc/lnx-release
test -f /usr/share/backgrounds/lnx/lnx-wallpaper.svg
test -f /etc/dconf/db/local
test -f /usr/share/plymouth/themes/lnx/lnx.plymouth
grep -q '^PRETTY_NAME="LNX OS 0.3"' /etc/os-release

echo "==> LNX post-install completado"
