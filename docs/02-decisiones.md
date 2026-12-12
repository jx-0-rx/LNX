# Decisiones técnicas (ADR)

Registro de decisiones importantes. Formato: contexto → decisión → consecuencias.

> **Vigencia (2026-12-12):** el proyecto pivó de LFS a **Arch Linux** (ADR-019). Los ADR-001, 002, 003, 005, 009 y 014 describen la etapa LFS y quedan **superseded**; se conservan como historial. ADR-006 (Steam) se resuelve con Steam nativo de Arch (multilib).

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

---

## ADR-011 — LNX Suite: Python 3 + GTK4 + D-Bus

**Fecha:** 2026-12-12

**Contexto:** LNX Shell, CMD, Store y Migrate deben iterar rápido con un equipo pequeño.

**Decisión:** Python 3.14 + GTK4/libadwaita para GUI, Rich/Textual para CLI/TUI y un daemon D-Bus común (`lnxd`). Código en `suite/` del repositorio.

**Consecuencias:** Desarrollo rápido y legible; dependencias Python empaquetadas en `lnxpkg`; revisar rendimiento del intérprete CMD.

---

## ADR-012 — Play Store vía Waydroid con GApps bajo demanda

**Fecha:** 2026-12-12

**Contexto:** Se pide Play Store nativo, pero GApps no es redistribuible y añade riesgos legales.

**Decisión:** Waydroid con `binder`/`ashmem` y GPU del host. El asistente de LNX Store descarga GApps **a petición del usuario**, aceptando sus términos. El ISO no incluye GApps.

**Consecuencias:** Apps Android en ventanas; SafetyNet/Play Integrity puede fallar; sin Widevine; el usuario asume los términos de Google.

---

## ADR-013 — Microsoft Store experimental vía Wine

**Fecha:** 2026-12-12

**Contexto:** La mayoría de apps de Microsoft Store son UWP/MSIX; Wine soporta Win32 de forma parcial.

**Decisión:** Proveedor experimental en LNX Store para apps gratuitas con cuenta del usuario: descarga MSIX/Win32, extrae y ejecuta en prefijo Wine con DXVK. Etiqueta de compatibilidad visible y fallo explícito para UWP no soportado.

**Consecuencias:** Solo un subconjunto funcional; sin DRM; la legalidad corre a cargo del usuario; se documenta como beta.

---

## ADR-014 — lnxpkg como gestor de paquetes propio

**Fecha:** 2026-12-12

**Contexto:** LFS no incluye gestor; se necesitan repos y actualizaciones integradas en LNX Store.

**Decisión:** Formato `.lnx` (tar + zstd + manifiesto + firma Ed25519), base de datos SQLite, repos HTTPS firmados, transacciones atómicas con rollback básico y CLI/API para la Store.

**Consecuencias:** Control e integración totales; hay que mantener resolución de dependencias y seguridad; si crece, evaluar adoptar `pacman`.

---

## ADR-015 — Kernel de amplio soporte de hardware

**Fecha:** 2026-12-12

**Contexto:** Se pide soporte de varios drivers y hardware; LFS por defecto trae un kernel mínimo.

**Decisión:** Configuración modular tipo distro para Linux 7.x: GPU (amdgpu/i915/xe/nouveau), Wi-Fi/BT, audio, cámaras, impresoras, almacenamiento, FS (`ntfs3`, exfat), Thunderbolt/USB4; `linux-firmware` y microcódigo; `binder`/`ashmem`; NVIDIA propietario como opción.

**Consecuencias:** Mejor compatibilidad y mayor tamaño de build/ISO; requiere matriz de pruebas; no se promete cobertura del 100 %.

---

## ADR-016 — Experiencia familiar de Windows

**Fecha:** 2026-12-12

**Contexto:** Muchos usuarios vienen de Windows y esperan botones y atajos conocidos.

**Decisión:** Botones minimizar/maximizar/cerrar vía perfil dconf; `lnx-keys` con preset Windows; `lnx-cmd` compatible con `cmd.exe`.

