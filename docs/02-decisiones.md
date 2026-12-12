# Decisiones técnicas (ADR)

Registro de decisiones importantes. Formato: contexto → decisión → consecuencias.

---

## ADR-001 — Base LFS en lugar de remasterizar una distro

**Fecha:** 2026-12-12

**Contexto:** Se podría partir de Debian/Ubuntu y remasterizar, pero el objetivo es aprender y controlar todo el sistema.

**Decisión:** Construir desde cero con LFS 13.1-systemd + BLFS 13.1.

**Consecuencias:**
- Control y conocimiento totales; sistema mínimo y a medida.
- Mucho más trabajo: toolchain, kernel, escritorio, drivers y actualizaciones son responsabilidad nuestra.
- GNOME y Steam requieren cadenas de dependencias grandes; se apoyará en BLFS para no reinventar.

---

## ADR-002 — Compilar en WSL2 (Ubuntu 24.04) con imagen ext4 dedicada

**Fecha:** 2026-12-12

**Contexto:** La máquina anfitriona es Windows; no hay Docker ni VirtualBox, pero sí WSL2 y QEMU.

**Decisión:** Usar la distro Ubuntu 24.04 de WSL2 como host LFS, con una **imagen ext4 dispersa de 25 GB** montada en `/mnt/lfs`.

**Consecuencias:**
- Rendimiento nativo (ext4) y aislamiento del build.
- La imagen se puede copiar/comprimir como snapshot y convertir para QEMU.
- Todo crece contra los 46 GB libres de `C:`; hay que reciclar fuentes y vigilar el espacio.
- QEMU en Windows se usa solo para probar arranques.

---

## ADR-003 — systemd

**Fecha:** 2026-12-12

**Contexto:** GNOME y gran parte del stack moderno (logind, polkit, NetworkManager, GDM) asumen systemd.

**Decisión:** LFS 13.1-systemd (el libro no-systemd dejó de publicarse desde 13.0).

**Consecuencias:** Camino estándar y soportado por BLFS; menos trabajo de integración.

---

## ADR-004 — GNOME como escritorio

**Fecha:** 2026-12-12

**Decisión:** GNOME vía BLFS 13.1, con GDM y sesión Wayland.

**Consecuencias:**
- Integración nativa con GSConnect (Android) y buena base Wayland.
- Build grande (muchas dependencias); es la fase más larga de BLFS.
- Más consumo de recursos que XFCE, aceptable para el hardware objetivo.

---

## ADR-005 — Kernel propio con opciones para gaming y Waydroid

**Fecha:** 2026-12-12

**Decisión:** Configurar el kernel LFS con amdgpu, DRM, Vulkan-ready y los módulos `binder`/`ashmem` (necesarios para Waydroid).

**Consecuencias:** Un kernel a medida desde el día uno evita recompilar en fases posteriores.

---

## ADR-006 — Estrategia de gaming: RADV + Wine/Proton; Steam por decidir

**Fecha:** 2026-12-12

**Contexto:** Steam en LFS es notoriamente frágil (runtime de 32-bit, dependencias propietarias).

**Decisión:** Fase 3 empieza con Mesa/RADV + Wine + Proton-GE. Para Steam se evaluarán dos rutas:
1. Nativa (multilib + runtime a mano).
2. Flatpak (más fácil de mantener, añade un ecosistema paralelo).

Se decidirá con evidencia cuando la Fase 2 esté estable.

**Consecuencias:** Se evita bloquear el avance por Steam; los juegos nativos y Wine funcionan antes.

---

## ADR-007 — Integración Android sin KDE

**Fecha:** 2026-12-12

**Decisión:** `adb` + `scrcpy` + GSConnect (extensión GNOME) + Waydroid. Se descarta KDE Connect por arrastrar bibliotecas de KDE.

**Consecuencias:** Todo el stack es GTK/GNOME; GSConnect cubre notificaciones, portapapeles y archivos.

---

## ADR-008 — `.exe` mediante Wine/Proton, sin virtualización

**Fecha:** 2026-12-12

**Decisión:** Wine + winetricks; juegos DirectX vía Proton/DXVK/VKD3D. Sin VM con passthrough para juegos.

**Consecuencias:** Rendimiento casi nativo y buena integración; algunas apps con anticheat o drivers de kernel no funcionarán (limitación aceptada).

---

## ADR-009 — x86_64 primero; multilib en Fase 3

**Fecha:** 2026-12-12

**Decisión:** El sistema base será 64-bit puro. Las bibliotecas de 32 bits se añaden en Fase 3, cuando se integren Steam/Wine.

**Consecuencias:** Fase 1–2 más simples y rápidas; hay que planear el soporte multilib de GCC con antelación.

---

## ADR-010 — Nombre y versionado

**Fecha:** 2026-12-12

**Decisión:** La distro se llama **LNX OS**. Versión de desarrollo `0.1` (etiquetas `0.x` hasta la primera ISO instalable).

**Consecuencias:** Branding y repositorio podrán usar el nombre desde el inicio.
