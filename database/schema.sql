-- ============================================================================
-- SATD - Sistema de Apoyo a la Toma de Decisiones (Guerra Cibernética)
-- Script: database/schema.sql
-- Motor: MySQL Server 8.0+
-- Descripción: Definición de las 6 tablas principales con PK, FK, índices
--              y restricciones de integridad.
-- ============================================================================

SET NAMES utf8mb4;
USE satd_db;

-- Eliminar tablas en orden inverso a sus dependencias para re-ejecución limpia
DROP TABLE IF EXISTS bitacora;
DROP TABLE IF EXISTS decisiones;
DROP TABLE IF EXISTS incidentes;
DROP TABLE IF EXISTS activos_criticos;
DROP TABLE IF EXISTS usuarios;
DROP TABLE IF EXISTS roles;

-- ----------------------------------------------------------------------------
-- 1. Tabla: roles
-- Define los perfiles de acceso al SATD (Administrador, Analista, Comandante).
-- ----------------------------------------------------------------------------
CREATE TABLE roles (
  id_rol INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nombre VARCHAR(60) NOT NULL UNIQUE,
  descripcion VARCHAR(255) NOT NULL,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Tabla: usuarios
-- Almacena credenciales con hash bcrypt (nunca texto plano) y rol asignado.
-- ----------------------------------------------------------------------------
CREATE TABLE usuarios (
  id_usuario INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_rol INT UNSIGNED NOT NULL,
  nombre_completo VARCHAR(120) NOT NULL,
  username VARCHAR(50) NOT NULL UNIQUE,
  correo VARCHAR(120) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  activo TINYINT(1) NOT NULL DEFAULT 1,
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_usuarios_rol
    FOREIGN KEY (id_rol) REFERENCES roles(id_rol)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. Tabla: activos_criticos
-- Inventario de infraestructuras críticas del Estado y sectores estratégicos.
-- ----------------------------------------------------------------------------
CREATE TABLE activos_criticos (
  id_activo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(20) NOT NULL UNIQUE,
  nombre VARCHAR(150) NOT NULL,
  sector ENUM('Energía', 'Banca', 'Telecomunicaciones', 'Hidrocarburos', 'Salud', 'Estado') NOT NULL,
  tipo_activo VARCHAR(80) NOT NULL,
  ubicacion VARCHAR(120) NOT NULL,
  criticidad ENUM('Baja', 'Media', 'Alta', 'Crítica') NOT NULL DEFAULT 'Alta',
  responsable VARCHAR(120) NOT NULL,
  estado ENUM('Operativo', 'Degradado', 'Afectado', 'Aislado') NOT NULL DEFAULT 'Operativo',
  creado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX idx_activos_sector (sector),
  INDEX idx_activos_estado (estado)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. Tabla: incidentes
-- Registro de incidentes cibernéticos, evaluación de riesgo (Probabilidad x Impacto)
-- y recomendación generada por el sistema.
-- Escala de riesgo:
--   1 - 4   : Bajo
--   5 - 9   : Medio
--   10 - 16 : Alto
--   17 - 25 : Crítico
-- ----------------------------------------------------------------------------
CREATE TABLE incidentes (
  id_incidente INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  codigo VARCHAR(20) NOT NULL UNIQUE,
  titulo VARCHAR(180) NOT NULL,
  descripcion TEXT NOT NULL,
  tipo_ataque ENUM('Ransomware', 'DDoS', 'Phishing', 'Intrusión SCADA', 'Desinformación') NOT NULL,
  id_activo INT UNSIGNED NOT NULL,
  id_usuario_reporta INT UNSIGNED NOT NULL,
  probabilidad TINYINT UNSIGNED NOT NULL,
  impacto TINYINT UNSIGNED NOT NULL,
  puntaje_riesgo TINYINT UNSIGNED NOT NULL,
  nivel_riesgo ENUM('Bajo', 'Medio', 'Alto', 'Crítico') NOT NULL,
  estado ENUM('Abierto', 'En análisis', 'En mitigación', 'Resuelto') NOT NULL DEFAULT 'Abierto',
  recomendacion_sistema TEXT NULL,
  fecha_reporte DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  actualizado_en DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_incidentes_probabilidad CHECK (probabilidad BETWEEN 1 AND 5),
  CONSTRAINT chk_incidentes_impacto CHECK (impacto BETWEEN 1 AND 5),
  CONSTRAINT chk_incidentes_puntaje CHECK (puntaje_riesgo BETWEEN 1 AND 25),
  CONSTRAINT fk_incidentes_activo
    FOREIGN KEY (id_activo) REFERENCES activos_criticos(id_activo)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_incidentes_usuario
    FOREIGN KEY (id_usuario_reporta) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  INDEX idx_incidentes_tipo (tipo_ataque),
  INDEX idx_incidentes_nivel (nivel_riesgo),
  INDEX idx_incidentes_estado (estado),
  INDEX idx_incidentes_fecha (fecha_reporte)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. Tabla: decisiones
-- Constancia formal de las decisiones tomadas por el operador/comandante ante
-- un incidente, comparando la recomendación del sistema con la acción ejecutada.
-- ----------------------------------------------------------------------------
CREATE TABLE decisiones (
  id_decision INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_incidente INT UNSIGNED NOT NULL,
  id_usuario INT UNSIGNED NOT NULL,
  accion_recomendada VARCHAR(255) NOT NULL,
  accion_tomada VARCHAR(150) NOT NULL,
  justificacion TEXT NOT NULL,
  estado_decision ENUM('Aprobada', 'En ejecución', 'Completada') NOT NULL DEFAULT 'Aprobada',
  fecha_decision DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_decisiones_incidente
    FOREIGN KEY (id_incidente) REFERENCES incidentes(id_incidente)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_decisiones_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  INDEX idx_decisiones_incidente (id_incidente),
  INDEX idx_decisiones_fecha (fecha_decision)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. Tabla: bitacora
-- Auditoría de todas las acciones relevantes realizadas por usuarios y decisiones.
-- ----------------------------------------------------------------------------
CREATE TABLE bitacora (
  id_bitacora BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_usuario INT UNSIGNED NULL,
  id_incidente INT UNSIGNED NULL,
  modulo VARCHAR(60) NOT NULL,
  accion VARCHAR(120) NOT NULL,
  detalle TEXT NOT NULL,
  ip_origen VARCHAR(45) NULL,
  fecha_hora DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_bitacora_usuario
    FOREIGN KEY (id_usuario) REFERENCES usuarios(id_usuario)
    ON UPDATE CASCADE
    ON DELETE SET NULL,
  CONSTRAINT fk_bitacora_incidente
    FOREIGN KEY (id_incidente) REFERENCES incidentes(id_incidente)
    ON UPDATE CASCADE
    ON DELETE SET NULL,
  INDEX idx_bitacora_fecha (fecha_hora),
  INDEX idx_bitacora_modulo (modulo)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
