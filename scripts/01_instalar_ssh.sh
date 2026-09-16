#!/usr/bin/env bash
set -e

sudo apt update
sudo apt install -y openssh-server
sudo systemctl enable --now ssh

echo "Estado de SSH:"
systemctl is-active ssh
sudo ss -tulnp | grep ':22'

