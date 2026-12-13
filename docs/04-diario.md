# Diario de construcción

## 2026-12-12 — Día 1: fundación

- Creado el espacio de trabajo `C:\Users\naira\Downloads\LNX`.
- Definido el proyecto: **LNX OS**, LFS 13.1-systemd + BLFS 13.1, GNOME, gaming, Android y `.exe`.
- Verificado hardware: 16 hilos, 11.8 GB RAM, AMD Radeon 860M; 46 GB libres en `C:` (vigilar).
- WSL2 Ubuntu 24.04 confirmado como host; `sudo` sin contraseña.
- Instaladas dependencias del host (`bison`, `m4`, `texinfo`, …) y ajustadas alternativas (`awk`→`gawk`, `yacc`→`bison`, `sh`→`bash`).
- Descargado el libro LFS 13.1-systemd y las listas oficiales (`wget-list`, `md5sums`).
- `version-check.sh` del libro ejecutado: **todo OK** (GCC 13.3, binutils 2.42, kernel 6.18, aliases `awk`/`yacc`/`sh` correctos).
- Ajustado WSL a 7 GB RAM / 4 GB swap (verificado: 6.8 GB visibles).
- Creada imagen ext4 dispersa de 25 GB (`/home/xt/lfs.img`) montada en `/mnt/lfs` (`/dev/loop0`).
- Iniciada la descarga de fuentes oficiales (~90 paquetes) hacia `/mnt/lfs/sources`.
- Creado usuario `lfs`, estructura de directorios y entorno (capítulos 2 y 4).
- Repositorio git inicializado; commit `e00d619` con documentación y scripts.
- Registradas decisiones ADR-001…010.

- `md5sums` verificado: **94/94 OK**.
- Lanzado el capítulo 5 (toolchain cruzada) en segundo plano.
- Escritos los scripts de los capítulos 6 y 7 (herramientas temporales y chroot).
- **Capítulo 5 completado en 23 minutos** (10:46–11:09): Binutils 1m48s, GCC pass 1 14m, glibc y libstdc++.
- Verificación final: `x86_64-lfs-linux-gnu-gcc (GCC) 16.2.0` → **TOOLCHAIN OK**.
- Capítulo 6 lanzado; limpia los árboles del capítulo 5 al arrancar para recuperar espacio.
- Añadido al plan **LNX Forge** (ADR-018): motor de builds con recetas, DAG, caché y `.lnx`.

**Prioridad fijada:** terminar la base LFS (capítulos 6–10) y las Fases 1–6 del ecosistema. LNX Forge se implementa después de la Fase 6.

**Siguiente:** completar capítulo 6, compactar el vhdx y encadenar capítulo 7.

---

## 2026-12-12 — Pivote a Arch Linux

- Decisión (ADR-019): base **Arch Linux + AUR + Flathub**; LFS se archiva (etiqueta `lfs-archive`) y se borra la imagen de 25 GB.
- La distro Ubuntu-24.04 de WSL **se conserva**: contiene proyectos del usuario (`xtron`, `xtron-arm64`, `libnx-src`, toolchains) y no se toca.
- Bootstrap oficial de Arch `2026.12.01` descargado y verificado por SHA256.
- Importado como distro WSL **`LNX-Arch`**; mirrorlist configurado, keyring inicializado, `base`, `base-devel` y **`archiso 92-1`** instalados; usuario `lnx` con sudo.
- Lanzada una **ISO releng de prueba** con `mkarchiso` para validar la cadena completa en WSL.

## 2026-12-12 — ISO releng validada

- ISO `archlinux-2026.12.12-x86_64.iso` construida en **~8 minutos** (pacstrap, SquashFS, xorriso).
- Primer intento con ventana GTK falló (memoria insuficiente / cierre de ventana); validación posterior **headless con QMP + capturas**.
- Capturas confirman: menú de arranque Arch → kernel/archiso hooks → systemd (red, journal, machine-id, target de arranque).
- Espacio: limpiados 5.6 GB de temporales; `C:` ~16 GB libres. Workspace de `mkarchiso` eliminado.
- **Fase 0 completada.**

