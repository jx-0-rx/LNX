# LNX Forge — sistema de compilación propio

Motor de builds declarativo para LNX OS: recetas en código, grafo de dependencias, caché, paralelismo, sandbox y empaquetado `.lnx`. Sustituye la ejecución manual de capítulos por una herramienta reproducible.

> **Estado:** diseño aprobado pero **aparcado hasta después de la Fase 6**. Con Arch, Forge se centrará en construir nuestros paquetes (`lnx-*`) e ISOs de forma reproducible, no en recompilar el sistema base.

## 1. Qué es y qué no es

**Es:**
- Un orquestador que lee **recetas** (TOML/YAML) y compila todo en orden de dependencias.
- Un **caché content-addressed**: si nada cambia, no se recompila.
- Un planificador **paralelo** para paquetes independientes (clave en BLFS).
- Un empaquetador que produce `.lnx` para `lnxpkg` y LNX Store.
- Un constructor de rootfs e ISO.
- Reproducible: lockfile, hashes, logs y sandbox.

**No es:**
- Un compilador nuevo. GCC seguirá tardando lo que tarde.
- Magia: la **primera** compilación completa de LFS tarda horas igual.
- Un atajo para saltarse LFS (salvo el modo `--seed`, que es opcional y consciente).

La diferencia está entre **primera compilación** (lenta) y **reconstrucción** (segundos o minutos gracias al caché).

## 2. Por qué

1. Los scripts actuales funcionan, pero son lineales y no reutilizan nada.
2. BLFS tiene cientos de paquetes con dependencias cruzadas: el paralelismo es dinero.
3. El ecosistema LNX necesita una cadena reproducible: Forge → `.lnx` → lnxpkg → Store.
4. Iterar el sistema (cambiar GNOME, añadir drivers) no debería implicar recompilar el mundo.

## 3. Arquitectura

```
forge (CLI)
 ├─ recipe loader        recetas TOML + validación
 ├─ resolver             grafo de dependencias (DAG)
 ├─ scheduler            orden topológico + paralelismo
 ├─ executor             sandbox chroot/bubblewrap, entorno limpio
 ├─ cache                content-addressed (local + remoto)
 ├─ logger               logs por paquete, tiempos, errores
 ├─ packager             artefactos .lnx firmados
 └─ iso builder          squashfs + initramfs + GRUB
```

### Receta de ejemplo

```toml
[recipe]
name = "zlib"
version = "1.3.2"
source = "https://zlib.net/fossils/zlib-1.3.2.tar.gz"
sha256 = "…"
build = "custom"
deps = []

[build]
configure = ["./configure", "--prefix=/usr"]
make = ["make", "-j{jobs}"]
install = ["make", "DESTDIR={destdir}", "install"]

[package]
files = ["/usr/lib/libz.so*", "/usr/include/zlib.h"]
```

### Clave de caché

```
sha256(receta + fuentes + parches + compilador + env + flags)
```

Si la clave existe → se reutiliza el artefacto. Si no → se construye y se guarda.

### Modos de uso

| Comando | Qué hace |
|---|---|
| `forge build --target rootfs` | Construye desde cero (DAG completo) |
| `forge build --incremental` | Solo lo que cambió |
| `forge build --seed <rootfs>` | Parte de un rootfs ya construido (vía rápida) |
| `forge rebuild <pkg>` | Fuerza un paquete y sus dependientes |
| `forge graph` | Muestra el grafo y el camino crítico |
| `forge explain <pkg>` | Explica por qué algo se recompila |
| `forge cache gc` | Limpia artefactos antiguos |
| `forge iso` | Genera la ISO instalable |

## 4. Integración con LNX OS

- **lnxpkg** instala los `.lnx` que produce Forge; firma Ed25519 por repo.
- **LNX Shell**: `lnx forge build|graph|rebuild`.
- **LNX Store**: publica binarios y actualizaciones.
- **CI**: el mismo motor corre en un runner y publica artefactos.
- **Trabajadores remotos (opcional)**: hook de `distcc`/`icecc` y caché remoto para sumar CPU de una VM o de otra máquina. Colab no sirve como disco, pero una VM sí puede aportar núcleos.

## 5. Tiempos honestos

| Escenario | Tiempo |
|---|---|
| Primera compilación LFS completa | horas (igual que ahora) |
| Recompilar un paquete y dependientes | segundos–minutos |
| BLFS con paralelismo | 20–40 % menos wall-clock |
| BLFS + distcc en 2–3 VMs | 2–3x en paquetes grandes |
| Arranque con `--seed` (binario) | minutos |
| "Todo en menos de 1 minuto" | solo con seed/binarios precompilados |

## 6. Plan de implementación

### M0 — MVP del motor
- Esquema de receta + parser + DAG + ejecución secuencial + logs.
- Prueba con 3 paquetes pequeños (`zlib`, `m4`, `bzip2`).
- `forge explain`, `--dry-run`.

### M1 — Caché y reanudación
- Caché local content-addressed, lockfile, reanudar tras fallo.
- Paralelismo de ramas independientes (`--jobs`).
- Sandbox con chroot (sobre `$LFS`).

### M2 — Paquetes
- Empaquetado `.lnx` (tar+zstd+manifiesto+firma).
- Integración con `lnxpkg` y LNX Store.

### M3 — Recetas LFS/BLFS
- Importador de los bloques `<pre>` del libro a borradores de recetas.
- Revisión manual de las recetas de BLFS por fases (GNOME primero).

### M4 — ISO y CI
- Constructor de ISO live.
- Pipeline reproducible; publicación de artefactos y caché remoto.

## 7. Relación con el build actual

- El build en curso no se toca: capítulos 5–7 siguen con scripts lineales.
- A partir de BLFS se puede usar Forge para paralelizar módulos independientes.
- Los scripts actuales se pueden envolver como recetas tipo `script` para migrar sin reescribir todo.

## 8. Riesgos

1. Mantener cientos de recetas es trabajo continuo (mitigación: importador + recetas comunitarias).
2. Determinismo y dependencias ocultas (mitigación: sandbox + lockfile).
3. Caché y firmas: un artefacto corrupto es peor que no tener caché (mitigación: hash + firma + verificación).
4. Complejidad: no construir el motor antes de tener el sistema base estable.
