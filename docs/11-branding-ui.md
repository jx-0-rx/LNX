# LNX OS 0.2 «Aurora» — Identidad y UI

## Auditoría: rastros de Arch Linux encontrados

| Ubicación | Problema | Solución |
|---|---|---|
| `/etc/os-release` (instalado) | Enlace a `/usr/lib/os-release` de Arch | Se reemplaza por un archivo regular de LNX |
| `/usr/lib/os-release` | `NAME="Arch Linux"` | Se sobrescribe con la plantilla LNX y hook de restauración |
| `/etc/lsb-release` | `DISTRIB_DESCRIPTION="Arch Linux"` | Plantilla LNX |
| `/etc/issue`, `/etc/motd` | Textos de Arch / guía de instalación | Plantilla LNX + ASCII de bienvenida |
| `/etc/arch-release` | Archivo de detección de Arch | Se elimina |
| `/usr/share/factory/etc/arch-release` | Plantilla de fábrica de Arch | Se elimina |
| `/usr/share/pixmaps/archlinux-logo*` | Logos de Arch usados por GDM | Se sustituyen por logo/wordmark LNX |
| GDM login | Logo y fondo de Arch | dconf `gdm` con logo LNX + wallpaper; pixmaps reemplazados |
| systemd-boot | Entrada `Arch Linux` | Título `LNX OS`, entrada `lnx.conf` y `splash` |
| GRUB | `GRUB_DISTRIBUTOR="Arch"` y fondo | `LNX OS`, fondo LNX y `splash` |
| Plymouth | No existía | Tema LNX con logo, spinner y colores de marca |
| Wallpaper | Texto «Arch base» | Nuevo wallpaper sin referencias a Arch |
| LNX Store | «pacman · Flatpak · AUR» | «Sistema · Flatpak · Comunidad» |
| LNX Shell | «pacman», «AUR (paru)» y kernel `-arch1-1` | «Sistema», «Comunidad» y kernel limpio |
| Avatar de usuario | Icono genérico | Avatar LNX vía AccountsService |
| Instalador (textos) | «archinstall» visible | «Instalador guiado de LNX OS» (el TUI interno sigue siendo archinstall) |

## Implementación

### Paquete `lnx-suite` 0.2
Incluye ahora:

- `lnx-branding-apply`: aplica/restaura os-release, lsb-release, issue, motd, logos,
  perfil GDM, bootloader y Plymouth.
- Hook de pacman `90-lnx-branding.hook`: restaura la identidad tras actualizar
  `filesystem`, `lsb-release`, `gdm` o `archlinux-logos`.
- Assets: logo, wordmark, avatar, iconos de la suite, wallpaper, fondos GDM/GRUB.
- Perfil y base dconf de GDM (`system-db:gdm`) con fondo y logo LNX.
- Tema Plymouth `lnx` (spinner + watermark) y dependencia de `plymouth`.
- Tipografía **Inter** para la UI y **Atkinson Hyperlegible Mono Nerd Font** para terminal.

### Rediseño de UI
- Wallpaper «Aurora»: gradiente azul noche, órbitas, retícula sutil y wordmark LNX.
- Iconos propios para Shell, Store, Migrate, CMD, MS Store, Android, Look, Instalar y logo.
- GNOME: acento azul, Adwaita-dark, Papirus-Dark, panel inferior de 44 px,
  iconos de escritorio (DING), 24 h, Nautilus en lista, 4 espacios de trabajo.
- Favoritos: Firefox, Archivos, Consola, LNX Store, Steam, Lutris y LNX Shell.
- LNX Store: banner, categorías rápidas (Gaming/Android/Windows/Internet), spinner,
  proveedores «Sistema/Comunidad», iconos por fila y toasts de instalación.
- `lnx-look`: presets Windows/macOS aplican wallpaper, acento, fuentes, iconos y extensiones.
- Instalador: icono propio y textos sin «archinstall».

### Live
Reglas de `tmpfiles.d` reemplazan os-release, lsb-release, issue, motd y logos al arrancar,
eliminan `arch-release` y dejan la identidad LNX también en el live.

## Límites actuales

- **TUI de archinstall**: el live parchea los textos visibles (`Arch Linux` → `LNX OS`,
  `Archinstall` → `LNX Installer`) al arrancar; el binario/comando interno sigue siendo
  `archinstall`. Un instalador propio eliminaría también esa dependencia.
- **Kernel**: `uname -r` todavía muestra `-arch1-1`; `lnx status` lo oculta. Un kernel
  propio con `CONFIG_LOCALVERSION="-lnx"` eliminaría el rastro, pero es un cambio mayor.
- **Paquetes técnicos**: `pacman`, `archlinux-keyring`, URLs de mirrors y metadatos de
  paquetes siguen siendo de Arch; son infraestructura, no branding visible.
- `ID_LIKE=arch` se mantiene para compatibilidad de paquetes/AUR.
- El logo de GDM y Plymouth deben verificarse en la QA de la ISO 0.2.

## Próximos pasos

1. QA visual de GDM, Plymouth y bootloader en la ISO 0.2.
2. Rebranding del TUI de archinstall (strings/ título) o instalador propio.
3. Kernel con localversion LNX (opcional, Fase 7).
4. Repo firmado y actualizaciones remotas.
