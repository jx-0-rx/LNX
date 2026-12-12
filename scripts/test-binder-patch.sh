#!/bin/bash
set -e
H=/usr/lib/modules/7.3.8-arch1-1/build
PKG=$(ls -1 /home/lnx/repo/binder_linux-dkms-git-*.pkg.tar.zst | tail -1)
D=/tmp/binder-git
rm -rf "$D"
mkdir -p "$D"
tar --force-local -xf "$PKG" -C "$D"
SRC=$(dirname "$(find "$D/usr/src" -name dkms.conf | head -1)")
echo "Fuente: $SRC"
ls "$SRC" | head
echo "==> task_euid antes:"
grep -n "task_euid" "$SRC/binder.c" || true
sed -i 's/task_euid(proc->tsk)/task_cred_xxx(proc->tsk, euid)/g' "$SRC/binder.c"
echo "==> task_cred_xxx después:"
grep -n "task_cred_xxx" "$SRC/binder.c" || true
echo "==> Compilando..."
make -C "$H" M="$SRC" modules -j8
echo "BINDER PATCH COMPILE OK"
