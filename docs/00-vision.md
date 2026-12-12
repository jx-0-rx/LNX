# Visión — LNX OS

## Qué es

Una distribución Linux **construida desde cero** (no un remaster), pensada para ser el sistema principal de un usuario entusiasta: escritorio moderno, juegos, móvil Android integrado y compatibilidad con software de Windows.

## Objetivos

1. **Uso diario real** — navegador, correo, multimedia, ofimática básica, terminal.
2. **Gaming** — Steam/Proton, juegos nativos Vulkan, mandos.
3. **Android integrado** — control del teléfono desde el escritorio, notificaciones, archivos, apps Android en ventana.
4. **Aplicaciones Windows** — ejecutar `.exe` (Wine/Proton) sin máquina virtual.
5. **Aprendizaje** — cada componente entendido y compilado, no "caja negra".

## No objetivos (por ahora)

- Soporte empresarial, flotas o servidores.
- Multi-arquitectura (ARM, RISC-V).
- Instalador gráfico pulido antes de tener un sistema estable.
- Reproducir todo el catálogo de Steam al 100 % desde el día uno.

## Principios

- **Del libro, no de la improvisación:** LFS y BLFS marcan el orden; las desviaciones se documentan como ADR.
- **Medir antes de presumir:** cada fase termina con una prueba verificable (arranque, escritorio, juego, móvil, .exe).
- **Reproducible:** scripts en `scripts/`, versiones fijadas, diario de cambios.
- **Espacio y tiempo son finitos:** 46 GB libres y una sola máquina; reciclar fuentes y artefactos.
