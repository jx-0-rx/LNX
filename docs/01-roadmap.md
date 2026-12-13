# Hoja de ruta — LNX OS (base Arch)

Estrategia: **Arch Linux** aporta el sistema, los paquetes y los drivers; **AUR + Flathub** amplían el catálogo; encima construimos el **ecosistema LNX** y las capas de compatibilidad. La ISO se genera con **archiso + Calamares**.

> El trabajo previo con LFS está archivado en la etiqueta `lfs-archive` y no forma parte del producto.

## Fase 0 — Entorno de build ✅

- [x] Bootstrap oficial de Arch verificado (SHA256)
- [x] Distro WSL `LNX-Arch` importada y configurada
- [x] pacman, keyring, mirrors, base-devel
- [x] `archiso 92-1`, usuario `lnx` con sudo
- [x] ISO releng de prueba validada en QEMU (menú, kernel y systemd)
- **Criterio de salida:** `mkarchiso` genera una ISO arrancable. ✅

## Fase 1 — Base LNX: GNOME, drivers, branding y UX

- [x] Perfil archiso `lnx-os` con paquetes base:
      `linux`, `linux-firmware`, `networkmanager`, `pipewire`, `wireplumber`,
      `gnome`, `gdm`, `mesa`, `vulkan-radeon`, `bluez`, `cups`, `fwupd`
- [x] Branding básico: `os-release`, hostname, issue, GDM y mensaje de bienvenida
- [ ] Branding final: logo, wallpapers, Plymouth, tema GDM
- [x] **Botones clásicos** minimizar/maximizar/cerrar (verificado en Nautilus)
- [x] **LNX Keys (base)**: `Win+E`, `Win+R`, `Ctrl+Shift+Esc` configurados
- [x] **LNX Look**: presets Windows y macOS validados en QEMU (capturas)
- [x] Tour/Software ocultos; servicio Flathub; getty@tty1 liberado para GDM
- [ ] Rebuild del ISO con los defaults estables (sin Blur)
- [x] Soporte AMD/Intel (Mesa + Vulkan + firmware); NVIDIA propietario pendiente
- [x] ISO booteable en QEMU (GDM + GNOME funcionando)
- [ ] Instalador Calamares (Fase 6)

**Criterio de salida:** escritorio GNOME con atajos y botones familiares, instalable desde la ISO.

## Fase 2 — Gaming de fábrica

- [x] Multilib habilitado + drivers 32-bit (Mesa/Vulkan)
- [x] Steam, Lutris, GameMode, MangoHud y Goverlay instalados y verificados en el ISO
- [ ] Heroic, Bottles y ProtonUp-Qt (vía AUR/Store en Fase 5)
- [ ] Proton-GE/DXVK/VKD3D y reglas udev para mandos (Steam incluye `steam-devices`)
- [ ] Pruebas: juego nativo Vulkan + juego Windows vía Proton (pendiente hardware real)

**Criterio de salida:** jugar en hardware real con rendimiento razonable. *(Pendiente de prueba en equipo real; el stack está validado en QEMU.)*

## Fase 3 — Android nativo y Play Store

- [x] Waydroid, scrcpy, android-tools, android-udev, python-gbinder incluidos en el ISO
- [x] GSConnect empaquetado y disponible para los presets
- [x] Asistente `lnx-android-setup` (AOSP o GApps/Play Store bajo demanda)
- [x] **binder_linux** compilado con parche para kernel 7.3 (`task_euid` → `task_cred_xxx`) y DKMS validado
- [x] Binderfs monta (`binder-control`, `features`) y `waydroid status` detecta el entorno
- [ ] Play Store probado de extremo a extremo (requiere `waydroid init` en sistema instalado o persistente)

**Criterio de salida:** app Android en ventana y Play Store operativo tras el asistente.
*(Stack validado; la prueba final de Play Store se hará sobre sistema instalado.)*

## Fase 4 — Windows y LNX CMD

- [x] Wine 11.23 + wine-mono/gecko + winetricks + msitools en el ISO
- [x] **LNX CMD** (`lnx-cmd`): comandos cmd.exe, variables `%VAR%`, scripts `.bat`, `winget` → Store
- [x] **LNX MS Store (experimental)**: instala `.msix/.appx/.msi` locales en prefijo Wine
- [x] Verificado en live: `lnx-cmd`, `wine --version`, `winetricks`, `lnx-msstore --help`
- [ ] Prueba de un `.exe` real con GUI (pendiente de imagen de prueba/instalación)
- [ ] Integración del proveedor MS Store en LNX Store (Fase 5)

