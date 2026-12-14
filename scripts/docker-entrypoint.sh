#!/usr/bin/env bash
# Entrypoint de NetPulse: en el primer arranque crea la base "netpulse" e
# instala el modulo con datos de demostracion; en los siguientes solo levanta
# el servidor. Permite que "docker compose up --build" deje el backend
# funcionando con datos de ejemplo desde un clon limpio (prueba de fuego).
#
# La imagen oficial de Odoo traduce las variables HOST/PORT/USER/PASSWORD a los
# parametros de conexion mediante su propio entrypoint. Como aqui lo
# reemplazamos, pasamos esos parametros de forma explicita en cada llamada.
set -euo pipefail

DB_NAME="${NETPULSE_DB_NAME:-netpulse}"
DB_HOST="${HOST:-db}"
DB_PORT="${PORT:-5432}"
DB_USER="${USER:-odoo}"
DB_PASSWORD="${PASSWORD:-odoo}"

export PGPASSWORD="${DB_PASSWORD}"

# Compatibilidad: si se invoca "... odoo <args>" (p. ej. docker compose run odoo
# odoo --database=...), se descarta el "odoo" inicial para no pasarlo como
# argumento posicional sobrante.
if [ "${1:-}" = "odoo" ]; then
    shift
fi

DB_ARGS=(
    --db_host="${DB_HOST}"
    --db_port="${DB_PORT}"
    --db_user="${DB_USER}"
    --db_password="${DB_PASSWORD}"
)

# Si se invoca con un comando que no sea el arranque normal del servidor
# (por ejemplo las pruebas: "odoo --database=netpulse_test --test-enable ..."),
# se delega directamente a Odoo sin la auto-inicializacion de la base de la app.
for arg in "$@"; do
    case "${arg}" in
        --database=*|-d|--test-enable|--stop-after-init|-u|--update=*|-i|--init=*)
            echo "NetPulse: comando personalizado detectado; se omite la auto-inicializacion."
            exec odoo "${DB_ARGS[@]}" "$@"
            ;;
    esac
done

echo "NetPulse: esperando a PostgreSQL en ${DB_HOST}:${DB_PORT}..."
until pg_isready -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" >/dev/null 2>&1; do
    sleep 1
done

# ¿Ya existe la base de la aplicacion?
db_exists="$(psql -h "${DB_HOST}" -p "${DB_PORT}" -U "${DB_USER}" -d postgres \
    -tAc "SELECT 1 FROM pg_database WHERE datname = '${DB_NAME}'" 2>/dev/null || true)"

if [ "${db_exists}" != "1" ]; then
    echo "NetPulse: base '${DB_NAME}' no existe. Inicializando modulo con datos de demostracion..."
    # No se pasa --without-demo: el valor por defecto de Odoo carga los datos
    # demo de los modulos que se instalan (incluido netpulse/demo/demo.xml).
    odoo -d "${DB_NAME}" -i netpulse \
        "${DB_ARGS[@]}" \
        --stop-after-init \
        --log-level=info
    echo "NetPulse: inicializacion completada."
else
    echo "NetPulse: base '${DB_NAME}' ya existe. Se omite la inicializacion."
fi

echo "NetPulse: iniciando servidor Odoo..."
exec odoo "${DB_ARGS[@]}" "$@"
