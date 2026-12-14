# NetPulse — v1.0.0

Ingeniería de Software II (2016702) · Universidad Nacional de Colombia · Sede Bogotá · 2026-II

[![NetPulse Odoo tests](https://github.com/julianabanana/NetPulse/actions/workflows/odoo-tests.yml/badge.svg)](https://github.com/julianabanana/NetPulse/actions/workflows/odoo-tests.yml)
![Versión](https://img.shields.io/badge/versi%C3%B3n-1.0.0-blue)
![Odoo 17](https://img.shields.io/badge/Odoo-17-714B67)
![PostgreSQL 15](https://img.shields.io/badge/PostgreSQL-15-336791)
![Python](https://img.shields.io/badge/Python-3.12-3776AB)
![JavaScript](https://img.shields.io/badge/JavaScript-OWL-F7DF1E?logo=javascript&logoColor=black)

NetPulse conecta el monitoreo de redes realizado con **GNS3** y la gestión de incidencias de **Odoo 17**. Cuando un dispositivo crítico cae, el sistema puede crear automáticamente una incidencia con prioridad alta y causa raíz. El administrador distribuye el trabajo y el técnico atiende sus incidencias mediante el flujo **Pendiente → En proceso → Resuelta**.

**Integrantes:** Juliana Parra Caro · Manuel Federico Castro Suarez · Fabian David Mora Martinez · Andres Felipe Arias Gonzalez.

## Enlaces

- [Repositorio](https://github.com/julianabanana/NetPulse).
- [Wireframes en Figma, solo lectura](https://www.figma.com/design/Z7XpwDRNMefjx80Mwmpafs/Wireframe-NetPulse?node-id=0-1&t=L85pH1zrQ5Nr9IPm-1).
- [Especificación OpenAPI](docs/openapi.yaml).
- [Tablero GitHub Projects](https://github.com/users/Fmoram/projects/2).
- [Trazabilidad detallada](docs/traceability.md).
- [Guía de evidencias visuales](docs/evidencias/README.md).
- [Plantilla histórica de evidencia de depuración](docs/debugging-evidence.md).

## Tecnologías

- **Odoo 17 Community:** modelos, ORM, vistas, reglas de acceso y cliente OWL/XML.
- **Python:** dominio, casos de uso, adaptadores y API HTTP.
- **JavaScript:** cliente OWL y cliente HTTP de la API.
- **JWT HS256:** autenticación de las rutas `/api/v1/*`, con expiración de 30 minutos.
- **PostgreSQL 15:** persistencia.
- **Docker Compose:** backend Odoo y base de datos.
- **GNS3:** monitoreo externo mediante su API REST; la simulación local permite demostrar la caída sin una topología activa.

## Funcionalidades principales

| Rol | Funcionalidades implementadas |
|---|---|
| **Administrador** | Iniciar sesión; consultar dispositivos e incidencias; crear incidencias; asignar técnicos; cambiar prioridad; simular caídas y recuperaciones; sincronizar con GNS3; crear usuarios Administrador o Técnico. |
| **Técnico** | Iniciar sesión; consultar dispositivos y las incidencias autorizadas; crear incidencias con valores seguros y autoasignación; iniciar la atención y resolver sus incidencias. No puede asignar técnicos, cambiar prioridad ni consultar incidencias ajenas. |

La autorización se valida en el servidor con grupos, reglas de registro y validaciones del modelo. Las peticiones sin autenticación reciben **401** y las operaciones no permitidas para un usuario autenticado reciben **403**.

## Arquitectura de contenedores

El cliente OWL y la API REST corren dentro del contenedor de Odoo. GNS3 es una integración externa y opcional para la demostración local.

```mermaid
flowchart LR
    Cliente["Cliente OWL<br/>Navegador + Odoo Web"]

    subgraph Backend["Backend<br/>Contenedor odoo · netpulse-backend"]
        API["API REST /api/v1<br/>Autenticación JWT"]
        App["Módulo NetPulse<br/>Casos de uso y ORM Odoo 17"]
        Monitor["Adaptador GNS3<br/>Acción programada"]
        API --> App
        Monitor --> App
    end

    DB[("Base de datos<br/>Contenedor db · PostgreSQL 15")]
    Volume[/"Volumen pgdata<br/>Datos persistentes"/]
    OdooData[/"Volumen odoo-data<br/>Datos de Odoo"/]
    GNS3["GNS3 externo<br/>API REST"]

    Cliente -->|"HTTP/JSON · Bearer JWT"| API
    App -->|"SQL"| DB
    DB --- Volume
    Backend --- OdooData
    Monitor -->|"GET /v2/projects/{id}/nodes"| GNS3
```

## Historias del flujo principal y trazabilidad

La tabla usa los identificadores del story map original. La creación manual desde OWL se documenta como una historia derivada del MVP; no corresponde a HU-02, que trata de gestión de usuarios y roles.

| Historia | Funcionalidad y componentes | Prueba automatizada representativa | Resultado en este entorno |
|---|---|---|---|
| **HU-01 — Iniciar sesión** | OWL → `POST /api/v1/auth/login` → validación de credenciales Odoo → JWT con usuario y rol. | `test_login_returns_signed_bearer_token` en `addons/netpulse/tests/test_api.py`. | **Verificado en la instancia local:** el formulario y el panel del administrador cargaron tras autenticarse (capturas 01 y 02); el login directo y el listado autenticado respondieron 200. La prueba unitaria complementaria `test_issued_token_contains_valid_user_identity` pasó y la suite completa aprobó. |
| **Historia derivada — Crear y consultar incidencias manualmente** | Formulario OWL → `POST /api/v1/incidents` → `IncidentApplicationService` → `OdooIncidentRepository`; consulta posterior mediante `GET /api/v1/incidents`. | `test_create_incident_returns_201` en `addons/netpulse/tests/test_api.py`; consulta complementaria: `test_list_incidents_with_token_returns_200`. | **Verificado en la instancia local:** el formulario OWL creó `INC-0005` sobre `SW2` y la incidencia apareció en el listado y en el detalle (capturas 03 y 04); la API devolvió las incidencias creadas al consultarlas. La suite completa aprobó. |
| **HU-09 — Atender y resolver**, con seguridad de **HU-08** | Detalle OWL → `PATCH /api/v1/incidents/{id}/state` → reglas de dominio y ORM; acceso ajeno rechazado con 403. | `test_technician_can_advance_own_incident` y `test_forbidden_incident_detail_returns_403` en `addons/netpulse/tests/test_api.py`. | **Verificado en la instancia local:** el técnico vio únicamente sus incidencias (captura 05), inició la atención de `INC-0005` (captura 06) y la incidencia quedó Resuelta (captura 08); una petición autenticada a una incidencia ajena devolvió 403 (captura 07). Las reglas unitarias de transición y la suite completa aprobaron. |

Las pruebas `HttpCase` cubren la API contra Odoo. La interfaz se verificó manualmente y el recorrido está en las capturas 01–08.

## Evidencias visuales del producto

Las ocho capturas reales del flujo principal están en [`docs/evidencias/capturas/`](docs/evidencias/capturas/) y se tomaron sobre una instancia local de NetPulse. El procedimiento de cada captura está en [`docs/evidencias/README.md`](docs/evidencias/README.md).

### HU-01 — Autenticación y acceso por rol

![Inicio de sesión de NetPulse](docs/evidencias/capturas/01-login-netpulse.png)

*01 — Formulario de inicio de sesión del cliente OWL.*

![Panel del administrador](docs/evidencias/capturas/02-panel-administrador.png)

*02 — Panel del administrador con las incidencias creadas en la instancia local.*

### Creación y consulta de incidencias

![Formulario de creación de incidencia](docs/evidencias/capturas/03-crear-incidencia.png)

*03 — Formulario OWL diligenciado para crear una incidencia sobre `SW2`.*

![Incidencia creada y visible](docs/evidencias/capturas/04-incidencia-creada.png)

*04 — `INC-0005` creada en estado Pendiente y visible en el listado.*

### HU-09 / HU-08 — Atención y autorización

![Panel del técnico](docs/evidencias/capturas/05-panel-tecnico.png)

*05 — Panel del técnico con las incidencias asignadas a su cuenta.*

![Incidencia en proceso](docs/evidencias/capturas/06-avance-estado.png)

*06 — `INC-0005` en estado En proceso con la acción para resolver.*

![Respuesta HTTP 403 por permisos](docs/evidencias/capturas/07-error-permisos-403.png)

*07 — Respuesta HTTP 403 del servidor al consultar una incidencia ajena. La contraseña visible en la petición fue redactada; la respuesta es original.*

![Incidencia resuelta](docs/evidencias/capturas/08-incidencia-resuelta.png)

*08 — `INC-0005` en estado Resuelta.*

## Instalación y ejecución local

### Requisitos

- Docker con el plugin Docker Compose.
- Git.
- Puerto `8069` disponible.

### Prueba de fuego desde un clon limpio

```bash
git clone https://github.com/julianabanana/NetPulse.git
cd NetPulse
cp .env.example .env
docker compose up --build
```

`compose.yaml` y `scripts/docker-entrypoint.sh` están configurados para esperar a PostgreSQL, crear la base `netpulse` si no existe, instalar el módulo con datos demo y levantar Odoo. En arranques posteriores se conserva la base en el volumen `pgdata`.

Las capturas 01–08 se tomaron sobre una instancia local de Docker Compose con la base ya inicializada. La prueba de fuego desde un clon limpio con `cp .env.example .env && docker compose up --build` se ejecutó correctamente: `GET /web/login` y `POST /api/v1/auth/login` respondieron 200. Si el puerto `8069` está ocupado por otra instancia, deténgala o cambie el mapeo de puertos antes de repetir la prueba.

Abra `http://localhost:8069`. En una base local recién inicializada, el administrador documentado es `admin` / `admin`; cambie esa contraseña al terminar la demostración y no la reutilice como credencial real.

Para una ejecución que no sea una demostración local clean-room, genere un secreto propio y edite `.env`:

```bash
openssl rand -hex 32
```

`.env` está ignorado por Git. Para reiniciar la instancia desde cero puede usar el siguiente comando, **que elimina los datos persistentes**:

```bash
docker compose down -v
docker compose up --build
```

Para actualizar el módulo en una base existente:

```bash
docker compose run --rm odoo odoo -d netpulse -u netpulse --stop-after-init
```

## Variables de entorno

Los valores siguientes son ejemplos locales, no credenciales reales. Consulte la plantilla completa en [`.env.example`](.env.example).

| Variable | Obligatoria | Propósito | Ejemplo seguro |
|---|---|---|---|
| `POSTGRES_USER` | Sí | Usuario de PostgreSQL utilizado por Odoo. | `odoo` |
| `POSTGRES_PASSWORD` | Sí | Contraseña local de PostgreSQL. | `cambie_esta_clave` |
| `NETPULSE_JWT_SECRET` | Sí | Clave de firma JWT de al menos 32 bytes. | Valor generado con `openssl rand -hex 32`; no se documenta ni se captura. |
| `NETPULSE_API_BASE_URL` | No | URL base que OWL usa para consumir la API; debe incluir el prefijo `/api/v1`. | `http://localhost:8069/api/v1` |
| `GNS3_URL` | No | Servidor GNS3; puede omitirse si se usa simulación. | `http://host.docker.internal:3080` |
| `GNS3_PROJECT_ID` | No | Identificador del proyecto GNS3. | Vacío para una demostración sin GNS3. |
| `GNS3_USER` | No | Usuario de GNS3, si exige autenticación. | Vacío en la plantilla. |
| `GNS3_PASSWORD` | No | Contraseña de GNS3. | Vacía en la plantilla; no usar una real en capturas. |

## Datos de demostración

La instalación con datos demo define:

| Recurso | Datos |
|---|---|
| Dispositivos críticos activos | `R1`, `SW1`, `SW2`. |
| Dispositivo normal activo | `SW3`. |
| Dispositivo normal desconocido | `R2`. |
| Usuario técnico | `tecnico@netpulse.local` (contraseña local de demostración definida en `demo.xml`). |
| Incidencias iniciales | No se definen incidencias demo; se crean desde OWL o al simular la caída de un dispositivo. |

El usuario técnico demo se crea con la contraseña local definida en `addons/netpulse/demo/demo.xml`; el flujo de dos roles no requiere asignar contraseñas a mano. Cámbiela fuera de la demostración. Las capturas 05–08 se tomaron con una segunda cuenta técnica local (`tecnet`) creada para probar la autorización; en un clon limpio puede crear una cuenta equivalente desde el asistente de usuarios del administrador.

Sin GNS3 puede generar una incidencia automática desde **NetPulse → Dispositivos → SW2 → Simular caída (demo)**. La creación manual se realiza desde **NetPulse → Incidencias → Cliente NetPulse → Nueva incidencia**.

## Cliente OWL y API JWT

El menú **NetPulse → Incidencias → Cliente NetPulse** abre el cliente OWL integrado en Odoo. El cliente consume la API versionada y conserva el JWT solamente en memoria.

Operaciones implementadas:

- `POST /api/v1/auth/login`: autenticación y emisión del token.
- `GET /api/v1/incidents`: listado visible para el usuario.
- `POST /api/v1/incidents`: creación manual.
- `GET /api/v1/incidents/{id}`: detalle autorizado.
- `GET /api/v1/devices`: dispositivos activos para el formulario.
- `GET /api/v1/technicians`: técnicos disponibles para el administrador.
- `PATCH /api/v1/incidents/{id}/assignment`: asignación de técnico.
- `PATCH /api/v1/incidents/{id}/priority`: cambio de prioridad.
- `PATCH /api/v1/incidents/{id}/state`: transición de estado.

Las rutas protegidas exigen `Authorization: Bearer <token>`. Un **401** indica falta de autenticación o token inválido; un **403** indica que el usuario autenticado no tiene permiso.

## Ejecución de pruebas

### Pruebas del cliente JavaScript

Requiere Node.js 20:

```bash
npm run test:client
```

**Resultado local verificado:** 5 pruebas ejecutadas, 5 aprobadas.

### Pruebas unitarias puras de dominio, aplicación y JWT

```bash
PYTHONPATH=addons python3 -m unittest discover \
  -s addons/netpulse/tests/unit -p 'test_*.py'
```

**Resultado local verificado:** 21 pruebas ejecutadas, 21 aprobadas.

### Cobertura de dominio y aplicación

```bash
python3 -m pip install coverage==7.6.1
PYTHONPATH=addons python3 -m coverage run \
  --source=netpulse_core.domain,netpulse_core.application \
  -m unittest discover -s addons/netpulse/tests/unit -p 'test_*.py'
python3 -m coverage report --fail-under=70
python3 -m coverage html -d addons/netpulse/coverage_html
```

El script `test_all.sh` exige una cobertura mínima de 70 %; la ejecución local aprobó.

### Pruebas ORM e integración HTTP de Odoo

Requiere Docker, PostgreSQL de Compose y el archivo `.env`:

```bash
docker compose up -d db
docker compose run --rm odoo \
  odoo --database=netpulse_test --db-filter='^netpulse_test$' \
  --init=netpulse --update=netpulse --test-enable \
  --stop-after-init --log-level=test
```

**Resultado:** la suite completa `bash scripts/test_all.sh` aprobó, incluidas las pruebas `HttpCase` y ORM. El workflow de CI ejecuta estas pruebas en cada push a `main`, en cada pull request y de forma manual; cuando pasan, un segundo job construye la imagen de Docker del backend (sin publicarla) para verificar que el `Dockerfile` sigue siendo válido.

### Suite completa

```bash
bash scripts/test_all.sh
```

El script inicia PostgreSQL, ejecuta las pruebas JavaScript, las unidades puras con cobertura y las pruebas ORM/HTTP. La suite completa se ejecutó con `bash scripts/test_all.sh` y aprobó. Si el usuario no pertenece al grupo `docker`, puede ejecutarla con `sudo`.

## Integración con GNS3

- Una acción programada consulta `GET /v2/projects/{id}/nodes` mediante el adaptador `netpulse.gns3.adapter`.
- Cada dispositivo puede asociarse a un nodo mediante su identificador GNS3.
- Si GNS3 no responde, los dispositivos asociados pasan a **Desconocido** y no se crean incidencias falsas por esa desconexión.
- Si Odoo está en la nube y GNS3 en el computador local, puede utilizarse [`scripts/gns3_push_monitor.py`](scripts/gns3_push_monitor.py).
- Para una demostración sin GNS3 se utilizan los botones de simulación disponibles para el administrador.

## Estructura del repositorio

```text
addons/netpulse/             Módulo Odoo: API, modelos, seguridad, OWL, vistas y pruebas
addons/netpulse_core/        Dominio, casos de uso y servicio JWT puros
config/odoo.conf             Configuración de Odoo
docs/evidencias/             Guía y capturas reales del flujo principal
docs/openapi.yaml            Especificación OpenAPI 3
docs/traceability.md         Trazabilidad ampliada de historias y pruebas
postman/                     Colección y entorno sin credenciales locales
scripts/                     Pruebas, monitoreo alterno e inicialización de Odoo
Dockerfile                   Construcción del backend
compose.yaml                 Backend Odoo y PostgreSQL
.env.example                 Plantilla de configuración sin secretos reales
```

## Seguridad y entrega

- `.env`, llaves, keystores y credenciales reales no se versionan.
- Las capturas y videos no muestran tokens, contraseñas ni encabezados `Authorization`.
- Las credenciales de demostración son locales y se cambian fuera de la demostración.
- La insignia de CI corresponde al workflow `odoo-tests.yml` del commit entregado.
- La etiqueta `v1.0.0` se crea después de verificar CI y el arranque limpio.
