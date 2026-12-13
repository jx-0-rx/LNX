# LNX Store 0.3 «Nova» — tienda universal

## Qué es

Una sola tienda para todo el ecosistema LNX OS:

| Tienda | Catálogo | Instalación / apertura |
|---|---|---|
| **Sistema** | pacman (`-Ss`) | `pacman -S` con `sudo`/`pkexec` |
| **Flatpak** | `flatpak search` (Flathub + remotos añadidos) | `flatpak install --user` |
| **Comunidad** | AUR (`aur.archlinux.org` RPC) | `paru` en una terminal |
| **Steam** | API pública de la Steam Store (búsqueda + ofertas) | `steam://install/<id>` con el cliente Steam |
| **Epic / Heroic** | Juegos gratis de Epic (API pública) | Heroic (Flatpak) para reclamar/instalar; enlace a Epic |
| **Play Store** | Apps Android destacadas + búsqueda en Play | Abre Play Store en Waydroid, deep links y APK |
| **Windows** | LNX CMD, MS Store, Bottles, Wine | Lanza las herramientas de Windows |

## UI

- Sidebar con **Descubrir**, **Buscar**, **Biblioteca** y **Tiendas**.
- Home con hero, **ofertas de Steam** con carátulas/precios, **gratis en Epic**,
  **Play Store**, apps destacadas y estado de las tiendas.
- Búsqueda universal con secciones por tienda y filtro por proveedor.
- Página **Tiendas** con estado de cada proveedor, switches para activar/desactivar
  y botones para **añadir un remoto Flatpak** o **instalar un APK**.
- Detalle de cada app/juego con carátula, descripción, precio y acciones.
- **Biblioteca** con apps Flatpak instaladas y juegos de Steam del equipo.

## Play Store en LNX

- **Abrir Play Store**: lanza `com.android.vending` dentro de Waydroid.
- **Buscar en Play Store**: el buscador universal incluye una acción que abre
  `market://search?q=...` en Android.
- **Abrir app**: `market://details?id=<paquete>` para las apps destacadas.
- **Instalar APK**: selector de archivos y `waydroid app install`.
- Si Android no está inicializado, la Store ofrece abrir el asistente
  **Configurar Android** (`lnx-android-setup`), que instala la imagen AOSP o GApps/Play.

> Google no ofrece una API pública de catálogo/instalación de Play Store para Linux.
> La integración lanza la Play Store real en Waydroid y usa deep links; la instalación
> y la cuenta de Google se gestionan dentro de Android.

## Epic y Heroic

- La Store muestra los **juegos gratis de Epic** con su carátula.
- **Abrir Heroic** si está instalado; si no, **Instalar Heroic** (Flatpak
  `com.heroicgameslauncher.hgl`). Heroic gestiona Epic, GOG y Amazon Games.
- El reclamo/instalación de juegos de Epic se hace dentro de Heroic con la cuenta
  del usuario; la Store no pide credenciales de Epic.

## Añadir tiendas

- **Añadir tienda Flatpak**: nombre + URL del remoto; se añade al usuario con
  `flatpak remote-add --user` y queda disponible en la búsqueda.
- **Activar/desactivar** cualquier proveedor con su switch.
- Los repositorios del sistema se gestionan con LNX Shell/pacman y contraseña;
  la Store no añade repos del sistema sin intervención del usuario por seguridad.

## QA 0.3

- Live: home con ofertas Steam y gratis Epic con imágenes; búsqueda universal
  (p. ej. `firefox`: 37 resultados; `cowsay`: 16); filtros por proveedor;
  instalación de `cowsay` desde la Store; diálogo de añadir tienda Flatpak;
  página Tiendas con estados (Sistema/Flatpak/Comunidad/Steam listos,
  Epic/Heroic no instalado, Play Android no inicializado, Windows Wine/LNX CMD).
- Instalado: pendiente de la QA final de la ISO 0.3.

## Límites

- Epic requiere Heroic y cuenta; Play requiere Waydroid + GApps y cuenta Google.
- La instalación AUR abre una terminal para autenticación de `paru`.
- Heroic es una descarga Flatpak grande; se instala bajo demanda.
- Los catálogos dependen de las APIs públicas de Steam/Epic y de la red.
