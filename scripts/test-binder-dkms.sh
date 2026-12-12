#!/bin/bash
set -e
D=/tmp/binder-check
SRC="$D/usr/src/binder-1"
if [ ! -d "$SRC" ]; then echo "Falta $SRC"; exit 1; fi
rm -rf /usr/src/binder-1
cp -a "$SRC" /usr/src/binder-1
dkms remove anbox-binder/1 --all >/dev/null 2>&1 || true
dkms add /usr/src/binder-1
echo "==> dkms status:"
dkms status || true
echo "==> dkms build 7.3.8:"
dkms build -m anbox-binder -v 1 -k 7.3.8-arch1-1
echo "==> dkms status final:"
dkms status
find /var/lib/dkms/anbox-binder -name 'binder_linux.ko*' -ls 2>/dev/null | head
echo "DKMS TEST OK"
