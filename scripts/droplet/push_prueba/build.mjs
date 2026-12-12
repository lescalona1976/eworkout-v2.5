// Prueba del push de la 2.5 en los teléfonos de Luis (11-Dic-2026), antes de desplegar el API 2.0. Corre en la Mac, en solo
// lectura contra `echronometer_test`, y arma los mensajes EXACTOS que mandaría el API 2.0 al crear un trabajo:
// - el texto con `noticeContent` y los datos con `noticeSubject`, del `dist` del API 2.0;
// - la forma con `fcmMessage(..., 'fids')`, un mensaje por FID, como `sendEachForMulticast`;
// - la conversión a REST con `validateMessage` de firebase-admin 14.6 (lo mismo que hace `send` antes del POST).
// No usa ninguna credencial. Escribe el lote en el archivo que se le pase (fuera del repositorio: lleva los FID).
//
//   cd ~/Development/APIs/api_echronometer_v2
//   node --env-file=.env <este archivo> <salida.json> <idUser> <idWorkoutAgendado> <idWorkoutHecho>
import { writeFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const API = `${process.env.HOME}/Development/APIs/api_echronometer_v2`;
const { fcmMessage, isFid } = await import(`${API}/dist/shared/push.js`);
const { noticeContent } = await import(`${API}/dist/modules/workouts/workouts.model.js`);
const { WorkoutsRepository } = await import(`${API}/dist/modules/workouts/workouts.repository.js`);
const require = createRequire(`${API}/package.json`);
const { validateMessage } = require(`${API}/node_modules/firebase-admin/lib/messaging/messaging-internal.js`);
const mysql = require('mysql2/promise');

const [out, idUser, scheduledId, doneId] = process.argv.slice(2);
if (!out || !idUser || !scheduledId || !doneId) throw new Error('uso: build.mjs <salida> <idUser> <agendado> <hecho>');
if (process.env.DB_NAME !== 'echronometer_test') throw new Error('Solo echronometer_test');

const db = mysql.createPool({
  host: process.env.DB_HOST, port: Number(process.env.DB_PORT), user: process.env.DB_USER,
  password: process.env.DB_PASSWORD, database: 'echronometer_test', connectionLimit: 1,
});
try {
  await db.query('SET SESSION TRANSACTION READ ONLY');
  const repo = new WorkoutsRepository(db);
  const fids = (await repo.fcmTokens([idUser])).filter(isFid);
  if (fids.length === 0) throw new Error('El usuario no tiene FID');

  const batch = {};
  for (const [name, kind, id] of [['agendado', 'scheduled', scheduledId], ['hecho', 'executed', doneId]]) {
    const subject = await repo.noticeSubject(idUser, id);
    if (!subject) throw new Error(`No existe el trabajo ${id}`);
    const content = noticeContent(kind, subject, idUser);
    const notice = {
      title: content.title,
      body: content.body,
      data: Object.fromEntries(Object.entries(content.payload).map(([k, v]) => [k, String(v)])),
      threadId: `workout-${subject.idHorse || 'unassigned'}`,
      imageUrl: content.imageUrl,
    };
    const { fids: targets, ...base } = fcmMessage(fids, notice, 'fids');
    batch[name] = targets.map((fid) => {
      const message = structuredClone({ ...base, fid });
      validateMessage(message);
      return message;
    });
    console.log(`${name}: «${notice.title}» · ${notice.body} · foto ${notice.imageUrl ? 'sí' : 'no'} · ${targets.length} teléfonos`);
  }
  writeFileSync(out, JSON.stringify(batch), { mode: 0o600 });
  console.log(`Lote: ${out}`);
} finally {
  await db.end();
}
