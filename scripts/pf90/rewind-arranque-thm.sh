#!/bin/bash
set -u

echo 'REWIND: comprobando la red del servidor'

for intento in $(seq 1 60); do
    interfaz=$(ip -o -4 route show default | awk '/default/ {print $5; exit}')
    if [ -n "$interfaz" ] && ip -o -4 address show dev "$interfaz" scope global | grep -q ' inet '; then
        echo "REWIND: IPv4 disponible en $interfaz"
        break
    fi

    if [ "$intento" -eq 15 ]; then
        echo 'REWIND: aún no hay IPv4; aplicando Netplan otra vez'
        netplan apply
    fi
    sleep 2
done

if [ -z "${interfaz:-}" ] || ! ip -o -4 address show dev "$interfaz" scope global | grep -q ' inet '; then
    echo 'REWIND: no se obtuvo IPv4; comprobar el adaptador y DHCP en la consola'
    exit 1
fi

systemctl start ssh
systemctl start dnsmasq
systemctl start vsftpd
systemctl start docker
systemctl start suricata

echo 'REWIND: servicios después del arranque'
systemctl is-active ssh dnsmasq vsftpd docker suricata
ss -tuln | grep -E ':(21|22|53|80|443)[[:space:]]' || true

