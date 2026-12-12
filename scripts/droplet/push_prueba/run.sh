#!/usr/bin/env bash
# Prueba del push de la 2.5 en los teléfonos de Luis (11-Dic-2026). Ver build.mjs y send.mjs.
#   run.sh armar                 arma el lote en la Mac (solo lectura de echronometer_test, sin credenciales)
#   run.sh ensayo agendado|hecho FCM valida sin entregar (validate_only)
#   run.sh enviar agendado|hecho envía de verdad a los FID de Luis
# Nada se guarda en el droplet: send.mjs va por stdin y el lote por una variable de entorno.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
lote="${TMPDIR:-/tmp}/push_prueba_lote.json"
user=1831866a-d0a8-4100-b0fe-c15962da7c93
scheduled=4daf4601-29f5-409a-960c-37d0d04f691a   # Estrella, 18-Dic (agendado)
done_=255aebad-1c30-4d64-981a-ded632f2f90d       # Kilometro, 10-Ago (hecho, con foto pública)

case "${1:-}" in
  armar)
    cd ~/Development/APIs/api_echronometer_v2
    node --env-file=.env "$here/build.mjs" "$lote" "$user" "$scheduled" "$done_" ;;
  ensayo | enviar)
    which="${2:-}"; [[ "$which" == agendado || "$which" == hecho ]] || { echo "uso: $0 $1 agendado|hecho" >&2; exit 2; }
    [ -f "$lote" ] || { echo "falta el lote: corre «$0 armar»" >&2; exit 2; }
    host=$(grep -E '^DROPLET_HOST=' ~/Development/APIs/api_eauction_v2/.env | cut -d= -f2-)
    b64=$(base64 < "$lote" | tr -d '\n')
    ssh -o BatchMode=yes -o ControlPath=none "lescalona@$host" \
      "cd /home/lescalona && LOTE='$b64' CUAL='$which' MODO='$1' node --input-type=module -" < "$here/send.mjs" ;;
  *) echo "uso: $0 armar | ensayo agendado|hecho | enviar agendado|hecho" >&2; exit 2 ;;
esac
