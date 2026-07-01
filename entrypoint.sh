#!/usr/bin/env bash
set -e 			# Se detiene el script si algún comando falla


sed -i 's#mongodb://localhost/open5gs#mongodb://mongo/open5gs#g' /etc/open5gs/*.yaml		# Reemplaza 'localhost' por nuestro contenedor 'mongo'

yq -i '.amf.metrics.server[0].address = "0.0.0.0"' /etc/open5gs/amf.yaml
yq -i '.amf.metrics.server[0].port = 9091' /etc/open5gs/amf.yaml

# Arranque de las funciones de red

sysctl -w net.ipv4.ip_forward=1 || true 	# Activación del IP forwarding - tráfico de UE enrutable

open5gs-nrfd & sleep 1						# Arranque del NRF 
open5gs-scpd & sleep 1						# Arranque del SCP - proxy de comunicación	
for nf in ausfd udmd udrd pcfd bsfd nssfd smfd upfd amfd; do	# Arranque del resto de equipos
	open5gs-"$nf" &
	sleep 0.5
done
sleep 5


iptables -t nat -A POSTROUTING -s 10.45.0.0/16 ! -o ogstun -j MASQUERADE || true

# Arranque de la gNB y el UE

/opt/UERANSIM/build/nr-gnb -c /opt/UERANSIM/config/open5gs-gnb.yaml & sleep 5

tail -F /var/log/open5gs/*.log
