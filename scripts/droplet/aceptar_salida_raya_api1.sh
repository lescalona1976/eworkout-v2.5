#!/usr/bin/env bash
# API 1 (producción): aceptar la distancia «02 Furlongs Plus», que es salir en la raya. Una sola línea.
# docs/sesiones/360_DATOS_231_20261212.md, § 1: la 2.3.1 la guarda, el API la rechaza con 400 y el trabajo nunca se crea.
# No necesita sudo (el archivo es de lescalona).
#
#   bash aceptar_salida_raya_api1.sh           -> ensayo: no escribe nada en el droplet
#   bash aceptar_salida_raya_api1.sh --apply   -> respalda, aplica, verifica y, si algo falla, restaura
#
# - El cambio: DISTANCE_TYPES de src/controllers/workout.controller.js. La lista de tendencias no se toca: es otra, va por
#   posición y la 2.3.1 calcula las suyas en el teléfono.
# - El ensayo arma el archivo nuevo en memoria, lo analiza con el Babel de la app y pasa por su validación los envíos que el
#   registro guardó como rechazados: antes fallan todos, después ninguno. No imprime sus datos.
# - nodemon reinicia solo al cambiar un .js de src/: el API 1 se corta unos segundos. El archivo entra con mv (atómico).
# - Si el md5 del archivo vivo no es el leído el 12-Dic, aborta.
# - Después, los teléfonos con la 2.3.1 suben solos lo atascado al sincronizar.
#
# Códigos de salida: 0 bien; 1 precondición; 2 el ensayo no da lo esperado; 3 verificación fallida (restaurado); 4 restauración
# fallida.
set -euo pipefail

APP="$HOME/api_echronometer"
export APP
FILE="$APP/src/controllers/workout.controller.js"
MD5="f0ca48342acc454120880bcec5d5aeee"
PORT=4200
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1
fail() { echo "ERROR: $2" >&2; exit "$1"; }

# --- 1. Precondiciones --------------------------------------------------------------------------------
[[ -f "$FILE" ]] || fail 1 "no encuentro $FILE"
[[ "$(md5sum "$FILE" | cut -d' ' -f1)" == "$MD5" ]] || fail 1 "workout.controller.js cambió desde el 12-Dic; no sigo"
echo "OK: el archivo vivo es el leído el 12-Dic"

# --- 2. El archivo nuevo, en memoria, y su prueba. Con OUT, además lo escribe ahí ----------------------
build() {
  node - <<'NODE'
const fs = require('fs');
const { createRequire } = require('module');
const app = process.env.APP;
const need = createRequire(app + '/package.json');
const die = (message) => { console.error('ERROR: ' + message); process.exit(2); };

const before = fs.readFileSync(app + '/src/controllers/workout.controller.js', 'utf8');
const from = "    'Gate A', 'Gate B'\n];";
const to = "    'Gate A', 'Gate B',\n    '02 Furlongs Plus' // Salir en la raya (12-Dic-2026): la 2.3.1 la guarda y aqui se rechazaba\n];";
if (before.split(from).length !== 2) die('la linea que cambia no aparece una sola vez');
const after = before.replace(from, to);
need('@babel/parser').parse(after, { sourceType: 'module' });
console.log('OK: sintaxis del archivo nuevo');
console.log('- ' + from.split('\n')[0].trim());
to.split('\n').slice(0, 2).forEach((line) => console.log('+ ' + line.trim()));

// La validación de verdad: desde las constantes hasta el final de createWorkoutSchema.
const Joi = need('joi');
const schemaOf = (source) => {
  const start = source.indexOf('const SURFACE_TYPES');
  const end = source.indexOf('const shareWorkoutSchema');
  if (start < 0 || end < start) die('no encuentro el esquema');
  return new Function('Joi', source.slice(start, end) + '\nreturn createWorkoutSchema;')(Joi);
};
const options = { abortEarly: false, allowUnknown: true, stripUnknown: true };
const [old, next] = [schemaOf(before), schemaOf(after)];

// Los envíos rechazados que guardó el registro. updateWorkout los escribe como JSON después de «Request body:».
const bodies = new Map();
const lines = fs.readFileSync(process.env.HOME + '/.pm2/logs/api-echronometer-out.log', 'utf8').split('\n');
for (let i = 0; i < lines.length; i++) {
  const at = lines[i].indexOf('Request body: {');
  if (at < 0) continue;
  let json = '{';
  while (++i < lines.length && lines[i] !== '}') json += lines[i] + '\n';
  try { const body = JSON.parse(json + '}'); if (body.id) bodies.set(body.id, body); } catch { /* cortado por otra linea */ }
}
const rejected = (schema) => [...bodies.values()].filter((body) => schema.validate(body, options).error).length;
const [r0, r1] = [rejected(old), rejected(next)];
console.log(`Envios rechazados en el registro: ${bodies.size} trabajos. Con la lista de hoy fallan ${r0}; con la nueva, ${r1}.`);
if (bodies.size === 0 || r0 === 0 || r1 !== 0) die('el ensayo no da lo esperado');

const sample = { idHorse: '', date: '2026-12-12T06:42:10' };
const fails = (schema, distance) => Boolean(schema.validate({ ...sample, distance }, options).error);
if (fails(next, '05 Furlongs') || fails(next, '') || !fails(next, '03 Furlongs Plus')) die('cambio algo mas que la raya');
console.log('OK: 05 Furlongs y vacia siguen entrando; una distancia que no existe sigue fuera');
if (process.env.OUT) fs.writeFileSync(process.env.OUT, after, { flag: 'wx' });
NODE
}
build || exit 2

