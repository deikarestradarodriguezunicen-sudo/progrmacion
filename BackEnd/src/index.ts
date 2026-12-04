import express, { Request, Response } from "express";
import cors from "cors";
import mysql from "mysql2/promise";

const db = mysql.createPool({
  host: "localhost",
  user: "satd_coe_user",
  password: "BoliviaSegura2026!",
  database: "satd_bolivia",
});

const app = express();
const PORT = 3000;

app.use(cors());
app.use(express.json());

const evaluarRiesgoYRecomendacion = (impacto: number, urgencia: number, vector: string) => {
  const puntaje = impacto * urgencia;
  let nivel = "";
  let recomendacion = "";

  if (puntaje >= 20) nivel = "CRÍTICO";
  else if (puntaje >= 12) nivel = "ALTO";
  else if (puntaje >= 6) nivel = "MEDIO";
  else nivel = "BAJO";

  if (vector === "Ransomware") {
    recomendacion = "Aislar subestaciones afectadas de la red corporativa, activar respaldo energético manual y restaurar desde copias inmutables.";
  } else if (vector === "DDoS") {
    recomendacion = "Activar mitigación de tráfico perimetral, aplicar rate-limiting y enrutar por centros de limpieza (scrubbing centers).";
  } else if (vector === "Intrusión SCADA") {
    recomendacion = "Pasar válvulas y PLCs críticos a control local aislado, desconectar enlaces remotos comprometidos y auditar registros de telemetría.";
  } else if (vector === "Desinformación") {
    recomendacion = "Emitir comunicado oficial verificado del COE y coordinar canales institucionales de desmentido.";
  } else {
    recomendacion = "Evaluar manualmente según protocolos estándar del COE.";
  }

  return { puntaje, nivel, recomendacion };
};

app.get("/api/saludo", (_req: Request, res: Response) => {
  res.json({ mensaje: "Servidor SATD activo y listo para operaciones." });
});

app.get("/api/incidentes", async (_req: Request, res: Response) => {
  try {
    const [rows] = await db.query("SELECT * FROM incidentes ORDER BY puntaje_riesgo DESC");
    res.json(rows);
  } catch (error) {
    res.status(500).json({ error: "Error al obtener incidentes" });
  }
});

app.post("/api/incidentes", async (req: Request, res: Response) => {
  const { titulo, sector_critico, vector_ataque, impacto, urgencia } = req.body;

  if (!titulo || !sector_critico || !vector_ataque || !impacto || !urgencia) {
    return res.status(400).json({ error: "Todos los campos son obligatorios" });
  }

  try {
    const { puntaje, nivel, recomendacion } = evaluarRiesgoYRecomendacion(Number(impacto), Number(urgencia), vector_ataque);
    const sql = `INSERT INTO incidentes (titulo, sector_critico, vector_ataque, impacto, urgencia, puntaje_riesgo, nivel_riesgo, recomendacion) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`;
    await db.query(sql, [titulo, sector_critico, vector_ataque, impacto, urgencia, puntaje, nivel, recomendacion]);
    res.status(201).json({ mensaje: "Incidente registrado exitosamente", puntaje, nivel });
  } catch (error) {
    res.status(500).json({ error: "Error al registrar el incidente" });
  }
});

app.post("/api/decisiones", async (req: Request, res: Response) => {
  const { incidente_id, operador, accion_decidida, justificacion } = req.body;

  if (!incidente_id || !operador || !accion_decidida) {
    return res.status(400).json({ error: "Faltan datos obligatorios para la decisión" });
  }

  try {
    const sql = `INSERT INTO decisiones (incidente_id, operador, accion_decidida, justificacion) VALUES (?, ?, ?, ?)`;
    await db.query(sql, [incidente_id, operador, accion_decidida, justificacion || ""]);
    res.status(201).json({ mensaje: "Decisión registrada en auditoría" });
  } catch (error) {
    res.status(500).json({ error: "Error al registrar la decisión" });
  }
});

app.listen(PORT, () => {
  console.log(`🚀 Servidor SATD corriendo en http://localhost:${PORT}`);
});
