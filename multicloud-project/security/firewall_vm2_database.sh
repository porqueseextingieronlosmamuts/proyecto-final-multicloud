#!/bin/bash
# Ejecutar en: Oracle VM2 (MySQL + proxy Nginx-stream).
# Esta VM NUNCA debe quedar abierta al público: solo la tocan las VMs backend.
set -e
sudo apt install -y ufw

IP_BACKEND_1="IP_PRIVADA_O_PUBLICA_BACKEND_1"
IP_BACKEND_2="IP_PUBLICA_BACKEND_2_GOOGLE"

sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow OpenSSH
sudo ufw allow from "$IP_BACKEND_1" to any port 6033 proto tcp
sudo ufw allow from "$IP_BACKEND_2" to any port 6033 proto tcp
# El puerto 3306 (MySQL real) NUNCA se abre en el firewall: solo escucha en localhost.

sudo ufw enable
sudo ufw status verbose

echo ">> Reemplaza las IPs arriba por las reales antes de correr este script."
