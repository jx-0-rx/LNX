#!/bin/bash
# Descarga los paquetes oficiales de extensiones y muestra sus claves de configuración.
set -e

D=/tmp/uischemas
rm -rf "$D"
mkdir -p "$D"
cd "$D"

BASE="https://geo.mirror.pkgbuild.com/extra/os/x86_64"

for f in \
  "gnome-shell-extension-dash-to-panel-74-2-any.pkg.tar.zst" \
  "gnome-shell-extension-arc-menu-70.0-1-any.pkg.tar.zst" \
  "gnome-shell-extension-appindicator-1:66-1-any.pkg.tar.zst" \
  "gnome-shell-extension-desktop-icons-ng-51.4.0-2-any.pkg.tar.zst"
do
  echo "==> $f"
  curl -sSLO "$BASE/$f"
  tar --force-local -xf "./$f"
done

glib-compile-schemas usr/share/glib-2.0/schemas

export GSETTINGS_SCHEMA_DIR="$D/usr/share/glib-2.0/schemas"
export GSETTINGS_BACKEND=memory

for s in \
  org.gnome.shell.extensions.dash-to-panel \
  org.gnome.shell.extensions.arcmenu \
  org.gnome.shell.extensions.dash-to-dock \
  org.gnome.shell.extensions.desktop-icons-ng
do
  echo "########## $s"
  gsettings list-recursively "$s" 2>&1 | head -60 || true
done
