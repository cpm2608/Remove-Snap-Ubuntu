#!/bin/bash

echo "=========================================================================="
echo " Iniciando optimización de Ubuntu 26.04"
echo " (Eliminación de Snap, Instalación de Flatpak y Navegador)"
echo "=========================================================================="

# 1. Eliminar todos los paquetes Snap instalados
installed_snaps=$(snap list 2>/dev/null | awk 'NR>1 {print $1}')
if [ -n "$installed_snaps" ]; then
    echo "Eliminando paquetes Snap..."
    for snap_pkg in $installed_snaps; do
        sudo snap remove --purge "$snap_pkg"
    done
fi

# 2. Detener y deshabilitar los servicios de snapd
echo "Deteniendo servicios de Snapd..."
sudo systemctl stop snapd.service snapd.socket snapd.seeded.service 2>/dev/null
sudo systemctl disable snapd.service snapd.socket snapd.seeded.service 2>/dev/null

# 3. Desinstalar snapd a través de APT
echo "Purgando snapd de APT..."
sudo apt-get autoremove --purge snapd -y

# 4. Eliminar todas las carpetas y rastros del sistema
echo "Limpiando directorios residuales..."
sudo rm -rf /var/cache/snapd/
sudo rm -rf ~/snap
sudo rm -rf /snap
sudo rm -rf /var/snap
sudo rm -rf /var/lib/snapd

# 5. Crear un archivo de preferencias para bloquear futuras instalaciones de Snap
echo "Bloqueando Snap para evitar reinstalaciones accidentales..."
cat <<EOF | sudo tee /etc/apt/preferences.d/nosnap.pref
Package: snapd
Pin: release a=*
Pin-Priority: -10
EOF

# 6. Actualizar la lista de repositorios base
echo "Actualizando repositorios..."
sudo apt-get update

# 7. Instalar GNOME Software, Flatpak, el plugin de integración y Controladores adicionales
echo "Instalando GNOME Software, soporte para Flatpak y Controladores adicionales..."
sudo apt-get install -y gnome-software flatpak gnome-software-plugin-flatpak ubuntu-drivers-common software-properties-gtk

# 8. Agregar el repositorio de Flathub
echo "Añadiendo el repositorio de Flathub..."
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

echo "=========================================================================="
echo " Snap eliminado y entorno Flatpak configurado."
echo "=========================================================================="

# 9. Menú interactivo para elegir e instalar navegador
echo "¿Qué navegador web deseas instalar?"
echo "1) Brave"
echo "2) Google Chrome"
echo "3) Firefox"
echo "4) Ninguno (Saltar)"
read -p "Introduce una opción (1-4): " browser_choice

case $browser_choice in
    1)
        echo "Instalando Brave..."
        sudo apt-get install -y curl
        curl -fsS https://dl.brave.com/install.sh | sh
        ;;
    2)
        echo "Instalando Google Chrome..."
        sudo apt-get install -y wget
        wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb
        sudo apt-get install -y ./google-chrome-stable_current_amd64.deb
        rm google-chrome-stable_current_amd64.deb
        echo "Archivo .deb de Chrome eliminado."
        ;;
    3)
        echo "Instalando Firefox (vía PPA oficial de Mozilla)..."
        sudo add-apt-repository -y ppa:mozillateam/ppa
        echo '
Package: *
Pin: release o=LP-PPA-mozillateam
Pin-Priority: 1001
' | sudo tee /etc/apt/preferences.d/mozilla-firefox
        sudo apt-get update
        sudo apt-get install -y firefox
        ;;
    4|*)
        echo "Saltando la instalación del navegador."
        ;;
esac

echo "=========================================================================="
echo " Configuración finalizada con éxito."
echo "=========================================================================="

# 10. Pregunta para reiniciar el sistema
read -p "¿Deseas reiniciar el equipo ahora para aplicar todos los cambios? (s/n): " reboot_choice

if [[ "$reboot_choice" == "s" || "$reboot_choice" == "S" ]]; then
    echo "Reiniciando el sistema en 3 segundos..."
    sleep 3
    sudo reboot
else
    echo "Reinicio omitido. Recuerda reiniciar manualmente para que la nueva tienda de GNOME y las aplicaciones se integren por completo."
fi
