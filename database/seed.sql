USE satd_bolivia;

INSERT INTO incidentes (titulo, sector_critico, vector_ataque, impacto, urgencia, puntaje_riesgo, nivel_riesgo, recomendacion) VALUES
('Ransomware en Subestación Norte', 'Sistema Eléctrico', 'Ransomware', 5, 5, 25, 'CRÍTICO', 'Aislar subestaciones afectadas de la red corporativa, activar respaldo energético manual y restaurar desde copias inmutables.'),
('Ataque DDoS masivo a Banca Nacional', 'Banca en Línea', 'DDoS', 4, 4, 16, 'ALTO', 'Activar mitigación de tráfico perimetral, aplicar rate-limiting y enrutar por centros de limpieza (scrubbing centers).'),
('Intento de intrusión en PLCs de Refinería', 'Hidrocarburos/SCADA', 'Intrusión SCADA', 5, 4, 20, 'CRÍTICO', 'Pasar válvulas y PLCs críticos a control local aislado, desconectar enlaces remotos comprometidos y auditar registros de telemetría.'),
('Campaña de Fake News sobre apagón nacional', 'Redes Sociales', 'Desinformación', 3, 3, 9, 'MEDIO', 'Emitir comunicado oficial verificado del COE y coordinar canales institucionales de desmentido.');

INSERT INTO decisiones (incidente_id, operador, accion_decidida, justificacion) VALUES
(1, 'Cmdt. R. Vargas', 'Activación de protocolo de aislamiento de red zona norte', 'Para evitar propagación lateral del ransomware al sistema nacional.'),
(2, 'Ing. L. Mamani', 'Implementación de reglas de firewall perimetral temporales', 'Mitigación inmediata mientras se contacta al proveedor de scrubbing.');
