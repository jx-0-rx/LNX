# Entorno de compilación y build

## Hardware anfitrión

| Componente | Detalle |
|---|---|
| CPU | 16 hilos lógicos |
| RAM | 11.8 GB (WSL 7 GB + 4 GB swap) |
| GPU | AMD Radeon 860M (iGPU RDNA) |
| Disco | `C:` ~30 GB libres; `G:` es Google Drive (no disco local) |

## Software

| Componente | Detalle |
|---|---|
| SO | Windows 11 |
| WSL2 | 2.7.10, kernel 6.18 |
| Distro de build | **LNX-Arch** (Arch Linux, `archiso 92-1`, usuario `lnx`) |
| Distro auxiliar | Ubuntu-24.04 (conserva proyectos del usuario: `xtron`, `xtron-arm64`, `libnx-src`; no se toca) |
| Pruebas | QEMU 11.x en Windows |

> Importante: la antigua imagen LFS (25 GB) fue eliminada al pivotar a Arch (ADR-019). Queda la etiqueta git `lfs-archive`.

## Rutas clave

| Qué | Dónde |
|---|---|
| Proyecto | `C:\Users\naira\Downloads\LNX` |
| Bootstrap Arch | `arch\archlinux-bootstrap-2026.12.01-x86_64.tar.zst` |
| Logs de build | `build\logs\` |
| Perfil e ISO (dentro de WSL) | `/home/lnx/lnx-iso`, `/home/lnx/iso-out` |
| Docs/scripts | `C:\Users\naira\Downloads\LNX\docs` / `scripts` |

## Distro de build `LNX-Arch`

- Importada desde el bootstrap oficial de Arch 2026.12.01 (SHA256 verificado).
- Mirrorlist configurado con mirrors HTTPS (`geo.mirror.pkgbuild.com`, `mirrors.kernel.org`, `mirror.rackspace.com`).
- `base`, `base-devel`, `archiso`, `squashfs-tools`, `libisoburn`, `dosfstools`, `mtools`, `git`, `zstd`, `python`.
- Usuario `lnx` con `sudo` sin contraseña (automatización).
- `/etc/wsl.conf`: systemd habilitado y usuario por defecto `lnx`.

### Comandos útiles

```powershell
# Entrar como lnx
wsl.exe -d LNX-Arch -- su - lnx

# Build de ISO (desde root/WSL)
wsl.exe -d LNX-Arch -- bash /mnt/c/Users/naira/Downloads/LNX/scripts/arch-build-iso.sh
```

## Restricciones y mitigaciones

1. **Disco:** ~30 GB libres en `C:`. Mitigación: borrar `iso-work` tras cada build, `pacman -Scc`, no duplicar ISOs y usar Google Drive solo para respaldos.
2. **Ubuntu WSL:** ocupa 30 GB (13 GB de proyectos del usuario). No se elimina ni compacta sin permiso.
3. **RAM:** WSL a 7 GB; builds de ISO con `mkarchiso` son moderados.
4. **Google Drive (`G:`):** almacenamiento de objetos, no disco de compilación. Útil para respaldar ISOs y documentación.

## Presupuesto de la ISO estimado

| Componente | Tamaño |
|---|---|
| Base Arch + GNOME | ~2–3 GB |
| Firmware + drivers + Mesa | ~1,5 GB |
| Gaming (Steam/Proton cliente) | ~2–3 GB |
| Waydroid + imagen Android | ~2–3 GB |
| Suite LNX + repo propio | <0,2 GB |
| **ISO final** | **~3–5 GB** |

El espacio de trabajo de `mkarchiso` necesita ~8–12 GB temporalmente; se limpia después de cada build.
