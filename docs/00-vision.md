# Visión — LNX OS

## Qué es

Una distribución Linux **basada en Arch Linux** que ofrece una experiencia integrada de escritorio: GNOME, gaming, Android con Play Store, aplicaciones Windows y una suite propia de gestión y tiendas.

No recompilamos el mundo: **construimos la integración**. La base (kernel, drivers, GNOME, paquetes) viene de Arch y su ecosistema; nuestro valor está en los defaults, la suite LNX, la tienda unificada y la experiencia de usuario.

## Objetivos

1. **Uso diario real** — navegador, correo, multimedia, ofimática, terminal.
2. **Gaming** — Steam/Proton, juegos nativos Vulkan y mandos, listo de fábrica.
3. **Android integrado** — móvil físico (scrcpy/GSConnect) y apps Android con Play Store (Waydroid).
4. **Aplicaciones Windows** — `.exe` con Wine/Proton y un LNX CMD compatible.
5. **Tienda unificada** — pacman, AUR, Flathub, Steam, Android y MS Store experimental en un solo lugar.
6. **Migración sencilla** — LNX Migrate desde Windows, 100 % local.

## No objetivos (por ahora)

- Ser una distro oficial de Arch ni implicar su respaldo.
- Reemplazar pacman o inventar un formato de paquete nuevo (ADR-020).
- Soportar ARM/RISC-V en el corto plazo.
- Garantizar apps UWP de Microsoft Store ni juegos con anticheat de kernel.

## Principios

- **Arch como base, LNX como experiencia.**
- **Capas transparentes:** nativo > Flatpak > Wine > Android; cada app muestra su origen y limitaciones.
- **Legalidad:** GApps y Microsoft Store se obtienen bajo demanda del usuario, no se redistribuyen.
- **Reproducible:** repo propio firmado, ISO generada con archiso y scripts versionados.
- **Medir antes de presumir:** cada fase termina con una prueba verificable.
