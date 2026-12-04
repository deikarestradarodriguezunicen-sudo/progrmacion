-- ============================================================================
-- SATD - Sistema de Apoyo a la Toma de Decisiones (Guerra Cibernética)
-- Script: database/seed.sql
-- Descripción: Datos iniciales de prueba:
--   - 3 roles del Centro de Operaciones de Emergencia
--   - 4 usuarios con contraseñas cifradas mediante bcrypt (costo 10)
--   - 8 activos críticos (energía, banca, telecomunicaciones, hidrocarburos, salud, estado)
--   - 12 incidentes de todos los tipos requeridos (ransomware, DDoS, phishing,
--     intrusión SCADA, desinformación)
--   - 5 decisiones registradas y 10 eventos en bitácora
-- ============================================================================

SET NAMES utf8mb4;
USE satd_db;

-- Limpieza ordenada antes de insertar datos semilla
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE bitacora;
TRUNCATE TABLE decisiones;
TRUNCATE TABLE incidentes;
TRUNCATE TABLE activos_criticos;
TRUNCATE TABLE usuarios;
TRUNCATE TABLE roles;
SET FOREIGN_KEY_CHECKS = 1;

-- ----------------------------------------------------------------------------
-- 1. Roles
-- ----------------------------------------------------------------------------
INSERT INTO roles (id_rol, nombre, descripcion) VALUES
  (1, 'Administrador', 'Gestión integral de usuarios, activos críticos, parámetros del sistema y auditoría.'),
  (2, 'Analista de Ciberseguridad', 'Registro, evaluación de riesgo técnico y seguimiento operativo de incidentes.'),
  (3, 'Comandante de Crisis', 'Toma de decisiones estratégicas, aprobación de acciones críticas y supervisión de bitácora.');

-- ----------------------------------------------------------------------------
-- 2. Usuarios (contraseñas cifradas con bcrypt, nunca en texto plano)
-- Credenciales de prueba:
--   admin      -> Admin@2026!
--   cmendoza   -> Analista@2026!
--   lrojas     -> Analista2@2026!
--   vsalazar   -> Comandante@2026!
-- ----------------------------------------------------------------------------
INSERT INTO usuarios (id_usuario, id_rol, nombre_completo, username, correo, password_hash, activo) VALUES
  (1, 1, 'Carlos Quispe Mamani', 'admin', 'admin@satd.gob.bo', '$2b$10$3B2q52MrOk8d3dKYjlJt1uPEXfOtHhrL76eRejBKvX.skZCJ6MP4O', 1),
  (2, 2, 'Camila Mendoza Torrez', 'cmendoza', 'c.mendoza@satd.gob.bo', '$2b$10$nrimfcPcQGl/liP4YMC53.bQbA94HMhn5yMOvWIfXfQm6uEy61VLa', 1),
  (3, 2, 'Luis Rojas Fernández', 'lrojas', 'l.rojas@satd.gob.bo', '$2b$10$3ms/AnaWfznaeBCerAvd8OMzFvAY87uUkTKlbB1sXzeMakuiwZwY2', 1),
  (4, 3, 'Valeria Salazar Arce', 'vsalazar', 'v.salazar@satd.gob.bo', '$2b$10$YOFlwm03O1fNlZRYaoM2KOcGiSKEcc5sBzOCVBN0YCK8jaOej6u7q', 1);

