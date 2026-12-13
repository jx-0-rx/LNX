# LNX OS 0.2 «Aurora» — Notas de la versión

**Base:** Arch Linux (rolling) + GNOME 51 + multilib  
**Fecha:** 2026-12-13  
**ISO:** `lnx-os-0.2-x86_64.iso` (~2.9 GB)

## Destacado

### Identidad LNX
- `os-release`, `lsb-release`, `issue` y `motd` propios; sin `arch-release`.
- Logos de GDM y fondo de login LNX; avatar de usuario LNX.
- Título **LNX OS** y splash **Plymouth** en el arranque; systemd-boot/GRUB brandeados.
- Hook de pacman que restaura la identidad tras actualizar `filesystem`, `lsb-release` o `gdm`.

### Interfaz
- Wallpaper «Aurora» (sin referencias a Arch) y logo/wordmark propios.
- Iconos propios para Shell, Store, Migrate, CMD, MS Store, Android, Look e Instalar.
- Tipografía **Inter**, acento azul, Adwaita-dark y Papirus-Dark.
- Panel inferior de 44 px con botón de inicio LNX (ArcMenu), iconos de escritorio (DING),
  24 h, cuatro espacios de trabajo y favoritos de LNX.
- **LNX Store** rediseñada: banner, categorías rápidas, spinner, proveedores
  «Sistema/Flatpak/Comunidad» y notificaciones de instalación.
- `lnx-look` aplica wallpaper, fuentes, acento, extensiones y botones en Windows/macOS.

### Instalación
- `lnx-install` integra `lnx-suite 0.2` y `lnx-meta 0.2` desde el repo de la ISO.
- Post-instalación: branding, Plymouth, GDM, avatar y servicios.
- QA de instalación UEFI con disco de 30 GB.

## Limitaciones conocidas

- **TUI de archinstall**: el live parchea los textos visibles a `LNX OS`/`LNX Installer`;
  el comando interno sigue llamándose `archinstall`.
- **Kernel**: `uname -r` aún contiene `-arch1-1`; `lnx status` lo oculta. Un kernel propio
  con `CONFIG_LOCALVERSION` eliminaría el rastro.
- **Paquetes técnicos**: `pacman`, `archlinux-keyring`, mirrors y metadatos siguen siendo de
  Arch; son infraestructura, no branding visible.
- `ID_LIKE=arch` se mantiene por compatibilidad.
- El repo local no está firmado y es efímero; los paquetes AUR instalados no se actualizan
  desde un repo remoto.
- Play Store/GApps y QA en hardware físico pendientes.

## Instalación

1. Arranca la ISO en UEFI o BIOS.
2. Abre **Instalar LNX OS**.
3. Elige disco, usuario y perfil **GNOME**.
4. Al terminar, la capa LNX se aplica automáticamente.
5. Reinicia y entra con tu usuario.

## Verificación

- **SHA256:** `PENDIENTE_BUILD_FINAL`
- Archivo: `build/iso/lnx-os.sha256`
- Capturas: `docs/screenshots/` (live 0.2, Store, GDM/Plymouth e instalado).
