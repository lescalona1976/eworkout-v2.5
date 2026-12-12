// Prueba del push «en vivo» en el iPhone de Luis (12-Dic-2026), antes de desplegar el API 2.0. Corre en la Mac, en SOLO LECTURA
// contra `echronometer_test`, y arma el mensaje EXACTO que mandaría el API 2.0 (`live.notices.ts`):
// - el texto y los datos con `liveNotice`, la forma con `fcmMessage(..., 'fids')` y la conversión a REST con `validateMessage`.
// - un solo destino: el FID de la sesión de iOS de Luis. Si no hay exactamente uno, no arma nada.
// No usa ninguna credencial. El lote lleva el FID: se escribe fuera del repositorio.
//
//   node --env-file=.env build_live.mjs <salida.json> ensayo   → con la última transmisión, aunque ya haya terminado
//   node --env-file=.env build_live.mjs <salida.json> esperar  → espera hasta 10 minutos a que otra cuenta empiece una y la usa
import { writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const API = `${process.env.HOME}/Development/APIs/api_echronometer_v2`;
const { fcmMessage, isFid } = await import(`${API}/dist/shared/push.js`);
const { LIVE_TIMEOUT_SECONDS, liveNotice } = await import(`${API}/dist/modules/live/live.model.js`);
const { WorkoutsRepository } = await import(`${API}/dist/modules/workouts/workouts.repository.js`);
const require = createRequire(`${API}/package.json`);
const { validateMessage } = require(`${API}/node_modules/firebase-admin/lib/messaging/messaging-internal.js`);
const mysql = require('mysql2/promise');

const RECEIVER = '1831866a-d0a8-4100-b0fe-c15962da7c93'; // la cuenta de Luis
const WAIT_MS = 10 * 60 * 1000;
const EVERY_MS = 2000;

const [out, mode] = process.argv.slice(2);
if (!out || !['ensayo', 'esperar'].includes(mode)) throw new Error('uso: build_live.mjs <salida> ensayo|esperar');
if (process.env.DB_NAME !== 'echronometer_test') throw new Error('Solo echronometer_test');

const db = await mysql.createConnection({
  host: process.env.DB_HOST, port: Number(process.env.DB_PORT), user: process.env.DB_USER,
  password: process.env.DB_PASSWORD, database: 'echronometer_test',
});
const all = async (sql, values = []) => (await db.query(sql, values))[0];

// Los caballos de la transmisión que Luis puede mirar, en su orden: si no hay ninguno, el API no le avisaría.
const FIND = `SELECT l.id, l.phase, l.createdBy, u.firstName, u.lastName
                FROM live l JOIN user u ON u.id = l.createdBy
               WHERE l.createdBy <> ? AND EXISTS (SELECT 1 FROM livehorse lh JOIN userhorse uh ON uh.idHorse = lh.idHorse
                     WHERE lh.idLive = l.id AND uh.idUser = ? AND uh.accessType NOT IN ('Blocked', 'Suspended'))`;
const latest = async () =>
  (await all(`${FIND} ${mode === 'esperar' ? "AND l.endedAt IS NULL AND l.phase <> 'stopped' AND TIMESTAMPDIFF(SECOND, l.receivedAt, CURRENT_TIMESTAMP(3)) BETWEEN 0 AND 30" : ''} ORDER BY l.registerDate DESC LIMIT 1`, [RECEIVER, RECEIVER]))[0];

try {
  await db.query('SET SESSION TRANSACTION READ ONLY');
  const phones = (await all("SELECT fcmToken, deviceModel FROM user_session WHERE idUser = ? AND platform = 'iOS' AND fcmToken IS NOT NULL", [RECEIVER])).filter((row) => isFid(row.fcmToken));
  if (phones.length !== 1) throw new Error(`Se esperaba un solo iPhone con FID y hay ${phones.length}`);

  let live = await latest();
  if (!live && mode === 'esperar') {
    console.log('Esperando a que empiece la transmisión…');
    const until = Date.now() + WAIT_MS;
    while (!live && Date.now() < until) {
      await new Promise((resolve) => setTimeout(resolve, EVERY_MS));
      live = await latest();
    }
  }
  if (!live) throw new Error('No hay transmisión: no se armó nada');

  const horses = await all(
    `SELECT h.id AS idHorse, h.name FROM livehorse lh JOIN horse h ON h.id = lh.idHorse
       JOIN userhorse uh ON uh.idHorse = h.id AND uh.idUser = ? AND uh.accessType NOT IN ('Blocked', 'Suspended')
      WHERE lh.idLive = ?`, [RECEIVER, live.id]);
  // El número del ícono que ya tenía, con la misma consulta del API.
  const unread = (await new WorkoutsRepository(db).pushTargets([RECEIVER])).find((item) => item.token === phones[0].fcmToken)?.unread;
  if (unread === undefined) throw new Error('El FID del iPhone no está en usertoken: el API no le avisaría');
  const name = [live.firstName, live.lastName].filter(Boolean).join(' ').trim();
  const { title, body, data } = liveNotice(live, { idUser: RECEIVER, horses }, { idUser: live.createdBy, name });
  const notice = { title, body, data, threadId: `live-${live.id}`, imageUrl: null, badge: Number(unread), ttlSeconds: LIVE_TIMEOUT_SECONDS };
  const { fids, ...base } = fcmMessage([phones[0].fcmToken], notice, 'fids');
  const message = structuredClone({ ...base, fid: fids[0] });
  validateMessage(message);
  writeFileSync(out, JSON.stringify({ vivo: [message] }), { mode: 0o600 });
  console.log(`«${title}» · ${body} · a ${phones[0].deviceModel} (${fids[0].slice(0, 4)}…) · transmisión ${live.id.slice(0, 8)} · número del ícono ${unread}`);
} finally {
  await db.end();
}
