# Ecosistema LNX — plan de funciones

Este documento define las funciones pedidas para LNX OS más allá del sistema base: soporte amplio de hardware, apps de fábrica, Play Store, compatibilidad Windows, y la suite de aplicaciones propias (LNX Shell, LNX CMD, LNX Store, LNX Migrate, LNX Keys).

> **Actualización tras el pivote (ADR-019/020):** la base es **Arch Linux**. Donde este documento diga LFS/BLFS, léase: paquetes oficiales Arch + multilib; el gestor es **pacman** (repo propio `lnx`), no `lnxpkg`; drivers vía kernel Arch + `linux-firmware` + Mesa; Android vía Waydroid/AUR; instalación vía **archiso + Calamares**. El plan de suite, UX y fases se mantiene.

## 1. Principios

1. **Integración, no Frankenstein:** todas las piezas comparten una misma CLI (`lnx`), un daemon (`lnxd`) y una tienda (`lnx-store`).
2. **Capas de compatibilidad transparentes:** nativo > Flatpak/AppImage > Wine > Android. Cada app muestra su origen y su nivel de compatibilidad.
3. **Nada de cajas negras:** todo se puede inspeccionar y desactivar desde LNX Shell.
4. **Legalidad primero:** GApps y Microsoft Store no se redistribuyen; se descargan bajo demanda del usuario y con sus cuentas.
5. **Prometer poco y cumplirlo:** las funciones experimentales se etiquetan como tales (UWP en Wine, SafetyNet en Android).

---

## 2. Componentes

### 2.1 LNX Shell (`lnx`)

CLI/TUI que gestiona todo el sistema. Es la puerta de entrada única.

| Comando | Función |
|---|---|
| `lnx status` | Estado general (kernel, servicios, disco, updates) |
| `lnx doctor` | Diagnóstico y reparación guiada |
| `lnx hardware` | Inventario de hardware + reporte compartible |
| `lnx drivers` | Estado de drivers/firmware y sugerencias |
| `lnx update` | Actualizaciones del sistema y proveedores |
| `lnx install/remove/search` | Gestión de paquetes (lnxpkg + proveedores) |
| `lnx services` | Wrapper de systemctl con nombres claros |
| `lnx network` | Red, Wi-Fi, VPN |
| `lnx users` | Cuentas y permisos |
| `lnx wine` | Prefijos, DXVK, winetricks |
| `lnx android` | Waydroid, scrcpy, GSConnect |
| `lnx store` | Abre LNX Store / gestiona proveedores |
| `lnx migrate` | Lanza LNX Migrate |
| `lnx shell` | Modo interactivo (dashboard TUI) |

**Stack:** Python 3.14 + Rich/Textual para la TUI, cliente D-Bus para el daemon.
**Fase:** esqueleto y modo CLI en Fase 6; puede prototiparse antes en el host.

### 2.2 LNX CMD (`lnx-cmd`)

Shell compatible con `cmd.exe`, interactiva y por lotes (`lnx-cmd /c "..."`).

- **Builtins:** `dir, cd/chdir, md/mkdir, rd/rmdir, copy, move, ren, del/erase, type, cls, echo, set, path, where, find, findstr, fc, more, tree, attrib, ipconfig, ping, tracert, nslookup, netstat, tasklist, taskkill, sc, shutdown, start, timeout, title, ver, systeminfo, whoami, hostname, date, time, vol, xcopy, robocopy` (subconjunto).
- **Variables:** `%USERPROFILE%`, `%APPDATA%`, `%TEMP%`, `%PATH%`, `%CD%`, `errorlevel`.
- **Scripts:** subconjunto de `.bat/.cmd` (`if`, `for`, `goto`, `call`, `set /a`, `set /p`).
- **Puentes:** `winget` → backend de LNX Store; `powershell` → `pwsh` si está instalado.
- **Stack:** Python 3 (intérprete propio), binario `lnx-cmd`.
- **Fase:** prototipo en paralelo (no depende de LFS); integración final en Fase 5.

### 2.3 LNX Store (`lnx-store` + `lnx-stored`)

Tienda unificada con GUI GTK4/libadwaita y daemon D-Bus.

**Proveedores:**

| Proveedor | Qué aporta | Estado |
|---|---|---|
| `lnxpkg` | Repo propio de LNX OS | Fase 6 |
| Flatpak | Flathub (apps de escritorio) | Fase 6 |
| Steam | Juegos y Proton | Fase 3/6 |
| Waydroid | Apps Android + Play Store | Fase 4 |
| Microsoft Store | Apps Win32/MSIX experimentales vía Wine | Fase 5 (beta) |
| AppImage | Apps portables | Fase 6 |
| Web apps (PWA) | Servicios web como apps | Fase 6 |

