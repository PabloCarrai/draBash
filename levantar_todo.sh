#!/bin/bash
set -e

actualizar_paqueteria(){
	echo "Actualizando paqueteria"
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq > /dev/null 2>&1
	apt-get upgrade -y -qq \
	  -o Dpkg::Options::="--force-confdef" \
	  -o Dpkg::Options::="--force-confold" > /dev/null 2>&1
	apt-get autoremove -y -qq  > /dev/null 2>&1
	apt-get autoclean -qq  > /dev/null 2>&1
}

instalar_apache_cgi(){
	echo "Instalando apache y cgi"
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq
	apt-get install -y -qq apache2
	a2enmod cgi > /dev/null 2>&1
	systemctl restart apache2
	systemctl is-enabled apache2 > /dev/null 2>&1
}

if [[ "$EUID" -eq 0 ]]; then
  echo "Arrancando"
  echo "Actualizando paqueterie"
  actualizar_paqueteria 
  echo "Instalando apache y habilitando cgi"
  instalar_apache_cgi
else
  echo "Error: Este script debe ejecutarse con permisos de administrador (usa sudo)."
  exit 1	   
fi
