# Auditoría técnica LNX OS 0.3 → 0.4

Fecha: 2026-12-13  
Base auditada: ISO 0.3 «Nova» (`c03a37d6…`) y árbol `main` posterior al tag `v0.3`.

Este documento separa **fallos reales** de **mejoras de producto**. Cada punto indica
evidencia, impacto y propuesta. La columna “Estado” se actualizará al implementar.

## Resumen ejecutivo

La 0.3 es una base funcional y ya instala, arranca y usa la Store. La auditoría
encuentra sobre todo **deuda de integración**:

1. En una instalación limpia, el destino no recibe los drivers Vulkan de AMD/Intel.
   `steam` satisface su dependencia virtual `vulkan-driver` con `nvidia-utils`, y
   además no se instala el módulo de kernel NVIDIA. Es el fallo más grave para gaming.
2. `.exe` no está soportado en absoluto; `.msi` solo se extrae, no se instala; `.apk`
   asume Waydroid ya iniciado y no soporta `.apks/.xapk`.
3. GameMode está instalado pero sin configuración ni wrapper; no hay perfil de
   rendimiento real ni ajustes de GPU.
4. No hay soporte para volantes/pedales: faltan drivers DKMS, reglas udev, Oversteer,
   Boxflat y herramientas de prueba.
5. La seguridad es la de Arch por defecto: repo local sin firmar y `TrustAll`, sin
   firewall, sin Secure Boot, sin sandbox para Wine/Waydroid y sin snapshots.
6. La Store usa iconos generados con iniciales; no resuelve iconos reales de
   AppStream/Flatpak ni muestra tamaño, licencia, repo, estado instalado o permisos.
7. La UI tiene extensiones de pulido instaladas pero desactivadas (Blur My Shell,
   Just Perfection); el panel es translúcido pero no tiene blur.

## 1. Gaming, drivers y GameMode

### 1.1 Vulkan en destino limpio — CRÍTICO

**Evidencia**

- `scripts/build-lnx-suite-pkg.sh` (dependencias de `lnx-meta`) no incluye
  `vulkan-radeon`, `vulkan-intel`, `lib32-vulkan-radeon` ni `lib32-vulkan-intel`.
- `steam` depende de `vulkan-driver` y `lib32-vulkan-driver` (proveedores virtuales).
- En la QA instalada se instalaron `nvidia-utils` y `lib32-nvidia-utils` sin
  `nvidia`/`nvidia-open-dkms`; el log de post-instalación lo muestra.
- El live sí lleva `vulkan-radeon`/`vulkan-intel`, por eso el fallo no se veía en live.

**Impacto**

- AMD/Intel: Steam puede arrancar sin ICD Vulkan de la GPU; DXVK/VKD3D fallan o
  caen a llvmpipe.
- NVIDIA: usuariospace instalado sin módulo de kernel; `nvidia-smi`/Vulkan fallan.

**Propuesta**

- Añadir a `lnx-meta`: `vulkan-radeon`, `vulkan-intel`, `lib32-vulkan-radeon`,
  `lib32-vulkan-intel`, `linux-firmware`, `sof-firmware`, `alsa-ucm-conf`.
- No instalar `nvidia-utils` por defecto en AMD/Intel. Instalar NVIDIA solo desde
  `lnx-drivers` tras detectar la GPU.
- Para NVIDIA Turing+ (RTX 20/GTX 16 y posteriores): `nvidia-open-dkms`,
  `nvidia-utils`, `lib32-nvidia-utils`, `nvidia-settings`; `nvidia-drm.modeset=1`.
  Para Maxwell/Pascal (900/10): `nvidia-580xx-dkms` (AUR) o `nouveau`/NVK.
- Regenerar initramfs y añadir `nvidia_drm.modeset=1 fbdev=1` en el arranque.

### 1.2 GameMode — ALTO

**Evidencia**

- `gamemode`/`mangohud`/`goverlay` se instalan, pero no hay `gamemode.ini` ni wrapper.
- `lnx-game` no existe; Steam/Lutris no usan `gamemoderun` por defecto.
- No se activa `power-profiles-daemon` en modo performance al jugar.
- No hay ajuste de GPU (AMD `power_dpm_force_performance_level`, NVIDIA clocks),
  scheduler `scx`, `gamescope` ni variables DXVK/VKD3D.

**Propuesta**

- Añadir `/etc/gamemode.ini` con `desiredgov=performance`, GPU AMD `high`,
  `softrealtime=auto`, `renice=10`.
