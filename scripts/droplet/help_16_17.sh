#!/bin/bash
# Los dos temas nuevos de la ayuda «?» (16-Dic-2026): 16 «Tendencias» y 17 «Compartir y recibir caballos». Luis aprobó los videos
# el 16-Dic («Sí, apruebo el 16 y el 17»). Van al final de la tabla `help` (position 16 y 17): la 2.3.1 de las tiendas abre la
# ayuda por posición y una fila al final no corre ninguna; la 2.5 abre por `id`.
#
#   scripts/droplet/help_16_17.sh           ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/help_16_17.sh --apply   sube los 4 videos y agrega las 2 filas
#   scripts/droplet/help_16_17.sh --undo    quita las 2 filas y los 4 videos (solo los de esta lista)
#
# Qué escribe, y nada más:
#   - 4 archivos nuevos en assets/help/videos_v25 (los lee la 2.5) y los mismos 4 en assets/help/videos (los lee la 2.3.1: sin
#     ellos, sus dos temas nuevos saldrían rotos). Se para si alguno ya existe. md5 comparado en el droplet con `help_16_17.md5`.
#   - 2 filas en `echronometer.help` (id 16 y 17), en una sola transacción. Se para si ya existe alguna.
# Después comprueba: los 8 archivos por https (200 y tamaño exacto), y que `GET /v2/help` trae 17 temas con los dos nuevos.
# Códigos de salida: 0 bien; 1 no se empezó o no cuadra.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ] || [ "$MODE" = "--undo" ]; } ||
  { echo "Uso: help_16_17.sh [--apply|--undo]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
LOCAL=~/Desktop/Videos_2.5_publicar/nuevos
LIST=scripts/droplet/help_16_17.md5
ASSETS=/home/lescalona/api_echronometer/assets/help
TMP=/home/lescalona/help_16_17_subida
PUBLIC=https://api.echronometer.gelfensteinfarm.com
DB=echronometer

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
KEY=(-i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20)
SSH=(ssh "${KEY[@]}" "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }
remote() { "${SSH[@]}" "$1"; }
read_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --batch --skip-column-names --init-command='SET SESSION transaction_read_only = 1, max_execution_time = 30000'" <<<"$1"
}
write_sql() {
  "${SSH[@]}" "mysql --database=$DB --default-character-set=utf8mb4 --init-command='SET SESSION lock_wait_timeout = 10'" <<<"$1"
}
topics() { curl -sf "$PUBLIC/v2/help" | python3 -c 'import json,sys; print(" ".join(str(i["id"]) for i in json.load(sys.stdin)["help"]))'; }

# Las dos filas. Los títulos siguen el estilo de la tabla (mayúscula en cada palabra) y las descripciones van vacías, como las demás.
INSERT="START TRANSACTION;
INSERT INTO help (id, position, titleEn, descriptionEn, fileEn, titleEs, descriptionEs, fileEs) VALUES
  (16, 16, 'Trends', '', '16_trends_en.mp4', 'Tendencias', '', '16_trends_es.mp4'),
  (17, 17, 'Share and Receive Horses', '', '17_horse_share_en.mp4', 'Compartir y Recibir Caballos', '', '17_horse_share_es.mp4');
COMMIT;"

# 1. Lo local: los 4 videos aprobados.
[ "$(wc -l <"$LIST" | tr -d ' ')" = 4 ] || stop "la lista no tiene 4 videos"
(cd "$LOCAL" && md5 -r *.mp4 | sed 's#  *# #') | diff -q - "$LIST" >/dev/null || stop "los videos de $LOCAL no son los de la lista"
echo "Local: 4 videos, md5 iguales a $LIST."

# 2. Lo remoto, solo leyendo.
read -r WHO BASE <<<"$(read_sql "SELECT CONCAT_WS(' ', CURRENT_USER(), DATABASE())")"
[ "$BASE" = "$DB" ] || stop "la sesión no está en $DB"
ROWS=$(read_sql "SELECT COUNT(*) FROM help WHERE id IN (16, 17) OR position IN (16, 17)")
TOTAL=$(read_sql "SELECT COUNT(*) FROM help")
NAMES=$(cut -d' ' -f2 "$LIST" | tr '\n' ' ')
FOUND=$(remote "cd $ASSETS && for f in $NAMES; do for d in videos videos_v25; do [ -e \$d/\$f ] && echo \$d/\$f; done; done; true")
echo "Base: $WHO en $BASE; help tiene $TOTAL filas; filas 16/17 ya: $ROWS."
echo "Archivos ya en el droplet: ${FOUND:-ninguno}."
echo "API 2.0, temas hoy: $(topics)"

if [ "$MODE" = "--undo" ]; then
  write_sql "DELETE FROM help WHERE id IN (16, 17);"
  remote "cd $ASSETS && for f in $NAMES; do rm -f videos/\$f videos_v25/\$f; done"
  [ "$(read_sql "SELECT COUNT(*) FROM help WHERE id IN (16, 17)")" = 0 ] || stop "las filas siguen"
  echo "Quitadas las 2 filas y los 4 videos de las dos carpetas. API 2.0, temas: $(topics)"
  exit 0
fi

if [ "$MODE" != "--apply" ]; then
  echo "Ensayo en seco: se subirían 4 videos a videos y a videos_v25, y se agregarían las filas 16 y 17. Nada se escribió."
  echo "$INSERT"
  exit 0
fi
[ "$ROWS" = 0 ] || stop "ya hay filas 16 o 17"
[ -z "$FOUND" ] || stop "ya hay archivos con esos nombres"

# 3. Subir: a una carpeta temporal, md5 en el droplet, y copiar a las dos carpetas.
remote "mkdir -p $TMP"
scp "${KEY[@]}" -q "$LOCAL"/*.mp4 "lescalona@$HOST:$TMP/"
sed 's/ /  /' "$LIST" | remote "cd $TMP && md5sum --quiet -c -" || stop "el md5 no cuadra; queda $TMP para revisar"
remote "chmod 664 $TMP/*.mp4 && cp -p $TMP/*.mp4 $ASSETS/videos/ && mv $TMP/*.mp4 $ASSETS/videos_v25/ && rmdir $TMP"
BAD=0
while read -r _ name; do
  size=$(stat -f %z "$LOCAL/$name")
  for d in videos videos_v25; do
    got=$(curl -s -o /dev/null -w '%{http_code} %{size_download}' "$PUBLIC/assets/help/$d/$name")
    [ "$got" = "200 $size" ] || { echo "  MAL $d/$name: $got"; BAD=1; }
  done
done <"$LIST"
[ "$BAD" = 0 ] || stop "algún video no responde bien (las filas aún no se agregaron)"
echo "Los 8 archivos responden 200 con su tamaño exacto."

# 4. Lo de la base, al final.
write_sql "$INSERT"
[ "$(read_sql "SELECT COUNT(*) FROM help WHERE id IN (16, 17)")" = 2 ] || stop "las filas no quedaron"
NOW=$(topics)
echo "Filas agregadas. API 2.0, temas: $NOW"
case " $NOW " in *" 16 17 "*) echo "Listo: la ayuda trae el 16 y el 17.";; *) stop "el API no trae el 16 y el 17";; esac
