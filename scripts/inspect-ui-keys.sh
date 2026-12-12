#!/bin/bash
set -e
D=/tmp/uischemas/usr/share/glib-2.0/schemas
echo "--- files"
ls "$D" | grep gschema
echo "--- arcmenu keys"
grep -o 'name="[^"]*"' "$D/org.gnome.shell.extensions.arcmenu.gschema.xml" 2>/dev/null | sed 's/name=//;s/"//g' | sort -u | grep -Ei 'layout|view|menu|hotkey|activities' || true
echo "--- dash-to-panel keys"
grep -o 'name="[^"]*"' "$D/org.gnome.shell.extensions.dash-to-panel.gschema.xml" 2>/dev/null | sed 's/name=//;s/"//g' | sort -u | grep -Ei 'panel|show|length|size|stock' | head -60 || true
echo "--- ding keys"
grep -o 'name="[^"]*"' "$D/org.gnome.shell.extensions.ding.gschema.xml" 2>/dev/null | sed 's/name=//;s/"//g' | sort -u | head -50 || true
