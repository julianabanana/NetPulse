# Trazabilidad de historias de usuario

Este documento amplía la tabla del [README principal](../README.md#historias-del-flujo-principal-y-trazabilidad). Los resultados distinguen pruebas unitarias, integración HTTP y verificación visual; ninguna categoría sustituye a otra.

## Correspondencia con el story map original

La fuente de los identificadores es `Prototipo 1 - Proyecto IngeSoft II.pdf`, secciones 1.3 y 1.4.

- **HU-01** es «Iniciar sesión».
- **HU-02** es «Gestionar usuarios y roles»; no corresponde a creación de incidencias.
- **HU-03** es «Ver la topología y el estado de la red»; no corresponde a atención de incidencias.
- **HU-04** trata la creación **automática** de incidencias ante una caída.
- **HU-08** trata la consulta restringida de incidencias propias.
- **HU-09** trata el avance de Pendiente a En proceso y Resuelta.

La creación manual desde OWL se documenta como «historia derivada» del MVP, sin reutilizar HU-02 ni atribuirle una correspondencia que no existe en el story map. Su prueba representativa es `test_create_incident_returns_201`; la creación automática de HU-04 se cubre con `test_critical_down_creates_one_incident` en `addons/netpulse/tests/test_incident.py`.

## Tres entradas del flujo documentado

| Historia | Criterio y recorrido técnico | Pruebas automatizadas existentes | Resultado verificado |
|---|---|---|---|
| **HU-01 — Iniciar sesión** | Desde OWL, el usuario envía credenciales a `POST /api/v1/auth/login`. El controlador valida el usuario de Odoo y emite un JWT; las rutas protegidas lo exigen. Credenciales inválidas o token ausente producen 401. | **Representativa HTTP:** `test_login_returns_signed_bearer_token`. **Complementarias:** `test_login_with_invalid_password_returns_401`, `test_list_incidents_without_token_returns_401`, `test_issued_token_contains_valid_user_identity`, `test_tampered_signature_is_rejected`. | **Verificado manualmente en la instancia local:** las capturas 01 y 02 muestran el formulario y el panel del administrador; el login directo y el listado autenticado respondieron 200. `test_issued_token_contains_valid_user_identity` y `test_tampered_signature_is_rejected` pasaron en la suite unitaria local (21/21). La suite completa aprobó. |
| **Historia derivada — Crear y consultar incidencias manualmente** | Como administrador autenticado, selecciona un dispositivo en OWL y envía causa raíz, descripción, prioridad y técnico. `POST /api/v1/incidents` pasa por `IncidentApplicationService` y `OdooIncidentRepository`; el listado se consulta con `GET /api/v1/incidents`. | **Representativa HTTP:** `test_create_incident_returns_201`. **Complementarias:** `test_list_incidents_with_token_returns_200`, `test_invalid_incident_payload_returns_400`, `test_missing_incident_returns_404`, `test_technician_creation_forces_safe_defaults_and_self_assignment`. | **Verificado manualmente en la instancia local:** las capturas 03 y 04 muestran la creación de `INC-0005` sobre `SW2` y su aparición en el listado y en el detalle. La API devolvió las incidencias creadas al consultarlas. La suite completa aprobó. La prueba de listado comprueba HTTP 200 y la clave `items`; no demuestra por sí sola que una incidencia recién creada aparezca después en ese listado, por eso se contrastó con las capturas. |
| **HU-09 — Atender y resolver**, con **HU-08** como seguridad complementaria | El técnico abre una incidencia propia y ejecuta `PATCH /api/v1/incidents/{id}/state` para avanzar Pendiente → En proceso → Resuelta. La consulta directa de una incidencia ajena mediante `GET /api/v1/incidents/{id}` debe devolver 403 y no alterar datos. | **Representativa HTTP:** `test_technician_can_advance_own_incident`. **403:** `test_forbidden_incident_detail_returns_403`. **Reglas complementarias:** `test_invalid_transition_cannot_skip_in_progress`, `test_invalid_transition_does_not_update_repository`, `test_pending_can_transition_to_in_progress`, `test_in_progress_can_transition_to_resolved`. | **Verificado manualmente en la instancia local:** las capturas 05–08 muestran el listado restringido del técnico, el avance de `INC-0005` a En proceso, el HTTP 403 real ante una incidencia ajena y el estado final Resuelta. Las reglas unitarias de transición y la suite completa aprobaron. |

> La captura 08 muestra `INC-0005` en estado Resuelta desde la sesión de administrador; la transición a En proceso con la sesión del técnico se documenta en la captura 06. En la captura 07 se redactó la contraseña de demostración visible en la petición; el código 403 y el cuerpo de error son originales.

> El nombre `test_invalid_transition`, citado anteriormente en este documento, no existe. Se sustituyó por los nombres reales `test_invalid_transition_cannot_skip_in_progress` y `test_invalid_transition_does_not_update_repository`.

## Ubicación de componentes y pruebas

| Capa | Ubicación |
|---|---|
| Plantilla OWL | `addons/netpulse/static/src/xml/netpulse_client.xml` |
| Componente OWL | `addons/netpulse/static/src/js/netpulse_client.js` |
| Cliente HTTP | `addons/netpulse/static/src/js/api_client.js` |
| Controladores API | `addons/netpulse/controllers/api.py` |
| Caso de uso de incidencias | `addons/netpulse_core/application/incident_service.py` |
| Reglas de dominio | `addons/netpulse_core/domain/incident_rules.py` |
| Repositorio Odoo | `addons/netpulse/services/odoo_incident_repository.py` |
| Seguridad | `addons/netpulse/security/security.xml` y `addons/netpulse/security/ir.model.access.csv` |
| API e integración HTTP | `addons/netpulse/tests/test_api.py` |
| ORM e incidencias | `addons/netpulse/tests/test_incident.py` |
| Reglas de dominio | `addons/netpulse/tests/unit/test_incident_rules.py` |
| Casos de uso con dobles | `addons/netpulse/tests/unit/test_incident_service.py` |
| JWT | `addons/netpulse/tests/unit/test_jwt_service.py` |
| Cliente JavaScript | `addons/netpulse/tests/client/api_client.test.js` |
| Estado de presentación | `addons/netpulse/tests/client/presentation_state.test.js` |

## Resultados de ejecución local

| Comando o alcance | Resultado |
|---|---|
| `npm run test:client` | **5/5 aprobadas** (verificado en este entorno). Las pruebas usan dobles/servidor simulado y no constituyen E2E de navegador. |
| `PYTHONPATH=addons python3 -m unittest discover -s addons/netpulse/tests/unit -p 'test_*.py'` | **21/21 aprobadas** (verificado en este entorno). |
| Pruebas `HttpCase` y ORM de Odoo | **Aprobadas** en la ejecución local de `sudo bash scripts/test_all.sh` (permisos de Docker). El workflow de CI las ejecuta en cada push a `main`, en cada pull request y de forma manual. |
| `docker compose up --build` desde clon limpio | **Aprobado:** el arranque desde un clon limpio con `cp .env.example .env && docker compose up --build` levantó PostgreSQL y Odoo; `GET /web/login` y `POST /api/v1/auth/login` respondieron 200. Las capturas 01–08 se tomaron sobre la instancia local ya inicializada. |
| Flujo visual en OWL y captura del 403 real | **Verificado manualmente y documentado** en las capturas 01–08; consulte `docs/evidencias/README.md`. |

La prueba de fuego desde un clon limpio ya se ejecutó correctamente. Antes de crear la etiqueta `v1.0.0`, confirme el resultado del workflow de CI sobre el commit integrado.