**Siguiente:** perfil `lnx-os` con GNOME, GDM, drivers, branding, botones clásicos y LNX Keys.

## 2026-12-12 — Fase 1: GNOME arranca

- ISO `lnx-os-0.1-x86_64.iso` (1.95 GB) con GNOME, GDM, NetworkManager, PipeWire, Mesa/Vulkan y firmware.
- Primer arranque en QEMU headless: branding «Welcome to LNX OS 0.1 (Arch base)», GDM con **autologin de `lnx`**, GNOME Shell, dock y tour.
- Captura guardada en `docs/screenshots/fase1-gnome.png`.
- Pendiente de Fase 1: botones clásicos (dconf), LNX Keys, branding final (logo/wallpapers/Plymouth); Calamares queda para Fase 6.

**Siguiente:** botones + LNX Keys y después Fase 2 (gaming).

## 2026-12-12 — Fase 2 validada

- ISO de 2.5 GB con Steam 1.0.0.87, Lutris 0.5.23, GameMode 1.8.2, MangoHud 0.8.4 y Goverlay 2.0.
- GNOME con wallpaper LNX OS, dock con Firefox/Archivos/Terminal/Steam/Lutris.
- **Botones clásicos** minimizar/maximizar/cerrar visibles en Nautilus; `button-layout` verificado por dconf.
- LNX Keys base: 3 keybindings (`Win+E`, `Win+R`, `Ctrl+Shift+Esc`) verificados.
- Consola serial habilitada (`console=ttyS0`) para pruebas automatizadas dentro del live.
- Capturas: `docs/screenshots/fase2-gnome.png` y `fase2-wallpaper.png`.
- Pendiente: Heroic/Bottles/ProtonUp-Qt vía Store (Fase 5) y prueba de juegos en hardware real.

**Siguiente:** Fase 3 (Waydroid + Play Store).

## 2026-12-12 — UI Windows/macOS validada

- **Windows** (por defecto): Dash-to-Panel + ArcMenu + AppIndicator + DING + GSConnect. Barra inferior, menú inicio, iconos de escritorio y bandeja funcionando.
- **macOS**: Dash-to-Dock + Unite + AppIndicator + GSConnect. Barra superior, dock inferior y botones a la izquierda funcionando.
- **Blur my Shell descartado**: con GNOME 51 y llvmpipe la sesión de usuario no arranca (GDM vuelve al greeter).
- Ajustes para la siguiente build: sin Blur en defaults; Tour y GNOME Software ocultos; servicio Flathub; `getty@tty1` enmascarado para que GDM use tty1.
- Capturas: `docs/screenshots/lnx-look-windows.png` y `lnx-look-macos.png`.
- **Pendiente Fase 3:** `binder_linux-dkms` 7.1 falla al compilar contra kernel 7.3.8. Se probará `binder_linux-dkms-git` (AUR) antes de reconstruir.

**Siguiente:** arreglar binder, reconstruir ISO con UI estable y validar Waydroid/Play Store.

## 2026-12-12 — Fase 3 validada

- Causa del “pantalla negra”: el parámetro de kernel `console=tty0` impedía que QEMU presentara la sesión gráfica. Revertido a `console=ttyS0,115200` y GNOME renderiza correctamente.
- **binder_linux** parcheado (`task_euid` → `task_cred_xxx`), DKMS compila para 7.3.8, módulo instalado y binderfs monta (`binder-control`, `features`).
- **Windows por defecto** (Dash-to-Panel + ArcMenu) validado con captura; **macOS** conmutable con `lnx-look` (Dash-to-Dock + Unite) validado.
- `waydroid status` responde “no inicializado”; el asistente instala AOSP o GApps/Play Store bajo demanda.
- Pendientes cosméticos: permisos de `lnx-look` en el ISO (añadido a tmpfiles) y ocultar `gnome-tour` (se lanza aparte del welcome dialog).
- Pendiente funcional: prueba completa de Play Store en sistema instalado.
- Capturas finales: `docs/screenshots/lnx-look-windows-final.png` y `lnx-look-macos-final.png`.

