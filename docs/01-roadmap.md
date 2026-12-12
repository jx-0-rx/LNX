# Hoja de ruta — LNX OS

Estrategia: **LFS** da el sistema base; **BLFS** aporta el stack gráfico (GNOME) y utilidades; encima construimos las capas propias (gaming, Android, Windows).

## Fase 0 — Preparación del entorno ✅

- [x] Espacio de trabajo y documentación
- [x] Verificación de hardware
- [x] Ubuntu 24.04 (WSL2) como host de compilación
- [x] Dependencias del host + `version-check.sh` del libro sin errores
- [x] Libro LFS 13.1-systemd y listas oficiales de paquetes
- [x] Ajustes de WSL (RAM/swap)
- **Criterio de salida:** entorno validado según el capítulo 2 del libro.

## Fase 1 — Sistema base LFS

- [ ] Imagen ext4 dedicada de 25 GB montada en `/mnt/lfs` + usuario `lfs`
- [ ] Toolchain temporal (capítulos 5–6)
- [ ] Chroot y sistema final (capítulos 7–8)
- [ ] Configuración del sistema (capítulo 9)
- [ ] Kernel + GRUB (capítulo 10)
      - amdgpu/RADV, firmware AMD
      - `binder` + `ashmem` para Waydroid (fase 4)
- [ ] Primer arranque en QEMU

**Criterio de salida:** login en consola del sistema propio dentro de QEMU.

## Fase 2 — BLFS base y GNOME

- [ ] Red: NetworkManager, `linux-firmware`, WiFi/Bluetooth
- [ ] Audio: ALSA + PipeWire + WirePlumber
- [ ] Gráficos: Wayland, Xorg (compatibilidad), Mesa (RADV), Vulkan loader
- [ ] GNOME completo + apps esenciales (Nautilus, Terminal, Firefox, ajustes…)
- [ ] GDM con sesión Wayland

**Criterio de salida:** escritorio GNOME funcional en QEMU y en hardware real.

## Fase 3 — Gaming

- [ ] Multilib (32-bit) y drivers 32-bit
- [ ] Steam (ruta a decidir: nativa vs Flatpak — ver ADR-006)
- [ ] Proton-GE, DXVK, VKD3D
- [ ] GameMode, MangoHud y reglas udev para mandos
- [ ] Pruebas: juego nativo Vulkan + juego Windows vía Proton

**Criterio de salida:** jugar en el hardware real con rendimiento razonable.

## Fase 4 — Integración Android

- [ ] `adb` + `scrcpy` (USB y WiFi)
- [ ] Reglas udev para dispositivos Android
- [ ] GSConnect (notificaciones, archivos, llamadas)
- [ ] Waydroid (aprovecha `binder`/`ashmem` del kernel de la Fase 1)

**Criterio de salida:** control del móvil desde el escritorio y apps Android en ventana.

## Fase 5 — Aplicaciones Windows (.exe)

- [ ] Wine 64-bit y 32-bit + Mono/Gecko
- [ ] winetricks, fuentes y configuraciones comunes
- [ ] Bottles (opcional)
- [ ] Asociaciones de archivos y entradas de menú

**Criterio de salida:** instalar y ejecutar `.exe` típicos y juegos DirectX 9–11 vía Proton/DXVK.

## Fase 6 — Producto

- [ ] Branding: logo, Plymouth, GDM, fondos
- [ ] ISO live + instalador (Calamares o propio)
- [ ] Repositorio de paquetes y actualizaciones
- [ ] Documentación de usuario

**Criterio de salida:** ISO instalable y reproducible.
