#!/bin/bash
set -e

echo "Arrancando"

actualizar_paqueteria(){
	echo "Actualizando paqueteria"
	export DEBIAN_FRONTEND=noninteractive
	apt-get update -qq 
	apt-get upgrade -y -qq \
	  -o Dpkg::Options::="--force-confdef" \
	  -o Dpkg::Options::="--force-confold"
	apt-get autoremove -y -qq 
	apt-get autoclean -qq 
}

verificar_permisos(){
	if [[ "$EUID" -eq 0 ]]; then
	  actualizar_paqueteria 
	else:
	  echo "Error: Este script debe ejecutarse con permisos de administrador (usa sudo)." >&2
	  exit 1	   
	fi
}

verificar_permisos