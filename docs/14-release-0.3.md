# LNX OS 0.3 «Nova» — Notas de la versión

**Base:** Arch Linux (rolling) + GNOME 51 + multilib  
**Fecha:** 2026-12-13  
**ISO:** `lnx-os-0.3-x86_64.iso` (~2.9 GB)

## Destacado

### LNX Store universal
Una tienda para **Sistema (pacman), Flatpak, Comunidad (AUR), Steam, Epic/Heroic,
Play Store y Windows**, con:

- Home con ofertas de Steam (carátulas/precios), gratis en Epic, Play Store y apps destacadas.
- Búsqueda universal por secciones, filtro por tienda y búsqueda paralela.
- Sidebar Descubrir/Buscar/Biblioteca/Tiendas.
- Página Tiendas con estado/switch de cada proveedor y **añadir remoto Flatpak**.
- **Play Store**: abrir la tienda, buscar, deep links de apps y **instalar APK**.
- **Steam**: búsqueda/ofertas reales e instalación vía cliente Steam.
- **Epic/Heroic**: gratis de Epic y Heroic para Epic/GOG/Amazon.
- **Biblioteca** de Flatpak y juegos de Steam.

### UI Nova
- Wallpaper «Nova» con aurora, planeta y wordmark LNX.
- Panel inferior translúcido (82 %), ArcMenu con logo LNX, iconos propios e Inter.
- Store con tarjetas, carátulas, acentos cian/violeta y notificaciones.
- GDM, Plymouth, avatar y systemd-boot/GRUB brandeados.

### Instalación
- `lnx-install` + `lnx-suite 0.3` / `lnx-meta 0.3`.
- Post-instalación aplica branding, Plymouth, GDM, avatar y servicios.
- El TUI del instalador muestra textos LNX (LNX OS / LNX Installer).

## Limitaciones

- Play Store requiere Waydroid + GApps y cuenta de Google; la Store integra la
  apertura/búsqueda/APK, no un catálogo nativo de Google.
- Epic se gestiona con Heroic y cuenta de Epic; la Store muestra gratis y abre Heroic.
- Steam instala a través del cliente Steam.
- AUR abre una terminal para `paru`/sudo.
- Repo local sin firma/remoto; kernel `uname` aún `-arch1-1` (oculto en `lnx status`).
- QA en hardware real y Play Store/Epic de extremo a extremo pendientes.

## Instalación

1. Arranca la ISO en UEFI o BIOS.
2. Abre **Instalar LNX OS**.
3. Elige disco, usuario y perfil **GNOME**.
4. La capa LNX se aplica automáticamente.
5. Reinicia y entra.

## Verificación

- **SHA256:** `PENDIENTE_BUILD_0.3`
- Archivo: `build/iso/lnx-os.sha256`
- Capturas: `docs/screenshots/` (Store Nova, Tiendas, búsqueda, instalado, GDM/Plymouth).
