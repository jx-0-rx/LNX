#!/bin/bash
# LFS 13.1-systemd — Capítulo 6: herramientas temporales con la toolchain cruzada
# Ejecutar como usuario lfs:
#   sudo -u lfs bash /mnt/c/Users/naira/Downloads/LNX/scripts/ch6-herramientas.sh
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

ts "Limpieza de fuentes extraídas del capítulo 5"
rm -rf binutils-2.47 gcc-16.2.0 glibc-2.44 linux-7.1.8

ts "6.2 M4-1.4.21"
rm -rf m4-1.4.21
tar -xf m4-1.4.21.tar.xz
cd m4-1.4.21
mkdir -pv "$LFS/usr/share"
cat > "$LFS/usr/share/config.site" << 'EOF'
ac_cv_func_posix_spawn_file_actions_addchdir=yes
ac_cv_func_posix_spawn_file_actions_addfchdir=yes
EOF
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.3 Ncurses-6.6"
rm -rf ncurses-6.6
tar -xf ncurses-6.6.tar.gz
cd ncurses-6.6
mkdir build
pushd build
  ../configure --prefix=$LFS/tools AWK=gawk
  make -C include
  make -C progs tic
  install progs/tic $LFS/tools/bin
popd
./configure --prefix=/usr                \
            --host=$LFS_TGT              \
            --build=$(./config.guess)    \
            --mandir=/usr/share/man      \
            --with-manpage-format=normal \
            --with-shared                \
            --without-normal             \
            --with-cxx-shared            \
            --without-debug              \
            --without-ada                \
            --disable-stripping          \
            AWK=gawk
make -j"$JOBS"
make DESTDIR=$LFS install
ln -sv libncursesw.so $LFS/usr/lib/libncurses.so
sed -e 's/^#if.*XOPEN.*$/#if 1/' \
    -i $LFS/usr/include/curses.h
cd "$SRC"

ts "6.4 Bash-5.3"
rm -rf bash-5.3
tar -xf bash-5.3.tar.gz
cd bash-5.3
./configure --prefix=/usr                      \
            --build=$(sh support/config.guess) \
            --host=$LFS_TGT                    \
            --without-bash-malloc              \
            --docdir=/usr/share/doc/bash-5.3
make -j"$JOBS"
make DESTDIR=$LFS install
ln -sv bash $LFS/bin/sh
cd "$SRC"

ts "6.5 Coreutils-9.11"
rm -rf coreutils-9.11
tar -xf coreutils-9.11.tar.xz
cd coreutils-9.11
./configure --prefix=/usr                     \
            --host=$LFS_TGT                   \
            --build=$(build-aux/config.guess) \
            --enable-install-program=hostname
make -j"$JOBS"
make DESTDIR=$LFS install
mv -v $LFS/usr/bin/chroot              $LFS/usr/sbin
mkdir -pv $LFS/usr/share/man/man8
mv -v $LFS/usr/share/man/man1/chroot.1 $LFS/usr/share/man/man8/chroot.8
sed -i 's/"1"/"8"/'                    $LFS/usr/share/man/man8/chroot.8
cd "$SRC"