**Criterio de salida:** `.exe` típicos funcionan; CMD ejecuta scripts; MS Store marca qué funciona.
*(Stack validado; falta prueba de ejecución gráfica de un .exe.)*

## Fase 5 — Suite LNX y repo propio

- [x] **LNX Shell** (`lnx`): status, doctor, hardware, drivers, update, search, install/remove, services, store, migrate, android, look, wine
- [x] **LNX Store** (GTK4): pacman, Flatpak y AUR; sincronización automática de DB; 58 resultados validados
- [x] **LNX Migrate**: CLI (`scan`/`copy`) + asistente GTK4 por categorías
- [x] **paru-bin** en el repo local (proveedor AUR) y validado en el live
- [x] Repo local `lnx-local` con `lnx-suite`, `lnx-meta`, `paru-bin`, binder y extensiones AUR
- [ ] Firma del repo y canal remoto estable/beta
- [ ] Canales de actualización estable/beta

**Criterio de salida:** instalar/actualizar desde el repo propio y migrar un perfil Windows de prueba.
*(Suite empaquetada e instalada en QA; falta firmar el repo y publicarlo remoto.)*

## Fase 6 — Producto 0.1

- [x] Instalador elegido: **archinstall wrapper** (`lnx-install` + app)
- [x] ISO combinada Fase 5+6 (2.91 GB) y arranque validado en QEMU
- [x] Windows por defecto + macOS conmutable; binder bajo demanda (sin crash al boot)
- [x] **QA de instalación en QEMU**: UEFI, disco 30 GB, archinstall + `lnx-meta`
- [x] Release `0.1` MVP live y `0.1.1` con instalador integrado
- [ ] Calamares (descartado por decisión: archinstall wrapper)
- [ ] Branding final: Plymouth, logo y tema GDM
- [ ] QA en hardware real y Play Store de extremo a extremo

**Criterio de salida:** ISO instalable y reproducible, con gaming, Android y Windows funcionando.
*(Instalación completa validada en QEMU con suite, Store y binder bajo demanda; pendiente hardware, firma del repo y branding final.)*

## Fase 6.5 — Identidad LNX 0.2 «Aurora»

- [x] Auditoría de rastros de Arch en os-release, lsb-release, motd, issue, pixmaps, GDM,
  bootloader y textos de UI
- [x] `lnx-suite` 0.2 con `lnx-branding-apply`, hook de pacman, logos e iconos propios
- [x] GDM con fondo/logo LNX, Plymouth, systemd-boot/GRUB y avatar de usuario
- [x] Rediseño de UI: wallpaper, Inter, panel 44, DING, Store con banner/categorías/toasts
- [x] `lnx-look` actualizado con wallpaper, acento, fuentes y extensiones
- [x] Rebranding de los textos visibles del TUI de archinstall en el live
- [x] **LNX Store universal 0.3**: Sistema, Flatpak, AUR, Steam, Epic/Heroic, Play Store,
  Windows, añadir remotos Flatpak, APK, biblioteca y búsqueda paralela
- [x] Wallpaper Nova, panel translúcido, ArcMenu con logo LNX e iconos propios
- [ ] Kernel con localversion LNX (eliminar `-arch1-1` de `uname`)
- [x] QA visual y de instalación de la ISO 0.3

**Criterio de salida:** la experiencia visible no muestra branding de Arch y la UI es coherente
en live e instalado.

## Fase 7 — Madurez (posterior)

- [ ] Matriz de hardware y reportes `lnx hardware`
- [ ] Canales de actualización y rollback
- [ ] **LNX Forge** para construir nuestros paquetes e ISOs de forma reproducible (después de la Fase 6)
- [x] Auditoría 0.3 → 0.4 y correcciones base (drivers/Vulkan, EXE/MSI, APK,
  GameMode, volantes, firewall, iconos/metadatos)
- [ ] Store 0.4: iconos/metadatos avanzados, estado instalado y capturas
- [ ] Seguridad de distribución: repo/ISO firmada, Secure Boot, LUKS/TPM, sandbox
- [ ] GUI de drivers/volantes y onboarding de primer arranque
