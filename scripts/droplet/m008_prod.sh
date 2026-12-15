#!/bin/bash
# Migración 008 en PRODUCCIÓN (`echronometer`): la tabla `workout_received`, lo recibido por enlace (04-TRABAJOS 4.7b). Luis dio el
# sí el 14-Dic-2026 («Sí, procede»). Mismo método que la 007: el MySQL del droplet con ~/.my.cnf (root), por SSH. La clave nunca
# sale del droplet ni pasa por aquí. Certificada antes en `echronometer_test` (check-008 6/6, workouts 305/305, more 87/87).
#
#   scripts/droplet/m008_prod.sh            ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/m008_prod.sh --apply    crea workout_received en echronometer y lo comprueba
#   scripts/droplet/m008_prod.sh --undo     la quita, solo si está vacía (antes de publicar el API que la usa)
#
# Qué escribe, y nada más: una tabla nueva y vacía. No toca filas ni tablas existentes; se deshace con un DROP de esa tabla.
# Se para si: el archivo cambió desde la revisión, nombra una base, la sesión no es root, la tabla ya existe, en `echronometer_test`
# no está la certificada o hay transacciones abiertas. Después comprueba que su forma (columnas e índices) es idéntica a la de la
# base de pruebas. Códigos de salida: 0 bien; 1 no se empezó o no cuadra.
# Va ANTES de publicar el API con 4.7b: deleteWorkout y el borrado de cuenta usan la tabla.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ] || [ "$MODE" = "--undo" ]; } || { echo "Uso: m008_prod.sh [--apply|--undo]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
FILE="$API/migrations/008_workout_received.sql"
REVIEWED=46b3e6d88fc27d821c2926d200e200e85919b59d2a6518fa7a83f4ba47f4e5b8
DB=echronometer
TEST=echronometer_test
TABLE=workout_received

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }
read_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --batch --skip-column-names --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'" <<<"$1"
}
exists() { read_sql "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$1' AND TABLE_NAME = '$TABLE'"; }
# La forma de la tabla, sin el nombre de la base: columnas (tipo, nulos, colación, valor por omisión, extra) e índices.
shape() {
  read_sql "SELECT MD5(CONCAT(
    (SELECT GROUP_CONCAT(CONCAT_WS(':', COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, IFNULL(COLLATION_NAME, '-'), IFNULL(COLUMN_DEFAULT, '-'), EXTRA) ORDER BY ORDINAL_POSITION)
       FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = '$1' AND TABLE_NAME = '$TABLE'), '|',
    (SELECT GROUP_CONCAT(CONCAT_WS(':', INDEX_NAME, SEQ_IN_INDEX, COLUMN_NAME, NON_UNIQUE) ORDER BY INDEX_NAME, SEQ_IN_INDEX)
       FROM information_schema.STATISTICS WHERE TABLE_SCHEMA = '$1' AND TABLE_NAME = '$TABLE')))"
}

# 1. El archivo, la sesión y el estado.
SUM=$(shasum -a 256 "$FILE" | cut -d' ' -f1)
[ "$SUM" = "$REVIEWED" ] || stop "la 008 cambió desde la revisión ($SUM)."
if grep -v -E '^[[:space:]]*--' "$FILE" | grep -q -i -E '^[[:space:]]*USE[[:space:]]|echronometer'; then stop "el archivo nombra una base."; fi
echo "Archivo 008: el revisado."
read -r WHO BASE <<<"$(read_sql "SELECT CONCAT_WS(' ', CURRENT_USER(), DATABASE())")"
[ "$BASE" = "$DB" ] || stop "la sesión no está en $DB."
[ "${WHO%@*}" = root ] || stop "la sesión no es root ($WHO)."
NOW=$(exists "$DB")
echo "Sesión: $WHO en $BASE. ¿Existe $TABLE en $DB?: $NOW."

if [ "$MODE" = "--undo" ]; then
  [ "$NOW" = 1 ] || stop "la tabla no existe; nada que quitar."
  ROWS=$(read_sql "SELECT COUNT(*) FROM $TABLE")
  [ "$ROWS" = 0 ] || stop "la tabla tiene $ROWS filas: no se borra lo recibido de nadie."
  "${SSH[@]}" "mysql --database=$DB --init-command='SET SESSION lock_wait_timeout = 10'" <<<"DROP TABLE $TABLE;"
  [ "$(exists "$DB")" = 0 ] || stop "la tabla sigue ahí."
  echo "Quitada. $DB quedó como antes."
  exit 0
fi

[ "$NOW" = 0 ] || stop "la tabla ya existe en $DB."
[ "$(exists "$TEST")" = 1 ] || stop "la tabla no está en $TEST, donde se certificó."
CERTIFIED=$(shape "$TEST")
echo "Forma certificada en $TEST: $CERTIFIED."
# La tabla con la que se une: `shareworkout.id` e `idWorkout`, con la colación de la nueva.
echo "shareworkout en $DB: $(read_sql "SELECT GROUP_CONCAT(CONCAT_WS(' ', COLUMN_NAME, COLUMN_TYPE, COLLATION_NAME) ORDER BY COLUMN_NAME) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = '$DB' AND TABLE_NAME = 'shareworkout' AND COLUMN_NAME IN ('id', 'idWorkout')")."
OPEN=$(read_sql "SELECT COUNT(*) FROM information_schema.INNODB_TRX WHERE trx_mysql_thread_id <> CONNECTION_ID() AND trx_started < NOW() - INTERVAL 5 SECOND")
echo "Transacciones abiertas hace más de 5 s: $OPEN. Tablas en $DB: $(read_sql "SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA = '$DB'")."

if [ "$MODE" != "--apply" ]; then
  echo "Ensayo en seco: se crearía $TABLE (vacía) en $DB y se compararía su forma con la de $TEST. Nada se escribió."
  exit 0
fi
[ "$OPEN" = 0 ] || stop "hay transacciones abiertas: esperar un momento y repetir."

# 2. Aplicar. Crear una tabla nueva no bloquea ninguna otra.
"${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --init-command='SET SESSION lock_wait_timeout = 10'" <"$FILE"
echo "Aplicado."

# 3. Comprobar: existe, está vacía y tiene la forma certificada.
[ "$(exists "$DB")" = 1 ] || stop "la tabla no quedó."
[ "$(read_sql "SELECT COUNT(*) FROM $TABLE")" = 0 ] || stop "la tabla no está vacía."
[ "$(shape "$DB")" = "$CERTIFIED" ] || stop "la forma en $DB no es la certificada: revisar y, si hace falta, --undo."
echo "Quedó en $DB: $TABLE vacía, con la forma idéntica a la certificada en $TEST."
