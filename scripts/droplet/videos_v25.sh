#!/bin/bash
# Los videos nuevos de la bienvenida y de la ayuda «?» de la 2.5 (16-Dic-2026), en carpetas NUEVAS del droplet. Luis dio el sí
# el 16-Dic («Sí, publica en carpetas nuevas para la 2.5»). Las carpetas de la 2.3.1 de las tiendas no se tocan: sus videos siguen
# donde están, con su sonido y sus pantallas.
#
#   scripts/droplet/videos_v25.sh             ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/videos_v25.sh --upload    sube los 44 videos a assets/{help,onboarding}/videos_v25 y los comprueba
#   scripts/droplet/videos_v25.sh --env       apunta el API 2.0 a help/videos_v25 (HELP_VIDEOS_BASE_URL) y lo reinicia
#   scripts/droplet/videos_v25.sh --undo-env  quita esa línea del .env y reinicia: el API vuelve a los videos de la 2.3.1
#
# Qué escribe, y nada más:
#   --upload: dos carpetas nuevas (`videos_v25`) dentro de assets del API 1, que las sirve solo (`express.static('assets')`).
#             Se para si ya existen. Sube primero a una carpeta temporal, compara el md5 de cada archivo con la lista revisada
#             (`videos_v25.md5`) y solo entonces la mueve a su lugar. Después pide cada video por https: 200 y el tamaño exacto.
#   --env:    una línea al final del .env del API 2.0, con respaldo del .env antes (en el droplet, permisos 600), y
#             `pm2 restart api_echronometer_v2`. Comprueba que `GET /v2/help` responde con el `videoBaseUrl` nuevo.
# Los videos vienen de ~/Desktop/Videos_2.5_publicar (help/ y onboarding/), los aprobados por Luis en las tandas 1 a 5.
# Códigos de salida: 0 bien; 1 no se empezó o no cuadra.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--upload" ] || [ "$MODE" = "--env" ] || [ "$MODE" = "--undo-env" ]; } ||
  { echo "Uso: videos_v25.sh [--upload|--env|--undo-env]"; exit 1; }

API=~/Development/APIs/api_echronometer_v2
LOCAL=~/Desktop/Videos_2.5_publicar
LIST=scripts/droplet/videos_v25.md5
ASSETS=/home/lescalona/api_echronometer/assets
TMP=/home/lescalona/videos_v25_subida
API2=/home/lescalona/api_echronometer_v2
PUBLIC=https://api.echronometer.gelfensteinfarm.com
NEW_BASE=$PUBLIC/assets/help/videos_v25
OLD_BASE=$PUBLIC/assets/help/videos
STAMP=$(TZ=America/Costa_Rica date +%Y%m%d_%H%M%S)

HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

stop() { echo "NO SIGO: $1"; exit 1; }
remote() { "${SSH[@]}" "$1"; }
help_base() { curl -sf "$PUBLIC/v2/help" | python3 -c 'import json,sys; print(json.load(sys.stdin)["videoBaseUrl"])'; }