- Búsqueda unificada, fichas con origen, tamaño, compatibilidad y avisos.
- Instalación/actualización/desinstalación, colas, historial y permisos.
- Etiquetas: `Nativo`, `Flatpak`, `Wine`, `Android`, `Experimental`.
- **Regla:** nunca ocultar de dónde viene una app ni sus limitaciones.

### 2.4 LNX Migrate (`lnx-migrate`)

Asistente de migración **100 % local** desde una instalación Windows.

- Detecta discos/particiones NTFS y listas de usuarios.
- Categorías: Documentos, Escritorio, Imágenes, Música, Vídeos, Descargas, perfiles de navegador (Firefox/Chrome/Edge), Thunderbird, partidas guardadas, biblioteca Steam, fondos de pantalla, perfiles Wi-Fi (con consentimiento).
- Copia conservando fechas y estructura; informe final por categoría.
- Funciona desde el ISO live y desde el sistema instalado.
- **Stack:** Python + GTK4, `ntfs-3g`, motor de copia con verificación.
- **Fase:** Fase 6 (prototipable antes).

### 2.5 LNX Keys (`lnx-keys`)

Atajos "familiares" de Windows sobre GNOME.

| Atajo | Acción |
|---|---|
| `Win` | Super (menú de actividades) |
| `Win+E` | Archivos (Nautilus) |
| `Win+R` | Ejecutar comando |
| `Win+D` | Mostrar escritorio |
| `Win+L` | Bloquear sesión |
| `Win+Tab` | Vista de actividades |
| `Win+Shift+S` | Captura de pantalla |
| `Ctrl+Shift+Esc` | Monitor del sistema |
| `Alt+F4` | Cerrar ventana |
| `PrtSc` | Captura rápida |

- Presets: **Windows**, **macOS**, **Linux clásico**; editable por app.
- Implementación con gsettings/keybindings de GNOME y, si hace falta, `keyd` para remaps de bajo nivel.
- **Fase:** Fase 2.

### 2.6 Botones de ventana clásicos

- Minimizar / maximizar / cerrar a la derecha, como Windows.
- Implementación: perfil dconf del sistema con
  `org.gnome.desktop.wm.preferences button-layout = 'appmenu:minimize,maximize,close'`.
- Toggle en Ajustes LNX para quien prefiera el estilo GNOME puro.
- **Fase:** Fase 2 (en cuanto GNOME arranque).

### 2.7 LNX Wine (backend de compatibilidad)

- Gestión de prefijos 64/32-bit, DXVK/VKD3D, Mono/Gecko y winetricks.
- Lanzador de `.exe`, asociaciones de archivos y entradas de menú.
- Base del proveedor "Microsoft Store" de LNX Store.
- **Fase:** Fase 5.

### 2.8 Android + Play Store

- **Waydroid** con `binder`/`ashmem` del kernel LNX y aceleración GPU (Mesa).
- Apps Android en ventanas integradas con el escritorio.
- **Asistente GApps bajo demanda:** el usuario descarga e instala Google Apps y Play Store desde LNX Store; no se redistribuyen en el ISO.
- Integración: Play Store aparece como proveedor "Android" en LNX Store.
- **Limitaciones honestas:** apps con SafetyNet/Play Integrity (banca, algunos juegos) pueden no funcionar; Widevine DRM no incluido.
- También: `scrcpy`, `adb` y GSConnect para el móvil físico.
- **Fase:** Fase 4.

### 2.9 Drivers y soporte de hardware

**Estrategia:** kernel modular de amplio espectro + firmware + microcódigo + usuarios de sistema.

- **Kernel:** GPU (amdgpu, i915/xe, nouveau), Wi-Fi (iwlwifi, ath, mt76, rtw88/89, brcmfmac), Bluetooth, audio (SOF/HDA), cámaras UVC, impresoras USB, almacenamiento (NVMe, AHCI, USB, SD), FS (ext4, btrfs, xfs, vfat, exfat, **ntfs3**), Thunderbolt/USB4, HID.
- **Firmware:** `linux-firmware` + microcódigo AMD/Intel con carga temprana.
- **Gráficos:** Mesa (RADV/ANV), Vulkan, VA-API para vídeo.
- **Otros:** PipeWire, NetworkManager, BlueZ, CUPS, SANE, fwupd, power-profiles-daemon.
- **NVIDIA propietario:** opcional vía paquete, nunca por defecto.
- **Herramientas:** `lnx hardware` (inventario) y `lnx drivers` (sugerencias), con reporte compartible tipo `hw-probe` sin telemetría.
- **Fase:** kernel en Fase 1; userspace en Fase 2; madurez y matriz de pruebas en Fase 7.

### 2.10 Apps de fábrica

