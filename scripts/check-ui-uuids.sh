#!/bin/bash
set -e
echo "=== AUR extensions:"
ls /tmp/uis-all/usr/share/gnome-shell/extensions 2>/dev/null || true
echo "=== official extensions:"
ls /tmp/uis-official/usr/share/gnome-shell/extensions 2>/dev/null || true
