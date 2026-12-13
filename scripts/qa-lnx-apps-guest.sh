#!/bin/bash
# QA de apps LNX dentro de un sistema instalado (usuario normal o root).
# Uso: bash qa-lnx-apps-guest.sh
BIN=/usr/local/bin
export PATH="$BIN:$PATH"
pass=0
fail=0
skip=0
run() {
    name="$1"; shift
    if timeout 25 "$@" >/tmp/lnx-test.out 2>/tmp/lnx-test.err; then
        echo "PASS $name"
        pass=$((pass+1))
    else
        echo "FAIL $name (rc=$?)"
        sed -n '1,3p' /tmp/lnx-test.err | sed 's/^/    /'
        fail=$((fail+1))
    fi
}
echo "== LNX apps instalado =="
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
run "lnx game run" lnx-game run /usr/bin/true
run "lnx look status" lnx-look status
for f in lnx-branding-apply lnx-install lnx-archinstall-branding gnome-tour lnx-look-gui; do
    if [ ! -e "$BIN/$f" ]; then
        echo "SKIP live-only $f"
        skip=$((skip+1))
        continue
    fi
    if bash -n "$BIN/$f" 2>/tmp/lnx-test.err; then
        echo "PASS syntax $f"; pass=$((pass+1))
    else
        echo "FAIL syntax $f"; sed -n '1,3p' /tmp/lnx-test.err; fail=$((fail+1))
    fi
done
if python3 - <<'PY' >/tmp/lnx-test.out 2>/tmp/lnx-test.err
from importlib.machinery import SourceFileLoader
m = SourceFileLoader('lnxstore', '/usr/local/bin/lnx-store').load_module()
assert m.icon_name_for({'id':'firefox','name':'Firefox'}) == 'firefox'
assert m.details_info({'provider':'system','id':'bash','name':'bash'})
print('store import/details OK')
PY
then echo "PASS store import/details"; pass=$((pass+1)); else echo "FAIL store import/details"; sed -n '1,5p' /tmp/lnx-test.err; fail=$((fail+1)); fi
if command -v desktop-file-validate >/dev/null 2>&1; then
    for d in lnx-shell os.lnx.Store lnx-migrate lnx-look lnx-cmd lnx-msstore lnx-msstore-handler lnx-android-setup lnx-apk lnx-apk-handler; do
        if [ ! -f "/usr/share/applications/$d.desktop" ]; then
            echo "SKIP desktop $d"; skip=$((skip+1)); continue
        fi
        if desktop-file-validate "/usr/share/applications/$d.desktop" 2>/tmp/lnx-test.err; then
            echo "PASS desktop $d"; pass=$((pass+1))
        else
            echo "FAIL desktop $d"; sed -n '1,3p' /tmp/lnx-test.err; fail=$((fail+1))
        fi
    done
fi
echo "== RESULT: PASS=$pass FAIL=$fail SKIP=$skip =="
exit $([ "$fail" -eq 0 ] && echo 0 || echo 1)
