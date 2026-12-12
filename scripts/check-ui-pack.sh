#!/bin/bash
set -e
echo "=== unite package:"
tar --force-local -tf /home/lnx/repo/gnome-shell-extension-unite-85-1-any.pkg.tar.zst | head -20
echo "=== dash-to-panel package:"
tar --force-local -tf /tmp/uis-official/gnome-shell-extension-dash-to-panel-74-2-any.pkg.tar.zst 2>/dev/null | head -20 || echo "no está en /tmp"
echo "=== dirs /tmp:"
ls -d /tmp/uis-all /tmp/uis-official 2>/dev/null || true
find /tmp/uis-all/usr/share -maxdepth 3 -type d 2>/dev/null | head -20
