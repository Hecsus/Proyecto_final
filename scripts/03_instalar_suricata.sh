#!/usr/bin/env bash
set -e

INTERFAZ=$(ip route show default | awk '{print $5; exit}')
IP_CIDR=$(ip -4 -o address show dev "$INTERFAZ" scope global | awk '{print $4; exit}')
IP=${IP_CIDR%/*}

if [ -z "$INTERFAZ" ] || [ -z "$IP" ]; then
  echo "No se ha podido identificar la interfaz o la IP."
  exit 1
fi

sudo apt update
sudo apt install -y suricata jq
sudo install -m 0644 suricata/local.rules /etc/suricata/rules/local.rules

sudo sed -i "s|^[[:space:]]*HOME_NET:.*|    HOME_NET: \"[$IP/32]\"|" /etc/suricata/suricata.yaml
sudo sed -i "s|interface: eth0|interface: $INTERFAZ|g" /etc/suricata/suricata.yaml
sudo sed -i 's|^RUN=.*|RUN=yes|' /etc/default/suricata
sudo sed -i "s|^IFACE=.*|IFACE=\"$INTERFAZ\"|" /etc/default/suricata
sudo sed -i '/^[[:space:]]*- suricata.rules[[:space:]]*$/d' /etc/suricata/suricata.yaml

if ! grep -q '^[[:space:]]*- local.rules' /etc/suricata/suricata.yaml; then
  sudo sed -i '/^[[:space:]]*rule-files:/a\  - local.rules' /etc/suricata/suricata.yaml
fi

echo "Interfaz: $INTERFAZ"
echo "HOME_NET: $IP/32"
sudo suricata -T -c /etc/suricata/suricata.yaml
sudo systemctl enable suricata
sudo systemctl restart suricata
systemctl is-active suricata
