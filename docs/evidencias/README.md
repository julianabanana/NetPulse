# Guía de evidencias visuales — NetPulse v1.0.0

Esta guía documenta el procedimiento seguido para incorporar las capturas **reales** del cliente Odoo/OWL y de la API. Las ocho capturas ya están guardadas en `docs/evidencias/capturas/` y se muestran en el README principal. No utilice imágenes genéricas, capturas de otros commits, tokens inventados ni resultados que no haya observado.

## Organización y nombres obligatorios

Guarde los archivos en `docs/evidencias/capturas/` con estos nombres exactos:

```text
docs/evidencias/
├── README.md
└── capturas/
    ├── 01-login-netpulse.png
    ├── 02-panel-administrador.png
    ├── 03-crear-incidencia.png
    ├── 04-incidencia-creada.png
    ├── 05-panel-tecnico.png
    ├── 06-avance-estado.png
    ├── 07-error-permisos-403.png
    └── 08-incidencia-resuelta.png
```

El README principal contiene las rutas relativas y muestra las ocho imágenes. Si se reemplaza una captura, conserve el mismo nombre para mantener la referencia.

**Estado de las capturas incorporadas:** las ocho imágenes son PNG válidos y se revisó que no mostraran tokens ni contraseñas. En `07-error-permisos-403.png` se redactó la contraseña de demostración visible en la petición; el código 403 y el cuerpo de error son originales. La captura `08-incidencia-resuelta.png` muestra el detalle desde la sesión de administrador; la transición a En proceso con la sesión del técnico está en `06-avance-estado.png`.

## Preparación común

1. Use el commit que se entregará, idealmente la etiqueta `v1.0.0` una vez creada.
2. Desde la raíz del repositorio, prepare una instancia local limpia:

   ```bash
   cp .env.example .env
   docker compose up --build
   ```

3. Confirme en otra terminal que Odoo y PostgreSQL están disponibles:

   ```bash
   docker compose ps
   ```

4. Abra `http://localhost:8069` y entre a **NetPulse → Incidencias → Cliente NetPulse**.
5. Para una base local recién inicializada, el administrador documentado es `admin` / `admin`. No use esa contraseña fuera de la demostración ni la muestre en las capturas.
6. El técnico demo `tecnico@netpulse.local` se crea con la contraseña local definida en `addons/netpulse/demo/demo.xml`, por lo que no hace falta asignarla manualmente. Las capturas 05–08 se tomaron con una segunda cuenta técnica local (`tecnet`) creada para probar la autorización; en un clon limpio puede crear una cuenta equivalente desde el asistente de usuarios del administrador.
7. Use una ventana limpia, con zoom de navegador al 100 % y resolución suficiente para leer los textos. Recorte únicamente información irrelevante, sin ocultar pasos o estados esenciales.
8. Antes de cada captura compruebe que no se vean contraseñas, tokens JWT, encabezados `Authorization`, cookies, secretos de `.env`, datos personales ni credenciales reales de GNS3.

## 01 — `01-login-netpulse.png`

- **Objetivo:** evidenciar el formulario de autenticación del cliente OWL.
- **Usuario/rol:** cualquier usuario NetPulse; capture el formulario antes de autenticarse.
- **Historia:** HU-01 — Iniciar sesión.
- **Sección del README:** «HU-01 — Autenticación y acceso por rol».

**Pasos:**

1. Cierre la sesión del cliente NetPulse si ya había ingresado.
2. Abra **NetPulse → Incidencias → Cliente NetPulse**.
3. Deje visible el formulario **Iniciar sesión**, con los campos de usuario y contraseña y el botón **Ingresar**.
4. No escriba una contraseña visible antes de capturar.

**Debe quedar visible:** título del formulario, campos de acceso, botón **Ingresar** y contexto NetPulse/Odoo.

**Ocultar:** contraseña, token, cookies y cualquier credencial precargada por el navegador.

## 02 — `02-panel-administrador.png`

- **Objetivo:** mostrar que el administrador autenticado accede al panel y a las funciones de su rol.
- **Usuario/rol:** Administrador.
- **Historia:** HU-01 — Iniciar sesión.
- **Sección del README:** «HU-01 — Autenticación y acceso por rol».

**Pasos:**

1. En **Cliente NetPulse**, inicie sesión como administrador.
2. Espere a que cargue el listado de incidencias.
3. Deje visible el nombre del usuario y el distintivo de rol Administrador.
4. Incluya los botones **Actualizar** y **Nueva incidencia**.

**Debe quedar visible:** usuario autenticado, rol, panel/listado y acciones disponibles para administrador.

