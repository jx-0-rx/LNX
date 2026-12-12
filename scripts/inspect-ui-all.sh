#!/bin/bash
# Inspección completa: oficiales + AUR, con valores posibles.
set -e
D=/tmp/uis-all
O=/tmp/uis-official
rm -rf "$D" "$O"
mkdir -p "$D" "$O"

for f in /home/lnx/repo/gnome-shell-extension-*.pkg.tar.zst; do
    tar --force-local -xf "$f" -C "$D"
done

cd "$O"
BASE="https://geo.mirror.pkgbuild.com/extra/os/x86_64"
for f in \
  "gnome-shell-extension-dash-to-panel-74-2-any.pkg.tar.zst" \
  "gnome-shell-extension-arc-menu-70.0-1-any.pkg.tar.zst" \
  "gnome-shell-extension-appindicator-1:66-1-any.pkg.tar.zst" \
  "gnome-shell-extension-desktop-icons-ng-51.4.0-2-any.pkg.tar.zst"
do
    curl -sSLO "$BASE/$f"
    tar --force-local -xf "./$f" -C "$O"
done

cp -a "$O/usr/share/glib-2.0/schemas/"*.gschema.xml "$D/usr/share/glib-2.0/schemas/"
glib-compile-schemas "$D/usr/share/glib-2.0/schemas"
export GSETTINGS_SCHEMA_DIR="$D/usr/share/glib-2.0/schemas"
export GSETTINGS_BACKEND=memory

echo "=== schemas disponibles:"
ls "$GSETTINGS_SCHEMA_DIR" | grep gschema | sed 's/\.gschema\.xml//'

echo "=== arcmenu menu-layout:"
gsettings range org.gnome.shell.extensions.arcmenu menu-layout 2>&1 || true
gsettings get org.gnome.shell.extensions.arcmenu menu-layout 2>&1 || true

echo "=== dash-to-panel:"
gsettings range org.gnome.shell.extensions.dash-to-panel stockgs-keep-top-panel 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel stockgs-keep-top-panel 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel panel-position 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel panel-size 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel show-activities-button 2>&1 || true

echo "=== unite window buttons:"
gsettings range org.gnome.shell.extensions.unite window-buttons-placement 2>&1 || true

echo "=== just-perfection keys:"
for s in $(ls "$GSETTINGS_SCHEMA_DIR" | grep just | sed 's/\.gschema\.xml//'); do
    echo "--- $s"
    gsettings list-recursively "$s" 2>&1 | grep -Ei 'panel|top|dash|overview' | head -30 || true
done