**Siguiente:** Fase 4 — Wine + LNX CMD + MS Store experimental.

## 2026-12-12 — Fase 4 validada

- ISO de 2.89 GB con **Wine 11.23**, wine-mono/gecko, winetricks, msitools y cabextract.
- **LNX CMD 1.0** operativo: `ver`, `whoami`, `dir`, variables `%VAR%`, `set`, comandos externos y base de scripts `.bat`.
- **LNX MS Store (experimental)** operativo: `--help`, extracción MSIX/AppX/MSI y prefijo Wine.
- `lnx-look` ahora ejecuta y responde `windows`; permisos corregidos vía tmpfiles.
- Binder DKMS y GNOME Windows/macOS siguen funcionando.
- Pendiente menor: el Tour lanza `/usr/bin/gnome-tour` por ruta absoluta; se neutraliza con `L+` en tmpfiles para la próxima build.
- Pendiente funcional: prueba gráfica de un `.exe` real y proveedor MS Store dentro de LNX Store.

**Siguiente:** Fase 5 — LNX Shell + LNX Store + LNX Migrate + repo propio.

## 2026-12-12 — Fases 5+6 combinadas (MVP)

- Implementada la suite: `lnx` (Shell), `lnx-store` (GTK4), `lnx-migrate` (CLI+GTK), `lnx-install` (archinstall wrapper).
- Proveedores de Store: **pacman + Flatpak + AUR** (paru-bin). Sincronización automática de la DB de pacman.
- Validado en live: Shell (`status`, `doctor`, `search`), Migrate (`scan`, `copy` con datos de prueba) y Store con **58 resultados pacman** de Firefox.
- `paru 2.2.1` operativo; `archinstall 4.5` y `lnx-install` presentes.
- **Binder bajo demanda:** Waydroid ya no carga el módulo al arranque; `pacman -Sy` y Store funcionan sin el Oops anterior.
- ISO combinada **2.91 GB** (`8D1215…`) arrancada en QEMU con GNOME, Store y suite.
- Pendientes: empaquetar/firmar `lnx-suite`, ocultar Tour al 100 % (NoExtract), branding final/Plymouth, QA de instalación y Play Store de extremo a extremo.
- Captura: `docs/screenshots/fase5-lnx-store.png`.

**Siguiente:** pulido de Fase 6 y QA final.
- Documentación, README y ADR actualizados al pivote. LNX Forge queda para después de la Fase 6.

**Siguiente:** validar la ISO en QEMU y crear el perfil `lnx-os` con GNOME, branding y UX.

### Añadido al plan (mismo día)

Nuevo alcance del ecosistema definido en [05-ecosistema-lnx.md](05-ecosistema-lnx.md):

- Soporte amplio de drivers/hardware (kernel modular + firmware + microcódigo).
- Apps de fábrica para juegos (Steam, Heroic, Lutris, Bottles…).
- Play Store nativo vía Waydroid (GApps bajo demanda, no redistribuidos).
- LNX Keys: atajos familiares de Windows en GNOME.
- LNX Shell: CLI/TUI de gestión total.
- LNX CMD: shell compatible con `cmd.exe`.
- LNX Store: tienda unificada con proveedores (lnxpkg, Flatpak, Steam, Android, MS Store experimental).
- LNX Migrate: migración local de archivos desde Windows.
- Botones clásicos minimizar/maximizar/cerrar en GNOME.
- Decisiones registradas: ADR-011 a ADR-017.

## 2026-12-12/13 — Pulido y release 0.1

