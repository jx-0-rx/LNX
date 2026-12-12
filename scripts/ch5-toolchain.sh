#!/bin/bash
# LFS 13.1-systemd — Capítulo 5: toolchain cruzada
# Ejecutar como usuario lfs, p. ej.:
#   sudo -u lfs bash /mnt/c/Users/naira/Downloads/LNX/scripts/ch5-toolchain.sh
set -euo pipefail

if [ "$(id -un)" != "lfs" ]; then
    echo "ERROR: este script debe ejecutarse como usuario lfs"
    exit 1
fi

export LFS=/mnt/lfs
export LFS_TGT=$(uname -m)-lfs-linux-gnu
export PATH=/usr/bin:$LFS/tools/bin
export LC_ALL=POSIX
umask 022

SRC=$LFS/sources
JOBS=${JOBS:-8}
GCC_JOBS=${GCC_JOBS:-4}

ts() { printf '\n===== [%s] %s =====\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }

cd "$SRC"

ts "5.2 Binutils-2.47 — Pass 1"
rm -rf binutils-2.47
tar -xf binutils-2.47.tar.xz
cd binutils-2.47
mkdir -v build
cd build
../configure --prefix=$LFS/tools \
             --with-sysroot=$LFS \
             --target=$LFS_TGT   \
             --disable-nls       \
             --enable-gprofng=no \
             --disable-werror    \
             --enable-new-dtags  \
             --enable-default-hash-style=gnu
make -j"$JOBS"
make install
cd "$SRC"

ts "5.3 GCC-16.2.0 — Pass 1 (gmp, mpfr, mpc)"
rm -rf gcc-16.2.0
tar -xf gcc-16.2.0.tar.xz
cd gcc-16.2.0
tar -xf ../mpfr-4.2.2.tar.xz
mv -v mpfr-4.2.2 mpfr
tar -xf ../gmp-6.3.0.tar.xz
mv -v gmp-6.3.0 gmp
tar -xf ../mpc-1.4.1.tar.xz
mv -v mpc-1.4.1 mpc
case $(uname -m) in
  x86_64)
    sed -e '/m64=/s/lib64/lib/' \
        -i.orig gcc/config/i386/t-linux64
  ;;
esac
mkdir -v build
cd build
../configure                  \
    --target=$LFS_TGT         \
    --prefix=$LFS/tools       \
    --with-glibc-version=2.44 \
    --with-sysroot=$LFS       \
    --with-newlib             \
    --without-headers         \
    --enable-default-pie      \
    --enable-default-ssp      \
    --disable-fixincludes     \
    --disable-nls             \
    --disable-shared          \
    --disable-multilib        \
    --disable-threads         \
    --disable-libatomic       \
    --disable-libgomp         \
    --disable-libquadmath     \
    --disable-libssp          \
    --disable-libvtv          \
    --disable-libstdcxx       \
    --enable-languages=c,c++
make -j"$GCC_JOBS"
make install
cat ../gcc/{limitx,glimits,limity}.h > \
  "$($LFS_TGT-gcc -print-file-name=include)/limits.h"
cd "$SRC"

ts "5.4 Linux-7.1.8 — API headers"
rm -rf linux-7.1.8
tar -xf linux-7.1.8.tar.xz
cd linux-7.1.8
make mrproper
make headers
find usr/include -type f ! -name '*.h' -delete
cp -rv usr/include $LFS/usr
cd "$SRC"

ts "5.5 Glibc-2.44"
rm -rf glibc-2.44
tar -xf glibc-2.44.tar.xz
cd glibc-2.44
case $(uname -m) in
    x86_64)
        ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64
        ln -sfv ../lib/ld-linux-x86-64.so.2 $LFS/lib64/ld-lsb-x86-64.so.3
        ;;
esac
patch -Np1 -i ../glibc-fhs-1.patch
patch -Np1 -i ../glibc-2.44-upstream_fixes-1.patch
mkdir -v build
cd build
echo "rootsbindir=/usr/sbin" > configparms
../configure                             \
      --prefix=/usr                      \
      --host=$LFS_TGT                    \
      --build=$(../scripts/config.guess) \
      --disable-nscd                     \
      libc_cv_slibdir=/usr/lib           \
      --enable-kernel=5.10
make -j"$JOBS"
make DESTDIR=$LFS install
sed '/RTLDLIST=/s@/usr@@g' -i $LFS/usr/bin/ldd

ts "5.5 Glibc — verificaciones de sanidad"
echo 'int main(){}' | $LFS_TGT-gcc -x c - -v -Wl,--verbose &> dummy.log
$LFS_TGT-readelf -l a.out | grep ': /lib'
grep -E -o "$LFS/lib.*/S?crt[1in].*succeeded" dummy.log
grep -B3 "^ $LFS/usr/include" dummy.log
grep 'SEARCH.*/usr/lib' dummy.log | sed 's|; |\n|g'
grep "/lib.*/libc.so.6 " dummy.log
grep found dummy.log
rm -v a.out dummy.log
cd "$SRC"

ts "5.6 Libstdc++ (GCC-16.2.0)"
cd gcc-16.2.0
# El libro usa 'build', ya usado por GCC pass 1; usamos un directorio separado.
mkdir -v build-libstdc++
cd build-libstdc++
../libstdc++-v3/configure      \
    --host=$LFS_TGT            \
    --build=$(../config.guess) \
    CXX=$LFS_TGT-gcc           \
    --prefix=/usr              \
    --disable-multilib         \
    --disable-nls              \
    --disable-libstdcxx-pch    \
    --with-gxx-include-dir=/tools/$LFS_TGT/include/c++/16.2.0
make -j"$JOBS"
make DESTDIR=$LFS install
rm -v $LFS/usr/lib/lib{stdc++{,exp,fs},supc++}.la
cd "$SRC"

ts "Verificación final del toolchain"
"$LFS_TGT-gcc" --version | head -1
ls -l "$LFS/tools/bin/$LFS_TGT-gcc"
echo "TOOLCHAIN OK"
