# LNX OS

Distro Linux construida **desde cero** con [Linux From Scratch](https://www.linuxfromscratch.org/lfs/) (LFS 13.1-systemd) y [Beyond Linux From Scratch](https://www.linuxfromscratch.org/blfs/) (BLFS 13.1).

**Objetivo:** un sistema de uso diario con GNOME, soporte amplio de hardware, orientado también a gaming, con integración directa con Android (Play Store incluido) y capacidad de ejecutar aplicaciones Windows (`.exe`).

**Ecosistema propio:** LNX Shell (gestión total), LNX CMD (compatibilidad `cmd.exe`), LNX Store (tiendas unificadas), LNX Migrate (migración desde Windows), LNX Keys (atajos familiares) y LNX Forge (sistema de compilación propio). Ver [docs/05-ecosistema-lnx.md](docs/05-ecosistema-lnx.md) y [docs/06-lnx-forge.md](docs/06-lnx-forge.md).

## Estado

- [x] **Fase 0** — Preparación del entorno
- [ ] **Fase 1** — Sistema base LFS (booteable en QEMU)
- [ ] **Fase 2** — BLFS + GNOME + drivers + botones clásicos + LNX Keys
- [ ] **Fase 3** — Gaming de fábrica (Steam, Heroic, Lutris, Proton)
- [ ] **Fase 4** — Android nativo + Play Store (Waydroid, scrcpy, GSConnect)
- [ ] **Fase 5** — Windows (Wine, LNX CMD, MS Store experimental)
- [ ] **Fase 6** — Suite LNX (Shell, Store, Migrate) + ISO e instalador
- [ ] **Fase 7** — Madurez y matriz de hardware

## Base técnica

| Componente | Elección |
|---|---|
| Base | LFS 13.1-systemd (publicado 2026-09) |
| Escritorio | GNOME (vía BLFS 13.1) |
| Initsystem | systemd |
| Gráficos | Wayland + Mesa/RADV (AMD Radeon 860M) |
| Gaming | Steam/Proton, DXVK, VKD3D |
| Android | adb/scrcpy, GSConnect, Waydroid |
| Windows | Wine + Proton |

## Estructura

```
docs/           Documentación del proyecto (visión, hoja de ruta, decisiones, diario)
scripts/        Automatización del build
docs/lfs/       Libro LFS y listas oficiales de paquetes
downloads/      Fuentes descargadas (temporal)
build/          Artefactos de compilación (imágenes, ISOs)
```

## Entorno de compilación

- Windows 11 + **WSL2 con Ubuntu 24.04** como host de compilación
- Imagen ext4 dedicada montada en `/mnt/lfs` (aísla el build y permite snapshots)
- **QEMU** para probar los arranques sin tocar el hardware real

Detalles en [docs/03-entorno.md](docs/03-entorno.md).

## Documentación

- [Visión](docs/00-vision.md)
- [Hoja de ruta](docs/01-roadmap.md)
- [Decisiones técnicas (ADR)](docs/02-decisiones.md)
- [Entorno](docs/03-entorno.md)
- [Diario de construcción](docs/04-diario.md)
- [Ecosistema LNX](docs/05-ecosistema-lnx.md)
- [LNX Forge (sistema de compilación)](docs/06-lnx-forge.md)
