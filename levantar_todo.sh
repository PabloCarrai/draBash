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

verificar_permisos(){
	if [[ "$EUID" -eq 0 ]]; then
	  echo "Arrancando"
	  echo $(date) > Logs
	  actualizar_paqueteria 
	else
	  echo "Error: Este script debe ejecutarse con permisos de administrador (usa sudo)."
	  echo $(date) >> Logs
	  exit 1	   
	fi
}


verificar_permisos

