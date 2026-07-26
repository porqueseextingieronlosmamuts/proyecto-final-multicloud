-- Ejecutar en la VM de base de datos (Oracle VM2), conectado como root a MySQL local.
-- mysql -u root -p < schema.sql

CREATE DATABASE IF NOT EXISTS multicloud CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE multicloud;

CREATE TABLE IF NOT EXISTS items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    creado_en TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO items (nombre) VALUES ('item de prueba 1'), ('item de prueba 2');

-- Usuario de aplicación con privilegios mínimos (no uses root desde el backend)
CREATE USER IF NOT EXISTS 'app_user'@'%' IDENTIFIED BY 'CAMBIA_ESTA_CLAVE';
GRANT SELECT, INSERT, UPDATE, DELETE ON multicloud.* TO 'app_user'@'%';
FLUSH PRIVILEGES;

-- Nota: MySQL debe escuchar en 0.0.0.0 (bind-address) para que el proxy Nginx local
-- (127.0.0.1:3306 -> stream en 6033) pueda alcanzarlo, pero el firewall del SO y de
-- Oracle Cloud son los que realmente impiden el acceso externo directo al 3306.
