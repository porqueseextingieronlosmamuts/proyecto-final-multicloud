# Proyecto Final — Arquitectura MultiCloud

Backend FastAPI + Nginx (balanceo y proxy) + MySQL, distribuidos entre Oracle Cloud y Google Cloud, con DNS en Cloudflare y correo en Zoho Mail.

## Contenido

- `backend/` — API FastAPI (misma app para Backend 1 y Backend 2), `requirements.txt`, servicio systemd y script de despliegue.
- `nginx/` — config del balanceador/proxy HTTP (`lb.conf`) y del proxy delante de MySQL (`db-proxy-stream.conf`).
- `security/` — scripts de firewall (`ufw`) para cada una de las 3 VMs.
- `db/` — esquema SQL inicial con usuario de aplicación de privilegios restringidos.
- `docs/guia_paso_a_paso.md` — **empieza aquí**: todo lo que debes hacer tú manualmente (cuentas, VMs, DNS, correo).

## Antes de subir esto a GitHub

Agrega un `.gitignore` con al menos:
```
.env
*.pem
*.key
__pycache__/
venv/
```
Nunca subas contraseñas ni llaves privadas al repositorio (el enunciado lo pide explícitamente).
