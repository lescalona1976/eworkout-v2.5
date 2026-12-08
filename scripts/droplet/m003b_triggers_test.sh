#!/bin/bash
# Migración 003b en `echronometer_test`: los 5 triggers de Trabajos (api_v2/04-TRABAJOS.md, sección 7.2). Mismo método que la
# 002b (scripts/droplet/m002b_triggers_test.sh, 8-Dic-2026), que sale de eAuction 2.0
# (`api_eauction_v2/scripts/deploy/v2-m006-gscoreprevious.sh`): el MySQL del droplet se usa con ~/.my.cnf (root), por SSH. La clave
# nunca sale del droplet ni pasa por este script.
#
#   scripts/droplet/m003b_triggers_test.sh            ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/m003b_triggers_test.sh --apply    crea los 5 triggers en echronometer_test y los comprueba
#
# Qué escribe, y nada más: los triggers trg_workout_version, trg_workouttime_touch_insert, trg_workouttime_touch_update,
# trg_workout_tombstone y trg_workout_horse_change, en `echronometer_test`. La base va siempre explícita; producción no se toca.
# Se para si: la 003 no está aplicada, ya existe alguno de estos 5, en workout ya hay triggers, el archivo 003b cambió desde
# que se revisó, o el archivo nombra otra base. Los 2 de velocidad de workouttime (de root, de la 2.3.1) se esperan y no se tocan.
# Para volver atrás, con el sí de Luis: DROP TRIGGER de los 5, en echronometer_test.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ]; } || { echo "Uso: m003b_triggers_test.sh [--apply]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
FILE="$API/migrations/003b_workouts_triggers.sql"
# La 003b revisada por Claude el 8-Dic. Si el archivo cambia, se revisa de nuevo y se actualiza esta suma.
REVIEWED=8369f4b0398e2a4284a68aef3aae6590893509105f00f00e232cc2d41f41c3c6
DB=echronometer_test
NAMES="'trg_workout_version','trg_workouttime_touch_insert','trg_workouttime_touch_update','trg_workout_tombstone','trg_workout_horse_change'"

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }

# Una consulta de solo lectura. MySQL rechaza cualquier escritura en esa sesión.
read_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --batch --skip-column-names --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'" <<<"$1"
}

# 1. El archivo: el mismo que se revisó, y sin otra base.
SUM=$(shasum -a 256 "$FILE" | cut -d' ' -f1)
[ "$SUM" = "$REVIEWED" ] || stop "003b cambió desde la revisión ($SUM)."
grep -q -i -E '^\s*USE\s|echronometer\.|`echronometer`' "$FILE" && stop "el archivo nombra una base."
echo "Archivo 003b: el revisado ($SUM)."

# 2. El estado: quién es la sesión, la base, la 003 aplicada y los triggers que ya hay.
STATE=$(read_sql "SELECT CONCAT_WS(' ',
  CURRENT_USER(), DATABASE(),
  (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = '$DB' AND TABLE_NAME = 'workout' AND COLUMN_NAME IN ('version','updatedAt')),
  (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$DB' AND TABLE_NAME = 'workoutcomment'),
  (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$DB' AND TABLE_NAME = 'sync_tombstone'),
  (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DB' AND EVENT_OBJECT_TABLE = 'workout'),
  (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DB' AND TRIGGER_NAME IN ($NAMES)))")
read -r WHO BASE WV WC TOMB EXIST MINE <<<"$STATE"
echo "Sesión: $WHO en $BASE. 003: workout 2 columnas=$WV, workoutcomment=$WC, sync_tombstone=$TOMB. Triggers en workout: $EXIST (de estos 5: $MINE)."
[ "$BASE" = "$DB" ] || stop "la sesión no está en $DB."
[ "${WHO%@*}" = root ] || stop "la sesión no es root ($WHO)."
[ "$WV" = 2 ] && [ "$WC" = 1 ] && [ "$TOMB" = 1 ] || stop "la 003 no está aplicada."

if [ "$MODE" != "--apply" ]; then
  [ "$EXIST" = 0 ] && [ "$MINE" = 0 ] || stop "ya hay triggers en workout o alguno de estos 5; no se crearían encima."
  echo "Ensayo en seco: se crearían los 5 triggers en $DB. Nada se escribió."
  exit 0
fi

[ "$EXIST" = 0 ] && [ "$MINE" = 0 ] || stop "ya hay triggers en workout o alguno de estos 5."

# 3. Aplicar: el archivo revisado, en la base explícita, sentencia por sentencia (cada CREATE TRIGGER es una sola).
"${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4" <"$FILE"
echo "Aplicado."

# 4. Comprobar: los 5, en su tabla y su momento, y nada más.
read_sql "SELECT CONCAT_WS(' ', TRIGGER_NAME, ACTION_TIMING, EVENT_MANIPULATION, EVENT_OBJECT_TABLE, DEFINER)
  FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DB' AND EVENT_OBJECT_TABLE IN ('workout','workouttime') ORDER BY TRIGGER_NAME"
COUNT=$(read_sql "SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA = '$DB' AND TRIGGER_NAME IN ($NAMES)")
[ "$COUNT" = 5 ] || stop "quedaron $COUNT de 5 triggers."
echo "Los 5 triggers quedaron en $DB."
