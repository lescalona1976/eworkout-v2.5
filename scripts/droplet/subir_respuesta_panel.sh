#!/usr/bin/env bash
# Sube a docs/ del panel PHP de eWorkout la respuesta a su plan y el documento 05 corregido (14-Dic-2026). Se corre en la Mac.
#
# Crea 07_RESPUESTA_PLAN_PANEL.md, que no debe existir, y reemplaza 05 solo si sigue siendo el que subimos (mismo md5).
# No toca el código del panel ni la base.
#
# Uso:  bash scripts/droplet/subir_respuesta_panel.sh           → ensayo: revisa, no escribe
#       bash scripts/droplet/subir_respuesta_panel.sh --apply   → sube, compara el md5 y comprueba el 403 desde internet
# Salida: 0 bien; 1 algo no cuadra; 2 mal uso.
# Vuelta atrás: borrar 07 y volver a subir el 05 anterior, que está en el commit 8d9b618 de este repositorio.
set -euo pipefail

mode="${1:---dry-run}"
case "$mode" in --dry-run | --apply) ;; *) echo "uso: $0 [--dry-run|--apply]" >&2; exit 2 ;; esac

app=$(cd "$(dirname "$0")/../.." && pwd)
host=lescalona@143.198.238.22
dest=/var/www/apps/eworkout/docs
url=https://apps.gelfensteinfarm.com/eworkout/docs
old05=cdc79df926dfa00e424269bebfdd0dd1
src05="$app/docs/sesiones/HANDOFF_PANEL_API2_20261214.md" out05=05_API2_CAMBIOS_PARA_EL_PANEL.md
src07="$app/docs/sesiones/RESPUESTA_PLAN_PANEL_20261214.md" out07=07_RESPUESTA_PLAN_PANEL.md

ssh_() { ssh -o BatchMode=yes -o ConnectTimeout=15 "$host" "$@"; }

for f in "$src05" "$src07"; do [ -s "$f" ] || { echo "falta $f" >&2; exit 1; }; done
if grep -nE 'BEGIN [A-Z ]*PRIVATE KEY|AKIA[0-9A-Z]{16}|DO[0-9A-Z]{18}|gh[pousr]_[A-Za-z0-9]{30}|AIza[0-9A-Za-z_-]{30}|(PASSWORD|SECRET|_KEY)=[^ `"]{6,}' "$src05" "$src07"; then
  echo "Parece haber una credencial: se para." >&2; exit 1
fi

now05=$(ssh_ "md5sum '$dest/$out05'" | cut -d' ' -f1)
[ "$now05" = "$old05" ] || { echo "$out05 cambió en el droplet ($now05): se para." >&2; exit 1; }
[ "$(ssh_ "test -e '$dest/$out07' && echo si || echo no")" = no ] || { echo "$out07 ya existe: se para." >&2; exit 1; }

echo "Destino: $host:$dest"
echo "  reemplaza $out05 ($(wc -c < "$src05" | tr -d ' ') bytes)"
echo "  crea      $out07 ($(wc -c < "$src07" | tr -d ' ') bytes)"
if [ "$mode" = "--dry-run" ]; then echo "Ensayo terminado: nada escrito."; exit 0; fi

# Se escribe aparte y se mueve al final: el archivo nunca queda a medias. Primero el nuevo.
bad=0
for pair in "$src07|$out07" "$src05|$out05"; do
  src=${pair%%|*} out=${pair##*|}
  ssh_ "umask 077; cat > '$dest/.$out.tmp' && mv '$dest/.$out.tmp' '$dest/$out'" < "$src"
  there=$(ssh_ "md5sum '$dest/$out'" | cut -d' ' -f1)
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 20 "$url/$out" || true)
  if [ "$(md5 -q "$src")" = "$there" ] && [ "$code" = 403 ]; then echo "  bien  $out"; else echo "  MAL   $out (md5 $there, web $code)" >&2; bad=1; fi
done
[ "$bad" = 0 ] || { echo "Algo no cuadra: revisar." >&2; exit 1; }
echo "Subidos 2 archivos: md5 igual y cerrados desde internet."
