#!/bin/bash
# Migración 007 en `echronometer_test`: el trigger de la baja del panel (360_BAJA_TRABAJO_PANEL_20261214.md). Mismo método que
# m003b_triggers_test.sh: el MySQL del droplet con ~/.my.cnf (root), por SSH. La clave nunca sale del droplet ni pasa por aquí.
#
#   scripts/droplet/m007_trigger_test.sh            ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/m007_trigger_test.sh --apply    crea trg_workout_status_off en echronometer_test y lo comprueba
#
# Qué escribe, y nada más: ese trigger, en `echronometer_test`. La base va siempre explícita; producción no se toca.
# Se para si: en workout no están justo los 3 de la 003b, el trigger ya existe, el archivo cambió desde que se revisó o nombra
# otra base. Para volver atrás: DROP TRIGGER trg_workout_status_off, en echronometer_test.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ]; } || { echo "Uso: m007_trigger_test.sh [--apply]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
FILE="$API/migrations/007_workout_status_tombstone.sql"
# La 007 revisada el 14-Dic. Si el archivo cambia, se revisa de nuevo y se actualiza esta suma.
REVIEWED=19b51292dc868df7ff7d0f57269f90c7d60fe6fef41b0e034b775e2cdcc03ed9
DB=echronometer_test
BEFORE="trg_workout_horse_change,trg_workout_tombstone,trg_workout_version"
AFTER="trg_workout_horse_change,trg_workout_status_off,trg_workout_tombstone,trg_workout_version"

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }

# Una consulta de solo lectura. MySQL rechaza cualquier escritura en esa sesión.
read_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --batch --skip-column-names --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'" <<<"$1"
}
# Los triggers de `workout` en una base, en orden.
on_workout() {
  read_sql "SELECT COALESCE(GROUP_CONCAT(TRIGGER_NAME ORDER BY TRIGGER_NAME), '') FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$1' AND EVENT_OBJECT_TABLE = 'workout'"
}

# 1. El archivo: el mismo que se revisó, y sin otra base.
SUM=$(shasum -a 256 "$FILE" | cut -d' ' -f1)
[ "$SUM" = "$REVIEWED" ] || stop "la 007 cambió desde la revisión ($SUM)."
if grep -v -E '^[[:space:]]*--' "$FILE" | grep -q -i -E '^[[:space:]]*USE[[:space:]]|echronometer'; then stop "el archivo nombra una base."; fi
echo "Archivo 007: el revisado ($SUM)."

# 2. El estado: quién es la sesión, la base y los triggers que ya hay.
read -r WHO BASE <<<"$(read_sql "SELECT CONCAT_WS(' ', CURRENT_USER(), DATABASE())")"
NOW_ON=$(on_workout "$DB")
PROD_BEFORE=$(on_workout echronometer)
echo "Sesión: $WHO en $BASE. Triggers en workout: $NOW_ON."
[ "$BASE" = "$DB" ] || stop "la sesión no está en $DB."
[ "${WHO%@*}" = root ] || stop "la sesión no es root ($WHO)."
[ "$NOW_ON" = "$BEFORE" ] || stop "no están justo los 3 de la 003b."

if [ "$MODE" != "--apply" ]; then
  echo "Ensayo en seco: se crearía trg_workout_status_off en $DB. Nada se escribió."
  exit 0
fi

# 3. Aplicar: el archivo revisado, en la base explícita. Espera como mucho 10 s si la tabla está ocupada.
"${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --init-command='SET SESSION lock_wait_timeout = 10'" <"$FILE"
echo "Aplicado."

# 4. Comprobar: los 4, y producción como estaba.
NOW_ON=$(on_workout "$DB")
[ "$NOW_ON" = "$AFTER" ] || stop "quedaron: $NOW_ON."
[ "$(on_workout echronometer)" = "$PROD_BEFORE" ] || stop "los triggers de producción cambiaron durante la corrida."
echo "Quedó en $DB: $NOW_ON. Producción, sin cambios: $PROD_BEFORE."