-- ----------------------------------------------------------------------------
-- 3. Activos Críticos
-- ----------------------------------------------------------------------------
INSERT INTO activos_criticos (id_activo, codigo, nombre, sector, tipo_activo, ubicacion, criticidad, responsable, estado) VALUES
  (1, 'ACT-001', 'Centro Nacional de Despacho de Carga Eléctrica', 'Energía', 'Sistema SCADA / OT', 'La Paz', 'Crítica', 'Ing. Roberto Choque', 'Afectado'),
  (2, 'ACT-002', 'Subestación Eléctrica Altiplano Norte', 'Energía', 'Infraestructura de Transmisión', 'El Alto', 'Alta', 'Ing. Paola Flores', 'Degradado'),
  (3, 'ACT-003', 'Plataforma de Banca en Línea Interbancaria', 'Banca', 'Aplicación Web Financiera', 'Santa Cruz', 'Crítica', 'Lic. Marco Antezana', 'Afectado'),
  (4, 'ACT-004', 'Cámara de Compensación Electrónica (ACH)', 'Banca', 'Core Transaccional', 'La Paz', 'Crítica', 'Lic. Andrea Guzmán', 'Operativo'),
  (5, 'ACT-005', 'Backbone Nacional de Fibra Óptica y DNS', 'Telecomunicaciones', 'Infraestructura de Red', 'Cochabamba', 'Crítica', 'Ing. Diego Paredes', 'Operativo'),
  (6, 'ACT-006', 'Sistema SCADA Planta de Gas Margarita-Huacaya', 'Hidrocarburos', 'Control Industrial SCADA', 'Tarija', 'Crítica', 'Ing. Jorge Villarroel', 'Aislado'),
  (7, 'ACT-007', 'Red Hospitalaria Nacional y Expediente Clínico', 'Salud', 'Base de Datos y Red Clínica', 'La Paz', 'Alta', 'Dra. Sofía Morales', 'Degradado'),
  (8, 'ACT-008', 'Portal Único de Trámites y Comunicación Estatal', 'Estado', 'Portal Web Gubernamental', 'La Paz', 'Alta', 'Ing. Mateo Suárez', 'Afectado');

