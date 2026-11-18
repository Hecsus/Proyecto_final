#!/bin/bash
set -u

# Se puede indicar INTERFAZ en /etc/default/comprobar-arranque.
interfaz=${INTERFAZ:-}
servicios=${SERVICIOS:-ssh docker}
reintentar_netplan=${REINTENTAR_NETPLAN:-0}

echo 'Esperando una dirección IPv4 en la máquina virtual...'
for intento in $(seq 1 60); do
    if [ -z "$interfaz" ]; then
        interfaz=$(ip -o -4 route show default | awk '/default/ {print $5; exit}')
    fi

    if [ -n "$interfaz" ] && ip -o -4 address show dev "$interfaz" scope global | grep -q ' inet '; then
        echo "IPv4 disponible en $interfaz"
        break
    fi

    if [ "$intento" -eq 15 ] && [ "$reintentar_netplan" = 1 ]; then
        echo 'Reintentando Netplan una vez...'
        netplan apply
    fi
    sleep 2
done

if [ -z "$interfaz" ] || ! ip -o -4 address show dev "$interfaz" scope global | grep -q ' inet '; then
    echo 'No se obtuvo IPv4. Revisa el adaptador de la VM, DHCP y Netplan.' >&2
    exit 1
fi

for servicio in $servicios; do
    if ! systemctl cat "$servicio.service" >/dev/null 2>&1; then
        echo "Servicio inexistente: $servicio" >&2
        exit 2
    fi
    systemctl start "$servicio.service" || exit 3
    systemctl is-active "$servicio.service" || exit 4
done

echo 'Puertos en escucha:'
ss -tuln

