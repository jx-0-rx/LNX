# LNX OS

Distro Linux **basada en Arch Linux** con GNOME, pensada para uso diario, gaming, integración directa con Android (Play Store) y aplicaciones Windows (`.exe`), con un ecosistema de herramientas propio.

> Antes el proyecto se construía desde cero con LFS; el 2026-12-12 se pivotó a Arch (ADR-019). El trabajo LFS queda archivado en la etiqueta git `lfs-archive`.

## Base técnica

| Componente | Elección |
|---|---|
| Base | Arch Linux (rolling) + multilib |
| Paquetes | pacman + repo propio `lnx` firmado |
| Apps extra | AUR (builds en sandbox) + Flathub |
| Escritorio | GNOME + GDM (Wayland) |
| Gráficos | Mesa/RADV, Vulkan, VA-API |
| Gaming | Steam, Lutris, GameMode wrapper, MangoHud, Goverlay, drivers |
| Android | Waydroid + Play Store bajo demanda; APK/XAPK/APKS |
| Windows | Wine/Proton + LNX CMD; EXE/MSI/MSIX con prefijos por app |
| Volantes | Logitech/Thrustmaster/Fanatec/Moza, Oversteer/Boxflat, FFB |
| Seguridad | Firewalld, auditoría `lnx security`, plan Secure Boot/LUKS |
| ISO | archiso + instalador archinstall (lnx-suite) |

## Ecosistema propio

LNX Shell (gestión) · LNX CMD (compatibilidad `cmd.exe`) · LNX Store (tiendas unificadas) · LNX Migrate (migración desde Windows) · LNX Keys (atajos familiares) · botones clásicos · LNX Forge. Nuevos: `lnx-drivers`, `lnx-game`, `lnx-wheels`, `lnx-apk`, `lnx-msstore`, `lnx-security`.

## Estado

- [x] **Fase 0** — Entorno Arch y archiso operativos
- [x] **Fase 1** — Base + GNOME + drivers + branding + ISO instalable
- [x] **Fase 2** — Gaming de fábrica
- [x] **Fase 3** — Android + Play Store
- [x] **Fase 4** — Windows + LNX CMD
- [x] **Fase 5** — LNX Suite (Store, Shell, Migrate) + repo `lnx-suite`/`lnx-meta`
- [x] **Fase 6** — Producto 0.1 (ISO + instalador archinstall + QA QEMU)
- [x] **Fase 6.5** — Identidad LNX 0.3 «Nova» (branding, Store universal, UI)
- [x] **Fase 6.6** — LNX OS 0.4: drivers/Vulkan, EXE/MSI, APK, GameMode y volantes
- [ ] **Fase 7** — Madurez y matriz de hardware (QA 0.4 en curso)

## Estructura

```
docs/       Documentación y ADR
scripts/    Automatización (setup de Arch, build de ISO)
arch/       Bootstrap y artefactos de Arch (ignorado en git)
build/      Logs de build (ignorado)
```

## Documentación

- [Visión](docs/00-vision.md)
- [Hoja de ruta](docs/01-roadmap.md)
- [Decisiones (ADR)](docs/02-decisiones.md)
- [Entorno](docs/03-entorno.md)
- [Diario](docs/04-diario.md)
- [Ecosistema LNX](docs/05-ecosistema-lnx.md)
- [LNX Forge](docs/06-lnx-forge.md)
- [LNX Look — experiencia de escritorio](docs/07-ui-experiencia.md)
- [Notas de LNX OS 0.1](docs/09-release-0.1.md)
- [Instalador LNX OS (archinstall + lnx-suite)](docs/10-instalador.md)
- [LNX OS 0.2 — Identidad y UI](docs/11-branding-ui.md)
- [Notas de LNX OS 0.2 «Aurora»](docs/12-release-0.2.md)
- [LNX Store universal 0.3](docs/13-lnx-store.md)
- [Notas de LNX OS 0.3 «Nova»](docs/14-release-0.3.md)
- [QA de LNX OS 0.3](docs/15-qa-0.3.md)
- [Auditoría técnica 0.3 → 0.4](docs/16-auditoria-0.4.md)
- [Guía de seguridad](docs/17-seguridad.md)
- [QA de aplicaciones LNX](docs/18-qa-apps.md)
- [Notas de LNX OS 0.4 «Nova»](docs/19-release-0.4.md)
- [QA de LNX OS 0.4](docs/20-qa-0.4.md)
