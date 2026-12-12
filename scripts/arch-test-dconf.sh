#!/bin/bash
set -e
pacman -S --needed --noconfirm dconf >/dev/null
rm -rf /tmp/dtest
mkdir -p /tmp/dtest
cp /mnt/c/Users/naira/Downloads/LNX/iso/lnx-os/airootfs/etc/dconf/db/local.d/00-lnx /tmp/dtest/
if dconf compile /tmp/dtest/local /tmp/dtest >/tmp/dtest/out 2>&1; then
    echo "DCONF OK"
    ls -l /tmp/dtest/local
else
    echo "DCONF FALLO"
    cat /tmp/dtest/out
    exit 1
fi
if [ -f /usr/lib/systemd/system/serial-getty@.service ]; then
    echo "SERIAL GETTY OK"
else
    echo "SERIAL GETTY FALTA"
    exit 1
fi
echo "CHECKS OK"
