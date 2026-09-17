#!/usr/bin/env bash
set -e

sudo apt update
sudo apt install -y openssh-server
sudo install -m 0644 config/00-pf88-ssh.conf /etc/ssh/sshd_config.d/00-pf88.conf
sudo /usr/sbin/sshd -t
sudo systemctl enable --now ssh
sudo systemctl reload ssh

echo "Estado de SSH:"
systemctl is-active ssh
sudo ss -tulnp | grep ':22'