- Build de release completada (2.91 GB) pese al fallo cosmético del `cp` por 9p; ISO copiada por UNC y hash verificado.
- **Diagnóstico del supuesto cuelgue:** la consola VGA se queda en `Probing EDD` porque el kernel solo escribe en `ttyS0`; el arranque sigue por serial y GNOME aparece a los ~2,5–3 min. No es un fallo de la ISO.
- **Welcome dialog:** no era `gnome-tour`, sino el welcome nativo de GNOME Shell 51. Se desactiva con `org.gnome.shell welcome-dialog-last-shown-version='999.0'` en los defaults dconf.
- Tour neutralizado además con `NoExtract` (binario y entrada de aplicaciones).
- Validado en live: GNOME con escritorio Windows, `lnx status` con pacman/Flatpak/Wine/Waydroid/AUR OK, `paru 2.2.1`, `archinstall 4.5`, scripts `lnx-*` presentes y binder **no cargado** al boot con módulo DKMS disponible.
- Pendiente inmediato: rebuild con el fix dconf y verificación de que el welcome ya no aparece; después, QA de instalación real.

### Cierre del release

- Build final con el fix dconf: **exit 0**, ISO **2.91 GB**, SHA256 `e75f95e2…0607ce`; copia a Windows y hash verificados.
- Validado en live: **sin welcome**, `gsettings` devuelve `'999.0'`, sin entrada de Tour en aplicaciones, binder no cargado y **LNX Store con 58 resultados** de Firefox.
- **Release `v0.1` (MVP live)** etiquetado. Capturas: `fase6-release-desktop-final.png` y `fase6-release-store.png`.
- Pendiente: QA de instalación/hardware, empaquetar `lnx-suite` y aplicarla post-instalación con `archinstall custom_commands`.

## 2026-12-13 — lnx-suite e instalación de extremo a extremo

- Creados los paquetes **`lnx-suite` 0.1-1** (Shell/Store/Migrate/branding/dconf) y
  **`lnx-meta` 0.1-1** (GNOME, gaming, Android, Windows, paru) y publicados en `lnx-local`.
- La ISO incluye el repo en `/opt/lnx/repo`; `lnx-install` levanta un HTTP local y ejecuta
  `archinstall` con `custom_commands`. `lnx-postinstall.sh` instala `lnx-meta`, compila dconf,
  habilita servicios y elimina el repo efímero.
- **QA de instalación en QEMU UEFI** (disco 30 GB, 3 GB RAM, systemd-boot):
  - Instalación completada sin errores; post-instalación completada.
  - Sistema instalado: GDM/login `lnx`, escritorio LNX sin welcome, Shell con LNX OS 0.1 y
    proveedores OK, **Store con 58 resultados**, binder no cargado, Flathub presente,
    `steam`/`wine`/`waydroid`/`paru-bin`/binder DKMS instalados.
  - Incidencias corregidas: bootloader `Systemd-boot` (no `systemd-bootctl`), flag `esp` en
    la partición EFI, comprobación `-x` → `-f` en `lnx-install` y espera con reintentos
    (hasta 15 s) a que el servidor HTTP local esté listo.
- Capturas QA: `fase6-qa-installed-store.png`, `fase6-qa-installed-status.png`,
  `fase6-qa-gdm.png`, `fase6-qa-checks.png`.
- Build 0.1.1 final (SHA256 `8c0b1f7c…`) validada: servidor HTTP del instalador con reintentos
  y TUI de archinstall abierta. Pendiente: firma del repo, branding GDM/Plymouth, Store Instalar
  y Play Store de extremo a extremo, QA en hardware real.
- Detalle: [10-instalador.md](10-instalador.md).

## 2026-12-13 — LNX OS 0.2 «Aurora»: identidad y UI

- Auditoría de branding: os-release/lsb-release/motd/issue, `arch-release`, pixmaps de Arch,
  logo de GDM, bootloader y textos «pacman/AUR/Arch base» en la UI.
- Implementado `lnx-branding-apply` + hook de pacman: os-release LNX, logos, perfil GDM,
  systemd-boot/GRUB, Plymouth y avatar; reglas tmpfiles para el live.
- Nuevo wallpaper e iconos propios (Shell, Store, Migrate, CMD, MS Store, Android, Look,
  Instalar), tipografía Inter, panel de 44 px, iconos de escritorio y favoritos.
