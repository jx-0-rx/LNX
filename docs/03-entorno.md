# Entorno de compilación

## Hardware anfitrión

| Componente | Detalle |
|---|---|
| CPU | 16 hilos lógicos |
| RAM | 11.8 GB (WSL configurado a 7 GB + 4 GB swap) |
| GPU | AMD Radeon 860M (iGPU RDNA) |
| Disco | `C:` ~25 GB libres y bajando (⚠️ restricción principal); `G:` es Google Drive, no un disco local |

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

1. **Disco:** solo hay un disco local (`C:`, unos 25 GB libres). Mitigación: limpiar los árboles de compilación tras cada capítulo, conservar solo tarballs y compactar el vhdx de WSL (`wsl --manage Ubuntu-24.04 --set-sparse true` con WSL apagado). Google Drive (`G:`) se usa únicamente para respaldos y artefactos, nunca como disco de compilación.
2. **RAM:** 11.8 GB totales. Mitigación: WSL a 7 GB, compilaciones paralelas moderadas (`-j8` en pasos pesados).
3. **Sin Docker/VirtualBox:** no hacen falta; WSL2 + QEMU cubren build y pruebas.
4. **9p (`/mnt/c`) es lento:** el build vive dentro de la imagen ext4; solo docs/scripts se editan en `C:`.
5. **vhdx de WSL:** `ext4.vhdx` ocupa ~29 GB (distro + build). Crece pero no se encoge solo; tras limpiar se convierte a disperso para devolver espacio a `C:`.

## Uso de Google Drive

`G:` es la unidad virtual de Google Drive (contiene «Mi unidad»). No es almacenamiento de bloque: sirve para respaldar tarballs, logs, documentación y el ISO final, pero **no** para compilar ni montar la imagen ext4.