**Ocultar:** respuesta del login con `access_token`, encabezados `Authorization`, contraseña y datos personales.

> Si abre DevTools para comprobar técnicamente el login, puede verificar `POST /api/v1/auth/login` y el siguiente `GET /api/v1/incidents`, pero no capture el token ni los encabezados sensibles.

## 03 — `03-crear-incidencia.png`

- **Objetivo:** evidenciar el formulario OWL de creación manual y los datos que se enviarán.
- **Usuario/rol:** Administrador.
- **Historia:** funcionalidad derivada de creación y consulta manual.
- **Sección del README:** «Creación y consulta de incidencias».

**Pasos:**

1. Con la sesión de administrador activa, pulse **Nueva incidencia**.
2. Seleccione uno de los dispositivos demo, por ejemplo `SW2`.
3. Diligencie **Causa raíz** y **Descripción** con datos ficticios claramente identificados como demostración.
4. Deje visibles los campos de administrador **Prioridad** y **Asignar técnico**.
5. Capture antes de pulsar **Crear**, de modo que el formulario y sus valores puedan leerse.

**Debe quedar visible:** dispositivo, causa raíz, descripción, prioridad, técnico y botón **Crear**.

**Ocultar:** credenciales, tokens y cualquier dato sensible ajeno a la demostración.

## 04 — `04-incidencia-creada.png`

- **Objetivo:** demostrar que la creación terminó y que la incidencia puede consultarse desde el cliente.
- **Usuario/rol:** Administrador.
- **Historia:** funcionalidad derivada de creación y consulta manual.
- **Sección del README:** «Creación y consulta de incidencias».

**Pasos:**

1. Continúe desde el formulario anterior y pulse **Crear**.
2. Verifique el aviso **La incidencia se creó correctamente**.
3. Localice la tarjeta creada en el listado y selecciónela.
4. Capture el detalle con el identificador, dispositivo, causa raíz, prioridad, técnico y estado inicial.
5. Si el aviso desaparece antes de capturar, repita el flujo con otra incidencia de demostración; no edite la imagen para añadirlo.

**Debe quedar visible:** incidencia creada, estado Pendiente y correspondencia con los datos del formulario.

**Ocultar:** token JWT, contraseña y datos de otros usuarios que no sean necesarios para la evidencia.

## 05 — `05-panel-tecnico.png`

- **Objetivo:** mostrar el acceso del técnico y la restricción del listado a las incidencias autorizadas.
- **Usuario/rol:** Técnico con una incidencia propia previamente asignada por el administrador.
- **Historia:** HU-08 como soporte de seguridad de HU-09.
- **Sección del README:** «HU-09 / HU-08 — Atención y autorización».

**Pasos:**

1. Como administrador, asigne al técnico de demostración la incidencia que se utilizará en las capturas siguientes.
2. Cierre la sesión del administrador en el cliente NetPulse.
3. Inicie sesión con el técnico cuyo acceso demo ya haya sido habilitado correctamente.
4. Abra el panel y deje visible su nombre, el distintivo de rol Técnico y la incidencia asignada.
5. Si existen otras incidencias ajenas en la instancia, compruebe que no aparecen en este listado.

**Debe quedar visible:** rol Técnico, listado autorizado e incidencia Pendiente que se atenderá.

**Ocultar:** contraseña del técnico, token, información de otros usuarios y credenciales utilizadas durante la preparación.

## 06 — `06-avance-estado.png`

- **Objetivo:** evidenciar la primera transición permitida: Pendiente → En proceso.
- **Usuario/rol:** Técnico propietario de la incidencia.
- **Historia:** HU-09 — Atender y resolver.
- **Sección del README:** «HU-09 / HU-08 — Atención y autorización».

**Pasos:**

1. Desde el panel técnico, seleccione la incidencia propia en estado **Pendiente**.
2. Compruebe que aparece **Iniciar atención** y púlselo una sola vez.
3. Espere la respuesta exitosa y la actualización del detalle.
4. Capture el distintivo **En proceso** y el botón **Resolver incidencia**.

**Debe quedar visible:** identificador de la incidencia, estado En proceso y acción disponible para resolver.

**Ocultar:** respuesta con tokens, encabezados de petición y cualquier credencial.

## 07 — `07-error-permisos-403.png`

- **Objetivo:** demostrar un **HTTP 403 real emitido por el servidor** cuando un técnico autenticado intenta consultar una incidencia ajena.
- **Usuario/rol:** Técnico autenticado; la incidencia objetivo debe pertenecer a otro técnico.
- **Historia:** HU-08 — Ver solo mis incidencias, como control de seguridad de HU-09.
- **Sección del README:** «HU-09 / HU-08 — Atención y autorización».

