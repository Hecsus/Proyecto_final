#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

echo "=== Ubuntu ==="
cat /etc/os-release | grep -E '^(NAME|VERSION)='
uname -r
uname -m

echo "=== Red y hora ==="
ip -br address
ip route
timedatectl | grep -E 'Time zone|System clock synchronized|NTP service'

echo "=== Servicios ==="
systemctl is-active ssh docker suricata

echo "=== Docker ==="
sudo docker compose ps
sudo docker network ls
sudo docker volume ls

echo "=== Puertos del host ==="
sudo ss -tulnp

echo "=== Suricata ==="
sudo tail -n 5 /var/log/suricata/fast.log


sudo docker compose config --quiet
sudo /usr/sbin/sshd -T | grep permitrootlogin
curl --fail --silent --output /dev/null --write-out "HTTP %{http_code}\n" http://127.0.0.1:8080/
