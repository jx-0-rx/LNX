# Diario de construcción

## 2026-12-12 — Día 1: fundación

- Creado el espacio de trabajo `C:\Users\naira\Downloads\LNX`.
- Definido el proyecto: **LNX OS**, LFS 13.1-systemd + BLFS 13.1, GNOME, gaming, Android y `.exe`.
- Verificado hardware: 16 hilos, 11.8 GB RAM, AMD Radeon 860M; 46 GB libres en `C:` (vigilar).
- WSL2 Ubuntu 24.04 confirmado como host; `sudo` sin contraseña.
- Instaladas dependencias del host (`bison`, `m4`, `texinfo`, …) y ajustadas alternativas (`awk`→`gawk`, `yacc`→`bison`, `sh`→`bash`).
- Descargado el libro LFS 13.1-systemd y las listas oficiales (`wget-list`, `md5sums`).
- `version-check.sh` del libro ejecutado: **todo OK** (GCC 13.3, binutils 2.42, kernel 6.18, aliases `awk`/`yacc`/`sh` correctos).
- Ajustado WSL a 7 GB RAM / 4 GB swap (verificado: 6.8 GB visibles).
- Creada imagen ext4 dispersa de 25 GB (`/home/xt/lfs.img`) montada en `/mnt/lfs` (`/dev/loop0`).
- Iniciada la descarga de fuentes oficiales (~90 paquetes) hacia `/mnt/lfs/sources`.
- Creado usuario `lfs`, estructura de directorios y entorno (capítulos 2 y 4).
- Repositorio git inicializado; commit `e00d619` con documentación y scripts.
- Registradas decisiones ADR-001…010.

**Siguiente:** verificar `md5sums` de las fuentes y comenzar el toolchain temporal (capítulo 5).
