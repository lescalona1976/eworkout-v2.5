#!/usr/bin/env bash
# Consulta de SOLO LECTURA a la base de producción de eWorkout (`echronometer`), por SSH al droplet.
# Luis autorizó leer el droplet el 7-Dic-2026. Escribir sigue prohibido sin su sí.
# Copia del candado de eAuction 2.0 (`api_eauction_v2/scripts/prod-read.sh`).
#
# Tres candados, porque la credencial del droplet es root:
#   1. Aquí: una sola sentencia, que empiece por SELECT, SHOW, EXPLAIN, DESCRIBE o WITH, sin «;».
#   2. En MySQL: la sesión se abre READ ONLY; el servidor rechaza cualquier escritura.
#   3. Tope de 30 s por SELECT, para no cargar la base en producción.
#
# Uso: scripts/prod-read.sh "SELECT ..."        (tabla, base echronometer)
#      scripts/prod-read.sh -t "SELECT ..."     (tabla y tiempo de MySQL)
#      scripts/prod-read.sh -r "SELECT ..."     (en bruto, sin cabecera)
#      scripts/prod-read.sh -l "SELECT ..."     (base vieja eWorkout de la v1, que api_echronometer aún lee)
# El host sale de DROPLET_HOST o del .env de api_eauction_v2; no se escribe en este repositorio.
set -euo pipefail

format='--table'
verbose=''
database='echronometer'
while [[ "${1:-}" == -* ]]; do
  case "$1" in
    -t) verbose='-vvv' ;;
    -r) format='--batch --skip-column-names --raw' ;;
    -l) database='eWorkout' ;;
    *) echo "opción desconocida: $1" >&2; exit 2 ;;
  esac
  shift
done
sql="${1:?falta la sentencia}"

reject() { echo "rechazado: $1" >&2; exit 2; }
first=$(printf '%s' "$sql" | sed -E 's/^[[:space:](]+//' | awk '{print toupper($1)}')
case "$first" in SELECT | SHOW | EXPLAIN | DESCRIBE | WITH) ;; *) reject 'solo SELECT, SHOW, EXPLAIN, DESCRIBE o WITH' ;; esac
[[ "$sql" == *';'* ]] && reject 'una sola sentencia, sin «;»'
if printf '%s' "$sql" | grep -qiE 'INTO[[:space:]]+(OUT|DUMP)FILE|FOR[[:space:]]+UPDATE|FOR[[:space:]]+SHARE|LOCK[[:space:]]+IN|GET_LOCK|SLEEP[[:space:]]*\('; then
  reject 'cláusula no permitida'
fi

host="${DROPLET_HOST:-}"
if [[ -z "$host" ]]; then
  host=$(grep -E '^DROPLET_HOST=' "$HOME/Development/APIs/api_eauction_v2/.env" 2>/dev/null | cut -d= -f2- || true)
fi
[[ -n "$host" ]] || reject 'falta DROPLET_HOST (variable o .env de api_eauction_v2)'

printf '%s\n' "$sql" | ssh -o BatchMode=yes -o ControlPath=none "lescalona@${host}" \
  "mysql --database=${database} $format $verbose --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'"
