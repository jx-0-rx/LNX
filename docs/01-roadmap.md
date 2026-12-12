# Hoja de ruta — LNX OS

Estrategia: **LFS** da el sistema base; **BLFS** aporta el stack gráfico (GNOME) y utilidades; encima construimos el **ecosistema LNX** (Shell, CMD, Store, Migrate, Keys) y las capas de compatibilidad (gaming, Android, Windows).

## Fase 0 — Preparación del entorno ✅

- [x] Espacio de trabajo y documentación
- [x] Verificación de hardware
- [x] Ubuntu 24.04 (WSL2) como host de compilación
- [x] Dependencias del host + `version-check.sh` sin errores
- [x] Libro LFS 13.1-systemd y listas oficiales de paquetes
- [x] Ajustes de WSL (RAM/swap)
- **Criterio de salida:** entorno validado según el capítulo 2 del libro.

## Fase 1 — Sistema base LFS

- [ ] Imagen ext4 dedicada montada en `/mnt/lfs` + usuario `lfs`
      *(imagen creada; toolchain en curso)*
- [ ] Toolchain temporal (capítulos 5–6)
- [ ] Chroot y sistema final (capítulos 7–8)
- [ ] Configuración del sistema (capítulo 9)
- [ ] Kernel + GRUB (capítulo 10)
      - drivers amplios: amdgpu/i915/xe/nouveau, Wi-Fi, BT, audio, cámaras, impresoras
      - `ntfs3`/exfat (migración), `binder`/`ashmem` (Waydroid)
- [ ] Primer arranque en QEMU

**Criterio de salida:** login en consola del sistema propio dentro de QEMU.

## Fase 2 — BLFS base, GNOME y experiencia Windows-like

- [ ] Red: NetworkManager, `linux-firmware`, microcódigo, WiFi/Bluetooth
- [ ] Audio: ALSA + PipeWire + WirePlumber
- [ ] Gráficos: Wayland, Xorg (compatibilidad), Mesa (RADV/ANV), Vulkan, VA-API
- [ ] GNOME completo + apps esenciales + GDM con Wayland
- [ ] **Botones clásicos** minimizar/maximizar/cerrar (dconf del sistema)
- [ ] **LNX Keys**: preset de atajos Windows + selector en Ajustes
- [ ] Impresoras (CUPS), escáneres (SANE), `fwupd`

**Criterio de salida:** escritorio GNOME funcional con atajos y botones familiares.

## Fase 3 — Gaming de fábrica

- [ ] Multilib (32-bit) y drivers 32-bit
- [ ] Steam (nativa o Flatpak — decidir en esta fase, ADR-006)
- [ ] Heroic, Lutris, Bottles, ProtonUp-Qt, MangoHud, GameMode
- [ ] Proton-GE, DXVK, VKD3D; reglas udev para mandos
- [ ] Pruebas: juego nativo Vulkan + juego Windows vía Proton

**Criterio de salida:** jugar en el hardware real con rendimiento razonable.

## Fase 4 — Android nativo y Play Store

- [ ] `adb` + `scrcpy` (USB y WiFi) + reglas udev
- [ ] GSConnect (notificaciones, archivos, llamadas)
- [ ] Waydroid con `binder`/`ashmem` y aceleración GPU
- [ ] Asistente GApps + Play Store **bajo demanda** (no redistribuido)
- [ ] Proveedor "Android" en LNX Store

**Criterio de salida:** app Android en ventana y Play Store operativo tras el asistente.

## Fase 5 — Compatibilidad Windows y LNX CMD

- [ ] Wine 64/32-bit + Mono/Gecko + winetricks
- [ ] DXVK/VKD3D, Proton-GE; lanzador `.exe` y asociaciones
- [ ] **LNX Wine**: gestor gráfico de prefijos
- [ ] **LNX CMD** integrado (`lnx-cmd`, scripts `.bat`, `winget` → Store)
- [ ] Proveedor "Microsoft Store" experimental (Win32/MSIX, solo apps gratuitas)
- [ ] Etiquetas de compatibilidad y mensajes claros en LNX Store

**Criterio de salida:** `.exe` típicos funcionan; CMD ejecuta scripts; MS Store marca qué funciona.

## Fase 6 — Suite LNX, producto e ISO

- [ ] **lnxpkg**: formato `.lnx`, firmas Ed25519, repos HTTPS, rollback
- [ ] **LNX Shell** (`lnx`): CLI completa + dashboard TUI
- [ ] **LNX Store**: GUI GTK4 + daemon `lnxd` con proveedores
- [ ] **LNX Migrate**: asistente local desde Windows (live e instalado)
- [ ] **LNX Forge**: motor propio de builds (recetas, DAG, caché, paralelo, `.lnx`)
- [ ] Branding: logo, Plymouth, GDM, fondos, sonidos
- [ ] ISO live + instalador (Calamares o propio)

**Criterio de salida:** ISO instalable, store propio funcionando y migración de prueba completada.

## Fase 7 — Madurez

- [ ] Matriz de hardware y reportes `lnx hardware`
- [ ] Actualizaciones seguras y canales (estable/beta)
- [ ] Documentación de usuario y de desarrollo
- [ ] Pruebas de regresión del ecosistema

**Criterio de salida:** release `1.0` candidata.

## Trabajo paralelo

LNX CMD, LNX Migrate, el esqueleto de LNX Shell y el MVP de **LNX Forge** no dependen del sistema base: se pueden prototipar en el host (Ubuntu/WSL) y empaquetar cuando LNX OS esté listo.
