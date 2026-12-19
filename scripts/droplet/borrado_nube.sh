#!/bin/bash
# Encender el borrado de los archivos en la nube al borrar una cuenta (360_PROMESAS_LEGALES_20261213, § 10). Luis dio el sí el
# 18-Dic-2026 («Sí, enciéndelo, prepáralo, ejecútalo de una vez»). El código está en producción, apagado, desde el 13-Dic: solo
# falta la bandera en el .env del API 2.0.
#
#   scripts/droplet/borrado_nube.sh           ensayo en seco: solo lee y dice qué haría
#   scripts/droplet/borrado_nube.sh --apply   respalda el .env, agrega SPACES_ACCOUNT_DELETE_ENABLED=true y reinicia el API 2.0
#   scripts/droplet/borrado_nube.sh --undo    respalda el .env, quita la línea y reinicia: vuelve a apagado
#
# Qué escribe, y nada más: una línea del .env del API 2.0 (con respaldo antes en $API2/backups, permisos 600) y
# `pm2 restart api_echronometer_v2`. No toca la base, ni el bucket, ni el API 1.
# Comprueba: que Node, leyendo ese .env como lo lee el API (`--env-file`), ve el valor esperado; pm2 en línea; /v2/health 200.
# Códigos de salida: 0 bien; 1 no se empezó o no cuadra.
set -euo pipefail
MODE="${1:-}"
[ "$#" -le 1 ] && { [ -z "$MODE" ] || [ "$MODE" = "--apply" ] || [ "$MODE" = "--undo" ]; } ||
  { echo "Uso: borrado_nube.sh [--apply|--undo]"; exit 1; }
API=~/Development/APIs/api_echronometer_v2
API2=/home/lescalona/api_echronometer_v2
PUBLIC=https://api.echronometer.gelfensteinfarm.com
KEY=SPACES_ACCOUNT_DELETE_ENABLED
STAMP=$(TZ=America/Costa_Rica date +%Y%m%d_%H%M%S)
HOST=$(grep -E '^DROPLET_HOST=' "$API/.env" | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o BatchMode=yes -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")
stop() { echo "NO SIGO: $1"; exit 1; }
remote() { "${SSH[@]}" "$1"; }
# El Node con que pm2 arranca el API (el del sistema es más viejo y no conoce --env-file).
node_bin() { remote "pm2 jlist" | python3 -c 'import json,sys; p=[x for x in json.load(sys.stdin) if x["name"]=="api_echronometer_v2"]; print(p[0]["pm2_env"]["pm_exec_path"] if p else "")'; }
# Lo que el API vería al arrancar: ese Node lee el .env igual que el API (`--env-file`). Solo imprime esta bandera.
seen() { remote "cd $API2 && $NODE --env-file=.env -e 'console.log(process.env.$KEY ?? \"(sin valor: apagado)\")'"; }
status() { remote "pm2 jlist" | python3 -c 'import json,sys; p=[x for x in json.load(sys.stdin) if x["name"]=="api_echronometer_v2"]; print(p[0]["pm2_env"]["status"] if p else "no existe")'; }
health() { curl -s -o /dev/null -w '%{http_code}' "$PUBLIC/v2/health"; }

# 1. Lo remoto, solo leyendo.
NODE=$(node_bin)
case "$NODE" in /*/bin/node) ;; *) stop "no se supo con qué Node corre el API ($NODE)";; esac
LINES=$(remote "grep -c '^$KEY=' $API2/.env || true")
NOW=$(seen)
echo "Droplet: líneas $KEY en el .env: $LINES; el API ve: $NOW; pm2: $(status); /v2/health: $(health)."
[ "$(status)" = online ] || stop "el API 2.0 no está en línea"

backup() {
  remote "mkdir -p $API2/backups && cp -p $API2/.env $API2/backups/.env.backup_${STAMP}_$1 && chmod 600 $API2/backups/.env.backup_${STAMP}_$1"
  echo "Respaldo: $API2/backups/.env.backup_${STAMP}_$1"
}
# Espera a que el API vuelva en línea y responda.
back() {
  for _ in $(seq 1 20); do
    sleep 2
    [ "$(status)" = online ] && [ "$(health)" = 200 ] && { echo "API 2.0 de vuelta: pm2 online, /v2/health 200."; return 0; }
  done
  stop "el API no volvió (revisar pm2 logs api_echronometer_v2)"
}
apply() {
  [ "$LINES" = 0 ] || stop "el .env ya tiene $KEY"
  backup borrado_nube
  remote "printf '\n$KEY=true\n' >> $API2/.env && pm2 restart api_echronometer_v2 >/dev/null"
  [ "$(seen)" = true ] || stop "el .env no quedó con $KEY=true"
  back
  echo "Encendido: al borrar una cuenta se borran sus archivos en la nube."
}
undo() {
  [ "$LINES" != 0 ] || stop "el .env no tiene $KEY"
  backup undo_borrado_nube
  remote "sed -i '/^$KEY=/d' $API2/.env && pm2 restart api_echronometer_v2 >/dev/null"
  [ "$(seen)" = "(sin valor: apagado)" ] || stop "la línea sigue en el .env"
  back
  echo "Apagado otra vez."
}
case "$MODE" in
  "") echo "Ensayo en seco: nada escrito. Para encender: --apply; para volver atrás: --undo.";;
  --apply) apply;;
  --undo) undo;;
esac
