import './style.css'

interface Incidente {
  id: number;
  titulo: string;
  sector_critico: string;
  vector_ataque: string;
  impacto: number;
  urgencia: number;
  puntaje_riesgo: number;
  nivel_riesgo: string;
  recomendacion: string;
  estado: string;
}

const app = document.querySelector<HTMLDivElement>('#app')!;

const getRiskClass = (nivel: string): string => {
  switch (nivel) {
    case 'CRÍTICO': return 'risk-critico';
    case 'ALTO': return 'risk-alto';
    case 'MEDIO': return 'risk-medio';
    case 'BAJO': return 'risk-bajo';
    default: return '';
  }
};

const getBadgeClass = (nivel: string): string => {
  switch (nivel) {
    case 'CRÍTICO': return 'bg-critico';
    case 'ALTO': return 'bg-alto';
    case 'MEDIO': return 'bg-medio';
    case 'BAJO': return 'bg-bajo';
    default: return 'bg-bajo';
  }
};

const renderApp = () => {
  app.innerHTML = `
    <div class="container">
      <h1>🛡️ SATD - Centro de Operaciones de Emergencia (COE)</h1>
      <p>Sistema de Apoyo a la Toma de Decisiones ante Crisis Cibernética en Bolivia</p>
      
      <div class="form-card">
        <h2>📝 Registrar Nuevo Incidente</h2>
        <form id="incidentForm">
          <label>Título del Incidente:</label>
          <input type="text" id="titulo" required minlength="5" placeholder="Ej: Fallo en subestación norte">
          
          <label>Sector Crítico:</label>
          <select id="sector" required>
            <option value="">Seleccione...</option>
            <option value="Sistema Eléctrico">Sistema Eléctrico</option>
            <option value="Banca en Línea">Banca en Línea</option>
            <option value="Portales del Estado">Portales del Estado</option>
            <option value="Hidrocarburos/SCADA">Hidrocarburos/SCADA</option>
            <option value="Redes Sociales">Redes Sociales / Desinformación</option>
          </select>

          <label>Vector de Ataque:</label>
          <select id="vector" required>
            <option value="">Seleccione...</option>
            <option value="Ransomware">Ransomware</option>
            <option value="DDoS">DDoS</option>
            <option value="Intrusión SCADA">Intrusión SCADA</option>
            <option value="Desinformación">Campaña de Desinformación</option>
          </select>

          <div style="display: flex; gap: 20px;">
            <div style="flex: 1;">
              <label>Impacto (1-5):</label>
              <input type="number" id="impacto" min="1" max="5" required>
            </div>
            <div style="flex: 1;">
              <label>Urgencia (1-5):</label>
              <input type="number" id="urgencia" min="1" max="5" required>
            </div>
          </div>

          <button type="submit">Registrar Incidente</button>
        </form>
      </div>

      <h2>📊 Tablero de Priorización de Riesgos</h2>
      <div id="dashboard">Cargando datos del servidor...</div>
    </div>
  `;

  const form = document.getElementById('incidentForm') as HTMLFormElement;
  form.addEventListener('submit', handleNewIncident);
  loadIncidents();
};

const handleNewIncident = async (e: Event) => {
  e.preventDefault();
  
  const tituloInput = document.getElementById('titulo') as HTMLInputElement;
  const sectorInput = document.getElementById('sector') as HTMLSelectElement;
  const vectorInput = document.getElementById('vector') as HTMLSelectElement;
  const impactoInput = document.getElementById('impacto') as HTMLInputElement;
  const urgenciaInput = document.getElementById('urgencia') as HTMLInputElement;

  const data = {
    titulo: tituloInput.value,
    sector_critico: sectorInput.value,
    vector_ataque: vectorInput.value,
    impacto: parseInt(impactoInput.value),
    urgencia: parseInt(urgenciaInput.value)
  };

  try {
    const response = await fetch('http://localhost:3000/api/incidentes', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    });

    if (response.ok) {
      alert('✅ Incidente registrado y evaluado correctamente.');
      (document.getElementById('incidentForm') as HTMLFormElement).reset();
      loadIncidents();
    } else {
      alert('❌ Error al registrar el incidente.');
    }
  } catch (error) {
    console.error(error);
    alert('⚠️ Error de conexión con el servidor SATD.');
  }
};

const loadIncidents = async () => {
  const dashboard = document.getElementById('dashboard');
  if (!dashboard) return;

  try {
    const response = await fetch('http://localhost:3000/api/incidentes');
    const incidents: Incidente[] = await response.json();

    if (incidents.length === 0) {
      dashboard.innerHTML = '<p>No hay incidentes registrados actualmente.</p>';
      return;
    }

    let html = '';
    incidents.forEach(inc => {
      html += `
        <div class="incident-card ${getRiskClass(inc.nivel_riesgo)}">
          <div class="incident-header">
            <h3>${inc.titulo}</h3>
            <span class="badge ${getBadgeClass(inc.nivel_riesgo)}">${inc.nivel_riesgo} (${inc.puntaje_riesgo})</span>
          </div>
          <p><strong>Sector:</strong> ${inc.sector_critico} | <strong>Vector:</strong> ${inc.vector_ataque}</p>
          <div class="recommendation-box">
            <strong>🤖 Recomendación del Sistema:</strong> ${inc.recomendacion}
          </div>
          
          <div class="decision-form">
            <label>Registrar Decisión del Operador:</label>
            <textarea id="justificacion-${inc.id}" placeholder="Describa la acción tomada..."></textarea>
            <input type="text" id="operador-${inc.id}" placeholder="Nombre del Operador" style="margin-bottom: 5px;">
            <button onclick="registerDecision(${inc.id})">Guardar Decisión</button>
          </div>
        </div>
      `;
    });

    dashboard.innerHTML = html;

  } catch (error) {
    dashboard.innerHTML = '<p style="color: red;">Error al conectar con la API del BackEnd.</p>';
  }
};

(window as any).registerDecision = async (id: number) => {
  const justificacion = (document.getElementById(`justificacion-${id}`) as HTMLTextAreaElement).value;
  const operador = (document.getElementById(`operador-${id}`) as HTMLInputElement).value;

  if (!justificacion || !operador) {
    alert('Debe ingresar su nombre y la justificación de la decisión.');
    return;
  }

  try {
    const response = await fetch('http://localhost:3000/api/decisiones', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        incidente_id: id,
        operador: operador,
        accion_decidida: justificacion
      })
    });

    if (response.ok) {
      alert('✅ Decisión registrada en la bitácora de auditoría.');
      loadIncidents();
    } else {
      alert('❌ Error al guardar la decisión.');
    }
  } catch (error) {
    alert('❌ Error al guardar la decisión.');
  }
};

renderApp();
