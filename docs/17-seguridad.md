# Seguridad en LNX OS — guía de implementación

Objetivo: pasar de “Arch por defecto” a una distro con cadena de confianza,
sandboxing y actualizaciones seguras. Se puede adoptar por fases; nada de esto
está activo en la ISO 0.3 publicada.

## 1. Modelo de amenazas

Activos: arranque, kernel, paquetes, repos, credenciales, datos del usuario,
Waydroid, Wine y apps de terceros.

Amenazas principales:

- Repo `lnx-local` manipulado (hoy sin firma y con `TrustAll`).
- ISO/kernel alterados (sin Secure Boot).
- `.exe`/`.msi` maliciosos ejecutados con acceso al home.
- APK/Play Store/Waydroid con imágenes no verificadas o permisos amplios.
- AUR compilado en el host sin revisión.
- Robo de disco sin cifrar.
- Servicios de red expuestos sin firewall.

## 2. Repo firmado

```bash
# Clave de firma (offline; no en el repo)
gpg --full-generate-key
gpg --armor --export TU_KEY_ID > lnx-repo.asc

# En el servidor de build
repo-add --sign --key TU_KEY_ID lnx-local.db.tar.gz *.pkg.tar.zst

# En live/target
pacman-key --add /usr/share/lnx/lnx-repo.asc
pacman-key --lsign-key TU_KEY_ID
```

En `pacman.conf`:

```ini
[lnx-local]
SigLevel = Required DatabaseOptional
Server = https://repo.lnx.os/$arch
```

Cambios necesarios en LNX:

- `scripts/build-lnx-suite-pkg.sh`: `repo-add --sign`.
- `scripts/build-lnx-iso.sh`: incluir `lnx-repo.asc` y firmar el índice.
- `lnx-postinstall.sh`: importar y firmar la clave; quitar `TrustAll`.
- CI: clave en secreto, nunca en el árbol.

## 3. ISO y cadena de arranque

- Publicar `lnx-os-x.y-x86_64.iso`, `.sha256` y `.sig`:
  `gpg --detach-sign --armor lnx-os...iso`.
- Secure Boot con `sbctl`:
```bash
sbctl status
sbctl create-keys
sbctl enroll-keys -m          # -m añade claves Microsoft si haces dual boot
sbctl sign -s /boot/vmlinuz-linux
sbctl sign -s /boot/EFI/systemd/systemd-bootx64.efi
sbctl verify
```
- UKI + `systemd-boot` firmada; hook de pacman de sbctl.
- Firmar también `memtest`/`edk2-shell` si se incluyen.
- Documentar que el usuario debe enrolar claves y activar Secure Boot.

## 4. Cifrado de disco

- En `lnx-install`, recomendar LUKS2 en portátiles y ofrecer TPM2:
```bash
cryptsetup luksFormat --type luks2 /dev/nvme0n1p2
systemd-cryptenroll --tpm2-device=auto /dev/nvme0n1p2
```
- En archinstall, usar `disk_encryption` en la configuración guiada.
- Sin TPM2, passphrase fuerte; no autologin en equipos portátiles.

## 5. Firewall

`firewalld` ya se instala y se habilita en la post-instalación:

```bash
firewall-cmd --state
firewall-cmd --set-default-zone=public
firewall-cmd --permanent --add-service=mdns   # si se usa descubrimiento
firewall-cmd --reload
```

- Abrir solo lo necesario (KDE Connect, Samba, impresión).
- `lnx security` muestra el estado.
- No abrir 8765 (repo de instalación) fuera de localhost.

## 6. Sandbox de Windows/Android

### Wine/EXE

- Prefijo por app (ya implementado en `lnx-msstore`).
- Para software no confiable: Bottles Flatpak (sandbox) o VM.
- Opción avanzada: `bwrap` con `--unshare-all`, home vacío, solo la carpeta
  de la app y red opcional; `WINEPREFIX` dentro del sandbox.
- No ejecutar instaladores como root; nunca.

### Waydroid

- Usar imágenes GApps oficiales y verificar checksums.
- Mantener `waydroid-container` bajo demanda (no en boot).
- No montar el home completo dentro de Android.
- Revisar permisos de apps Android; Play Protect.

### AUR

- `paru` debe mostrar el PKGBUILD y diff; no usar `--noconfirm` a ciegas.
- Compilar en chroot con `devtools`/`makechrootpkg` o `aurutils`.
- No ejecutar `makepkg` como root.
- Para 0.4: helper `lnx-aur` con revisión obligatoria y build en chroot.

## 7. Store y polkit

- Sustituir `pkexec pacman -S` por un helper `lnx-install-pkg` con:
  - allowlist de repos,
  - validación de nombre de paquete,
  - registro de auditoría,
  - `auth_admin` y sin argumentos arbitrarios.
- Flatpak: instalar con `--user` y remoto de usuario; revisar permisos con
  Flatseal. Evitar `--filesystem=host` por defecto.
- Añadir confirmación explícita antes de instalar AUR o remotos nuevos.

## 8. Actualizaciones y rollback

- Ext4 no permite snapshots; para 0.4 considerar Btrfs + snapper:
```bash
snapper -c root create-config /
snapper create --description "pre-update"
```
- Hook de pacman antes/después; `lnx update` muestra el snapshot.
- `lnx update` ya hace `pacman -Syu` y `flatpak update`; añadir aviso de
  reinicio y kernel.
- `fwupd` para firmware; `lnx doctor` puede ejecutar `fwupdmgr get-updates`.

## 9. Auditoría y respuesta

- `lnx security` (implementado) revisa firewall, Secure Boot, LUKS,
  actualizaciones, repo, sudoers, Flatpak/Wine/Waydroid.
- Añadir `lynis`/`auditd` opcional y `journalctl` persistente.
- Monitorizar `dmesg` por fallos de firmware; `lnx drivers` ya lo muestra.
- Reporte de vulnerabilidades: `arch-audit`/`arch-audit-gtk`.

## 10. Orden recomendado

1. Firmar repo + ISO (impacto alto, bajo cambio de UX).
2. Firewall y `lnx security` (ya base).
3. Secure Boot/UKI + LUKS (requiere intervención del usuario).
4. Sandbox Wine/Waydroid y helper polkit.
5. Btrfs/snapper y auditoría continua.

> La seguridad total no existe: el objetivo es reducir privilegios, verificar
> artefactos y hacer explícito el riesgo de ejecutar software de terceros.