- Añadir `lnx-game run <comando>`: activa `powerprofilesctl set performance`,
  exporta `MANGOHUD=1`, `DXVK_STATE_CACHE=1`, `PROTON_ENABLE_NVAPI=1`,
  `mesa_glthread=true`, `RADV_PERFTEST=gpl`, y ejecuta `gamemoderun`.
- Añadir `lnx game status|run|steam` y un acceso “Jugar con GameMode”.
- Ofrecer `gamescope` y `scx-scheds` como opcionales.
- Documentar que GameMode **no hace overclock**: para exprimir hardware hacen falta
  PPD performance, curvas de ventilación, ReBAR, límites de potencia y OC controlado
  (LACT/CoreCtrl/nvidia-settings).

### 1.3 Drivers y firmware — ALTO

**Evidencia**

- `lnx drivers` solo imprime `lspci` y errores de firmware; no detecta ni instala.
- Faltan en el destino: `fprintd`, `switcheroo-control`, `linux-firmware`,
  `sof-firmware`, `alsa-ucm-conf`.
- No hay kernel de respaldo (`linux-lts`) ni política de DKMS tras actualizar.
- `binder_linux-dkms-git` y futuros drivers DKMS pueden romperse al cambiar kernel.

**Propuesta**

- `lnx-drivers` con `status` e `install`:
  - NVIDIA: detección por `lspci`; open-dkms para Turing+; legacy 580xx para Pascal.
  - AMD: `mesa`, `vulkan-radeon`, `lib32-vulkan-radeon`, `libva-mesa-driver`.
  - Intel: `vulkan-intel`, `intel-media-driver`, `libva-intel-driver`, `sof-firmware`.
  - Híbridos: `switcheroo-control`; NVIDIA Prime.
  - Fingerprint: `fprintd`/`libfprint` y `fprintd-enroll`.
- `lnx doctor` debe comprobar: módulo NVIDIA, ICD Vulkan, firmware con errores,
  `dkms status`, Secure Boot y firewall.
- Añadir `linux-lts` como opción de rescate en el instalador.

## 2. Instaladores Windows/Android

### 2.1 `.exe` no existe — CRÍTICO

**Evidencia**

- `lnx-msstore` solo acepta `.msix`, `.appx`, `.msi` y `.zip`.
- `lnx-msstore.desktop` ejecuta `lnx-msstore --help`, sin `%f` ni MIME.
- La Store solo ofrece LNX CMD/MS Store/Bottles/Winecfg; no un selector `.exe`.

**Propuesta**

- Soportar `.exe` y `.msi` con prefijo Wine **por aplicación**.
- `.msi`: ejecutar `wine msiexec /i` (no solo `msiextract`).
- `.exe`: ejecutar instalador/portable en su prefijo; detectar el `.exe` instalado en
  `drive_c/Program Files` y crear lanzador `.desktop`.
- Añadir MIME `application/x-msdownload`, `application/x-msi`,
  `application/vnd.ms-appx`, `application/msix`; `Exec=lnx-msstore install %f`.
- Añadir a la Store “Instalar EXE/MSI” con `Gtk.FileDialog`.
- Para software no confiable: recomendar Bottles Flatpak o una VM; el handler directo
  no es un sandbox.

### 2.2 `.msi` mal instalado — ALTO

**Evidencia**

- `lnx-msstore install` hace `msiextract -C tmp pkg` y busca un `.exe`; no ejecuta el
  instalador MSI, así que no se registran componentes, servicios ni accesos directos.

**Propuesta**

- Ejecutar `wine msiexec /i <msi>` dentro de un prefijo; conservar `msiextract` solo
  como fallback de inspección.

### 2.3 APK/APKS — ALTO

**Evidencia**

- `install_apk` llama a `waydroid app install` sin comprobar sesión; si Waydroid está
  detenido, falla con un error críptico.
- No soporta `.apks`, `.xapk` ni `.apkm` (APKs divididos), ni OBB.
- No hay MIME/handler para `.apk`; el selector de la Store es la única vía.

**Propuesta**

- Nuevo `lnx-apk`: comprobar Waydroid, iniciar sesión si hace falta, instalar `.apk`.
- `.xapk/.apkm/.apks`: extraer, ordenar base + splits y usar
  `adb connect 192.168.240.112:5555` + `adb install-multiple -r`.
- OBB: extraer y copiar a `/sdcard/Android/obb/<package>/` (requiere `aapt`).
- Añadir MIME `application/vnd.android.package-archive` y handler.
- La Store debe ofrecer “Configurar Android” si no está listo.

