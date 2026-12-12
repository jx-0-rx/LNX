# Entorno de compilación

## Hardware anfitrión

| Componente | Detalle |
|---|---|
| CPU | 16 hilos lógicos |
| RAM | 11.8 GB (WSL configurado a 7 GB + 4 GB swap) |
| GPU | AMD Radeon 860M (iGPU RDNA) |
| Disco | `C:` ~46 GB libres, `G:` ~44 GB libres (⚠️ restricción principal) |

## Software anfitrión

| Componente | Detalle |
|---|---|
| SO | Windows 11 |
| WSL2 | Ubuntu 24.04.5 LTS (kernel 6.18), usuario `xt` |
| Host LFS | Ubuntu 24.04, `sudo` sin contraseña |
| Pruebas | QEMU 11.x (Windows), OVMF/UEFI |

## Herramientas del host (LFS)

- gcc 13.3, binutils 2.42, make 4.3 — dentro del rango soportado por LFS 13.1 (GCC ≤ 16.2, binutils ≤ 2.47).
- Instalados/extras: `bison`, `m4`, `texinfo`, `gawk`, `python3`, `perl`, `bc`, `wget`, `git`.
- Ajustes de compatibilidad:
  - `awk` → `gawk`
  - `yacc` → `bison`
  - `/bin/sh` → `bash` (requisito del libro)

## Rutas clave

| Qué | Dónde |
|---|---|
| Proyecto | `/mnt/c/Users/naira/Downloads/LNX` |
| Libro LFS | `docs/lfs/` |
| Imagen del sistema | `build/lfs.img` → montada en `/mnt/lfs` (25 GB) |
| Fuentes | `/mnt/lfs/sources` |
| Logs de build | `build/logs/` |

## Restricciones y mitigaciones

1. **Disco:** 46 GB libres. Mitigación: imagen dispersa, borrar tarballs tras extraer, limpiar árboles de compilación por paquete y vigilar el crecimiento del vhdx de WSL (vive en `C:`).
2. **RAM:** 11.8 GB totales. Mitigación: WSL a 7 GB, compilaciones paralelas moderadas (`-j8` en pasos pesados).
3. **Sin Docker/VirtualBox:** no hacen falta; WSL2 + QEMU cubren build y pruebas.
4. **9p (`/mnt/c`) es lento:** el build vive dentro de la imagen ext4; solo docs/scripts se editan en `C:`.
