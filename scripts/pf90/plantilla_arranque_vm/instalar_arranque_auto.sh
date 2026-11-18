#!/usr/bin/env bash
set -euo pipefail

# Plantilla para una VM Ubuntu/Debian con systemd. No cambia el firewall ni Netplan.
DESTINO=/usr/local/sbin/comprobar-arranque-auto.sh
UNIDAD=/etc/systemd/system/comprobar-arranque-auto.service

comprobar() {
    echo 'Esperando la IP de la interfaz de salida...'
    interfaz=''
    for intento in $(seq 1 60); do
        interfaz=$(ip -o -4 route show default | awk 'NR == 1 {print $5}')
        if [[ -n "$interfaz" ]] && ip -o -4 addr show dev "$interfaz" scope global | grep -q ' inet '; then
            break
        fi
        sleep 2
    done
    if [[ -z "$interfaz" ]] || ! ip -o -4 addr show dev "$interfaz" scope global | grep -q ' inet '; then
        echo 'No hay IP en la interfaz de salida. Revisa DHCP o la red de la VM.' >&2
        return 1
    fi
    echo "Interfaz: $interfaz"
    ip -br addr show dev "$interfaz"

    # Solo se revisan servicios habituales que ya estaban habilitados al arranque.
    servicios=(ssh sshd docker suricata nginx apache2 mariadb mysql postgresql vsftpd dnsmasq)
    encontrados=0
    fallos=0
    for servicio in "${servicios[@]}"; do
        if systemctl is-enabled --quiet "$servicio.service" 2>/dev/null; then
            encontrados=$((encontrados + 1))
            if systemctl is-active --quiet "$servicio.service"; then
                echo "$servicio: activo"
            elif systemctl start "$servicio.service"; then
                echo "$servicio: iniciado"
            else
                echo "$servicio: error al iniciar" >&2
                fallos=$((fallos + 1))
            fi
        fi
    done
    if (( encontrados == 0 )); then
        echo 'No se detectaron servicios habituales habilitados. Revisa los tuyos manualmente.'
    fi
    if systemctl is-active --quiet docker.service; then
        echo 'Contenedores Docker en ejecución:'
        docker ps --format '  {{.Names}}: {{.Status}}'
    fi
    echo 'Puertos en escucha:'
    ss -tuln
    (( fallos == 0 ))
}

if [[ "${1:-}" == '--comprobar' ]]; then
    comprobar
    exit $?
fi

if (( EUID != 0 )); then
    echo 'Ejecuta: sudo bash instalar_arranque_auto.sh' >&2
    exit 1
fi

if [[ "${1:-}" == '--desinstalar' ]]; then
    systemctl disable --now comprobar-arranque-auto.service 2>/dev/null || true
    rm -f "$UNIDAD" "$DESTINO"
    systemctl daemon-reload
    echo 'Comprobación automática retirada.'
    exit 0
fi

if [[ -n "${1:-}" ]]; then
    echo 'Uso: sudo bash instalar_arranque_auto.sh [--comprobar|--desinstalar]' >&2
    exit 1
fi

install -m 755 "$0" "$DESTINO"
cat > "$UNIDAD" <<'EOF'
[Unit]
Description=Comprobar IP y servicios habituales al arrancar la VM
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
RemainAfterExit=yes
ExecStart=/usr/local/sbin/comprobar-arranque-auto.sh --comprobar

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload
systemctl enable --now comprobar-arranque-auto.service
echo 'Instalado. Para ver el resultado: journalctl -u comprobar-arranque-auto.service -b --no-pager'

