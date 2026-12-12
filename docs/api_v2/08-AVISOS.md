# API 2.0: la bandeja de avisos (`/v2/notifications`)

Fase 6, tramo 3c. Maqueta aprobada: `sesiones/maqueta_bandeja_20261211.html`. El 360 y su 360 empírico de implementación están en `sesiones/360_BANDEJA_20261211.md`. Decisión: doc 01, 11-Dic («La bandeja "Notificaciones"»).

## 1. Fuentes leídas

- **eAuction 2.0, completos:** `src/modules/notifications/*` y sus pruebas. Se copian sus rutas, sus nombres y su forma de respuesta. Cambian la tabla y el código de error (§ 2).
- **El droplet (solo lectura):**
  - `api_echronometer/src/controllers/user.controller.js`, que tiene el mismo md5 en el droplet y en la Mac: las 5 funciones de la bandeja, completas;
  - las rutas, en `user.routes.js` del droplet;
  - el panel PHP, `src/management/notification.php`, el envío manual (líneas 150–200).
- **La 2.3.1:** `notification_repository.dart` y la bandeja, en lectura delegada. «Leída» se manda al revés, comprobado a mano.
- **La base:** la tabla `notification` (`SHOW CREATE TABLE` en `echronometer_test`). Las cifras de producción salen de `prod-read.sh` (§ 6).

## 2. El contrato

Todo con sesión (`Authorization: Bearer`). El usuario sale siempre del token: cada quien ve y cambia solo sus filas. Cada ruta vuelve a leer la cuenta (`requireActiveUser`): bloqueada da 403 `ACCOUNT_DISABLED`.

Un aviso que no existe o es de otro usuario da 404 `NOTIFICATION_NOT_FOUND`, con el mensaje «Notification not found.». En eAuction es `NOT_FOUND`; aquí cada entidad tiene su código (`HORSE_NOT_FOUND`, `WORKOUT_NOT_FOUND`).

| Ruta | Qué hace | Respuesta |
|---|---|---|
| `GET /notifications?page=1&archived=false` | Tus avisos, de 50 en 50, del más nuevo al más viejo. `archived=true` lista solo los archivados | `200 {total, unread, page, pageSize, data:[aviso]}` |
| `GET /notifications/unread-count` | Las no leídas y no archivadas | `200 {unread}` |
| `POST /notifications/read-all` | Marca leídas todas las no archivadas | `200 {updated, unread}` |
| `POST /notifications/archive {ids}` | Archiva de 1 a 200, todo o nada | `200 {archived, unread}`; 404 si alguna no es tuya, y no archiva ninguna |
| `POST /notifications/:id/read` | Marca leída; repetirla da lo mismo | `204` |
| `POST /notifications/:id/restore` | La saca de archivadas | `204` |
| `DELETE /notifications/:id` | **Archiva, no borra**; se deshace con `restore` | `204` |

`page` va de 1 a 10 000. Los esquemas son estrictos: un parámetro de más da 400 `VALIDATION_FAILED`.

**Cada aviso:**

```json
{
  "id": "notif_6f0c…",
  "type": "new_workout",
  "title": "Workout Completed",
  "body": "Karla Mora completed a workout for Luna Tormenta on 12/11/2026",
  "photoUrl": "https://eworkoutspace.sfo3.digitaloceanspaces.com/…jpg",
  "data": { "typeElement": "new_workout", "workoutId": "…", "idHorse": "…", "horseName": "Luna Tormenta",
            "executedDate": "2026-12-11T09:20:00", "executedBy": "…", "executedByName": "Karla Mora" },
  "sentAt": "2026-12-11T14:31:02.000Z",
  "read": false,
  "archived": false
}
```

- **`id`:** es `idNotification`, la llave que ya usan la 2.3.1, el API 1 y el panel. Nunca el `id` autoincremental.
- **`type`:**
  - `new_workout` o `schedule_workout`, según `data.typeElement`;
  - cualquier otra cosa es `general`: el envío manual del panel (`data.type = "manual_notification"`), un tipo desconocido o un `payload` ilegible.
- **`title` y `body`:** como se guardaron, en inglés. La app arma el texto de los avisos de trabajos en su idioma, a partir de `data`, como el aviso corto del push. Los del panel los muestra tal cual.
- **`photoUrl`:** `data.imageUrl` si viene. Si no, `null`.
- **`data`:** el `payload` interpretado, o `null` si no es JSON.
- **`sentAt`:** `registerDate` en UTC. La base guarda la hora de Nueva York, y el API la convierte con `UNIX_TIMESTAMP`, como eAuction.
- **`read`:** `status = 1`. La tabla no tiene hora de lectura, y no se agrega.
- **`archived`:** `archivedAt` no es nulo (migración 005).

## 3. La migración 005 (`migrations/005_notifications.sql`)

