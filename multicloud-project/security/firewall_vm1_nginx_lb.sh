#!/bin/bash
# Ejecutar en: Oracle VM1 (Nginx + Backend 1). Es la única VM realmente pública.
set -e

sudo apt install -y ufw

sudo ufw default deny incoming
sudo ufw default allow outgoing

sudo ufw allow OpenSSH        # SSH (asegúrate de tener ya cargada tu llave pública antes de activar ufw)
sudo ufw allow 80/tcp         # HTTP público (Nginx)
sudo ufw allow 443/tcp        # HTTPS público (si activas TLS)

sudo ufw enable
sudo ufw status verbose

echo ">> Recuerda: en Oracle Cloud también debes abrir estos mismos puertos en la 'Security List' / 'Network Security Group' de la consola web, o el firewall del SO no será suficiente."
