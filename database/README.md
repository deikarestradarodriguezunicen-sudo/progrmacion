# Base de Datos MySQL — SATD

Esta carpeta contiene los scripts de base de datos para el **Sistema de Apoyo a la Toma de Decisiones (SATD)** en MySQL 8.

## Archivos incluidos

- `setup_user.sql`: Crea la base de datos `satd_db` y el usuario dedicado `satd_app` (sin usar `root` desde la aplicación).
- `schema.sql`: Crea las 6 tablas requeridas (`roles`, `usuarios`, `activos_criticos`, `incidentes`, `decisiones`, `bitacora`) con claves primarias, claves foráneas, restricciones `CHECK` e índices.
- `seed.sql`: Inserta datos de prueba (3 roles, 4 usuarios con contraseñas cifradas con `bcrypt`, 8 activos críticos, 12 incidentes de los 5 tipos de ataque, 5 decisiones y 10 registros de bitácora).

## Modelo Entidad–Relación

```mermaid
erDiagram
    roles ||--o{ usuarios : "asigna"
    usuarios ||--o{ incidentes : "reporta"
    activos_criticos ||--o{ incidentes : "sufre"
    incidentes ||--o{ decisiones : "genera"
    usuarios ||--o{ decisiones : "toma"
    usuarios ||--o{ bitacora : "registra"
    incidentes ||--o{ bitacora : "referencia"
```

## Ejecución en Ubuntu con MySQL Server 8

1. **Crear la base de datos y el usuario de aplicación** (una sola vez como administrador):
   ```bash
   sudo mysql < database/setup_user.sql
   ```

2. **Crear las tablas** usando el usuario dedicado `satd_app` (NO `root`):
   ```bash
   mysql -u satd_app -p satd_db < database/schema.sql
   ```

3. **Cargar los datos de prueba**:
   ```bash
   mysql -u satd_app -p satd_db < database/seed.sql
   ```

4. **Verificar tablas y registros**:
   ```bash
   mysql -u satd_app -p satd_db -e "SHOW TABLES; SELECT tipo_ataque, COUNT(*) AS total FROM incidentes GROUP BY tipo_ataque;"
   ```

## Credenciales de prueba (`seed.sql`)

Las contraseñas están almacenadas únicamente como hashes `bcrypt` (`$2b$10$...`):

| Usuario | Correo | Contraseña | Rol |
| :--- | :--- | :--- | :--- |
| `admin` | `admin@satd.gob.bo` | `Admin@2026!` | Administrador |
| `cmendoza` | `c.mendoza@satd.gob.bo` | `Analista@2026!` | Analista de Ciberseguridad |
| `lrojas` | `l.rojas@satd.gob.bo` | `Analista2@2026!` | Analista de Ciberseguridad |
| `vsalazar` | `v.salazar@satd.gob.bo` | `Comandante@2026!` | Comandante de Crisis |

## Configuración sugerida en `BackEnd/.env`

```env
DB_HOST=127.0.0.1
DB_PORT=3306
DB_USER=satd_app
DB_PASSWORD=Satd_B0livia#2026
DB_NAME=satd_db
```
