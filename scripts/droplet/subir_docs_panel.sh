#!/usr/bin/env bash
# Sube a docs/ del panel PHP de eWorkout la documentación del API 2.0 (14-Dic-2026). Se corre en la Mac.
#
# Solo crea archivos nuevos: si alguno ya existe en el droplet, se para y no sube nada. No toca el código del panel ni la base.
# Todo va en .md y .sql, que nginx no sirve, y con permiso 600, porque docs/ está dentro del sitio web.
#
# Uso:  bash scripts/droplet/subir_docs_panel.sh           → ensayo: revisa y muestra la lista, no escribe
#       bash scripts/droplet/subir_docs_panel.sh --apply   → sube, compara el md5 y comprueba el 403 desde internet
# Salida: 0 bien; 1 algo no cuadra; 2 mal uso.
# Vuelta atrás: borrar docs/05_API2_CAMBIOS_PARA_EL_PANEL.md y docs/api_v2/ del panel; antes no existían.
set -euo pipefail

mode="${1:---dry-run}"
case "$mode" in --dry-run | --apply) ;; *) echo "uso: $0 [--dry-run|--apply]" >&2; exit 2 ;; esac

app=$(cd "$(dirname "$0")/../.." && pwd)
api="$HOME/Development/APIs/api_echronometer_v2"
host=lescalona@143.198.238.22
dest=/var/www/apps/eworkout/docs
url=https://apps.gelfensteinfarm.com/eworkout/docs

ssh_() { ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "$@"; }

# origen|destino dentro de docs/
list=("$app/docs/sesiones/HANDOFF_PANEL_API2_20261214.md|05_API2_CAMBIOS_PARA_EL_PANEL.md")
for f in 01-ACCESO 02-MAS 03-CABALLOS 04-TRABAJOS 08-AVISOS 09-EN_VIVO; do
  list+=("$app/docs/api_v2/$f.md|api_v2/$f.md")
done
for f in 001_access 002_horses 002b_horses_triggers 002c_003c_updated_from_last_change 003_workouts 003b_workouts_triggers \
  004_workout_utc_offset 005_notifications 005b_notifications_old_read 006_live; do
  list+=("$api/migrations/$f.sql|api_v2/migraciones/$f.sql")
done

stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
mkdir -p "$stage/api_v2/migraciones"
for item in "${list[@]}"; do
  src=${item%%|*} out=${item##*|}
  [ -f "$src" ] || { echo "falta $src" >&2; exit 1; }
  cp "$src" "$stage/$out"
done

# Ninguna credencial: llaves privadas, llaves de Spaces o AWS, tokens de GitHub, o una clave con su valor.
if grep -rnE 'BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|DO[0-9A-Z]{18}|gh[pousr]_[A-Za-z0-9]{30}|AIza[0-9A-Za-z_-]{30}|(PASSWORD|SECRET|_KEY)=[^ `"]{6,}' "$stage"; then
  echo "Parece haber una credencial: se para." >&2; exit 1
fi

# Nada de esto debe existir ya.
[ "$(ssh_ "test -d '$dest' && echo si || echo no")" = si ] || { echo "no existe $dest" >&2; exit 1; }
found=$(ssh_ "ls -d '$dest/05_API2_CAMBIOS_PARA_EL_PANEL.md' '$dest/api_v2' 2>/dev/null || true")
[ -z "$found" ] || { echo "Ya existe en el droplet: $found. Se para." >&2; exit 1; }

echo "Destino: $host:$dest"
for item in "${list[@]}"; do
  out=${item##*|}
  printf '  %7s bytes  %s\n' "$(wc -c < "$stage/$out" | tr -d ' ')" "$out"
done
if [ "$mode" = "--dry-run" ]; then echo "Ensayo terminado: ${#list[@]} archivos, nada escrito."; exit 0; fi

ssh_ "umask 077; mkdir -p '$dest/api_v2/migraciones'"
for item in "${list[@]}"; do
  out=${item##*|}
  ssh_ "umask 077; cat > '$dest/$out'" < "$stage/$out"
done

bad=0
for item in "${list[@]}"; do
  out=${item##*|}
  here=$(md5 -q "$stage/$out")
  there=$(ssh_ "md5sum '$dest/$out'" | cut -d' ' -f1)
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$url/$out" || true)
  if [ "$here" = "$there" ] && [ "$code" = 403 ]; then echo "  bien  $out"; else echo "  MAL   $out (md5 $there, web $code)" >&2; bad=1; fi
done
ssh_ "ls -lR '$dest/05_API2_CAMBIOS_PARA_EL_PANEL.md' '$dest/api_v2'"
[ "$bad" = 0 ] || { echo "Algo no cuadra: revisar." >&2; exit 1; }
echo "Subidos ${#list[@]} archivos: md5 igual y cerrados desde internet."