Solo crece la base (regla 4):
- **`archivedAt DATETIME NULL`:** archivar guarda la primera hora; recuperar la deja en NULL.
- **Índices** `(idUser, registerDate)` e `(idUser, idNotification)`.

El API 1 y la 2.3.1 no la ven: leen con columnas explícitas. Lo archivado en la 2.5 lo sigue viendo la 2.3.1, como se aceptó en el 360.

Va con su `scripts/check-005.mjs`: ensayo, migración y verificación, como la 004.

**Al desplegar, aparte (`005b`), con el sí de Luis:** se marcan leídas las filas anteriores al despliegue (abierto 1 del 360, aprobado). Se ensaya antes en `echronometer_test`.

## 4. El push lleva el id de su aviso

Al avisar de un trabajo (4.2, `WorkoutNotices`), el API 2.0 genera **un** `notif_<uuid>` por aviso. Lo guarda en todas las filas de los destinatarios y lo manda en `data.idNotification`. Así, al tocar el push, la app marca leída la fila de quien lo tocó, con su `idUser`: `POST /notifications/:id/read`.

Antes, cada fila tenía su propio id, generado por MySQL. Los avisos del API 1 no lo traen y la app simplemente no marca nada.

**El número del ícono (12-Dic):** `badge` lleva los avisos sin leer de cada usuario, los mismos de `/notifications/unread-count`, contando
el que se manda. Va un envío de FCM por cada número distinto. Solo para la 2.5 (FID): a la 2.3.1 le sigue llegando el 1 del API 1.
La app lo corrige al abrir, al leer y al salir de la cuenta. Desde hoy el aviso de un trabajo necesita la migración 005 (`archivedAt`).

## 5. Equivalencia con el API 1

Las 5 rutas del API 1 están en `user.routes.js` y `user.controller.js` del droplet.

| API 1 | API 2.0 | Diferencias |
|---|---|---|
| `POST /api/user/fetchallnotifications {idUser, page, limit, searchKey, isNew}` | `GET /notifications?page&archived` | El usuario sale del token, no del cuerpo. 50 fijos por página, como eAuction. Sin búsqueda: se retiró (abierto 2). Excluye los archivados. Las fechas van en UTC. `id` es `idNotification` |
| `POST /api/user/fetchtotalnotification {idUser, isNew}` | `GET /notifications/unread-count` | Cuenta `status = 0` y no archivadas. En el API 1, `isNew` elegía qué `status` contar |
| `PUT /api/user/setstatusnotification {idUser, idNotification, isNew, isMarkAll}` | `POST /:id/read` y `POST /read-all` | Siempre `status = 1`. El API 1 guardaba `status = isNew`, y la 2.3.1 manda 0 para «leída», así que nunca quedaba leída. El API 1 respondía 200 aunque nada cambiara (mysql2 cuenta las filas encontradas), y la fila seguía sin leer; aquí repetir da 204 |
| `DELETE /api/user/deletenotification` | `DELETE /:id` (archiva), `restore` y `archive` | En el API 1 siempre daba 500 (`userId` no definido) |
| `POST /api/user/fetchnotification {id}` | — | No lo usa la 2.3.1, y no filtraba por usuario |

## 6. Cifras de referencia

**En producción**, el 11-Dic, con `prod-read.sh`:
- 269 filas de 9 usuarios, todas con `status = 0`;
- 230 `new_workout`, 25 `schedule_workout` y 14 del panel;
- la más nueva es del 4-jun-2026;
- por usuario: de 1 a 84.

**En `echronometer_test`:** 272 filas, con 272 `idNotification` distintos.

## 7. Certificación

Todo el 11-Dic, contra `echronometer_test`:

| Prueba | Resultado |
|---|---|
| `scripts/check-005.mjs` (005) | en seco 8/8, aplicada, verificación 6/6; la huella de la tabla no cambió (272 filas) |
| `scripts/check-005.mjs` (005b, corte del ensayo) | en seco 272 filas por marcar, aplicada, verificación 4/4; la huella sin `status` no cambió |
| `npm run check` (pruebas unitarias, tipos y lint) | 211/211, 13 de ellas nuevas en `tests/notifications.test.ts` |
| `scripts/certify-notifications.mjs` | 41/41; limpieza completa y huella de los demás usuarios sin cambio |
| `scripts/compare-v1/notifications.mjs` (contra el API 1 con el controlador igual al del droplet, md5 comparado) | 11/11; 250 campos iguales. Medianas: lista 836 ms frente a 600 ms del API 1; contador 720 ms frente a 598 ms |
| `scripts/certify-workouts.mjs` (el id compartido del aviso) | 196/196; las filas de un envío comparten `idNotification` y el push lo lleva |
| Postman, `scripts/postman-e2e.mjs` | 77/77, con las 6 nuevas (57.1 a 57.6) |

En producción, al desplegar y con el sí de Luis: la 005 y la 005b con el corte real.
