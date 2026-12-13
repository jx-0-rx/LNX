# Instalador LNX OS (archinstall + lnx-suite)

## Componentes

- **`lnx-suite`**: paquete con LNX Shell, Store, Migrate, branding (`/etc/lnx-release`),
  wallpaper, defaults dconf, unidad Flathub y utilidades.
- **`lnx-meta`**: meta paquete con GNOME, extensiones, gaming (Steam/Lutris/GameMode/MangoHud),
  Android (Waydroid + binder DKMS), Windows (Wine/LNX CMD/MS Store), paru y utilidades.
- **`lnx-local`**: repo local incluido en la ISO en `/opt/lnx/repo` (paquetes sin firma,
  `SigLevel = Optional TrustAll`).
- **`lnx-install`**: wrapper que inicia un servidor HTTP en `127.0.0.1:8765` y lanza
  `archinstall` con un `custom_commands` que aplica el post-instalación.
- **`lnx-postinstall.sh`**: se ejecuta dentro del sistema instalado; añade multilib y
  `lnx-local`, instala `lnx-meta`, compila dconf, habilita servicios y elimina el repo efímero.

## Flujo

1. Arrancar la ISO y abrir **Instalar LNX OS**.
2. `lnx-install` sirve `/opt/lnx` por HTTP y genera `/tmp/lnx-archinstall.json`.
3. `archinstall` abre el TUI con multilib preseleccionado; el usuario elige disco, usuario y
   perfil (recomendado **GNOME**).
4. Al terminar los paquetes base, archinstall ejecuta el comando de post-instalación dentro del
   chroot. El sistema descarga el script por `127.0.0.1:8765` e instala `lnx-meta` desde el repo.
5. El script compila los defaults dconf, habilita GDM/NetworkManager/Bluetooth/Flathub y deja
   el sistema listo. El repo temporal se elimina para no romper actualizaciones.
6. Reiniciar y entrar con el usuario creado.

## QA de instalación (2026-12-13)

- QEMU UEFI (OVMF), disco virtio de **30 GB**, 3 GB de RAM, archinstall 4.5 silencioso.
- Configuración: GNOME + multilib, `/boot` FAT32 con flags `boot,esp`, raíz ext4, systemd-boot.
- **Instalación completada sin errores**; post-instalación completada.
- Sistema instalado validado:
  - GDM y login del usuario `lnx`.
  - Escritorio GNOME con wallpaper/panel LNX, sin welcome (`999.0`).
  - `lnx status`: LNX OS 0.1, kernel 7.3.8, pacman/Flatpak/Wine/Waydroid/AUR OK.
  - **LNX Store con 58 resultados** de Firefox; Flathub como remoto del sistema.
  - Binder **no cargado** al boot; módulo DKMS presente.
  - `steam`, `wine`, `waydroid`, `paru-bin`, `binder_linux-dkms-git` y extensiones instalados.
  - Servicios GDM/NetworkManager/Bluetooth/lnx-flathub habilitados.
- Capturas: `docs/screenshots/fase6-qa-installed-store.png`,
  `fase6-qa-installed-status.png`, `fase6-qa-gdm.png`, `fase6-qa-checks.png`.

### Incidencias corregidas durante la QA

- archinstall 4.5 usa el nombre de bootloader **`Systemd-boot`** (no `systemd-bootctl`).
- La partición EFI necesita el flag **`esp`** además de `boot`.
- `lnx-install` comprobaba `-x` en el script de post-instalación (que se lee con `bash`);
  corregido a `-f` y `chmod 755` en runtime.
- El wrapper esperaba solo **1 segundo** a que el servidor HTTP estuviera listo; en el live
  bajo QEMU no siempre era suficiente. Ahora reintenta hasta **15 segundos** antes de fallar.

## Limitaciones actuales

- Repo local **sin firma** y efímero; los paquetes AUR instalados desde él no reciben
  actualizaciones hasta publicar un repo remoto firmado.
- GDM conserva el logo/tema de Arch; Plymouth y branding final pendientes.
- La Store valida búsqueda; el botón **Instalar** requiere autenticación polkit y no se probó
  de extremo a extremo.
- Play Store/GApps: el asistente existe, pero no se inicializó de extremo a extremo en QA.
- El instalador requiere red durante la instalación (paquetes oficiales + repo LNX).
- QA en hardware físico pendiente.

## Próximos pasos

1. Firmar `lnx-local` y publicar un repo remoto estable/beta.
2. Branding de GDM/Plymouth y tema de arranque.
3. Probar Instalar desde la Store y `waydroid init -s GAPPS` de extremo a extremo.
4. QA en hardware real (UEFI/BIOS, NVIDIA/AMD/Intel, Wi-Fi/Bluetooth).
