#!/usr/bin/env bash
# Base de desarrollo `echronometer_test` y copia de los 8 usuarios que solo existen en la base v1 (`eWorkout`).
# Decidido por Luis el 7-Dic-2026 («Sí a todo, copia los 8 y usa echronometer_test»), sobre docs/api_v2/01-ACCESO.md, sección 9.
# Sigue el precedente de eAuction 2.0: api_eauction_v2/scripts/db/refresh-test-from-prod.sh.
#
# Lo ejecuta lescalona en el droplet. No necesita sudo: MySQL se usa con ~/.my.cnf, como prod-read.sh.
#
#   bash ~/echronometer_test_y_usuarios_v1.sh <paso>            ensayo en seco: comprueba y dice qué haría; no escribe
#   bash ~/echronometer_test_y_usuarios_v1.sh <paso> --apply    lo ejecuta
#
# Pasos, en este orden. Cada --apply lleva antes el sí de Luis:
#   prod        respaldo completo de `echronometer` en ~/backups (tablas, datos, rutinas y disparadores)
#   load        crea `echronometer_test` y la carga con ese respaldo. Si ya existe, no sigue (la primera vez no existe)
#   user        crea el usuario MySQL `eChronometerTest`@`localhost`, con permisos solo sobre `echronometer_test`.
#               La clave se genera aquí y va a ~/.echronometer_test.cnf (permisos 600). Nunca se imprime
#   v1-test     ensaya la copia de los 8 en `echronometer_test`
#   v1-prod     copia los 8 en `echronometer` (producción). Exige el respaldo del paso prod de hoy
#   verify      compara `echronometer_test` con producción y comprueba los 8 en las dos (solo lectura)
#
# La copia de los 8 (docs/api_v2/01-ACCESO.md, sección 6; leídos el 7-Dic):
#   - Están activos en `eWorkout.user` y no existen en `echronometer.user`, ni por correo ni por id.
#   - Se registraron entre el 8 y el 28-Oct-2025 y no tienen trabajos, caballos, permisos ni accesos.
#   - Solo se copia la fila de `user`. La clave sigue en md5 (`password_type='md5'`); el API 2.0 la pasa a bcrypt al entrar.
#   - Quedan sin verificar y sin plazo de gracia (`emailVerified=0`, `emailGraceUntil=NOW()`): al entrar se les pide el código.
#   - Es aditivo: el INSERT no pisa ninguna fila (NOT EXISTS por id y por correo). `user` no tiene disparadores.
#   - Para deshacerlo, si hiciera falta (NO se ejecuta aquí):
#       DELETE FROM echronometer.user WHERE id IN (<los 8>) AND password_type='md5' AND emailVerified=0;
#
# Códigos de salida: 0 bien; 1 precondición; 2 la verificación posterior no cuadra.
set -euo pipefail

STEP="${1:-}"
APPLY=false
[[ "${2:-}" == "--apply" ]] && APPLY=true
STAMP="$(TZ=America/Costa_Rica date +%Y%m%d)"
BACKUP=~/backups/echronometer_full.backup_${STAMP}_para_test.sql.gz
CNF=~/.echronometer_test.cnf
DUMP=(mysqldump --single-transaction --quick --routines --events --triggers --no-tablespaces --hex-blob --set-gtid-purged=OFF)

V1_IDS="'ecf7b5c9-9e53-4223-bb64-30d1ac207d62','bee99814-60f4-4ec2-b2ca-7532bd86b383','92faf2c6-1ef7-4d28-8789-de0453b20e3c',\
'ea47e12e-8d71-4a73-8748-9ec599b0dd07','0f9888ce-090c-48d7-823a-cac3b408665b','ee8dd6bb-0c7b-48e2-b026-4294fb107df6',\
'6d41873c-229e-490a-8bf2-6d822fa5103f','c85405e1-de0f-4b89-ab2b-62fd5b2a42fd'"

fail() { echo "ERROR: $2" >&2; exit "$1"; }
q() { mysql -N -e "$1"; }
db_exists() { [[ "$(q "SELECT COUNT(*) FROM information_schema.SCHEMATA WHERE SCHEMA_NAME='$1'")" == "1" ]]; }

if $APPLY; then echo "== APLICANDO: $STEP =="; else echo "== ENSAYO EN SECO: $STEP (no se escribe nada) =="; fi

counts() {
  q "SELECT
    (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='$1' AND TABLE_TYPE='BASE TABLE'),
    (SELECT COUNT(*) FROM information_schema.TABLES WHERE TABLE_SCHEMA='$1' AND TABLE_TYPE='VIEW'),
    (SELECT COUNT(*) FROM information_schema.ROUTINES WHERE ROUTINE_SCHEMA='$1'),
    (SELECT COUNT(*) FROM information_schema.TRIGGERS WHERE TRIGGER_SCHEMA='$1'),
    (SELECT COUNT(*) FROM information_schema.EVENTS WHERE EVENT_SCHEMA='$1')" |
    awk -v db="$1" '{printf "%-18s tablas %s · vistas %s · rutinas %s · disparadores %s · eventos %s\n", db, $1, $2, $3, $4, $5}'
}

