#!/bin/bash
# QA rápida de las apps LNX (CLI + imports). Ejecutar dentro de Arch/LNX.
BIN=/mnt/c/Users/naira/Downloads/LNX/iso/lnx-os/airootfs/usr/local/bin
export PATH="$BIN:$PATH"
pass=0
fail=0
run() {
    name="$1"; shift
    if timeout 20 "$@" >/tmp/lnx-test.out 2>/tmp/lnx-test.err; then
        echo "PASS $name"
        pass=$((pass+1))
    else
        echo "FAIL $name (rc=$?)"
        sed -n '1,3p' /tmp/lnx-test.err | sed 's/^/    /'
        fail=$((fail+1))
    fi
}
echo "== LNX apps QA =="
run "lnx version" lnx version
run "lnx help" lnx help
run "lnx status" lnx status
run "lnx doctor" lnx doctor
run "lnx cmd ver" lnx-cmd /c ver
run "lnx cmd whoami" lnx-cmd /c whoami
run "lnx cmd echo" lnx-cmd /c echo hola
run "lnx migrate help" lnx-migrate --help
run "lnx migrate scan" lnx-migrate scan
run "lnx msstore help" lnx-msstore --help
run "lnx msstore list" lnx-msstore list
run "lnx apk help" lnx-apk --help
run "lnx drivers status" lnx-drivers status
run "lnx wheels status" lnx-wheels status
run "lnx security" lnx-security
run "lnx game status" lnx-game status
run "lnx game off" lnx-game off
run "lnx look status" lnx-look status
for f in lnx-branding-apply lnx-install lnx-archinstall-branding gnome-tour lnx-look-gui; do
    if bash -n "$BIN/$f" 2>/tmp/lnx-test.err; then
        echo "PASS syntax $f"; pass=$((pass+1))
    else
        echo "FAIL syntax $f"; sed -n '1,3p' /tmp/lnx-test.err; fail=$((fail+1))
    fi
done
if python3 - <<'PY' >/tmp/lnx-test.out 2>/tmp/lnx-test.err
from importlib.machinery import SourceFileLoader
m = SourceFileLoader('lnxstore', '/mnt/c/Users/naira/Downloads/LNX/iso/lnx-os/airootfs/usr/local/bin/lnx-store').load_module()
assert m.icon_name_for({'id':'firefox','name':'Firefox'}) == 'firefox'
assert m.details_info({'provider':'system','id':'bash','name':'bash'})
print('store import/details OK')
PY
then echo "PASS store import/details"; pass=$((pass+1)); else echo "FAIL store import/details"; sed -n '1,4p' /tmp/lnx-test.err; fail=$((fail+1)); fi
echo "== RESULT: PASS=$pass FAIL=$fail =="
exit $([ "$fail" -eq 0 ] && echo 0 || echo 1)
