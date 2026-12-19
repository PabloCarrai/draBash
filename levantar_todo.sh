#!/bin/bash
set -euo pipefail

mover_cgi(){
	archivo=$(find /home -type f -name '*.cgi' -print -quit)
	dest="/usr/lib/cgi-bin/"
	if [[ -d "$dest" ]]; then
	   echo "Moviendo script cgi como la vecina manda"
	   cp $archivo $dest
	   chmod +755 "$dest"*.cgi
	   chown root:root $dest
	else
	   exit 1
	fi
}

actualizar_paqueteria() {
  echo "Actualizando paqueteria..."
  printf '%s\n' 'grub-pc grub-pc/install_devices multiselect /dev/sda' | debconf-set-selections
  DEBIAN_FRONTEND=noninteractive dpkg --configure -a
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -qq
  apt-get upgrade -y -qq \
    -o Dpkg::Options::="--force-confdef" \
    -o Dpkg::Options::="--force-confold"
  apt-get autoremove -y -qq
  apt-get autoclean -qq
}

instalar_apache_cgi() {
  echo "Instalando Apache y modulo CGI..."
  export DEBIAN_FRONTEND=noninteractive
  apt-get install -y -qq apache2
  a2enmod cgi
  systemctl restart apache2
  systemctl enable apache2 >/dev/null 2>&1 || true
}

copiar_index_nuevo(){
 	archivoindex=$(find /home -type f -name '*.html' -print -quit)
  destinoweb="/var/www/html/"
  archivoweb=$(compgen -G "${destinoweb}*.html" | head -n 1)
  if [ -f "$archivoweb" ]; then
    echo "Eliminando cosas que no nos sirven ${archivoweb}"
    rm "$archivoweb"
    cp "$archivoindex" "$destinoweb"
    chown www-data:www-data "$destinoweb"*.html
    chmod +644 "$destinoweb"*.html
    systemctl restart apache2
    echo "$(hostname -I|awk '{print $1}')"
  fi
}

if [[ "$EUID" -eq 0 ]]; then
  echo "Arrancando..."
  actualizar_paqueteria
  instalar_apache_cgi
  mover_cgi
  copiar_index_nuevo
  echo "Proceso completado correctamente."
else
  echo "Error: Este script debe ejecutarse con permisos de administrador (usa sudo)." >&2
  exit 1
fi
