#!/bin/bash
set -e
S=/mnt/c/Users/naira/Downloads/LNX/iso/lnx-os/airootfs/usr/local/bin
python3 "$S/lnx-cmd" /c 'ver & whoami & echo Hola %USERNAME%'
echo ---
python3 "$S/lnx-cmd" /c 'set TEST=LNX & echo %TEST%'
echo ---
python3 "$S/lnx-cmd" /c 'dir /tmp' | head -6
echo ---
python3 "$S/lnx-msstore" --help | head -6
