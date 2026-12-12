// Prueba del push de la 2.5 en los teléfonos de Luis (11-Dic-2026), antes de desplegar el API 2.0. Corre en la Mac, en solo
// lectura contra `echronometer_test`, y arma los mensajes EXACTOS que mandaría el API 2.0 al crear un trabajo:
// - el texto con `noticeContent` y los datos con `noticeSubject`, del `dist` del API 2.0;
// - la forma con `fcmMessage(..., 'fids')`, un mensaje por FID, como `sendEachForMulticast`;
// - la conversión a REST con `validateMessage` de firebase-admin 14.6 (lo mismo que hace `send` antes del POST).
// No usa ninguna credencial. Escribe el lote en el archivo que se le pase (fuera del repositorio: lleva los FID).
//
//   cd ~/Development/APIs/api_echronometer_v2
//   node --env-file=.env <este archivo> <salida.json> <idUser> <idWorkoutAgendado> <idWorkoutHecho>
//
// Opcional (bandeja, tramo 3c):
// - SOLO=<inicio del FID>: solo a ese teléfono.
// - BANDEJA=1: además guarda la fila del aviso en `echronometer_test` con el mismo `idNotification` del push, como el API 2.0
//   (`WorkoutNotices`). Es la única escritura, y solo en la base de prueba.
import { randomUUID } from 'node:crypto';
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
  const inbox = process.env.BANDEJA === '1';
  if (!inbox) await db.query('SET SESSION TRANSACTION READ ONLY');
  const repo = new WorkoutsRepository(db);
  const only = process.env.SOLO ?? '';
  const fids = (await repo.fcmTokens([idUser])).filter(isFid).filter((fid) => fid.startsWith(only));
  if (fids.length === 0) throw new Error('El usuario no tiene FID');

  const batch = {};
  for (const [name, kind, id] of [['agendado', 'scheduled', scheduledId], ['hecho', 'executed', doneId]]) {
    const subject = await repo.noticeSubject(idUser, id);
    if (!subject) throw new Error(`No existe el trabajo ${id}`);
    const content = noticeContent(kind, subject, idUser);
    const data = Object.fromEntries(Object.entries(content.payload).map(([k, v]) => [k, String(v)]));
    if (inbox) {
      const idNotification = `notif_${randomUUID()}`;
      await repo.saveNotices([idUser], idNotification, content.title, content.body, JSON.stringify(content.payload));
      data.idNotification = idNotification;
      console.log(`${name}: fila de la bandeja ${idNotification}`);
    }
    const notice = {
      title: content.title,
      body: content.body,
      data,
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