-- ----------------------------------------------------------------------------
-- 4. Incidentes (12 incidentes de los 5 tipos y distintos niveles de riesgo)
-- ----------------------------------------------------------------------------
INSERT INTO incidentes (
  id_incidente, codigo, titulo, descripcion, tipo_ataque,
  id_activo, id_usuario_reporta, probabilidad, impacto,
  puntaje_riesgo, nivel_riesgo, estado, recomendacion_sistema, fecha_reporte
) VALUES
  (
    1, 'INC-2026-001',
    'Ransomware en servidores de despacho eléctrico',
    'Cifrado activo en estaciones de operación y telemetría del despacho eléctrico regional con interrupción parcial de suministro en tres departamentos.',
    'Ransomware', 1, 2, 5, 5, 25, 'Crítico', 'En mitigación',
    'Aislar red OT/IT afectada de inmediato, activar respaldo inmutable fuera de línea y escalar a autoridad nacional de energía.',
    '2026-12-01 08:15:00'
  ),
  (
    2, 'INC-2026-002',
    'Ataque DDoS masivo contra banca en línea',
    'Tráfico volumétrico distribuido superior a 180 Gbps saturando los balanceadores y dejando inaccesibles los canales digitales bancarios.',
    'DDoS', 3, 2, 5, 4, 20, 'Crítico', 'Abierto',
    'Activar mitigación perimetral y filtrado BGP con proveedores de telecomunicaciones, activar respaldo en centro alterno y comunicar a la población por canales oficiales.',
    '2026-12-01 09:40:00'
  ),
  (
    3, 'INC-2026-003',
    'Intrusión detectada en controlador SCADA de hidrocarburos',
    'Sesiones no autorizadas sobre PLC de válvulas de presión mediante credenciales comprometidas en la red de mantenimiento remoto.',
    'Intrusión SCADA', 6, 3, 4, 5, 20, 'Crítico', 'En análisis',
    'Aislar red industrial de acceso externo, pasar operación a control local manual seguro y escalar a autoridad de hidrocarburos y defensa.',
    '2026-12-01 11:10:00'
  ),
  (
    4, 'INC-2026-004',
    'Campaña de desinformación sobre colapso financiero',
    'Difusión coordinada de cuentas automatizadas anunciando falso corralito bancario para provocar retiros masivos de efectivo.',
    'Desinformación', 3, 3, 4, 4, 16, 'Alto', 'En mitigación',
    'Comunicar a la población mediante vocería oficial unificada junto a ASFI y BCB, y escalar a autoridad para contención de plataformas.',
    '2026-12-01 14:25:00'
  ),
  (
    5, 'INC-2026-005',
    'DDoS sostenido sobre portal único del Estado',
    'Inundación de peticiones HTTP/2 que degrada los servicios de trámites ciudadanos y certificados digitales.',
    'DDoS', 8, 2, 4, 3, 12, 'Alto', 'Abierto',
    'Aplicar limitación de tasa (rate limiting) en WAF, activar respaldo estático informativo y coordinar limpieza de tráfico con ISP.',
    '2026-12-02 07:50:00'
  ),
  (
    6, 'INC-2026-006',
    'Phishing dirigido a operadores de subestación eléctrica',
    'Correos suplantando al área de soporte técnico solicitando credenciales VPN de acceso a la subestación Altiplano Norte.',
    'Phishing', 2, 3, 3, 4, 12, 'Alto', 'En análisis',
    'Revocar sesiones y rotar credenciales de operadores expuestos, bloquear dominios maliciosos y reforzar MFA obligatorio.',
    '2026-12-02 10:05:00'
  ),
  (
    7, 'INC-2026-007',
    'Ransomware en nodo administrativo de red hospitalaria',
    'Ejecución de binario malicioso en servidor de archivos administrativos de hospitales sin afectar equipos médicos de soporte vital.',
    'Ransomware', 7, 2, 3, 5, 15, 'Alto', 'Resuelto',
    'Aislar segmento administrativo afectado, restaurar respaldo verificado de las últimas 24 horas y auditar puntos finales.',
    '2026-12-02 13:30:00'
  ),
  (
    8, 'INC-2026-008',
    'Tráfico anómalo de sondeo en telemetría SCADA secundaria',
    'Escaneo de puertos Modbus/TCP detectado desde subred de contratistas hacia servidores de monitoreo de flujo.',
    'Intrusión SCADA', 6, 3, 2, 4, 8, 'Medio', 'En análisis',
    'Aislar subred de contratistas, revisar reglas de firewall industrial y capturar registros forenses para análisis.',
    '2026-12-02 16:45:00'
  ),
  (
    9, 'INC-2026-009',
    'Campaña de noticias falsas sobre racionamiento eléctrico nacional',
    'Mensajería viral en redes sociales con cronogramas apócrifos de cortes eléctricos prolongados en el eje troncal.',
    'Desinformación', 1, 2, 3, 3, 9, 'Medio', 'Abierto',
    'Comunicar a la población el estado real del sistema eléctrico mediante boletín oficial y desmentido verificado.',
    '2026-12-03 08:20:00'
  ),
  (
    10, 'INC-2026-010',
    'Phishing suplantando mesa de ayuda de telecomunicaciones',
    'Envío masivo de enlaces falsos de renovación de certificados a técnicos de planta externa.',
    'Phishing', 5, 3, 3, 2, 6, 'Medio', 'Resuelto',
    'Bloquear remitentes y URLs en pasarela de correo, alertar al personal técnico y verificar ausencia de inicios de sesión anómalos.',
    '2026-12-03 11:15:00'
  ),
  (
    11, 'INC-2026-011',
    'Intento menor de DDoS contra servidor DNS secundario',
    'Pico breve de consultas DNS UDP reflejadas contenido automáticamente por las listas de control de acceso.',
    'DDoS', 5, 2, 2, 2, 4, 'Bajo', 'Resuelto',
    'Mantener monitoreo continuo y verificar cuotas de respuesta recursiva en nodos DNS.',
    '2026-12-03 15:00:00'
  ),
  (
    12, 'INC-2026-012',
    'Rumores aislados sobre pérdida de historiales médicos',
    'Publicaciones aisladas sin tracción viral afirmando borrado de expedientes clínicos en hospitales públicos.',
    'Desinformación', 7, 3, 1, 3, 3, 'Bajo', 'Resuelto',
    'Monitorear evolución en redes y preparar comunicado preventivo breve si aumenta la difusión.',
    '2026-12-04 06:30:00'
  );

