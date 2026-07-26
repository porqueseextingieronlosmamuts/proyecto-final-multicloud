#!/bin/bash
# Ejecutar EN LA VM backend (Oracle VM1 o Google Cloud VM), no en tu computador.
# Uso: subir esta carpeta "backend/" a la VM y correr:  bash deploy_backend.sh
set -e

APP_DIR="/opt/multicloud/backend"
sudo mkdir -p "$APP_DIR"
sudo chown "$USER":"$USER" "$APP_DIR"

sudo apt update
sudo apt install -y python3-venv python3-pip

shopt -s dotglob
cp -r ./* "$APP_DIR"/
shopt -u dotglob
cd "$APP_DIR"

if [ ! -f .env ]; then
  cp .env.example .env
  echo ">> Edita $APP_DIR/.env con tus datos reales antes de continuar (DB_HOST, DB_PASSWORD, INSTANCE_NAME)."
fi

python3 -m venv venv
./venv/bin/pip install --upgrade pip
./venv/bin/pip install -r requirements.txt

sudo cp api.service /etc/systemd/system/multicloud-api.service
sudo systemctl daemon-reload
sudo systemctl enable multicloud-api
sudo systemctl restart multicloud-api

echo ">> Backend corriendo. Verifica con: curl http://localhost:8000/health"