- LNX Store rediseñada: banner, categorías rápidas, spinner, proveedores «Sistema/Comunidad»
  y toasts. `lnx-look` aplica wallpaper/acento/fuentes/extensiones.
- Build 0.2 lanzada; pendiente QA visual de GDM/Plymouth/bootloader y de la instalación.
- El live parchea al arrancar los textos visibles del TUI de archinstall (LNX OS/LNX Installer).
- Detalle: [11-branding-ui.md](11-branding-ui.md).

## 2026-12-13 — LNX OS 0.3 «Nova»: Store universal

- Rediseño completo de la Store: sidebar, home con hero, ofertas Steam con carátulas,
  gratis Epic, Play Store, apps destacadas, tiendas y biblioteca.
- Proveedores: Sistema, Flatpak, Comunidad (AUR), Steam, Epic/Heroic, Play Store y Windows.
- Búsqueda universal paralela + filtro por tienda; instalación de sistema/Flatpak/AUR/Steam.
- Play Store: abrir/buscar/deep links e instalar APK; asistente Android si falta.
- Añadir remotos Flatpak desde la UI; switches de proveedores y estados.
- UI Nova: wallpaper aurora/planeta, panel translúcido, ArcMenu LNX e iconos propios.
- QA live: ofertas Steam y gratis Epic con imágenes, búsqueda `firefox` 37 resultados,
  `cowsay` 16, instalación de `cowsay` desde la Store y diálogo de añadir tienda.
- Pendiente: QA de la ISO 0.3 instalada (GDM/Plymouth/Store/Play/Epic), hash y tag v0.3.
- Detalle: [13-lnx-store.md](13-lnx-store.md) y [14-release-0.3.md](14-release-0.3.md).

## 2026-12-13 — QA de LNX OS 0.3 «Nova»

- Instalación UEFI 30 GB con archinstall: RC=0 y post-instalación LNX completada.
- Destino verificado: os-release 0.3, suite/meta 0.3, systemd-boot «LNX OS (linux)»,
  Plymouth `lnx`, GDM, avatar y dconf.
- Live e instalado: Store universal con home Steam/Epic, búsqueda `firefox`/`cowsay`,
  Tiendas con todos los proveedores e instalación real de `cowsay` vía `pkexec`.
- Fallos corregidos: logo GDM 512→160, TUI sin bit ejecutable, `/etc/issue` con kernel
  Arch, wordmark del hero y gesto de fila que abría detalles al pulsar «Instalar».
- Pendiente: rebuild final con los fixes, QA rápida del ISO y tag v0.3.
- Detalle: [15-qa-0.3.md](15-qa-0.3.md).

## 2026-12-13 — Auditoría 0.4: drivers, Windows, Android, GameMode y volantes

- Detectado el fallo Vulkan/NVIDIA del destino limpio: `steam` satisfacía
  `vulkan-driver` con `nvidia-utils` y no se instalaba el módulo de kernel.
- Añadidos Vulkan AMD/Intel, firmware/audio, fprintd, switcheroo, firewalld y
  grupos `adbusers` al destino.
- Nuevos `lnx-drivers`, `lnx-apk`, `lnx-msstore` con `.exe/.msi`, `lnx-game`,
  `lnx-wheels` y `lnx-security`; handlers MIME para `.exe/.msi/.apk`.
- GameMode: `gamemode.ini`, wrapper `lnx-game` con PPD performance y variables
  DXVK/MangoHud.
- Volantes: detección, reglas udev `uaccess`, Oversteer/Boxflat y drivers DKMS
  Logitech/Thrustmaster/Fanatec; Moza/Asetek/etc. por `hid-universal-pidff`.
- Store: iconos reales básicos, metadatos (repo/tamaño/licencia/estado) y
  “Instalar EXE/MSI”; Flatpak asegura remoto de usuario.
- UI: habilitados Blur My Shell y Just Perfection.
- Auditoría completa: [16-auditoria-0.4.md](16-auditoria-0.4.md).
