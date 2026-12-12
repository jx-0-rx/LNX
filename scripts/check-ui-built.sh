#!/bin/bash
set -e
echo "--- repo:"
ls -lh /home/lnx/repo
echo "--- schemas extraídos:"
ls /tmp/uis-all/usr/share/glib-2.0/schemas 2>/dev/null | grep -Ei 'just|unite|dock|blur|dash|arcmenu' || true
