#!/usr/bin/env bash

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
docker compose ps
docker network ls
docker volume ls

echo "=== Puertos del host ==="
sudo ss -tulnp

echo "=== Suricata ==="
sudo tail -n 5 /var/log/suricata/fast.log

