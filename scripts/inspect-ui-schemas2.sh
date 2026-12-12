#!/bin/bash
# Vuelca todas las claves de los esquemas de extensiones ya extraídos.
set -e
D=/tmp/uischemas
export GSETTINGS_SCHEMA_DIR="$D/usr/share/glib-2.0/schemas"
export GSETTINGS_BACKEND=memory
echo "=== esquemas disponibles:"
ls "$GSETTINGS_SCHEMA_DIR" | grep -E 'dash|arcmenu|ding|desktop|appindicator' | sed 's/\.gschema\.xml//'
for s in \
  org.gnome.shell.extensions.dash-to-panel \
  org.gnome.shell.extensions.arcmenu \
  org.gnome.shell.extensions.ding \
  org.gnome.shell.extensions.desktop-icons-ng \
  org.gnome.shell.extensions.appindicator
do
  echo "########## $s"
  gsettings list-recursively "$s" 2>&1 || true
done