ts "6.6 Diffutils-3.12"
rm -rf diffutils-3.12
tar -xf diffutils-3.12.tar.xz
cd diffutils-3.12
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            gl_cv_func_strcasecmp_works=yes \
            --build=$(./build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.7 File-5.48"
rm -rf file-5.48
tar -xf file-5.48.tar.gz
cd file-5.48
mkdir build
pushd build
  ../configure --disable-bzlib      \
               --disable-libseccomp \
               --disable-xzlib      \
               --disable-zlib
  make
popd
./configure --prefix=/usr --host=$LFS_TGT --build=$(./config.guess)
make -j"$JOBS" FILE_COMPILE=$(pwd)/build/src/file
make DESTDIR=$LFS install
rm -v $LFS/usr/lib/libmagic.la
cd "$SRC"

ts "6.8 Findutils-4.11.0"
rm -rf findutils-4.11.0
tar -xf findutils-4.11.0.tar.xz
cd findutils-4.11.0
./configure --prefix=/usr                   \
            --localstatedir=/var/lib/locate \
            --host=$LFS_TGT                 \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.9 Gawk-5.4.1"
rm -rf gawk-5.4.1
tar -xf gawk-5.4.1.tar.xz
cd gawk-5.4.1
sed -i 's/extras//' Makefile.in
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.10 Grep-3.12"
rm -rf grep-3.12
tar -xf grep-3.12.tar.xz
cd grep-3.12
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.11 Gzip-1.14"
rm -rf gzip-1.14
tar -xf gzip-1.14.tar.xz
cd gzip-1.14
./configure --prefix=/usr --host=$LFS_TGT
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.12 Make-4.4.1"
rm -rf make-4.4.1
tar -xf make-4.4.1.tar.gz
cd make-4.4.1
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.13 Patch-2.8"
rm -rf patch-2.8
tar -xf patch-2.8.tar.xz
cd patch-2.8
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.14 Sed-4.10"
rm -rf sed-4.10
tar -xf sed-4.10.tar.xz
cd sed-4.10
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(./build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.15 Tar-1.35"
rm -rf tar-1.35
tar -xf tar-1.35.tar.xz
cd tar-1.35
./configure --prefix=/usr   \
            --host=$LFS_TGT \
            --build=$(build-aux/config.guess)
make -j"$JOBS"
make DESTDIR=$LFS install
cd "$SRC"

ts "6.16 Xz-5.8.3"
rm -rf xz-5.8.3
tar -xf xz-5.8.3.tar.xz
cd xz-5.8.3
./configure --prefix=/usr                     \
            --host=$LFS_TGT                   \
            --build=$(build-aux/config.guess) \
            --disable-static                  \
            --docdir=/usr/share/doc/xz-5.8.3
make -j"$JOBS"
make DESTDIR=$LFS install
rm -v $LFS/usr/lib/liblzma.la
cd "$SRC"

ts "6.17 Binutils-2.47 — Pass 2"
rm -rf binutils-2.47
tar -xf binutils-2.47.tar.xz
cd binutils-2.47
sed '6031s/$add_dir//' -i ltmain.sh
mkdir -v build
cd build
../configure                   \
    --prefix=/usr              \
    --build=$(../config.guess) \
    --host=$LFS_TGT            \
    --disable-nls              \
    --enable-shared            \
    --enable-gprofng=no        \
    --disable-werror           \
    --enable-64-bit-bfd        \
    --enable-new-dtags         \
    --enable-default-hash-style=gnu
make -j"$JOBS"
make DESTDIR=$LFS install
rm -v $LFS/usr/lib/lib{bfd,ctf,ctf-nobfd,opcodes,sframe}.{a,la}
cd "$SRC"

ts "6.18 GCC-16.2.0 — Pass 2"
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
../configure                   \
    --build=$(../config.guess) \
    --host=$LFS_TGT            \
    --target=$LFS_TGT          \
    --prefix=/usr              \
    --with-build-sysroot=$LFS  \
    --enable-default-pie       \
    --enable-default-ssp       \
    --disable-fixincludes      \
    --disable-nls              \
    --disable-multilib         \
    --disable-libatomic        \
    --disable-libgomp          \
    --disable-libquadmath      \
    --disable-libsanitizer     \
    --disable-libssp           \
    --disable-libvtv           \
    --enable-languages=c,c++   \
    CXX_FOR_TARGET="$LFS_TGT-gcc -nostdinc++" \
    LDFLAGS_FOR_TARGET=-L$PWD/$LFS_TGT/libgcc \
    target_configargs=gcc_cv_target_thread_file=posix
make -j"$GCC_JOBS"
make DESTDIR=$LFS install
ln -sv gcc $LFS/usr/bin/cc
cd "$SRC"

ts "6.19 Limpieza de fuentes extraídas del capítulo 6"
rm -rf m4-1.4.21 ncurses-6.6 bash-5.3 coreutils-9.11 diffutils-3.12 file-5.48 \
      findutils-4.11.0 gawk-5.4.1 grep-3.12 gzip-1.14 make-4.4.1 patch-2.8 \
      sed-4.10 tar-1.35 xz-5.8.3 binutils-2.47 gcc-16.2.0

ts "Verificación del capítulo 6"
ls -l "$LFS/bin/sh" "$LFS/usr/bin/cc"
"$LFS/usr/bin/bash" --version 2>/dev/null | head -1 || true
echo "CHAPTER 6 OK"