**Preparación puntual:** cree o utilice una segunda cuenta técnica y una incidencia asignada a esa otra cuenta. Anote únicamente el identificador numérico de la incidencia ajena. Esta preparación sirve para probar la autorización y no sustituye la evidencia de datos demo automáticos.

**Pasos:**

1. Autentique al primer técnico mediante `POST /api/v1/auth/login`. No capture la contraseña ni la respuesta que contiene `access_token`.
2. Guarde el token en la variable de entorno `NETPULSE_TEST_TOKEN` sin escribir su valor en la captura.
3. Guarde el identificador ajeno en `NETPULSE_FOREIGN_INCIDENT_ID`.
4. Desde una terminal limpia, ejecute:

   ```bash
   curl -i \
     -H "Authorization: Bearer ${NETPULSE_TEST_TOKEN}" \
     "http://localhost:8069/api/v1/incidents/${NETPULSE_FOREIGN_INCIDENT_ID}"
   ```

5. Capture la línea de estado **HTTP/1.1 403** —o el código 403 equivalente reportado por el servidor— y el cuerpo controlado del error.
6. Compruebe además que la incidencia no fue modificada. No utilice una respuesta 401: esta prueba exige un usuario autenticado sin permiso.

**Debe quedar visible:** método/ruta o identificador de la petición y respuesta HTTP 403 real.

**Ocultar:** valor del token, contraseña, comandos anteriores que contengan credenciales, cookies y encabezados `Authorization` completos.

> El listado OWL no permite seleccionar una incidencia ajena porque las reglas ya la excluyen. Por eso esta evidencia se obtiene mediante una petición directa. Una alerta genérica en la interfaz, sin el 403 del servidor, no es suficiente para esta captura. La prueba automatizada relacionada es `test_forbidden_incident_detail_returns_403`.

> En la captura incorporada se redactó el valor de la contraseña de demostración visible en la petición; el código 403 y el cuerpo de error son originales.

## 08 — `08-incidencia-resuelta.png`

- **Objetivo:** evidenciar la segunda transición permitida: En proceso → Resuelta.
- **Usuario/rol:** Técnico propietario de la incidencia.
- **Historia:** HU-09 — Atender y resolver.
- **Sección del README:** «HU-09 / HU-08 — Atención y autorización».

**Pasos:**

1. Continúe con la misma incidencia de la captura 06, en estado **En proceso**.
2. Pulse **Resolver incidencia** una sola vez.
3. Espere la actualización del detalle.
4. Capture el estado **Resuelta** y, si está disponible en la vista, la fecha de cierre.
5. No intente saltar directamente de Pendiente a Resuelta: esa transición está prohibida y no es la evidencia solicitada.

**Debe quedar visible:** identificador de la misma incidencia y estado Resuelta.

**Ocultar:** tokens, contraseñas, información personal y datos no relacionados con la demostración.

> La captura incorporada muestra el detalle desde la sesión de administrador; la transición previa a En proceso con la sesión del técnico está en `06-avance-estado.png`.

## Comprobación de archivos

Ejecute desde la raíz del repositorio para verificar las capturas incorporadas:

```bash
find docs/evidencias/capturas -maxdepth 1 -type f -name '*.png' -printf '%f\n' | sort
```

Compruebe que no falte ninguno de los ocho nombres y que ningún archivo esté vacío:

```bash
for name in \
  01-login-netpulse.png \
  02-panel-administrador.png \
  03-crear-incidencia.png \
  04-incidencia-creada.png \
  05-panel-tecnico.png \
  06-avance-estado.png \
  07-error-permisos-403.png \
  08-incidencia-resuelta.png
do
  test -s "docs/evidencias/capturas/${name}" || echo "Falta o está vacía: ${name}"
done
```

Verifique que sean PNG reales y legibles:

```bash
file docs/evidencias/capturas/*.png
```

Finalmente:

1. Abra el README renderizado y compruebe que aparecen las ocho imágenes sin avisos de capturas pendientes.
2. Revise cada imagen ampliada para detectar secretos antes de confirmar cualquier reemplazo.
3. Compruebe que `docs/traceability.md` conserve los resultados visuales observados.
4. Revise los archivos que se incorporarán:

   ```bash
   git status --short README.md docs/traceability.md docs/evidencias \
     .env.example compose.yaml addons/netpulse/demo/demo.xml
   ```