## 3. LNX Store: iconos, metadatos y estado

### 3.1 Iconos — MEDIO

- `card_art()` pinta un degradado con la inicial; solo Steam/Epic tienen carátula.
- No se resuelven iconos de AppStream ni de Flatpak.
- Propuesta:
  - Índice de AppStream (`/usr/share/metainfo/*.metainfo.xml`) con `<pkgname>` e
    `<icon type="stock">`.
  - Flatpak: `flatpak info --show-metadata <id>` → `Icon=`, o buscar en
    `/var/lib/flatpak/app/<id>/current/active/files/share/icons`.
  - Play: mapa de apps destacadas + icono de categoría; no hay API oficial de Google.
  - Fallback: degradado + inicial (actual), pero con tamaño controlado.

### 3.2 Información — MEDIO

- La ficha solo muestra nombre, versión, precio y descripción.
- Propuesta: tamaño descarga/instalado, repo, licencia, web, estado “Instalado”,
  permisos Flatpak (`flatpak info --show-permissions`), capturas (Steam/Epic API) y
  dependencias relevantes.
- Cachear metadatos por sesión y cargarlos en hilo para no bloquear la UI.

### 3.3 Estado y acciones — MEDIO

- `action_label` siempre devuelve “Instalar” para sistema/Flatpak/AUR; no distingue
  instalado.
- Propuesta: `pacman -Q`/`flatpak info` y botón “Abrir”/“Reinstalar” según estado.
- AUR: abrir terminal es correcto, pero conviene revisar PKGBUILD y usar chroot.

### 3.4 Flatpak — ALTO

- La Store instala `--user`, pero `lnx-flathub.service` añade el remoto **system**.
- Propuesta: `flatpak remote-add --user --if-not-exists flathub …` antes de instalar,
  o instalar `--system` con `pkexec`. Validar ambos casos.

## 4. Seguridad

### 4.1 Repo local sin firma — CRÍTICO

- `[lnx-local] SigLevel = Optional TrustAll` en live y post-instalación.
- `repo-add` sin `--sign`; no hay clave pública en el ISO.
- Propuesta: clave GPG offline, `repo-add --sign`, `SigLevel = Required DatabaseOptional`,
  importar la clave en live/target y verificar el script de post-instalación con SHA256.
- Mientras no haya firma, no presentar el repo como seguro.

### 4.2 Sin Secure Boot ni ISO firmada — ALTO

- Propuesta: `sbctl` + UKI firmada; hook de pacman; documentar enrolado de claves.
- Firmar la ISO y publicar `.sha256` + `.sig`; verificar en la web.

### 4.3 Sin firewall — ALTO

- No hay `firewalld`/`nftables`/`ufw`; todo el tráfico entrante queda según el servicio.
- Propuesta: `firewalld` por defecto, zona `public`, permitir DHCP/cliente; reglas
  explícitas para Samba/KDE Connect/impresión. `lnx security` muestra el estado.

### 4.4 Ejecución de código no confiable — CRÍTICO

- `.exe`/`.msi` corren con Wine sobre el home del usuario; Waydroid comparte red;
  AUR compila en el host.
- Propuesta:
  - Prefijo Wine por app + `bubblewrap`/Bottles Flatpak para software no verificado.
  - Desactivar acceso al home salvo carpeta de la app; red opcional.
  - Waydroid: imágenes GApps verificadas, sin montajes del host, actualizar imágenes.
  - AUR: revisar PKGBUILD, construir en chroot (`devtools`) y no ejecutar como root.
  - Store: helper polkit propio (`lnx-install-pkg`) con allowlist, no `pkexec pacman`
    genérico.
  - Flatpak: revisar permisos con `flatseal`; no `--filesystem=host` por defecto.

### 4.5 Otros

- Sin LUKS por defecto; archinstall lo permite, pero el wrapper no lo recomienda.
- Sin snapshots; ext4 no permite rollback. Considerar Btrfs + snapper.
- Sin `auditd`/`lynis`; añadir auditoría opcional.
- `lnx update` hace `pacman -Syu`; correcto, pero sin snapshots ni confirmación de
  reinicio.
- El usuario live tiene `NOPASSWD:ALL`; aceptable en live, pero confirmar que no se
  copia al destino (no se copia).
- `ID_LIKE=arch` es metadata, no marca visible; se puede cambiar a `lnx` si se quiere
  desligar de Arch, con riesgo de compatibilidad.

## 5. Volantes, pedales y simuladores

### 5.1 Estado actual — ALTO (funcionalidad ausente)