- **Gaming:** Steam, Heroic Games Launcher, Lutris, Bottles, ProtonUp-Qt, MangoHud, GameMode.
- **Escritorio:** Firefox, Thunderbird, VLC, GIMP, Inkscape, calculadora, editor de texto, visor de documentos, utilidades GNOME.
- **Fase:** Fase 3 (gaming) y Fase 6 (resto).

---

## 3. Arquitectura

```
┌─────────────────────────────────────────────────────────────┐
│  LNX Shell (CLI/TUI)   LNX Store (GUI)   LNX CMD           │
│  LNX Migrate (GUI/CLI)  LNX Keys        Ajustes LNX        │
├─────────────────────────────────────────────────────────────┤
│  lnxd (D-Bus): store · drivers · wine · android · updates  │
├─────────────────────────────────────────────────────────────┤
│  lnxpkg │ Flatpak │ Steam │ Waydroid │ Wine │ AppImage      │
├─────────────────────────────────────────────────────────────┤
│  GNOME · Mesa · PipeWire · NetworkManager · BlueZ · CUPS   │
├─────────────────────────────────────────────────────────────┤
│  Kernel LNX (drivers, binder/ashmem, ntfs3) + firmware     │
└─────────────────────────────────────────────────────────────┘
```

### Formato de paquete `.lnx` (lnxpkg)

- Contenedor `tar` + `zstd` con `manifest.json` (nombre, versión, dependencias, hashes, scripts de instalación declarativos).
- Firma **Ed25519** por repositorio; verificación obligatoria.
- Base de datos SQLite; transacciones atómicas con staging y rollback básico.
- Repositorios HTTPS con índice firmado; posibilidad de mirrors.

---

## 4. Fases, hitos y criterios de aceptación

| Fase | Entregable | Criterio de aceptación | Esfuerzo |
|---|---|---|---|
| 1 | Kernel amplio + binder/ashmem + ntfs3 | Arranca en QEMU y detecta hardware del equipo real | M |
| 2 | GNOME + drivers + botones + LNX Keys | Escritorio usable, botones clásicos, atajos Windows | L |
| 3 | Gaming de fábrica | Steam/Heroic/Lutris instalados; juego nativo y Proton | L |
| 4 | Android + Play Store | App Android en ventana; Play Store operativo tras asistente GApps | L |
| 5 | Wine + LNX CMD + MS Store beta | `.exe` típico funciona; `lnx-cmd` ejecuta scripts CMD; MS Store etiqueta compatibilidad | L |
| 6 | lnxpkg + LNX Shell + LNX Store + LNX Migrate + ISO | Instalar/actualizar desde repo propio; migrar un perfil Windows de prueba; ISO instalable | XL |
| 7 | Madurez | Matriz de hardware, actualizaciones seguras, documentación | XL |

**Trabajo paralelo:** LNX CMD, LNX Migrate y el esqueleto de LNX Shell son apps de usuarios y pueden prototiparse en el host (Ubuntu/WSL) mientras LFS y BLFS compilan.

---

## 5. Riesgos y limitaciones (honestas)

1. **Microsoft Store/UWP:** la mayoría de apps son UWP/MSIX; Wine no ejecuta UWP. Solo funcionará un subconjunto Win32/MSIX. Se etiqueta como beta y se falla con mensaje claro.
2. **Play Store/Google:** GApps no redistribuibles; SafetyNet/Play Integrity puede fallar en apps sensibles; sin Widevine.
3. **Anticheat:** juegos con anticheat de kernel no funcionarán (ADR-008).
4. **Hardware:** ningún sistema cubre el 100 %; Wi-Fi/impresoras/RGB exóticos pueden requerir drivers externos.
5. **Disco:** el ecosistema completo no cabe en 25 GB con fuentes; habrá que ampliar la imagen y limpiar artefactos (ver §6).
6. **Wayland:** algunos atajos globales están limitados por el portal de GNOME; LNX Keys usará las APIs soportadas.
7. **Mantenimiento:** LNX Store/lnxpkg exigen disciplina de repositorio y firmas; sin ello, las actualizaciones son un riesgo.

---

## 6. Presupuesto de disco estimado

| Componente | Tamaño instalado |
|---|---|
| LFS base | ~2–3 GB |
| BLFS + GNOME | ~5–7 GB |
| Firmware + drivers + Mesa | ~1,5 GB |
| Waydroid + imagen Android | ~3–4 GB |
| Steam + Proton (cliente) | ~4–5 GB |
| Wine + prefijos | ~2 GB |
| Suite LNX | <0,2 GB |
| Fuentes y builds temporales | 8–10 GB (se limpian) |
| **Total** | **~26–32 GB** |

Con 46 GB libres en `C:` el margen es corto. Plan: imagen de 25 GB para el sistema, fuentes limpiadas tras cada fase y, si hace falta, ampliar la imagen o mover artefactos a `G:`.
