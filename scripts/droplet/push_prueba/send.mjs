// Prueba del push de la 2.5 (11-Dic-2026): corre EN EL DROPLET, leída por stdin (no se guarda ningún archivo allá), con el Node
// del API 1 (v18). Toma la cuenta de servicio de eWorkout que ya usa el API 1 (la ruta sale de su .env; el contenido nunca se
// imprime), pide un token de acceso con firebase-admin 13.5 del API 1 y hace el mismo POST que firebase-admin 14.6:
// `https://fcm.googleapis.com/v1/projects/<proyecto>/messages:send` con `{ message }`.
// No toca la base ni escribe en el droplet.
//
// Entradas por entorno: LOTE (el JSON de build.mjs en base64), CUAL (agendado | hecho), MODO (ensayo | enviar).
// En «ensayo» va `validate_only: true`: FCM valida el mensaje y el FID, y no entrega nada.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';

const API1 = '/home/lescalona/api_echronometer';
const require = createRequire(`${API1}/package.json`);
const { cert } = require('firebase-admin/app');

const mode = process.env.MODO;
const which = process.env.CUAL;
if (!['ensayo', 'enviar'].includes(mode)) throw new Error('MODO debe ser ensayo o enviar');
const batch = JSON.parse(Buffer.from(process.env.LOTE ?? '', 'base64').toString('utf8'));
const messages = batch[which];
if (!Array.isArray(messages) || messages.length === 0) throw new Error(`No hay mensajes «${which}»`);

const envLine = readFileSync(`${API1}/.env`, 'utf8').split('\n').find((line) => line.startsWith('FIREBASE_SERVICE_ACCOUNT_PATH='));
if (!envLine) throw new Error('FIREBASE_SERVICE_ACCOUNT_PATH no está en el .env del API 1');
let path = envLine.slice('FIREBASE_SERVICE_ACCOUNT_PATH='.length).trim().replace(/^["']|["']$/g, '');
if (!path.startsWith('/')) path = `${API1}/${path}`;
const projectId = JSON.parse(readFileSync(path, 'utf8')).project_id;
if (projectId !== 'eworkout-push-notifications') throw new Error(`Proyecto inesperado: ${projectId}`);

const { access_token: token } = await cert(path).getAccessToken();
let failures = 0;
for (const message of messages) {
  const response = await fetch(`https://fcm.googleapis.com/v1/projects/${projectId}/messages:send`, {
    method: 'POST',
    headers: { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(mode === 'ensayo' ? { message, validate_only: true } : { message }),
  });
  const text = await response.text();
  const fid = `${message.fid.slice(0, 4)}…`;
  if (response.ok) {
    console.log(`${mode} ${which} → ${fid}: ${response.status} OK`);
  } else {
    failures++;
    console.log(`${mode} ${which} → ${fid}: ${response.status} ${text.slice(0, 300)}`);
  }
}
process.exit(failures === 0 ? 0 : 1);
