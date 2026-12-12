#!/bin/bash
# Parchea el PKGBUILD de binder_linux-dkms-git y reconstruye el paquete.
set -euo pipefail
if [ "$(id -u)" -eq 0 ]; then echo "Ejecutar como lnx"; exit 1; fi

cd "$HOME/aur/binder_linux-dkms-git"

python3 - << 'PYEOF'
from pathlib import Path
p = Path('PKGBUILD')
t = p.read_text()
if 'prepare()' not in t:
    patch = '''prepare() {
  cd "$srcdir/anbox-modules"
  sed -i "s/task_euid(proc->tsk)/task_cred_xxx(proc->tsk, euid)/" binder/binder.c
}

package() {'''
    t = t.replace('package() {', patch, 1)
t = t.replace('pkgrel=1', 'pkgrel=2')
p.write_text(t)
PYEOF

echo "==> PKGBUILD actualizado:"
grep -n -A4 '^prepare' PKGBUILD || true
grep -n '^pkgrel' PKGBUILD

makepkg -s --noconfirm --needed --cleanbuild --skippgpcheck -f
cp -v ./*.pkg.tar.zst "$HOME/repo/"
repo-add "$HOME/repo/lnx-local.db.tar.gz" "$HOME/repo"/*.pkg.tar.zst
echo "==> Comprobando parche dentro del paquete:"
PKG=$(ls -1t "$HOME/repo"/binder_linux-dkms-git-*.pkg.tar.zst | head -1)
D=/tmp/binder-check
rm -rf "$D"; mkdir -p "$D"
tar --force-local -xf "$PKG" -C "$D"
grep -n "task_cred_xxx" "$D/usr/src/binder-1/binder.c" | head
cat "$D/usr/src/binder-1/dkms.conf"
echo "BINDER DKMS PATCH OK"
