#!/usr/bin/env bash
# Publica el API 2.0 de eWorkout en https://api.echronometer.gelfensteinfarm.com/v2/ (360_DESPLIEGUE_API2_20261213.md, § 6).
# Es el mismo bloque que eAuction 2.0 tiene en su sitio desde el 9-Nov-2026, con el puerto 4400.
#
# Qué hace:
#   1. Comprueba que el API 2.0 responde en 127.0.0.1:4400.
#   2. Agrega el bloque antes de la regla de los archivos ocultos. Todo lo demás sigue yendo al API 1 (4200).
#   3. Valida con «nginx -t». Si falla, restaura el respaldo y no recarga.
#   4. Recarga nginx (reload: no corta conexiones) y prueba las dos direcciones.
#
# Uso:  sudo bash nginx_v2_echronometer.sh          → ensayo en seco: muestra el diff, no cambia nada
#       sudo bash nginx_v2_echronometer.sh --apply  → aplica
# Reversa: restaurar el respaldo que indica la salida, «nginx -t» y «systemctl reload nginx».

set -euo pipefail

CONF=/etc/nginx/sites-available/api.echronometer.gelfensteinfarm.com
BACKUP_DIR=/var/backups/nginx
URL=https://api.echronometer.gelfensteinfarm.com
TS=$(date +%Y%m%d_%H%M%S)
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

if [[ $EUID -ne 0 ]]; then echo "ERROR: correr con sudo." >&2; exit 1; fi
if [[ ! -f "$CONF" ]]; then echo "ERROR: no existe $CONF" >&2; exit 1; fi
if grep -qE '^[[:space:]]*location (= )?/v2' "$CONF"; then echo "El bloque /v2 ya está. Nada que hacer."; exit 0; fi

# Una sola ancla: el comentario de la regla de archivos ocultos (2-Dic-2026).
ANCHOR='# Ningún archivo ni carpeta oculta'
ANCHORS=$(grep -cF "$ANCHOR" "$CONF" || true)
if [[ "$ANCHORS" != "1" ]]; then echo "ERROR: se esperaba una sola ancla y hay $ANCHORS. No se toca nada." >&2; exit 1; fi

curl -fsS -o /dev/null http://127.0.0.1:4400/health || { echo "ERROR: el API 2.0 no responde en el 4400. Primero la fase 1." >&2; exit 1; }

NEW=$(mktemp)
trap 'rm -f "$NEW"' EXIT
while IFS= read -r line || [[ -n "$line" ]]; do
  if [[ "$line" == *"$ANCHOR"* ]]; then
    cat <<'BLOCK'
        # El API 2.0 (13-Dic-2026). Lo demás sigue en el API 1.
        location = /v2 { return 301 /v2/; }
        location /v2/ {
              proxy_set_header X-Real-IP $remote_addr;
              proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
              proxy_set_header Host $http_host;
              proxy_read_timeout 300s;
              proxy_pass http://127.0.0.1:4400/;
        }

BLOCK
  fi
  printf '%s\n' "$line"
done <"$CONF" >"$NEW"

echo "Cambio en $CONF:"
diff -u "$CONF" "$NEW" || true
if [[ "$(diff "$CONF" "$NEW" | grep -c '^<' || true)" != "0" ]]; then echo "ERROR: el cambio quitaría líneas. No se toca nada." >&2; exit 1; fi

if [[ $APPLY -eq 0 ]]; then echo; echo "ENSAYO EN SECO: no se cambió nada. Para aplicar: --apply"; exit 0; fi

mkdir -p "$BACKUP_DIR"
BACKUP="$BACKUP_DIR/api.echronometer.gelfensteinfarm.com.backup_${TS}_v2"
cp -p "$CONF" "$BACKUP"
echo "Respaldo: $BACKUP"
# «cat >» conserva el dueño y los permisos del archivo.
cat "$NEW" >"$CONF"
if ! nginx -t; then
  cat "$BACKUP" >"$CONF"
  echo "ERROR: nginx -t falló. Se restauró el respaldo; nginx no se recargó." >&2
  exit 1
fi
systemctl reload nginx
sleep 1
curl -sS -o /dev/null -w 'API 2.0  /v2/health (se espera 200): %{http_code}\n' "$URL/v2/health"
curl -sS -o /dev/null -w 'API 1    /api/help/fetchallhelp:     %{http_code}\n' "$URL/api/help/fetchallhelp"