-- ----------------------------------------------------------------------------
-- 5. Decisiones registradas
-- ----------------------------------------------------------------------------
INSERT INTO decisiones (id_decision, id_incidente, id_usuario, accion_recomendada, accion_tomada, justificacion, estado_decision, fecha_decision) VALUES
  (
    1, 1, 4,
    'Aislar red OT/IT afectada de inmediato, activar respaldo inmutable fuera de línea y escalar a autoridad nacional de energía.',
    'Aislar red',
    'Se ordenó la desconexión inmediata de los enlaces IT/OT del Centro Nacional de Despacho para frenar la propagación lateral del ransomware mientras se prepara la restauración limpia.',
    'En ejecución',
    '2026-12-01 08:35:00'
  ),
  (
    2, 3, 4,
    'Aislar red industrial de acceso externo, pasar operación a control local manual seguro y escalar a autoridad de hidrocarburos y defensa.',
    'Escalar a autoridad',
    'Debido al riesgo físico sobre ductos y válvulas de gas, se aisló la planta del acceso remoto y se notificó formalmente al Comité Nacional de Seguridad Crítica.',
    'Aprobada',
    '2026-12-01 11:30:00'
  ),
  (
    3, 4, 4,
    'Comunicar a la población mediante vocería oficial unificada junto a ASFI y BCB, y escalar a autoridad para contención de plataformas.',
    'Comunicar a la población',
    'Se emitió comunicado oficial conjunto desmintiendo el supuesto corralito y aclarando que la indisponibilidad parcial obedece a mitigación técnica.',
    'Completada',
    '2026-12-01 15:00:00'
  ),
  (
    4, 7, 4,
    'Aislar segmento administrativo afectado, restaurar respaldo verificado de las últimas 24 horas y auditar puntos finales.',
    'Activar respaldo',
    'Validada la integridad de la copia fuera de línea del nodo hospitalario, se ejecutó la recuperación completa sin pérdida de expedientes clínicos.',
    'Completada',
    '2026-12-02 15:10:00'
  ),
  (
    5, 10, 2,
    'Bloquear remitentes y URLs en pasarela de correo, alertar al personal técnico y verificar ausencia de inicios de sesión anómalos.',
    'Aislar red',
    'Se bloquearon los dominios de phishing en el perímetro y se forzó el restablecimiento preventivo de dos cuentas que hicieron clic en el enlace.',
    'Completada',
    '2026-12-03 12:00:00'
  );

-- ----------------------------------------------------------------------------
-- 6. Bitácora de auditoría
-- ----------------------------------------------------------------------------
INSERT INTO bitacora (id_bitacora, id_usuario, id_incidente, modulo, accion, detalle, ip_origen, fecha_hora) VALUES
  (1, 1, NULL, 'Autenticación', 'INICIO_SESION', 'Inicio de sesión exitoso del administrador del sistema.', '192.168.1.10', '2026-12-01 08:00:00'),
  (2, 2, 1, 'Incidentes', 'CREAR_INCIDENTE', 'Registro de incidente crítico INC-2026-001 (Ransomware en despacho eléctrico).', '192.168.1.21', '2026-12-01 08:15:00'),
  (3, 4, 1, 'Decisiones', 'REGISTRAR_DECISION', 'Decisión tomada: Aislar red sobre INC-2026-001 por Comandante de Crisis.', '192.168.1.15', '2026-12-01 08:35:00'),
  (4, 2, 2, 'Incidentes', 'CREAR_INCIDENTE', 'Registro de incidente crítico INC-2026-002 (DDoS masivo contra banca en línea).', '192.168.1.21', '2026-12-01 09:40:00'),
  (5, 3, 3, 'Incidentes', 'CREAR_INCIDENTE', 'Registro de incidente crítico INC-2026-003 (Intrusión SCADA en hidrocarburos).', '192.168.1.22', '2026-12-01 11:10:00'),
  (6, 4, 3, 'Decisiones', 'REGISTRAR_DECISION', 'Decisión tomada: Escalar a autoridad sobre INC-2026-003.', '192.168.1.15', '2026-12-01 11:30:00'),
  (7, 1, NULL, 'Activos Críticos', 'ACTUALIZAR_ACTIVO', 'Estado de ACT-006 actualizado a Aislado tras protocolo de contención SCADA.', '192.168.1.10', '2026-12-01 11:35:00'),
  (8, 4, 4, 'Decisiones', 'REGISTRAR_DECISION', 'Decisión tomada: Comunicar a la población sobre campaña de desinformación bancaria INC-2026-004.', '192.168.1.15', '2026-12-01 15:00:00'),
  (9, 4, 7, 'Decisiones', 'REGISTRAR_DECISION', 'Decisión tomada: Activar respaldo en red hospitalaria INC-2026-007.', '192.168.1.15', '2026-12-02 15:10:00'),
  (10, 2, 7, 'Incidentes', 'ACTUALIZAR_ESTADO', 'Incidente INC-2026-007 marcado como Resuelto tras verificación de respaldo.', '192.168.1.21', '2026-12-02 17:45:00');
