-- ============================================================================
-- SATD - Sistema de Apoyo a la Toma de Decisiones (Guerra Cibernética)
-- Script: database/setup_user.sql
-- Propósito: Crear la base de datos y el usuario propio de la aplicación
--            (NO usar root en la aplicación / backend).
-- Ejecutar una sola vez como administrador de MySQL (ej. sudo mysql < database/setup_user.sql)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS satd_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Usuario dedicado para conexiones locales (socket) y TCP dentro de la VM/red
CREATE USER IF NOT EXISTS 'satd_app'@'localhost'
  IDENTIFIED BY 'Satd_B0livia#2026';

CREATE USER IF NOT EXISTS 'satd_app'@'127.0.0.1'
  IDENTIFIED BY 'Satd_B0livia#2026';

-- Permisos restringidos exclusivamente al esquema satd_db
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, ALTER, INDEX, REFERENCES
  ON satd_db.* TO 'satd_app'@'localhost';

GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, DROP, ALTER, INDEX, REFERENCES
  ON satd_db.* TO 'satd_app'@'127.0.0.1';

FLUSH PRIVILEGES;
