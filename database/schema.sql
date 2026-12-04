USE satd_bolivia;

CREATE TABLE IF NOT EXISTS incidentes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titulo VARCHAR(255) NOT NULL,
    sector_critico ENUM('Sistema Eléctrico', 'Banca en Línea', 'Portales del Estado', 'Hidrocarburos/SCADA', 'Redes Sociales') NOT NULL,
    vector_ataque ENUM('Ransomware', 'DDoS', 'Intrusión SCADA', 'Desinformación') NOT NULL,
    impacto INT NOT NULL CHECK (impacto BETWEEN 1 AND 5),
    urgencia INT NOT NULL CHECK (urgencia BETWEEN 1 AND 5),
    puntaje_riesgo INT NOT NULL,
    nivel_riesgo ENUM('CRÍTICO', 'ALTO', 'MEDIO', 'BAJO') NOT NULL,
    recomendacion TEXT NOT NULL,
    estado ENUM('ABIERTO', 'EN_MITIGACION', 'CONTROLADO') DEFAULT 'ABIERTO',
    fecha_registro TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS decisiones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    incidente_id INT NOT NULL,
    operador VARCHAR(100) NOT NULL,
    accion_decidida TEXT NOT NULL,
    justificacion TEXT,
    fecha_decision TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (incidente_id) REFERENCES incidentes(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS bitacora_auditoria (
    id INT AUTO_INCREMENT PRIMARY KEY,
    evento VARCHAR(255) NOT NULL,
    detalle TEXT,
    fecha_evento TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