# 1. Lo local: 44 archivos, todos con el md5 de la lista revisada y ninguno de más.
[ -f "$LIST" ] || stop "falta $LIST"
[ "$(wc -l <"$LIST" | tr -d ' ')" = 44 ] || stop "la lista no tiene 44 videos"
(cd "$LOCAL" && md5 -r help/*.mp4 onboarding/*.mp4 | sed 's#  *# #') | diff -q - "$LIST" >/dev/null ||
  stop "los videos de $LOCAL no son los de la lista revisada"
echo "Local: 44 videos, md5 iguales a $LIST."

# 2. Lo remoto, solo leyendo.
EXISTS=$(remote "ls -d $ASSETS/help/videos_v25 $ASSETS/onboarding/videos_v25 $TMP 2>/dev/null || true")
FREE=$(remote "df --output=avail -m / | tail -1" | tr -d ' ')
HAS_ENV=$(remote "grep -c '^HELP_VIDEOS_BASE_URL=' $API2/.env || true")
BASE=$(help_base)
echo "Droplet: carpetas ya creadas: ${EXISTS:-ninguna}; libres ${FREE} MB; HELP_VIDEOS_BASE_URL en el .env: $HAS_ENV."
echo "API 2.0: videoBaseUrl = $BASE"
[ "$FREE" -gt 2000 ] || stop "quedan menos de 2 GB libres"

upload() {
  [ -z "$EXISTS" ] || stop "ya existe: $EXISTS"
  remote "mkdir -p $TMP/help $TMP/onboarding"
  scp -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -q "$LOCAL"/help/*.mp4 "lescalona@$HOST:$TMP/help/"
  scp -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -q "$LOCAL"/onboarding/*.mp4 "lescalona@$HOST:$TMP/onboarding/"
  # md5sum -c espera «md5  archivo» (dos espacios).
  sed 's/ /  /' "$LIST" | remote "cd $TMP && md5sum --quiet -c -" || stop "el md5 no cuadra en el droplet; queda $TMP para revisar"
  [ "$(remote "find $TMP -type f | wc -l" | tr -d ' ')" = 44 ] || stop "en $TMP no hay 44 archivos"
  remote "chmod 664 $TMP/*/*.mp4 && mv $TMP/help $ASSETS/help/videos_v25 && mv $TMP/onboarding $ASSETS/onboarding/videos_v25 && rmdir $TMP"
  echo "Subidos y movidos. Compruebo por https:"
  local bad=0
  while read -r _ path; do
    local folder=${path%%/*} name=${path#*/}
    local size; size=$(stat -f %z "$LOCAL/$path")
    local got; got=$(curl -s -o /dev/null -w '%{http_code} %{size_download}' "$PUBLIC/assets/$folder/videos_v25/$name")
    [ "$got" = "200 $size" ] || { echo "  MAL $path: $got (esperado 200 $size)"; bad=1; }
  done <"$LIST"
  [ "$bad" = 0 ] || stop "algún video no responde bien"
  echo "Los 44 responden 200 con su tamaño exacto. Las carpetas de la 2.3.1 siguen igual."
}

set_env() {
  [ "$HAS_ENV" = 0 ] || stop "el .env ya tiene HELP_VIDEOS_BASE_URL"
  [ "$(curl -s -o /dev/null -w '%{http_code}' "$NEW_BASE/3_chronometer_menu_es.mp4")" = 200 ] || stop "los videos nuevos no están arriba (primero --upload)"
  remote "mkdir -p $API2/backups && cp -p $API2/.env $API2/backups/.env.backup_${STAMP}_videos_v25 && chmod 600 $API2/backups/.env.backup_${STAMP}_videos_v25"
  remote "printf '\nHELP_VIDEOS_BASE_URL=%s\n' '$NEW_BASE' >> $API2/.env && pm2 restart api_echronometer_v2 >/dev/null"
  wait_base "$NEW_BASE"
}

undo_env() {
  [ "$HAS_ENV" != 0 ] || stop "el .env no tiene HELP_VIDEOS_BASE_URL"
  remote "mkdir -p $API2/backups && cp -p $API2/.env $API2/backups/.env.backup_${STAMP}_undo_videos_v25 && chmod 600 $API2/backups/.env.backup_${STAMP}_undo_videos_v25"
  remote "sed -i '/^HELP_VIDEOS_BASE_URL=/d' $API2/.env && pm2 restart api_echronometer_v2 >/dev/null"
  wait_base "$OLD_BASE"
}

# Espera a que el API vuelva y diga la dirección esperada.
wait_base() {
  for _ in $(seq 1 20); do
    sleep 2
    [ "$(help_base 2>/dev/null || true)" = "$1" ] && { echo "API 2.0 de vuelta: videoBaseUrl = $1"; return 0; }
  done
  stop "el API no responde con videoBaseUrl = $1 (revisar pm2 logs api_echronometer_v2)"
}

case "$MODE" in
  "") echo "Ensayo en seco: nada escrito. Siguiente: --upload (carpetas nuevas), luego --env (API 2.0).";;
  --upload) upload;;
  --env) set_env;;
  --undo-env) undo_env;;
esac
