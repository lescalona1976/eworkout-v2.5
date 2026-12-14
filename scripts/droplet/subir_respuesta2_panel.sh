#!/usr/bin/env bash
# Sube a docs/ del panel PHP de eWorkout la respuesta a su documento 08 (14-Dic-2026). Se corre en la Mac.
# Solo crea 09_RESPUESTA_APP25.md: si ya existe, se para. No toca el código del panel ni la base.
#
# Uso:  bash scripts/droplet/subir_respuesta2_panel.sh           → ensayo: revisa, no escribe
#       bash scripts/droplet/subir_respuesta2_panel.sh --apply   → sube, compara el md5 y comprueba el 403 desde internet
# Salida: 0 bien; 1 algo no cuadra; 2 mal uso.
# Vuelta atrás: borrar docs/09_RESPUESTA_APP25.md del panel.
set -euo pipefail

mode="${1:---dry-run}"
case "$mode" in --dry-run | --apply) ;; *) echo "uso: $0 [--dry-run|--apply]" >&2; exit 2 ;; esac

src="$(cd "$(dirname "$0")/../.." && pwd)/docs/sesiones/RESPUESTA_2_PANEL_20261214.md"
out=09_RESPUESTA_APP25.md
host=lescalona@143.198.238.22
dest=/var/www/apps/eworkout/docs
url=https://apps.gelfensteinfarm.com/eworkout/docs

ssh_() { ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "$@"; }

[ -s "$src" ] || { echo "falta $src" >&2; exit 1; }
if grep -nE 'BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|DO[0-9A-Z]{18}|gh[pousr]_[A-Za-z0-9]{30}|AIza[0-9A-Za-z_-]{30}|(PASSWORD|SECRET|_KEY)=[^ `"]{6,}' "$src"; then
  echo "Parece haber una credencial: se para." >&2; exit 1
fi
[ "$(ssh_ "test -d '$dest' && ! test -e '$dest/$out' && echo libre || echo no")" = libre ] || { echo "$out ya existe o falta $dest: se para." >&2; exit 1; }

echo "Crea $host:$dest/$out ($(wc -c < "$src" | tr -d ' ') bytes)"
if [ "$mode" = "--dry-run" ]; then echo "Ensayo terminado: nada escrito."; exit 0; fi

ssh_ "umask 077; cat > '$dest/.$out.tmp' && mv -n '$dest/.$out.tmp' '$dest/$out'" < "$src"
there=$(ssh_ "md5sum '$dest/$out'" | cut -d' ' -f1)
code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$url/$out" || true)
if [ "$(md5 -q "$src")" != "$there" ] || [ "$code" != 403 ]; then echo "MAL: md5 $there, web $code" >&2; exit 1; fi
echo "Subido: md5 igual y cerrado desde internet."
