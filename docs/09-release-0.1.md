# LNX OS 0.1 — Notas de la versión

**Base:** Arch Linux (rolling) + GNOME 51 + multilib  
**Fecha:** 2026-12-12  
**ISO:** `lnx-os-0.1-x86_64.iso` (~2.9 GB)

## Incluido

### Sistema y escritorio
- GNOME 51 + GDM con autologin live
- **LNX Look**: preset Windows por defecto y preset macOS conmutable
- Botones clásicos min/max/cerrar, atajos `Win+E`, `Win+R`, `Ctrl+Shift+Esc`
- Wallpaper y branding LNX OS; welcome de GNOME desactivado por dconf y Tour neutralizado
- Drivers AMD/Intel, Mesa/Vulkan, PipeWire, NetworkManager, Bluetooth, CUPS, fwupd

### Gaming
- Steam, Lutris, GameMode, MangoHud, Goverlay
- Librerías 32-bit (Mesa/Vulkan)

### Android
- Waydroid + binder DKMS parcheado para kernel 7.3
- scrcpy, adb, android-udev, GSConnect
- Asistente **Configurar Android** (AOSP o GApps/Play Store bajo demanda)
- Binder se carga bajo demanda (no al arranque)

### Windows
- Wine 11.23 + mono/gecko + winetricks + msitools
- **LNX CMD** (`lnx-cmd`): compatible cmd.exe, variables `%VAR%`, scripts `.bat`, `winget` → Store
- **LNX MS Store (experimental)**: instala MSIX/AppX/MSI locales en `~/.wine-msstore`

### Suite LNX
- **LNX Shell** (`lnx`): status, doctor, hardware, drivers, update, search, install, services, store, migrate, android, look, wine
- **LNX Store**: GTK4; proveedores pacman, Flatpak y AUR (paru-bin), con búsqueda y botón Instalar
- **LNX Migrate**: CLI + asistente GTK4 para Documentos/Imágenes/Música/Vídeos/Descargas
- **paru-bin** y repo local `lnx-local` (binder, extensiones, paru)

### Instalación
- **Instalar LNX OS**: wrapper de `archinstall` con avisos de backup/dual boot
- `archinstall 4.5` incluido

## Limitaciones conocidas

- **Play Store** requiere ejecutar el asistente (`waydroid init`) en sistema instalado o persistente; en live los datos van a RAM.
- **Microsoft Store/UWP**: Wine no ejecuta UWP; solo un subconjunto Win32/MSIX.
- **Anticheat de kernel** no soportado.
- **Calamares** no incluido (decisión: archinstall wrapper).
- **QA**: falta prueba de instalación completa y hardware físico real.
- **Instalación**: el wrapper ejecuta `archinstall`; el sistema instalado recibe Arch + el escritorio elegido. La capa LNX (suite, branding, dconf) vive en el live hasta que `lnx-suite` esté empaquetado y se aplique post-instalación.
- Repo `lnx-suite` firmado pendiente; suite instalada directamente en la ISO.
- El aviso de actualización de Dash-to-Panel es cosmético.

## Instalación

1. Arranca la ISO en modo UEFI o BIOS.
2. Abre **Instalar LNX OS**.
3. Sigue `archinstall`; haz backup y elige el disco correcto.
4. Reinicia y selecciona LNX OS en el gestor de arranque.

## Verificación

- **SHA256:** `e75f95e2e615b18f7d9935155039c334c611109835b29ca304b84ddebd0607ce` (2.91 GB)
- Archivo de checksum: `build/iso/lnx-os.sha256`
- Capturas: `docs/screenshots/fase6-release-desktop-final.png` y `docs/screenshots/fase6-release-store.png`