**Consecuencias:** Curva de aprendizaje menor; Wayland limita algunos atajos globales; se documentan diferencias.

---

## ADR-017 — LNX Migrate local, sin nube

**Fecha:** 2026-12-12

**Contexto:** Migrar archivos de Windows debe ser sencillo y privado.

**Decisión:** Asistente GTK4 + CLI que lee NTFS con `ntfs-3g` desde live o sistema instalado, con categorías, verificación y reporte. Nada sale del equipo.

**Consecuencias:** Migración guiada; hay que manejar perfiles y credenciales con cuidado; NTFS montado en solo lectura durante el live por seguridad.

---

## ADR-018 — LNX Forge como sistema de compilación propio

**Fecha:** 2026-12-12

**Contexto:** El build manual por capítulos es lineal, no reutiliza artefactos y no escala a BLFS (cientos de paquetes). Se quiere compilar "por código directo", reproducible y reanudable.

**Decisión:** Motor propio declarativo (Python + recetas TOML) con DAG, caché content-addressed, sandbox, paralelismo y empaquetado `.lnx`; integrado en `lnxpkg`, LNX Shell y LNX Store. Modo `--seed` opcional para arranques rápidos y hook de distcc para trabajadores remotos.

**Consecuencias:**
- La primera compilación completa tarda lo mismo que la manual; las reconstrucciones pasan a segundos/minutos.
- BLFS se puede paralelizar; la caché y los binarios habilitan iteraciones rápidas e ISO reproducibles.
- Hay que mantener recetas y garantizar determinismo/firmas.
- No sustituye la ley de la compilación: "todo en <1 minuto" solo es posible con binarios/seed.

---

## ADR-019 — Pivote de LFS a Arch Linux

**Fecha:** 2026-12-12

**Contexto:** La base LFS (capítulos 5–7 completados) exigía semanas o meses para llegar a GNOME, gaming, Waydroid y Wine. El objetivo del producto es una distro usable con esas integraciones, no demostrar que podemos compilar cada paquete.

**Decisión:** Construir LNX OS sobre **Arch Linux** (paquetes oficiales, multilib, AUR y Flathub) usando `archiso` + Calamares. El trabajo LFS se archiva en la etiqueta git `lfs-archive` y no continúa. La identidad LNX OS se mantiene: branding, defaults, suite y tienda propios; no se implica respaldo oficial de Arch.

**Consecuencias:**
- Tiempo a producto usable: semanas, no meses.
- Se heredan kernel, drivers, firmware, firmas y actualizaciones de Arch.
- Rolling release exige snapshots y canal beta; AUR exige builds en sandbox y advertencias.
- LNX Forge se reorienta a construir paquetes propios e ISOs (después de la Fase 6).

---

## ADR-020 — Paquetes y tiendas: pacman + repo `lnx` + AUR + Flathub

**Fecha:** 2026-12-12

**Contexto:** Con Arch no hace falta un gestor de paquetes propio; se necesita una Store que unifique fuentes y un repo firmado para nuestros paquetes.

**Decisión:**
- **pacman** (oficial + multilib) es el gestor del sistema.
- Repo propio **`lnx`** firmado con clave pacman para `lnx-meta`, `lnx-branding` y `lnx-suite`.
- **AUR** como proveedor de LNX Store, con builds en sandbox (`devtools`/`aurutils`), auditoría básica y advertencias.
- **Flathub** para apps de escritorio; **Steam** para juegos; **Waydroid** para Android; **MS Store** experimental vía Wine/MSIX.
- `lnxpkg` y el gestor propio de ADR-014 quedan descartados; la Store es un frontend/daemon sobre proveedores.

**Consecuencias:**
- Menos mantenimiento y actualizaciones reales desde el día uno.
- Dependemos de la infraestructura y las firmas de Arch para la base.
- La seguridad de AUR es responsabilidad del usuario; la Store debe aislar y avisar.
- El repo `lnx` debe firmarse y documentarse para instalaciones reproducibles.
