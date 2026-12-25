# Remove-Snap-Ubuntu

Elimina por completo **Snap** (`snapd`), bloquea su reinstalación mediante APT, activa **Flatpak + Flathub** y ofrece la instalación opcional de un navegador web (Brave, Google Chrome o Firefox).

No es necesario descargar archivos `.sh` desde los *Releases*: basta con copiar y pegar el comando completo correspondiente en tu terminal.

---

## Ubuntu (GNOME)

Elimina Snap, instala **GNOME Software**, **Flatpak** y su plugin (`gnome-software-plugin-flatpak`), y activa **Flathub**:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/cpm2608/Remove-Snap-Ubuntu/main/Remove-Snap-Ubuntu.sh)
```

---

## Kubuntu (KDE Plasma / Discover)

Elimina Snap **sin instalar GNOME Software ni sus plugins**; instala **Flatpak** y activa el motor de Flatpak en **Discover** (`plasma-discover-backend-flatpak`) con **Flathub** habilitado:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/cpm2608/Remove-Snap-Ubuntu/main/Remove-Snap-Kubuntu.sh)
```

---

## Qué hacen los comandos

1. Eliminan todos los paquetes Snap instalados (`snap remove --purge`).
2. Detienen y deshabilitan los servicios `snapd.service`, `snapd.socket` y `snapd.seeded.service`.
3. Purgan `snapd` mediante APT (`apt-get autoremove --purge snapd -y`).
4. Borran los directorios residuales (`/var/cache/snapd/`, `~/snap`, `/snap`, `/var/snap`, `/var/lib/snapd`).
5. Bloquean futuras instalaciones de `snapd` en `/etc/apt/preferences.d/nosnap.pref` (`Pin-Priority: -10`).
6. Actualizan los repositorios (`apt-get update`).
7. Configuran Flatpak, Flathub y la app `.deb` de **Controladores adicionales** (NVIDIA, Wi-Fi, etc.):
   - **Ubuntu:** `gnome-software flatpak gnome-software-plugin-flatpak ubuntu-drivers-common software-properties-gtk` + Flathub.
   - **Kubuntu:** `flatpak plasma-discover-backend-flatpak ubuntu-drivers-common software-properties-qt` + Flathub (sin GNOME Software).
8. Muestran un menú interactivo para instalar opcionalmente **Brave**, **Google Chrome**, **Firefox** (vía PPA oficial de Mozilla) o saltar este paso.
9. Preguntan si deseas reiniciar el equipo al finalizar.

> **Nota:** Se usa `bash <(curl -fsSL ...)` en lugar de `curl ... | bash` para que los menús interactivos (navegador y reinicio) funcionen correctamente.