# Lo que se copiaría: solo los que siguen sin existir en la base destino, por id y por correo.
v1_select() { # $1 base destino
  echo "SELECT v.id, v.firstName, v.lastName, v.email, v.password, 'md5', COALESCE(v.phoneNumber, ''), 'UTC', 'en',
               0, 1, v.registerDate, v.lastAccessDate, NOW()
          FROM eWorkout.user v
         WHERE v.id IN ($V1_IDS) AND v.status = 1
           AND NOT EXISTS (SELECT 1 FROM $1.user u WHERE u.id = v.id)
           AND NOT EXISTS (SELECT 1 FROM $1.user u WHERE u.email = v.email)"
}

copy_v1() { # $1 base destino
  local target="$1"
  db_exists "$target" || fail 1 "no existe la base $target"
  local pending before after
  pending=$(q "SELECT COUNT(*) FROM ($(v1_select "$target")) t")
  before=$(q "SELECT COUNT(*) FROM $target.user")
  echo "Usuarios en $target.user: $before. De los 8, faltan por copiar: $pending."
  q "SELECT LEFT(v.id, 8), LEFT(v.email, 3), v.registerDate FROM eWorkout.user v WHERE v.id IN ($V1_IDS) ORDER BY v.registerDate" |
    awk '{print "  " $0}'
  if ! $APPLY; then
    echo "Haría: INSERT INTO $target.user (id, firstName, lastName, email, password, password_type, phoneNumber, timezone,"
    echo "       language, emailVerified, status, registerDate, lastAccessDate, emailGraceUntil) <SELECT de arriba>"
    return 0
  fi
  [[ "$pending" -gt 0 ]] || { echo "Nada que copiar: los 8 ya están en $target."; return 0; }
  q "INSERT INTO $target.user (id, firstName, lastName, email, password, password_type, phoneNumber, timezone, language,
                               emailVerified, status, registerDate, lastAccessDate, emailGraceUntil)
     $(v1_select "$target")"
  after=$(q "SELECT COUNT(*) FROM $target.user")
  local present
  present=$(q "SELECT COUNT(*) FROM $target.user WHERE id IN ($V1_IDS)")
  echo "Usuarios en $target.user: $before -> $after. De los 8, presentes: $present."
  [[ $((after - before)) -eq "$pending" && "$present" -eq 8 ]] || fail 2 "la copia no cuadra (esperaba +$pending y 8 presentes)"
  echo "OK: copia hecha en $target."
}

case "$STEP" in
prod)
  counts echronometer
  [[ ! -e "$BACKUP" ]] || fail 1 "ya existe $BACKUP: no se pisa"
  mkdir -p ~/backups
  if $APPLY; then
    start=$(date +%s)
    "${DUMP[@]}" echronometer | gzip > "$BACKUP"
    gzip -t "$BACKUP"
    echo "Respaldo: $BACKUP ($(du -h "$BACKUP" | cut -f1), $(( $(date +%s) - start )) s)"
    echo "  CREATE TABLE: $(zcat "$BACKUP" | grep -c '^CREATE TABLE') · disparadores: $(zcat "$BACKUP" | grep -c 'CREATE.*TRIGGER') · rutinas: $(zcat "$BACKUP" | grep -cE 'CREATE.*(FUNCTION|PROCEDURE)')"
  else
    echo "Haría: ${DUMP[*]} echronometer | gzip > $BACKUP (libre: $(df -h ~ | tail -1 | awk '{print $4}'))"
  fi
  ;;

load)
  ! db_exists echronometer_test || fail 1 "echronometer_test ya existe: este paso solo la crea la primera vez"
  if [[ ! -s "$BACKUP" ]]; then
    $APPLY && fail 1 "falta $BACKUP: primero el paso prod"
    echo "Falta $BACKUP: primero el paso prod --apply."
  else
    echo "USE o CREATE DATABASE en el respaldo (debe ser 0): $(zcat "$BACKUP" | grep -cE '^(USE |CREATE DATABASE)' || true)"
  fi
  if ! $APPLY; then
    echo "Haría: CREATE DATABASE echronometer_test (utf8mb4, utf8mb4_0900_ai_ci);"
    echo "       { SET SESSION sql_log_bin = 0; zcat $BACKUP; } | mysql echronometer_test"
    echo "       con log_bin_trust_function_creators = 1 solo durante la carga (3 funciones sin DETERMINISTIC),"
    echo "       como en eAuction (19-Nov, opción A); se devuelve a su valor al salir, también si falla."
    exit 0
  fi
  if zcat "$BACKUP" | grep -qE '^(USE |CREATE DATABASE)'; then fail 1 "el respaldo trae USE o CREATE DATABASE"; fi
  trust=$(q "SELECT @@GLOBAL.log_bin_trust_function_creators")
  restore_trust() { mysql -e "SET GLOBAL log_bin_trust_function_creators = $trust"; echo "log_bin_trust_function_creators devuelto a $(q 'SELECT @@GLOBAL.log_bin_trust_function_creators')"; }
  trap restore_trust EXIT
  mysql -e "SET GLOBAL log_bin_trust_function_creators = 1"
  start=$(date +%s)
  mysql -e "CREATE DATABASE echronometer_test CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci"
  { echo 'SET SESSION sql_log_bin = 0;'; zcat "$BACKUP"; } | mysql echronometer_test
  echo "Cargada en $(( $(date +%s) - start )) s."
  counts echronometer
  counts echronometer_test
  ;;

