#!/usr/bin/env bash
# Prueba del push «en vivo» en el iPhone de Luis, con la app cerrada (12-Dic-2026). Ver build_live.mjs y send.mjs.
#   run_live.sh ensayo-local  arma y valida el mensaje en la Mac, con la última transmisión: ni credenciales ni droplet
#   run_live.sh validar       FCM revisa ese mensaje sin entregarlo (validate_only). Usa la credencial de producción
#   run_live.sh enviar        espera a que empiece una transmisión (10 minutos) y manda UN push al iPhone. Usa la credencial de producción
# Nada se guarda en el droplet: send.mjs va por stdin y el lote por una variable de entorno. El lote se borra al terminar.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
api=~/Development/APIs/api_echronometer_v2
umask 077
lote="$(mktemp "${TMPDIR:-/tmp}/push_live.XXXXXX")"
trap 'rm -f "$lote"' EXIT

armar() { (cd "$api" && node --env-file=.env "$here/build_live.mjs" "$lote" "$1"); }

mandar() {
  local host b64
  host=$(grep -E '^DROPLET_HOST=' ~/Development/APIs/api_eauction_v2/.env | cut -d= -f2-)
  [ -n "$host" ] || { echo "falta DROPLET_HOST" >&2; exit 2; }
  b64=$(base64 < "$lote" | tr -d '\n')
  ssh -o BatchMode=yes -o ControlPath=none "lescalona@$host" \
    "cd /home/lescalona && LOTE='$b64' CUAL=vivo MODO='$1' node --input-type=module -" < "$here/send.mjs"
}

case "${1:-}" in
  ensayo-local) armar ensayo ;;
  validar) armar ensayo && mandar ensayo ;;
  enviar) armar esperar && mandar enviar ;;
  *) echo "uso: $0 ensayo-local | validar | enviar" >&2; exit 2 ;;
esac
