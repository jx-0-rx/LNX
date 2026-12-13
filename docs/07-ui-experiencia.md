# LNX Look — experiencia de escritorio

LNX OS ofrece dos experiencias conmutables sobre GNOME, sin forks del shell: **Windows** (por defecto) y **macOS**.

## Preset Windows (por defecto)

| Pieza | Implementación |
|---|---|
| Barra de tareas inferior | Dash-to-Panel |
| Menú inicio | ArcMenu (`menu-layout=windows`) |
| Bandeja del sistema | AppIndicator |
| Iconos en escritorio | Desktop Icons NG (DING) |
| Integración móvil | GSConnect |
| Botones de ventana | minimizar/maximizar/cerrar a la derecha |
| Barra superior GNOME | oculta (`stockgs-keep-top-panel=false`) |

## Preset macOS

| Pieza | Implementación |
|---|---|
| Barra superior | GNOME Shell + Unite |
| Dock inferior | Dash-to-Dock (autoocultar, centrado) |
| Menú global | Unite |
| Bandeja | AppIndicator |
| Integración móvil | GSConnect |
| Botones de ventana | cerrar/minimizar/maximizar a la izquierda |

## Cambio de estilo

```bash
lnx-look windows    # experiencia Windows
lnx-look macos      # experiencia macOS
lnx-look status
```

También está la app **«Estilo de escritorio (LNX Look)»** en el menú, con selector gráfico (Zenity).

## Extensiones descartadas

- **Blur my Shell**: con GNOME 51 y render por software (QEMU/llvmpipe) provoca que la sesión de usuario no arranque (GDM vuelve al greeter). Se instala pero **no se activa** en los presets.

## Detalles técnicos

- Configuración por defecto en `/etc/dconf/db/local.d/00-lnx` (compilada a `/etc/dconf/db/local` en la build).
- `lnx-look` escribe las claves de usuario y la lista `enabled-extensions` con `gsettings`.
- Welcome nativo de GNOME Shell desactivado con `welcome-dialog-last-shown-version='999.0'`; Tour neutralizado con `NoExtract` y stub en `/usr/bin/gnome-tour`.
- Servicio `lnx-flathub.service` añade Flathub a nivel de sistema al arrancar.
- GDM: se desactiva el autologin de `getty@tty1` de releng y se enmascara para que GDM controle tty1.
- Consola serial (`console=ttyS0`) y QMP para pruebas automatizadas en QEMU.

## Riesgos

- Las extensiones de GNOME pueden romperse con actualizaciones del shell. Se fijan versiones en el ISO y se prueba cada release.
- Unite/Dash-to-Dock/Dash-to-Panel dependen de APIs internas de GNOME Shell.
- En hardware real con GPU dedicada, Blur podría funcionar; aun así queda fuera del preset por estabilidad.
