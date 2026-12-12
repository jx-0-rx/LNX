# Diario de construcción

## 2026-12-12 — Día 1: fundación

- Creado el espacio de trabajo `C:\Users\naira\Downloads\LNX`.
- Definido el proyecto: **LNX OS**, LFS 13.1-systemd + BLFS 13.1, GNOME, gaming, Android y `.exe`.
- Verificado hardware: 16 hilos, 11.8 GB RAM, AMD Radeon 860M; 46 GB libres en `C:` (vigilar).
- WSL2 Ubuntu 24.04 confirmado como host; `sudo` sin contraseña.
- Instaladas dependencias del host (`bison`, `m4`, `texinfo`, …) y ajustadas alternativas (`awk`→`gawk`, `yacc`→`bison`, `sh`→`bash`).
- Descargado el libro LFS 13.1-systemd y las listas oficiales (`wget-list`, `md5sums`).
- `version-check.sh` del libro ejecutado.
- Ajustado WSL a 7 GB RAM / 4 GB swap con `sparseVhd` para ahorrar disco.
- Registradas decisiones ADR-001…010.

**Siguiente:** crear la imagen ext4 de 25 GB, usuario `lfs` y comenzar el capítulo 2.
