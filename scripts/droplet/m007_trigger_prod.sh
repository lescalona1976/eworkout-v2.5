#!/bin/bash
# Migración 007 en PRODUCCIÓN (`echronometer`): el trigger de la baja del panel (360_BAJA_TRABAJO_PANEL_20261214.md). Luis dio el sí
# el 14-Dic-2026. Mismo método que m007_trigger_test.sh, con el que se certificó en `echronometer_test` (275/275): el MySQL del
# droplet con ~/.my.cnf (root), por SSH. La clave nunca sale del droplet ni pasa por aquí.
#
#   scripts/droplet/m007_trigger_prod.sh            ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/m007_trigger_prod.sh --apply    crea trg_workout_status_off en echronometer y lo comprueba
#   scripts/droplet/m007_trigger_prod.sh --undo     lo quita (solo ese trigger), si algo fallara
#
# Qué escribe, y nada más: ese trigger. No toca filas. El respaldo son las definiciones de los triggers de `workout`, que se guardan
# en backups/ de esta app antes de escribir: crear un trigger no cambia datos y se deshace con un DROP TRIGGER.
# Se para si: el archivo cambió desde la revisión, la sesión no es root, en `workout` no están justo los 3 de la 003b, el de
# `echronometer_test` no es el certificado o hay transacciones abiertas. Después comprueba que la definición en producción es
# idéntica a la de la base de pruebas. Códigos de salida: 0 bien; 1 no se empezó o no cuadra.
# v2-migrate.sh no se toca: sus listas son las de las 10 migraciones del despliegue del 13-Dic.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ] || [ "$MODE" = "--undo" ]; } || { echo "Uso: m007_trigger_prod.sh [--apply|--undo]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
FILE="$API/migrations/007_workout_status_tombstone.sql"
REVIEWED=19b51292dc868df7ff7d0f57269f90c7d60fe6fef41b0e034b775e2cdcc03ed9
DB=echronometer
TEST=echronometer_test
NAME=trg_workout_status_off
BEFORE="trg_workout_horse_change,trg_workout_tombstone,trg_workout_version"
AFTER="trg_workout_horse_change,trg_workout_status_off,trg_workout_tombstone,trg_workout_version"

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }
read_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --batch --skip-column-names --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'" <<<"$1"
}
on_workout() {
  read_sql "SELECT COALESCE(GROUP_CONCAT(TRIGGER_NAME ORDER BY TRIGGER_NAME), '') FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$1' AND EVENT_OBJECT_TABLE = 'workout'"
}
# La huella de la definición, sin el nombre de la base: la de producción tiene que ser la certificada en pruebas.
body_of() {
  read_sql "SELECT CONCAT_WS(' ', ACTION_TIMING, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, MD5(ACTION_STATEMENT)) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$1' AND TRIGGER_NAME = '$NAME'"
}

# 1. El archivo, la sesión y el estado.
SUM=$(shasum -a 256 "$FILE" | cut -d' ' -f1)
[ "$SUM" = "$REVIEWED" ] || stop "la 007 cambió desde la revisión ($SUM)."
if grep -v -E '^[[:space:]]*--' "$FILE" | grep -q -i -E '^[[:space:]]*USE[[:space:]]|echronometer'; then stop "el archivo nombra una base."; fi
echo "Archivo 007: el revisado."
read -r WHO BASE <<<"$(read_sql "SELECT CONCAT_WS(' ', CURRENT_USER(), DATABASE())")"
[ "$BASE" = "$DB" ] || stop "la sesión no está en $DB."
[ "${WHO%@*}" = root ] || stop "la sesión no es root ($WHO)."
NOW_ON=$(on_workout "$DB")
CERTIFIED=$(body_of "$TEST")
echo "Sesión: $WHO en $BASE. Triggers en workout: $NOW_ON."
echo "Certificado en $TEST: ${CERTIFIED:-no está}."

if [ "$MODE" = "--undo" ]; then
  [ "$NOW_ON" = "$AFTER" ] || stop "no están los 4 esperados; no quito nada a ciegas."
  "${SSH[@]}" "mysql --database=$DB --init-command='SET SESSION lock_wait_timeout = 10'" <<<"DROP TRIGGER $NAME;"
  [ "$(on_workout "$DB")" = "$BEFORE" ] || stop "no quedó como antes."
  echo "Quitado. Quedan: $BEFORE."
  exit 0
fi

[ "$NOW_ON" = "$BEFORE" ] || stop "no están justo los 3 de la 003b."
[ -n "$CERTIFIED" ] || stop "el trigger no está en $TEST, donde se certificó."
OPEN=$(read_sql "SELECT COUNT(*) FROM information_schema.INNODB_TRX WHERE trx_mysql_thread_id <> CONNECTION_ID() AND trx_started < NOW() - INTERVAL 5 SECOND")
echo "Transacciones abiertas hace más de 5 s: $OPEN. Trabajos: $(read_sql "SELECT CONCAT(SUM(status = 1), ' activos, ', SUM(status <> 1), ' dados de baja') FROM workout")."

if [ "$MODE" != "--apply" ]; then
  echo "Ensayo en seco: se guardarían las definiciones de los 3 triggers en backups/ y se crearía $NAME en $DB. Nada se escribió."
  exit 0
fi
[ "$OPEN" = 0 ] || stop "hay transacciones abiertas: esperar un momento y repetir."

# 2. Respaldo: las definiciones de hoy, en esta Mac.
SAVE="backups/triggers_workout_echronometer.backup_$(TZ=America/Costa_Rica date +%Y%m%d)_m007.tsv"
read_sql "SELECT TRIGGER_NAME, ACTION_TIMING, EVENT_MANIPULATION, ACTION_STATEMENT FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DB' AND EVENT_OBJECT_TABLE = 'workout' ORDER BY TRIGGER_NAME" >"$SAVE"
[ "$(wc -l <"$SAVE" | tr -d ' ')" -ge 3 ] || stop "no se guardó el respaldo."
echo "Respaldo: $SAVE."

# 3. Aplicar. Espera como mucho 10 s si la tabla está ocupada.
"${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --init-command='SET SESSION lock_wait_timeout = 10'" <"$FILE"
echo "Aplicado."

# 4. Comprobar: los 4, y la definición idéntica a la certificada.
NOW_ON=$(on_workout "$DB")
[ "$NOW_ON" = "$AFTER" ] || stop "quedaron: $NOW_ON."
[ "$(body_of "$DB")" = "$CERTIFIED" ] || stop "la definición en $DB no es la certificada: revisar y, si hace falta, --undo."
echo "Quedó en $DB: $NOW_ON. Definición idéntica a la certificada en $TEST."