- No hay paquetes, reglas udev ni detección de volantes.
- El kernel 6.15+ incluye `hid-universal-pidff` para muchos volantes modernos
  (Moza R5, Asetek, Cammus, PXN, etc.).
- Logitech G29/G27/DFGT: `new-lg4ff` mejora FFB (no G920/G923).
- Thrustmaster: `hid-tmff2` (DKMS).
- Fanatec: `hid-fanatecff` (DKMS).
- Oversteer (Logitech/Thrustmaster/Fanatec) y Boxflat (Moza) están en Flathub.

### 5.2 Propuesta

- `lnx-wheels` con `status`, `install`, `test`:
  - Detectar vendor/producto (`lsusb`, `/dev/input/by-id`).
  - Logitech: `new-lg4ff-dkms-git` (AUR), `oversteer`.
  - Thrustmaster: `hid-tmff2-dkms-git`, `oversteer`.
  - Fanatec: `hid-fanatecff-dkms-git`, `boxflat`.
  - Moza/Asetek/Cammus/PXN/Simagic: mainline + `boxflat`/`oversteer` si aplica.
  - `joyutils` (`ffcfstress`), `evtest`, `jstest-gtk`.
- Reglas udev con `TAG+="uaccess"` para hidraw; no `MODE=0666`.
- Añadir `games`/`uaccess` y documentar reinicio/`udevadm`.
- Soporte de emulación virtual: `evsieve`/`uinput` + `input-remapper`/`antimicrox`
  para mapear volante/pedales a mando o teclado.
- Probar FFB con `ffcfstress`, ejes con `evtest`/`jstest-gtk`, y en Steam Input.
- Añadir página “Volantes” en la Store/Settings con estado y driver recomendado.

## 6. UI/pulido

- Activar `blur-my-shell@aunetx` y `just-perfection-desktop@just-perfection`.
- Panel: blur + transparencia; evitar conflicto con Dash-to-Panel.
- Animaciones: `enable-animations=true`; Just Perfection a velocidad 2–3.
- Store: iconos reales, estados, skeletons de carga, no bloquear el hilo principal.
- DING: presembrar posiciones o aceptar que tarda unos segundos.
- Añadir onboarding de primer arranque: drivers, GameMode, Android, Wine, volantes.
- Añadir `lnx security` y `lnx drivers` al menú de Ajustes.
- Revisar textos en español y consistencia de nombres (LNX Store vs Tienda).

## 7. Plan recomendado

### Fase A — Correcciones críticas (0.4)

1. Vulkan/NVIDIA/firmware en `lnx-meta` y `lnx-drivers`.
2. `.exe/.msi` con prefijos por app y MIME; `.apk/.xapk/.apks`.
3. Flatpak user remote; APK session; Store “Instalar EXE/MSI”.
4. `adbusers` y grupos; firewall.
5. GameMode wrapper + `gamemode.ini`.

### Fase B — Producto

6. `lnx-wheels` + Oversteer/Boxflat + udev.
7. Store: iconos AppStream/Flatpak, metadatos, estado instalado.
8. UI: blur/just-perfection/animaciones/onboarding.
9. `lnx security`, `lnx doctor` ampliado.

### Fase C — Seguridad de distribución

10. Repo firmado, ISO firmada, Secure Boot/UKI, LUKS/TPM, snapshots Btrfs.
11. Sandbox Wine/Waydroid, helper polkit dedicado, auditoría AUR.

## 8. Estado de implementación en esta iteración

- [x] Vulkan/firmware en `lnx-meta`
- [x] `lnx-drivers` (status/install)
- [x] `.exe/.msi` + prefijos por app + MIME
- [x] `.apk/.xapk/.apkm/.apks` + sesión Waydroid
- [x] Flatpak user remote
- [x] GameMode wrapper + `gamemode.ini`
- [x] `lnx-wheels` + udev/Oversteer/Boxflat/DKMS
- [x] Firewall (`firewalld`) y `lnx-security`
- [x] Iconos reales básicos y metadatos en la Store
- [x] UI: Blur My Shell + Just Perfection habilitados

> Implementado en `main` sobre la base 0.3; paquetes `lnx-suite`/`lnx-meta`
> **0.3-2** construidos en el repo local. La ISO publicada sigue siendo la 0.3
> validada; estos cambios requieren rebuild de ISO y QA 0.4. Los puntos
> de seguridad de distribución (repo/ISO firmada, Secure Boot, LUKS/TPM, sandbox
> Wine/Waydroid, snapshots) siguen en la fase C.