if [[ $APPLY -eq 0 ]]; then
  echo
  echo "ENSAYO: no se escribió nada. Para aplicar: --apply"
  exit 0
fi

# --- 3. El API debe responder antes -------------------------------------------------------------------
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$@" || true; }
alive() { [[ "$(code "http://127.0.0.1:$PORT/api/user/me")" == "401" ]]; }
BABEL="$APP/node_modules/@babel/node/lib/_babel-node"
pid() { pgrep -f "$BABEL" | head -1 || true; }
alive || fail 1 "el API no responde 401 en GET /api/user/me; no sigo"
old_pid="$(pid)"
[[ -n "$old_pid" ]] || fail 1 "no encuentro el proceso babel-node"
echo "OK: el API responde (proceso $old_pid)"

# --- 4. Respaldo y sustitución (al final) --------------------------------------------------------------
WORK="$(mktemp -d "$HOME/tmp_salida_raya_XXXXXX")"
trap 'rm -rf "$WORK"' EXIT
OUT="$WORK/workout.controller.js" build >/dev/null || fail 2 "no pude armar el archivo nuevo"
chmod 644 "$WORK/workout.controller.js"
# No termina en .js: nodemon reiniciaría también por el respaldo.
BACKUP="$FILE.backup_$(date +%Y%m%d_%H%M%S)_salida_raya"
cp -p "$FILE" "$BACKUP"
[[ "$(md5sum "$BACKUP" | cut -d' ' -f1)" == "$MD5" ]] || fail 1 "el respaldo no quedó igual; no sigo"
echo "Respaldo: $BACKUP"

# Reiniciado: cambió el proceso, responde 401 y sigue igual 4 s después.
restarted() {
  local from="$1" now
  for _ in $(seq 1 30); do
    sleep 2
    now="$(pid)"
    [[ -n "$now" && "$now" != "$from" ]] && alive || continue
    sleep 4
    [[ "$(pid)" == "$now" ]] && alive && return 0
  done
  return 1
}

mv -f "$WORK/workout.controller.js" "$FILE"
echo "Archivo sustituido. Espero a que nodemon reinicie..."
if restarted "$old_pid"; then
  echo "OK: reinició (proceso $old_pid -> $(pid)) y responde"
  echo "md5 nuevo: $(md5sum "$FILE" | cut -d' ' -f1)"
  exit 0
fi

echo "ERROR: no reinició bien en 60 s. Restauro el respaldo." >&2
broken_pid="$(pid)"
cp -p "$BACKUP" "$WORK/restore.js" && mv -f "$WORK/restore.js" "$FILE" || exit 4
restarted "${broken_pid:-0}" || { echo "Restaurado, pero el API no responde: pm2 logs api_echronometer" >&2; exit 4; }
echo "Restaurado: el API responde como antes." >&2
exit 3
