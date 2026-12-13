# LNX OS 0.1 — Notas de la versión

**Base:** Arch Linux (rolling) + GNOME 51 + multilib  
**Fecha:** 2026-12-12 (live 0.1) / 2026-12-13 (instalador 0.1.1)  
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
- **lnx-suite** y **lnx-meta**: paquetes con la suite y el stack completo (GNOME, gaming, Android, Windows)
- **paru-bin** y repo local `lnx-local` (binder, extensiones, paru)

### Instalación
- **Instalar LNX OS**: wrapper de `archinstall` con avisos de backup/dual boot
- Inicia un repo HTTP local y ejecuta `archinstall` con `custom_commands`; al terminar,
  `lnx-postinstall.sh` instala `lnx-meta` desde el repo de la ISO y configura el sistema
- `archinstall 4.5` incluido; validado en QEMU UEFI con disco de 30 GB
- Detalle técnico: [10-instalador.md](10-instalador.md)

## Limitaciones conocidas

- **Play Store** requiere ejecutar el asistente (`waydroid init`) en sistema instalado o persistente; en live los datos van a RAM.
- **Microsoft Store/UWP**: Wine no ejecuta UWP; solo un subconjunto Win32/MSIX.
- **Anticheat de kernel** no soportado.
- **Calamares** no incluido (decisión: archinstall wrapper).
- **QA**: instalación completa validada en QEMU UEFI; falta hardware físico real y Play Store de extremo a extremo.
- **Repo local**: `lnx-local` viaja en la ISO sin firma (`Optional TrustAll`) y es efímero; los paquetes AUR instalados desde él no reciben actualizaciones hasta publicar un repo remoto firmado.
- **Branding**: GDM conserva el logo/tema de Arch; Plymouth y branding final pendientes.
- **Store**: búsqueda validada (58 resultados); el botón Instalar requiere autenticación polkit y no se probó de extremo a extremo.
- El aviso de actualización de Dash-to-Panel es cosmético.

## Instalación

1. Arranca la ISO en modo UEFI o BIOS.
2. Abre **Instalar LNX OS**.
3. Sigue `archinstall`; haz backup, elige el disco correcto y el perfil **GNOME**.
4. Al terminar, LNX OS aplica automáticamente la suite y los paquetes del sistema.
5. Reinicia y entra con el usuario creado.

## Verificación

- **SHA256:** `8c0b1f7ceedb6192f206691fa27a5caa3ff298359a1fc25e5f6bf40ac6da40d8` (2.91 GB)
- Archivo de checksum: `build/iso/lnx-os.sha256`
- Capturas: `docs/screenshots/fase6-release-desktop-final.png`,
  `fase6-release-store.png`, `fase6-qa-installed-store.png` y `fase6-qa-installed-status.png`
