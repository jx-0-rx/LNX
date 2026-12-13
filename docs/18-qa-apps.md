# QA de aplicaciones LNX — 2026-12-13

Entorno: QEMU 11.1, UEFI, 3 GB RAM, disco virtio 30 GB.  
Sistema: LNX OS 0.3 instalado + `lnx-suite 0.3-2` (suite nueva de la auditoría 0.4).  
Método: tests CLI, importación de módulos GTK, validación de `.desktop`, y pruebas
gráficas de las ventanas principales.

## Resumen

| Entorno | PASS | FAIL | SKIP |
|---|---:|---:|---:|
| Arch/WSL (solo CLI/imports) | 24 | 0 | 0 |
| LNX OS instalado | 32 | 0 | 2 |

Los 2 `SKIP` son `lnx-install` y `lnx-archinstall-branding`: **herramientas exclusivas
del live**, no se instalan en el destino por diseño. Se validaron en la QA del ISO
live (parche TUI activo y `lnx-install` arrancando archinstall).

## Matriz de aplicaciones

| App | Entorno | Resultado | Notas |
|---|---|---|---|
| `lnx` version/help/status/doctor | instalado | PASS | Estado, doctor y proveedores responden |
| `lnx-cmd` | instalado | PASS | `ver`, `whoami`, `echo`; consola cmd |
| `lnx-migrate` CLI + GUI | instalado | PASS | `--help`, `scan`; ventana Origen/Destino |
| `lnx-store` GUI | instalado | PASS | Home, Tiendas, búsqueda, iconos, sección Windows |
| `lnx-msstore` CLI + GUI | instalado | PASS | Selector `.exe/.msi/.msix/.appx`; prefijo por app |
| `lnx-msstore` `.exe` real | instalado | PASS | Notepad de Wine: prefijo y lanzador correctos |
| `lnx-apk` CLI | instalado | PASS (help) | Falta imagen Waydroid/GApps para instalar |
| `lnx-android-setup` | instalado | PASS | Diálogo de aviso y elección GApps |
| `lnx-look` / `lnx-look-gui` | instalado | PASS | Selector Windows/macOS |
| `lnx-branding-apply` | instalado | PASS | Aplicado por post-instalación |
| `lnx-install` | live | PASS | Wrapper archinstall; QA de instalación RC=0 |
| `lnx-archinstall-branding` | live | PASS | Servicio activo; textos LNX en TUI |
| `lnx-drivers` | instalado | PASS | `status`; instalación real pendiente de GPU |
| `lnx-game` | instalado | PASS | `status`, `run true`, restaura PPD |
| `lnx-wheels` | instalado | PASS (status) | Sin volante físico en QEMU |
| `lnx-security` | instalado | PASS | Auditoría; avisos esperados en 0.3 |
| `gnome-tour` wrapper | instalado | PASS | Sintaxis/ejecutable |
| Desktop files | instalado | PASS | `desktop-file-validate` con hints no fatales |

## Hallazgos y correcciones

### 1. `lnx-msstore` detectaba `iexplore.exe` en `.exe` portables — CORREGIDO

Al instalar un `.exe` portable, escaneaba `Program Files` y elegía el primer EXE
de Wine (`iexplore.exe`) en vez del ejecutable original.

Corrección: si el nombre no parece instalador (`setup/install/update/...`), se
copia el EXE original y se usa como lanzador; además se excluyen directorios
internos de Wine. Verificado con `notepad.exe`:

```json
"launch": "/home/lnx/.local/share/lnx/msstore/notepad/notepad.exe"
```

### 2. Directorios del paquete con permisos 777 — CORREGIDO

`cp -a` desde `/mnt/c` conservaba 777 en `/usr/share/icons`, `/usr/share/mime`, etc.
El paquete mostraba warnings de permisos.

Corrección: `find "$F" -type d -exec chmod 755 {} +` antes de empaquetar. Los
archivos mantienen 644/755.

### 3. `lnx-game status` ejecutaba `nvidia-smi` en equipos sin NVIDIA — CORREGIDO

En QEMU mostraba un error de NVIDIA aunque la GPU era virtio/bochs.

Corrección: solo se ejecuta si `lspci` detecta `[10de:]`.

### 4. `lnx-apk` podía tardar sin feedback — MEJORADO

Si Waydroid está inicializado pero detenido, `waydroid session start` puede tardar
hasta 30 s. Ahora imprime “Iniciando sesión de Waydroid…” y evita abrir zenity
cuando no hay display (CLI/serial).

### 5. Categorías de escritorio — CORREGIDO

`desktop-file-validate` avisaba de categorías principales duplicadas y de
`PackageManager` sin `Settings`. Se ajustaron Store, MS Store, APK y Android Setup.

### 6. `lnx drivers status` en el 0.3 instalado — PENDIENTE DE 0.4

El disco QA 0.3 aún tiene `nvidia-utils` como único ICD Vulkan porque se instaló
con la meta 0.3-1. La meta 0.3-2 ya añade `vulkan-radeon`, `vulkan-intel` y
`lib32-*`; se verificará en una instalación 0.4 limpia.

### 7. `lnx security` en 0.3 — ESPERADO

Muestra `REVISAR` en firewall, Secure Boot y LUKS porque el disco QA no tiene
`firewalld`/`mokutil` (la meta 0.3-2 los añade) y no se cifró el disco de pruebas.
No es un fallo de la app, sino del estado del sistema de QA.

### 8. Waydroid/Play/APK real — NO PROBADO

La imagen GApps (~1,2 GB) no se descargó en esta QA. `lnx-apk` responde a `--help`
y `lnx-android-setup` abre el asistente. La instalación real de `.apk/.xapk`
requiere completar `lnx android` y una sesión Android.

## Pruebas gráficas realizadas

- Store: home Nova, ofertas Steam, gratis Epic, Play Store con iconos reales,
  **Windows en LNX** (Instalar EXE/MSI, LNX CMD, MS Store, Bottles, Winecfg),
  apps destacadas con iconos de Firefox/Heroic/Bottles/GIMP y Tiendas.
- “Instalar EXE/MSI” abre el selector con filtro Windows.
- Migrate: ventana con origen/destino, categorías y botones Escanear/Migrar.
- LNX Look: diálogo Windows/macOS.
- MS Store: selector de archivos Windows y flujo `.exe` con prefijo por app.
- Android Setup: aviso de datos en live y elección GApps.

## Limitaciones de esta QA

- No hay GPU NVIDIA/AMD real ni volante/pedales en QEMU.
- No se probó un `.msi`/`.msix` real (sí el flujo `.exe` portable).
- No se inicializó Waydroid/GApps ni se instaló un APK real.
- El primer prefijo Wine tarda ~30 s y el instalador debe cerrarse para que
  `lnx-msstore` guarde los metadatos; es el comportamiento esperado, pero conviene
  mostrar una barra de progreso en 0.4.
- `lnx-install` y `lnx-archinstall-branding` solo existen en live; el test instalado
  los marca `SKIP`.

## Reproducir

```bash
# En live o instalado
bash scripts/qa-lnx-apps-guest.sh

# Pruebas CLI en Arch
bash scripts/test-lnx-apps.sh
```
