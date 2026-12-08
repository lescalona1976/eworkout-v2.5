#!/usr/bin/env bash
# Cierra las rutas públicas peligrosas de api_echronometer (API 1, producción), sin romper la 2.3.1.
# Lo ejecuta Luis en el droplet como lescalona; no necesita sudo (los archivos son suyos).
#
#   bash ~/proteger_migracion_api_echronometer.sh           -> ensayo en seco: muestra el diff, no toca nada
#   bash ~/proteger_migracion_api_echronometer.sh --apply   -> aplica, verifica y, si algo falla, restaura
#
# Qué cambia (inventario backend, 7-Dic-2026):
#   1. src/routes/migration.routes.js
#      - POST /migrate: ahora exige sesión (checkauth) y que el userId del cuerpo sea el del token.
#        La 2.3.1 lo usa para bajar los caballos (sync_service.dart:1662) y siempre manda Bearer con su propio id.
#      - /check, /stats/:userId, /clean/:email y /migrate-notifications: se quitan (responden el 404 del API).
#        Ninguna la llama la 2.3.1 ni el panel; en el log de PM2 solo aparece /migrate.
#   2. src/routes/test.routes.js
#      - POST /fcm-by-user (push a cualquier usuario, sin sesión): se quita. Queda un router vacío (404).
#
# Cómo se aplica:
#   - nodemon vigila src/ y reinicia solo al cambiar un .js. Por eso los archivos nuevos se arman y se
#     revisan fuera de src/, y entran con mv (renombrado atómico, mismo disco).
#   - Si el md5 de los archivos vivos no es el leído el 7-Dic, aborta: alguien los cambió después.
#   - Lo destructivo (sustituir los archivos) va al final, después de todas las comprobaciones.
#   - Si la verificación falla, restaura los respaldos y sale con código distinto de 0.
#
# Códigos de salida: 0 bien; 1 precondición; 2 sintaxis; 3 verificación fallida (restaurado); 4 restauración fallida.
set -euo pipefail

APP="$HOME/api_echronometer"
ROUTES="$APP/src/routes"
PORT=4200
STAMP="$(date +%Y%m%d_%H%M%S)"
TAG="backup_${STAMP}_proteger_migracion"
WORK="$HOME/tmp_proteger_migracion_${STAMP}"
APPLY=0
[[ "${1:-}" == "--apply" ]] && APPLY=1

MIG="$ROUTES/migration.routes.js"
TST="$ROUTES/test.routes.js"
MD5_MIG="26f7c5abac4c183a6863c7473b488493"
MD5_TST="2c0622d1441472069f661a90b026e877"

fail() { echo "ERROR: $2" >&2; exit "$1"; }

# --- 1. Precondiciones --------------------------------------------------------------------------------
[[ -f "$MIG" && -f "$TST" ]] || fail 1 "no encuentro los archivos de rutas en $ROUTES"
[[ "$(md5sum "$MIG" | cut -d' ' -f1)" == "$MD5_MIG" ]] || fail 1 "migration.routes.js cambió desde el 7-Dic; no sigo"
[[ "$(md5sum "$TST" | cut -d' ' -f1)" == "$MD5_TST" ]] || fail 1 "test.routes.js cambió desde el 7-Dic; no sigo"
command -v curl >/dev/null || fail 1 "falta curl"
echo "OK: precondiciones (md5 de los dos archivos vivos coinciden)"

# --- 2. Archivos nuevos, fuera de src/ ----------------------------------------------------------------
mkdir -p "$WORK"
trap 'rm -rf "$WORK"' EXIT

cat > "$WORK/migration.routes.js" <<'EOF'
/**
 * =============================================================================
 * MIGRATION ROUTES - eWorkout v1.0 → v2.0
 * =============================================================================
 * 7-Dic-2026: estas rutas estaban públicas. Se deja solo POST /migrate, con sesión y
 * limitado al propio usuario, porque la 2.3.1 lo usa para bajar sus caballos
 * (sync_service.dart:1662). /check, /stats, /clean y /migrate-notifications se retiran:
 * nadie las llama y /clean borraba cualquier cuenta. Respaldo: migration.routes.js.backup_*.
 */

import express from 'express';
import checkauth from '../middleware/checkauth';
import * as migrationController from '../controllers/migration.controller.js';

const router = express.Router();

// Solo el dueño de la sesión puede pedir sus propios datos.
// Sin userId sigue de largo y el controlador responde 400, como antes.
const onlySelf = (req, res, next) => {
    const userId = req.body ? req.body.userId : undefined;
    if (userId !== undefined && userId !== null && userId !== '' &&
        String(userId) !== String(req.user && req.user.id)) {
        return res.status(403).json({
            success: false,
            message: 'Forbidden'
        });
    }
    next();
};

/**
 * @route   POST /api/migration/migrate
 * @desc    Devuelve (y migra de la v1 si hace falta) los datos del usuario de la sesión
 * @access  Private (checkauth + onlySelf)
 * @body    { userId: string }
 */
router.post('/migrate', checkauth, onlySelf, migrationController.performMigration);

export default router;
EOF

cat > "$WORK/test.routes.js" <<'EOF'
import express from 'express';

