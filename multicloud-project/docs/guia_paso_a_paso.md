# Guía paso a paso — Proyecto Final MultiCloud

Todo lo que ya está resuelto (código, configs, scripts) está en las carpetas `backend/`, `nginx/`, `security/` y `db/`. Esta guía cubre lo que **solo tú puedes hacer** (crear cuentas, VMs, DNS) porque requiere acceso a tus propias credenciales.

## 1. Cuentas y dominio

1. Entra a **education.github.com/pack**, verifica tu condición de estudiante (correo institucional o carné) y espera la aprobación.
2. Dentro del pack, busca la oferta de **Namecheap** y reclama tu dominio `.me` gratis (1 año). Ejemplo: `tuproyecto.me`.
3. Crea una cuenta en **Cloudflare** (cloudflare.com, plan Free).
4. En Cloudflare, agrega tu dominio como un "sitio nuevo". Te dará 2 nameservers (ej. `ana.ns.cloudflare.com`).
5. Vuelve a Namecheap → tu dominio → **Nameservers** → reemplaza los de Namecheap por los 2 que te dio Cloudflare. (Puede tardar hasta unas horas en propagar).
6. Crea una cuenta en **Oracle Cloud** (cloud.oracle.com/free) — pide tarjeta solo para verificar identidad, la capa Always Free no cobra.
7. Crea una cuenta en **Google Cloud** (cloud.google.com/free) — también pide tarjeta; activa el free tier y **no actives facturación con upgrade automático**.
8. Crea una cuenta en **Zoho Mail** (zoho.com/mail, plan Free) cuando ya tengas el dominio apuntando a Cloudflare.

## 2. Crear las 2 VMs en Oracle Cloud

1. Consola Oracle → **Compute → Instances → Create Instance**.
2. Shape: elige **VM.Standard.E2.1.Micro** (AMD, Always Free) — crea 2 instancias así (VM1 y VM2). Región: la que te asigne tu "home region" al crear la cuenta.
3. Imagen: Ubuntu 22.04 o 24.04.
4. En "Add SSH keys": sube tu llave pública (genera un par con `ssh-keygen -t ed25519` en tu computador si no tienes una). **Nunca actives contraseña como único método de acceso.**
5. Anota la IP pública de cada VM al crearlas.
6. En la consola, ve a la **Subred** de cada instancia → **Security List** → agrega reglas de entrada (Ingress) para los puertos 22, 80, 443 (VM1) y para el puerto 6033 solo desde las IPs de tus VMs backend (VM2). Esto es además del firewall del sistema operativo (`ufw`), que también debes configurar (ver carpeta `security/`).

## 3. Crear la VM en Google Cloud

1. Consola GCP → **Compute Engine → VM instances → Create instance**.
2. Nombre libre, región **us-central1**, **us-west1** o **us-east1** (son las únicas con Always Free), tipo de máquina **e2-micro**.
3. Disco: 30 GB estándar (no SSD/balanceado, esos sí cobran).
4. En "Security" añade tu llave SSH pública.
5. En **VPC network → Firewall**, crea una regla que permita el puerto 8000 solo desde la IP pública de tu Oracle VM1.

## 4. Instalar y desplegar

En cada VM, conéctate por SSH: `ssh ubuntu@IP_DE_LA_VM`

**Oracle VM1 (Nginx + Backend 1):**
```bash
# Sube la carpeta backend/ y nginx/ a esta VM (scp o git clone de tu repo)
bash backend/deploy_backend.sh
sudo apt install -y nginx
sudo cp nginx/lb.conf /etc/nginx/sites-available/lb.conf
sudo ln -s /etc/nginx/sites-available/lb.conf /etc/nginx/sites-enabled/
sudo rm -f /etc/nginx/sites-enabled/default
sudo nginx -t && sudo systemctl restart nginx
bash security/firewall_vm1_nginx_lb.sh
```

**Oracle VM2 (MySQL + proxy):**
```bash
sudo apt install -y mysql-server nginx
sudo mysql < db/schema.sql
# Pega el contenido de nginx/db-proxy-stream.conf al final de /etc/nginx/nginx.conf
sudo nginx -t && sudo systemctl restart nginx
bash security/firewall_vm2_database.sh
```

**Google Cloud VM (Backend 2):**
```bash
# Sube la carpeta backend/
# Edita .env: INSTANCE_NAME=backend-2, DB_HOST=IP_DE_ORACLE_VM2, DB_PORT=6033
bash backend/deploy_backend.sh
bash security/firewall_vm3_backend2_gcloud.sh
```

Luego, en Oracle VM1, edita `/etc/nginx/sites-available/lb.conf` y reemplaza `IP_PUBLICA_BACKEND_2` por la IP real de tu VM de Google, y `api.TUDOMINIO.me` por tu dominio real.

## 5. Registros DNS (en Cloudflare → DNS → Records)

| Tipo | Nombre | Valor | Notas |
|---|---|---|---|
| A | `api` | IP pública de Oracle VM1 | Activa el proxy naranja de Cloudflare para HTTPS gratis |
| MX | `@` | `mx.zoho.com` (prioridad 10) | Los valores exactos te los da Zoho al verificar el dominio |
| MX | `@` | `mx2.zoho.com` (prioridad 20) | — |
| MX | `@` | `mx3.zoho.com` (prioridad 50) | — |
| TXT (SPF) | `@` | `v=spf1 include:zoho.com ~all` | Evita que tu correo caiga en spam |
| TXT (DKIM) | según panel de Zoho | según panel de Zoho | Zoho te da el nombre y valor exactos al activarlo |
| TXT (verificación) | según panel de Zoho | según panel de Zoho | Paso obligatorio antes de que Zoho active el dominio |

## 6. Correo (Zoho Mail)

1. En Zoho Mail → **Add Domain**, ingresa tu dominio.
2. Sigue el asistente: te pedirá agregar un registro TXT de verificación (cópialo exacto a Cloudflare).
3. Una vez verificado, Zoho te muestra los registros MX y te permite activar SPF/DKIM con un clic — agrégalos en Cloudflare.
4. Crea al menos 2 cuentas, ej. `admin@tudominio.me` y `soporte@tudominio.me`.
5. Envía un correo de prueba entre ambas y a un correo externo (Gmail) para tener evidencia de envío/recepción.

## 7. Evidencia para el informe

- `dig api.tudominio.me` o `nslookup` → muestra que el dominio resuelve.
- `curl -I http://api.tudominio.me/health` repetido varias veces → muestra el header `X-Upstream` cambiando entre las dos IPs (evidencia de balanceo).
- Captura del panel de Zoho enviando/recibiendo correo.
- `curl http://api.tudominio.me/health/db` → muestra la conexión backend → proxy → MySQL funcionando.
- Diagrama de arquitectura actualizado (usa el que ya generamos como base).

## 8. Seguridad — checklist final

- [ ] SSH solo con llave (revisa `/etc/ssh/sshd_config`: `PasswordAuthentication no`)
- [ ] Firewall de sistema (`ufw`) + Security List/Firewall de cada nube configurados
- [ ] MySQL no expuesto directamente (solo vía proxy Nginx `stream`)
- [ ] Credenciales fuera de GitHub (`.env` en `.gitignore`)
- [ ] (Opcional) HTTPS activado vía proxy naranja de Cloudflare o Let's Encrypt/Certbot en Nginx