user)
  db_exists echronometer_test || { $APPLY && fail 1 "falta echronometer_test: primero el paso load"; echo "Falta echronometer_test (paso load)."; }
  exists=$(q "SELECT COUNT(*) FROM mysql.user WHERE User='eChronometerTest' AND Host='localhost'")
  [[ "$exists" == "0" ]] || fail 1 "el usuario eChronometerTest ya existe: no se toca"
  # Sin el usuario, un $CNF que exista es el sobrante de un intento fallido (7-Dic: la clave no cumplía la política
  # MEDIUM de validate_password y el archivo se había escrito antes). Se reemplaza.
  [[ ! -e "$CNF" ]] || echo "Hay un $CNF sobrante de un intento fallido: se reemplazará."
  if ! $APPLY; then
    echo "Haría: CREATE USER 'eChronometerTest'@'localhost' con una clave aleatoria de 32 caracteres;"
    echo "       GRANT ALL PRIVILEGES ON echronometer_test.* (y nada más); la clave a $CNF con permisos 600, sin imprimirla."
    exit 0
  fi
  umask 077
  # La política del servidor es MEDIUM: al menos una mayúscula, una minúscula, un número y un símbolo.
  # 28 aleatorios más uno de cada clase; los símbolos (- _ .) no rompen ni el SQL ni el .cnf.
  secret="$(openssl rand -base64 33 | tr -dc 'A-Za-z0-9' | head -c 28)Kq7-"
  [[ ${#secret} -eq 32 ]] || fail 1 "no se pudo generar la clave"
  # Por la entrada estándar y no con -e: así la clave no aparece en la lista de procesos.
  printf "CREATE USER 'eChronometerTest'@'localhost' IDENTIFIED BY '%s';\nGRANT ALL PRIVILEGES ON echronometer_test.* TO 'eChronometerTest'@'localhost';\n" "$secret" | mysql \
    || fail 1 "MySQL no creó el usuario"
  # El archivo se escribe solo cuando el usuario ya existe.
  printf '[client]\nuser=eChronometerTest\npassword=%s\ndatabase=echronometer_test\n' "$secret" > "$CNF"
  chmod 600 "$CNF"
  unset secret
  echo "Usuario creado. Clave guardada en $CNF (600). Permisos:"
  q "SHOW GRANTS FOR 'eChronometerTest'@'localhost'" | awk '{print "  " $0}'
  mysql --defaults-file="$CNF" -N -e "SELECT CONCAT('  Prueba de conexión: ', COUNT(*), ' usuarios en echronometer_test.user') FROM user"
  ;;

v1-test)
  copy_v1 echronometer_test
  ;;

v1-prod)
  [[ -s "$BACKUP" ]] || fail 1 "falta el respaldo de hoy ($BACKUP): primero el paso prod --apply"
  copy_v1 echronometer
  ;;

verify)
  counts echronometer
  db_exists echronometer_test && counts echronometer_test
  for table in user horse userhorse workout workouttime accesslog usertoken; do
    p=$(q "SELECT COUNT(*) FROM echronometer.$table")
    t=$(db_exists echronometer_test && q "SELECT COUNT(*) FROM echronometer_test.$table" || echo '-')
    printf '  %-14s producción %7s · test %7s\n' "$table" "$p" "$t"
  done
  echo "Los 8 en producción: $(q "SELECT COUNT(*) FROM echronometer.user WHERE id IN ($V1_IDS)") · en test: $(db_exists echronometer_test && q "SELECT COUNT(*) FROM echronometer_test.user WHERE id IN ($V1_IDS)" || echo '-')"
  echo "Respaldos de hoy:"; ls -lh ~/backups/echronometer_*_"${STAMP}"_* 2>/dev/null | awk '{print "  " $5 "  " $9}' || true
  ;;

*)
  fail 1 "paso desconocido: '$STEP' (prod, load, user, v1-test, v1-prod o verify)"
  ;;
esac
