#!/usr/bin/env bash
# Cierra en nginx los archivos de apps.gelfensteinfarm.com que no son páginas web (7-Dic-2026, Luis).
#
# Por qué: el sitio sirve toda la carpeta /var/www/apps, y se podían descargar desde internet llaves de Firebase,
# documentos con claves, logs, scripts, datos y un phpinfo. Ver docs/sesiones/TRABAJO_20261207.md de eWorkout 2.5.
#
# Qué hace:
#   1. Crea el snippet /etc/nginx/snippets/apps-deny-private.conf con las reglas de bloqueo.
#   2. Agrega una sola línea «include» antes del primer «location / {» del sitio.
#   3. Valida con «nginx -t». Si falla, restaura el respaldo y no recarga.
#   4. Recarga nginx (reload: no corta conexiones).
#
# Uso:  sudo bash cerrar_archivos_privados_apps.sh          → ensayo en seco: muestra el diff, no cambia nada
#       sudo bash cerrar_archivos_privados_apps.sh --apply  → aplica
# Reversa: restaurar el respaldo que indica la salida y «systemctl reload nginx».

set -euo pipefail

CONF=/etc/nginx/sites-available/apps.gelfensteinfarm.com
SNIP=/etc/nginx/snippets/apps-deny-private.conf
INCLUDE_LINE=$'\tinclude snippets/apps-deny-private.conf;'
BACKUP_DIR=/var/backups/nginx
TS=$(date +%Y%m%d_%H%M%S)
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

if [[ $EUID -ne 0 ]]; then echo "ERROR: correr con sudo." >&2; exit 1; fi
if [[ ! -f "$CONF" ]]; then echo "ERROR: no existe $CONF" >&2; exit 1; fi

# Ya aplicado: no se repite.
if grep -qF 'apps-deny-private.conf' "$CONF"; then
  echo "Ya está incluido en $CONF. Nada que hacer."; exit 0
fi

# Debe existir exactamente un «location / {» como ancla.
ANCHORS=$(grep -cE '^[[:space:]]*location / \{' "$CONF" || true)
if [[ "$ANCHORS" != "1" ]]; then
  echo "ERROR: se esperaba un solo 'location / {' y hay $ANCHORS. No se toca nada." >&2; exit 1
fi

read -r -d '' SNIPPET <<'EOF' || true
# Archivos de apps.gelfensteinfarm.com que no son páginas web: nunca se sirven (7-Dic-2026, Luis).
# PHP los sigue leyendo desde el disco; esto solo cierra la descarga por internet.

# Credenciales, documentos, logs, scripts, datos y configuración.
location ~* \.(md|log|sh|sql|json|lock|conf|ini|ya?ml|txt|py|pem|key|p8|p12|jks|env|dist)$ {
	deny all;
}

# Carpetas de credenciales de los paneles.
location ^~ /eauction/src/credentials/ {
	deny all;
}
location ^~ /eworkout/src/credentials/ {
	deny all;
}

# Diagnóstico de PHP y sesiones del panel.
location = /info.php {
	deny all;
}
location ^~ /temp/ {
	deny all;
}
EOF

# Copia de trabajo para mostrar el cambio sin tocar el original.
WORK=$(mktemp)
trap 'rm -f "$WORK"' EXIT
cp -p "$CONF" "$WORK"
# GNU sed: inserta la línea antes de la primera coincidencia del ancla.
sed -i "0,/^[[:space:]]*location \/ {/s//${INCLUDE_LINE//\//\\/}\n\n&/" "$WORK"

echo "=== Cambio en $CONF ==="
diff -u "$CONF" "$WORK" || true   # diff sale con 1 cuando hay diferencias: es lo esperado
echo
echo "=== Snippet nuevo $SNIP ==="
printf '%s\n' "$SNIPPET"
echo

if [[ $APPLY -eq 0 ]]; then
  echo "Ensayo en seco: no se cambió nada. Para aplicar: sudo bash $0 --apply"; exit 0
fi

if [[ -e "$SNIP" ]]; then echo "ERROR: $SNIP ya existe. Revisar antes de seguir." >&2; exit 1; fi

mkdir -p "$BACKUP_DIR"
BACKUP="$BACKUP_DIR/apps.gelfensteinfarm.com.backup_${TS}_cerrar_privados"
cp -p "$CONF" "$BACKUP"
echo "Respaldo: $BACKUP"

printf '%s\n' "$SNIPPET" > "$SNIP"
cp "$WORK" "$CONF"

if nginx -t; then
  systemctl reload nginx
  echo "OK: nginx validado y recargado."
else
  echo "ERROR: nginx -t falló. Restaurando el respaldo." >&2
  cp -p "$BACKUP" "$CONF"
  rm -f "$SNIP"
  nginx -t && echo "Restaurado: la configuración quedó como antes (sin recargar)." >&2
  exit 1
fi