// 7-Dic-2026: se retiró POST /fcm-by-user, que mandaba push a cualquier usuario sin sesión.
// El router queda vacío para no tocar app.js; todo /api/test responde el 404 del API.
// Respaldo: test.routes.js.backup_*.
const router = express.Router();

export default router;
EOF

# --- 3. Sintaxis (Node del droplet, como módulo ES; no resuelve imports) --------------------------------
for f in migration.routes test.routes; do
  cp "$WORK/$f.js" "$WORK/$f.check.mjs"
  node --check "$WORK/$f.check.mjs" || fail 2 "sintaxis inválida en $f.js"
done
echo "OK: sintaxis de los dos archivos nuevos"

# --- 4. Diff ------------------------------------------------------------------------------------------
echo "===== diff migration.routes.js"; diff -u "$MIG" "$WORK/migration.routes.js" || true
echo "===== diff test.routes.js";      diff -u "$TST" "$WORK/test.routes.js" || true

if [[ $APPLY -eq 0 ]]; then
  echo
  echo "ENSAYO EN SECO: no se tocó nada. Para aplicar: bash $0 --apply"
  exit 0
fi

# --- 5. Estado antes de aplicar (el API debe responder) -----------------------------------------------
code() { curl -s -o /dev/null -w '%{http_code}' --max-time 10 "$@" || echo 000; }
before=$(code "http://127.0.0.1:$PORT/api/user/me")
[[ "$before" == "401" ]] || fail 1 "el API no responde como se espera antes de aplicar (GET /api/user/me = $before, se espera 401)"
echo "OK: el API responde (GET /api/user/me sin token = 401)"

# El proceso que atiende es el hijo babel-node de nodemon; su PID cambia al reiniciar.
BABEL="$APP/node_modules/@babel/node/lib/_babel-node"
pid() { pgrep -f "$BABEL" | head -1 || true; }
old_pid=$(pid)
[[ -n "$old_pid" ]] || fail 1 "no encuentro el proceso babel-node de api_echronometer"
echo "OK: proceso actual $old_pid"

# --- 6. Respaldo y sustitución (lo destructivo, al final) ----------------------------------------------
cp -p "$MIG" "$MIG.$TAG"
cp -p "$TST" "$TST.$TAG"
echo "Respaldos: $MIG.$TAG"
echo "           $TST.$TAG"

restore() {
  echo "Restaurando respaldos..." >&2
  cp -p "$MIG.$TAG" "$WORK/mig.restore" && mv -f "$WORK/mig.restore" "$MIG" || exit 4
  cp -p "$TST.$TAG" "$WORK/tst.restore" && mv -f "$WORK/tst.restore" "$TST" || exit 4
  echo "Restaurado. nodemon reinicia solo; revisa: pm2 logs api_echronometer --lines 40" >&2
}

chmod 644 "$WORK/migration.routes.js" "$WORK/test.routes.js"
mv -f "$WORK/migration.routes.js" "$MIG"
mv -f "$WORK/test.routes.js" "$TST"
echo "Archivos sustituidos. Espero a que nodemon reinicie..."

# --- 7. Verificación (sin llamar ninguna ruta que escriba) ---------------------------------------------
# Se da por reiniciado cuando el PID cambió, responde 401 y sigue igual 4 s después
# (los dos mv pueden provocar dos reinicios seguidos).
ok=0
for i in $(seq 1 30); do
  sleep 2
  p1=$(pid)
  [[ -n "$p1" && "$p1" != "$old_pid" ]] || continue
  [[ "$(code "http://127.0.0.1:$PORT/api/user/me")" == "401" ]] || continue
  sleep 4
  [[ "$(pid)" == "$p1" && "$(code "http://127.0.0.1:$PORT/api/user/me")" == "401" ]] && { ok=1; break; }
done
[[ $ok -eq 1 ]] || { echo "ERROR: el API no reinició con los archivos nuevos en 60 s" >&2; restore; exit 3; }
echo "OK: nodemon reinició (proceso $old_pid -> $(pid))"

J='Content-Type: application/json'
m_noauth=$(code -X POST -H "$J" -d '{"userId":"00000000-0000-0000-0000-000000000000"}' "http://127.0.0.1:$PORT/api/migration/migrate")
m_check=$(code -X POST -H "$J" -d '{"email":"nobody@example.invalid"}' "http://127.0.0.1:$PORT/api/migration/check")
m_stats=$(code "http://127.0.0.1:$PORT/api/migration/stats/00000000-0000-0000-0000-000000000000")
t_fcm=$(code -X POST -H "$J" -d '{"userId":"00000000-0000-0000-0000-000000000000"}' "http://127.0.0.1:$PORT/api/test/fcm-by-user")

echo "POST /api/migration/migrate sin token = $m_noauth (se espera 401)"
echo "POST /api/migration/check            = $m_check (se espera 404)"
echo "GET  /api/migration/stats/:userId    = $m_stats (se espera 404)"
echo "POST /api/test/fcm-by-user           = $t_fcm (se espera 404)"

if [[ "$m_noauth" == "401" && "$m_check" == "404" && "$m_stats" == "404" && "$t_fcm" == "404" ]]; then
  echo "OK: rutas cerradas y /migrate protegido."
  echo "Falta la prueba con la app: abre la 2.3.1 y comprueba que los caballos bajan."
  exit 0
fi
restore
exit 3
