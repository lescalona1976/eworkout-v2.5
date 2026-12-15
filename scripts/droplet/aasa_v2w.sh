#!/bin/bash
# El archivo de Apple que deja abrir en la app los enlaces del dominio (apple-app-site-association): le suma `/v2/w/*`, el
# enlace de un trabajo de la 2.5, sin quitar `/v2/h/*` ni las dos rutas de la 2.3.1 (360_ENLACE_TRABAJO_20261214.md; maqueta de
# recibir un trabajo aprobada por Luis el 14-Dic-2026). Mismo molde que `aasa_v2h.sh`.
#
#   scripts/droplet/aasa_v2w.sh            ensayo en seco: lee el archivo, compara y muestra el nuevo; no escribe nada
#   scripts/droplet/aasa_v2w.sh --apply    lo cambia, con respaldo al lado
#   scripts/droplet/aasa_v2w.sh --undo     vuelve al respaldo
#
# Lo sirve el API 1 como archivo estático (`app.use('/.well-known', express.static('.well-known'))`), desde la carpeta de
# lescalona: no pide sudo, ni reiniciar nada, ni tocar nginx. Android no cambia: su `assetlinks.json` ya vale para todo el
# dominio y lleva la huella de la llave de subida.
# Escribe en el droplet solo dos archivos: el AASA y su respaldo `apple-app-site-association.backup_20261214_v2w`.
# Se para si el archivo de hoy no es justo el leído el 14-Dic a las 20:39 (md5), si el nuevo no es JSON válido o si el respaldo
# ya existe. Importa el orden: este va después de publicar el API con 4.7b; antes, la app abriría un enlace que el API no conoce.
# Apple guarda el archivo en su CDN: los teléfonos pueden tardar hasta un día en ver la ruta nueva, o hasta reinstalar la app.
set -euo pipefail
cd "$(dirname "$0")/../.."

MODE=dry
case "${1:-}" in
  "") ;;
  --apply) MODE=apply ;;
  --undo) MODE=undo ;;
  *) echo "Uso: $0 [--apply | --undo]"; exit 2 ;;
esac

HOST=$(grep -E '^DROPLET_HOST=' ~/Development/APIs/api_echronometer_v2/.env | cut -d= -f2-)
[ -n "$HOST" ] || { echo "Falta DROPLET_HOST en el .env del API 2.0"; exit 1; }
SSH=(ssh -i "$HOME/.ssh/droplet_key" -o ControlPath=none -o ConnectTimeout=20 "lescalona@$HOST")

# El archivo leído el 14-Dic-2026, a las 20:39: 246 bytes, las dos rutas de la 2.3.1 y `/v2/h/*` (el que dejó aasa_v2h.sh).
EXPECTED_MD5=10d05ade38d2ec006a729872ae4d83a3
NEW=$(cat <<'JSON'
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "B8CB6K4QGC.com.stelliscorp.eworkout",
        "paths": [
          "/api/workout/share",
          "/api/horse/share",
          "/v2/h/*",
          "/v2/w/*"
        ]
      }
    ]
  }
}
JSON
)
# El nuevo tiene que ser JSON válido antes de salir de la Mac.
printf '%s\n' "$NEW" | python3 -m json.tool >/dev/null || { echo "El archivo nuevo no es JSON válido. No sigo."; exit 1; }
NEW_B64=$(printf '%s\n' "$NEW" | base64 | tr -d '\n')

# Todo en una sola conexión SSH (fail2ban corta tras 5 fallos en 10 minutos).
"${SSH[@]}" "MODE=$MODE EXPECTED_MD5=$EXPECTED_MD5 NEW_B64=$NEW_B64 bash -s" <<'REMOTE'
set -euo pipefail
DIR=$HOME/api_echronometer/.well-known
FILE=$DIR/apple-app-site-association
BACKUP=$FILE.backup_20261214_v2w
URL=https://api.echronometer.gelfensteinfarm.com/.well-known/apple-app-site-association
NEW_FILE=$(mktemp)
trap 'rm -f "$NEW_FILE"' EXIT
echo "$NEW_B64" | base64 -d > "$NEW_FILE"
node -e 'JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))' "$NEW_FILE" || { echo "El nuevo no es JSON válido en el droplet. No sigo."; exit 1; }
CURRENT_MD5=$(md5sum "$FILE" | cut -d' ' -f1)
NEW_MD5=$(md5sum "$NEW_FILE" | cut -d' ' -f1)

# Lo que sirve el dominio, comparado con el archivo.
served() { curl -fsS "$URL" | md5sum | cut -d' ' -f1; }

case "$MODE" in
  dry)
    echo "1. El archivo de hoy: md5 $CURRENT_MD5 (esperado $EXPECTED_MD5)."
    [ "$CURRENT_MD5" = "$EXPECTED_MD5" ] && echo "   Es el leído el 14-Dic." || echo "   CAMBIÓ desde el 14-Dic: --apply se va a negar."
    echo "2. El dominio lo sirve igual: $( [ "$(served)" = "$CURRENT_MD5" ] && echo sí || echo NO )."
    echo "3. El respaldo $( [ -e "$BACKUP" ] && echo 'YA EXISTE: --apply se va a negar' || echo 'no existe todavía' )."
    echo "4. Los cambios (diff del de hoy al nuevo, md5 $NEW_MD5):"
    diff "$FILE" "$NEW_FILE" | sed 's/^/     /' || true
    echo
    echo "== ENSAYO EN SECO: nada se escribió en el droplet =="
    ;;
  apply)
    [ "$CURRENT_MD5" = "$EXPECTED_MD5" ] || { echo "El archivo cambió desde el 14-Dic ($CURRENT_MD5). No sigo."; exit 1; }
    [ ! -e "$BACKUP" ] || { echo "El respaldo ya existe: $BACKUP. No sigo."; exit 1; }
    cp -p "$FILE" "$BACKUP"
    [ "$(md5sum "$BACKUP" | cut -d' ' -f1)" = "$EXPECTED_MD5" ] || { echo "El respaldo no salió igual. No sigo."; exit 1; }
    # Se escribe al lado y se mueve: el archivo nunca queda a medias.
    cp "$NEW_FILE" "$FILE.new"
    chmod 664 "$FILE.new"
    mv "$FILE.new" "$FILE"
    echo "1. Respaldo: $BACKUP"
    echo "2. Archivo nuevo: md5 $(md5sum "$FILE" | cut -d' ' -f1)"
    [ "$(served)" = "$NEW_MD5" ] || { echo "El dominio NO sirve el nuevo. Para volver: --undo"; exit 1; }
    echo "3. El dominio ya sirve el nuevo."
    ;;
  undo)
    [ -e "$BACKUP" ] || { echo "No hay respaldo: $BACKUP. Nada que deshacer."; exit 1; }
    cp -p "$BACKUP" "$FILE.new"
    mv "$FILE.new" "$FILE"
    echo "1. Vuelto al respaldo: md5 $(md5sum "$FILE" | cut -d' ' -f1)"
    [ "$(served)" = "$EXPECTED_MD5" ] || { echo "El dominio NO sirve el respaldo."; exit 1; }
    echo "2. El dominio ya sirve el de antes. El respaldo se queda."
    ;;
esac
REMOTE
