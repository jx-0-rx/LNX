#!/bin/bash
# Inspecciona esquemas oficiales + AUR y muestra valores posibles de las claves clave.
set -e
D=/tmp/uis-all
rm -rf "$D"
mkdir -p "$D"
cd "$D"
for f in /home/lnx/repo/gnome-shell-extension-*.pkg.tar.zst; do
    tar --force-local -xf "$f"
done
cp /tmp/uischemas/usr/share/glib-2.0/schemas/*.gschema.xml usr/share/glib-2.0/schemas/ 2>/dev/null || true
glib-compile-schemas usr/share/glib-2.0/schemas
export GSETTINGS_SCHEMA_DIR="$D/usr/share/glib-2.0/schemas"
export GSETTINGS_BACKEND=memory

echo "=== arcmenu menu-layout:"
gsettings range org.gnome.shell.extensions.arcmenu menu-layout 2>&1 || true
gsettings get org.gnome.shell.extensions.arcmenu menu-layout 2>&1 || true

echo "=== dash-to-panel top panel:"
gsettings range org.gnome.shell.extensions.dash-to-panel stockgs-keep-top-panel 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel stockgs-keep-top-panel 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel panel-position 2>&1 || true
gsettings get org.gnome.shell.extensions.dash-to-panel panel-size 2>&1 || true

echo "=== dash-to-dock:"
gsettings list-recursively org.gnome.shell.extensions.dash-to-dock 2>&1 | grep -Ei 'position|autohide|icon-size|extend|trash|mount|background|running|fixed' | head -40 || true

echo "=== unite:"
gsettings list-recursively org.gnome.shell.extensions.unite 2>&1 | head -80 || true

echo "=== just-perfection:"
gsettings list-recursively org.gnome.shell.extensions.just-perfection 2>&1 | grep -Ei 'panel|top|dash|overview|activities|workspace' | head -40 || true
