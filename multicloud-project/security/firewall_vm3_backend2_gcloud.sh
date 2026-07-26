#!/bin/bash
# Ejecutar en: VM de Google Cloud (Backend API 2).
set -e
sudo apt install -y ufw

IP_NGINX_LB="IP_PUBLICA_ORACLE_VM1"

sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow OpenSSH
sudo ufw allow from "$IP_NGINX_LB" to any port 8000 proto tcp
# El puerto 8000 solo se abre para el Nginx balanceador, no para todo internet.

sudo ufw enable
sudo ufw status verbose

echo ">> En Google Cloud también debes crear una regla de Firewall (VPC network > Firewall) que permita el puerto 8000 solo desde la IP de Oracle VM1."
