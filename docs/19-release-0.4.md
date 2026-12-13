# LNX OS 0.4 «Nova» — Notas de la versión

**Base:** Arch Linux (rolling) + GNOME 51 + multilib  
**Fecha:** 2026-12-13  
**ISO:** `lnx-os-0.4-x86_64.iso` (3 140 190 208 bytes, ~3,0 GB)  
**Paquetes:** `lnx-suite 0.4-1`, `lnx-meta 0.4-1`

## Destacado

### Drivers y gaming

- Corregido el fallo de Vulkan en instalaciones limpias: `lnx-meta` incluye
  `vulkan-radeon`, `vulkan-intel`, `lib32-vulkan-radeon` y `lib32-vulkan-intel`.
- `lnx-drivers` detecta GPU e instala drivers:
  - NVIDIA Turing+ con `nvidia-open-dkms`, `nvidia-utils`, `lib32-nvidia-utils`,
    `nvidia-settings`, `nvidia-drm.modeset=1`.
  - AMD con Mesa/RADV/VA-API.
  - Intel con Vulkan, media driver y SOF.
- `lnx-game` + `/etc/gamemode.ini`: GameMode, `powerprofilesctl performance`,
  MangoHud y variables DXVK/VKD3D; restaura el perfil al salir.
- Firmware/audio/fingerprint/híbridos: `linux-firmware`, `sof-firmware`,
  `alsa-ucm-conf`, `fprintd`, `switcheroo-control`, `adbusers`.

### Windows y Android

- `lnx-msstore` soporta `.exe`, `.msi`, `.msix` y `.appx` con **prefijo Wine por
  aplicación**; `.msi` se instala con `wine msiexec /i`.
- `.exe` portable usa el ejecutable original (no `iexplore.exe` de Wine).
- Handlers MIME para abrir `.exe/.msi/.msix/.appx` desde Nautilus y botón
  “Instalar EXE/MSI” en la Store.
- `lnx-apk` instala `.apk`, `.xapk`, `.apkm` y `.apks`; inicia Waydroid si está
  detenido y usa `adb install-multiple` para APKs divididos.
- `lnx-android-setup` sigue gestionando GApps/Play Store bajo demanda.

### Volantes y pedales

- `lnx-wheels`: detección, reglas udev `uaccess`, Oversteer/Boxflat y drivers:
  - Logitech G29/G27/DFGT: `new-lg4ff` (G920/G923 usan el driver stock).
  - Thrustmaster: `hid-tmff2`.
  - Fanatec: `hid-fanatecff`.
  - Moza/Asetek/Cammus/PXN/Simagic: `hid-universal-pidff` (kernel 6.15+).
- Herramientas `joyutils`, `evtest` y documentación de FFB.

### Seguridad

- `lnx-security`: auditoría de firewall, Secure Boot, LUKS, actualizaciones,
  repo, sudoers, Flatpak, Wine/Waydroid y vulnerabilidades (`arch-audit`).
- `firewalld` por defecto (zona `public`).
- Plan de firma de repo/ISO, Secure Boot con `sbctl`, LUKS/TPM2, sandbox y AUR
  en `docs/17-seguridad.md`.

### LNX Store

- Iconos reales para apps comunes (AppStream/Papirus/Flatpak mapping) con fallback.
- Ficha con repo, versión, tamaño, licencia, web y estado instalado.
- Sección **Windows en LNX** y selector EXE/MSI.
- Remoto Flatpak de usuario asegurado antes de instalar.
- UI: Blur My Shell + Just Perfection habilitados; hero sin wordmark.

## QA 0.4

- Instalación UEFI limpia: `archinstall` **RC=0**, post-instalación completada.
- `lnx-suite 0.4-1` / `lnx-meta 0.4-1`; os-release/issue/motd 0.4.
- Vulkan del destino: `intel_hasvk_icd.json`, `intel_icd.json`, `radeon_icd.json`;
  sin `nvidia_icd.json` por defecto.
- `firewalld` activo; `adbusers`/`games`; `binder` DKMS.
- QA de apps: **32 PASS / 0 FAIL / 2 SKIP** (live-only).
- Informe completo: [20-qa-0.4.md](20-qa-0.4.md).

## Limitaciones

- Play Store/Epic requieren Waydroid+GApps y cuentas; la Store integra la
  apertura/búsqueda/instalación, no un catálogo nativo.
- Steam instala los juegos con su cliente.
- `uname -r` sigue conteniendo `-arch1-1`; `lnx status` lo sanea. Kernel propio
  pendiente.
- Repo local/ISO aún sin firma; Secure Boot/LUKS no activos por defecto.
- QA de hardware real (GPU, volantes, Wi-Fi, audio, suspensión) pendiente.
- `.msi/.msix` reales y Waydroid/GApps de extremo a extremo pendientes.

## Instalación

1. Arranca la ISO en UEFI o BIOS.
2. Abre **Instalar LNX OS**.
3. Elige disco, usuario y cifrado si lo deseas.
4. Deja el perfil **GNOME**.
5. Reinicia y ejecuta `lnx doctor` / `lnx drivers`.

## Verificación

- **SHA256:** `dd0b3296f00d66f3630ef455c6841e91b93622873e6be30a266a667197d9ad72`
- Archivo: `build/iso/lnx-os.sha256`
- Capturas: `docs/screenshots/0.4-*.png`
- QA: `docs/20-qa-0.4.md`
