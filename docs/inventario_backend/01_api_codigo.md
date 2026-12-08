# Inventario del backend 01: código de `api_echronometer`

- **Fecha:** lunes 7-dic-2026, 16:29 (CST, `TZ=America/Costa_Rica date`).
- **Fuente:** copia del droplet tomada el 7-dic-2026, que es la fuente de verdad, en
  `scratchpad/droplet_api_echronometer/src`. Solo se leyó.
- **Contraste:** la copia de la Mac (`~/Development/APIs/api_echronometer`), atrasada, solo para la sección 11.
- **Modelo de formato:** `eauction/v2.0/eauction/docs/04-INVENTARIO_BACKEND.md`.
- **Regla de este documento:** no copia credenciales, claves, tokens, IP ni correos. Donde el código los tiene se escribe
  «[credencial omitida]» o «[correos omitidos]».
- **Estado:** todo lo marcado **Deducido** sale de leer el código y falta certificarlo contra la base o con una llamada real
  (regla de oro del API 2.0).

---

## 1. Archivos leídos

### Leídos completos (37 de 37 archivos `.js` del API vivo, más `package.json`)

| Archivo | Líneas |
|---|---:|
| `src/app.js` | 206 |
| `src/index.js` | 102 |
| `src/middleware/checkauth.js` | 313 |
| `src/database/database.js` | 77 |
| `src/database/database_legacy.js` | 74 |
| `src/libs/firebase-admin.js` | 76 |
| `src/libs/multer.js` | 139 |
| `src/libs/nodemailer.js` | 227 |
| `src/libs/recaptcha.js` | 75 |
| `src/services/push-notification.service.js` | 208 |
| `src/services/fcm.service.js` | 347 |
| `src/services/migration.service.js` | 663 |
| `src/routes/contact.routes.js` | 16 |
| `src/routes/help.routes.js` | 22 |
| `src/routes/horse.routes.js` | 159 |
| `src/routes/migration.routes.js` | 64 |
| `src/routes/test.routes.js` | 32 |
| `src/routes/trend.routes.js` | 98 |
| `src/routes/user.routes.js` | 117 |
| `src/routes/utilities.routes.js` | 62 |
| `src/routes/workout.routes.js` | 336 |
| `src/controllers/help.controller.js` | 77 |
| `src/controllers/contact.controller.js` | 298 |
| `src/controllers/utilities.controller.js` | 586 |
| `src/controllers/migration.controller.js` | 440 |
| `src/controllers/workout_stream.controller.js` | 703 |
| `src/controllers/horse.controller.js` | 1685 |
| `src/controllers/trend.controller.js` | 2028 |
| `src/controllers/user.controller.js` | 2632 |
| `src/controllers/workout.controller.js` | 2950 |
| `cleanup_fcm.js` (raíz, fuera de `src`) | 46 |
| `package.json` | — |

Son 35 archivos de `src` (todos) más `cleanup_fcm.js` y `package.json`.

### No leídos (solo listados)

- `scripts/`: `migrate_all_v1_to_v2.js` (1049), `rollback_migration.js` (151), `validate_migration.js` (313),
  `fix_workouttime_decimals.js` (160), `cleanup_fcm_tokens.js` (99), `migrate_email_verification.js` (382). Son de
  mantenimiento y no los monta Express.
- Las vistas EJS (`views/`), los `.backup` y `database/migrations/2026-05-20_contact_messages.sql`.
- **No existen** `validators/` ni `schemas/`: cada controlador define sus esquemas Joi arriba del archivo.

### Fuentes de «quién la llama»

- `docs/inventario_231/05_datos_sync_api_push.md`, «Contrato con el API» y «Métodos de ApiDataBase sin llamadores».
- Verificado con grep en la 2.3.1: la cola `userhorseworkout` llama `POST /api/workout/:id/status`
  (`sync_service.dart:1250`). Lo que decía `lectura_231` sobre un `PUT /:id/favorite` es viejo y queda corregido.

---

## 2. Arranque y middleware

### Stack (`package.json`)

- Express 4 ejecutado con `babel-node` (sin compilación previa, sin TypeScript).
- `mysql2` con pool de promesas; `multipleStatements: true` y `dateStrings` (`database/database.js`).
- Un segundo pool hacia la base v1 legada (`database/database_legacy.js`), que usan signin, forgotPassword y migración.
- Joi 17 con `abortEarly:false`, `allowUnknown:true`, `stripUnknown:true` en todos los controladores.
- `jsonwebtoken`, `bcrypt` y MD5 (`crypto`).
- `multer-s3` sobre DigitalOcean Spaces, `firebase-admin`, `nodemailer` (Gmail), EJS, `helmet`, `express-rate-limit`,
  `morgan`.
- `index.js`: `unhandledRejection` solo escribe en el log; `uncaughtException` termina el proceso (lo levanta PM2).

### Orden de montaje en `app.js`

| # | Pieza | Líneas | Nota |
|---|---|---|---|
| 1 | `dotenv`, import de `libs/firebase-admin` | inicio | Firebase se inicializa al importar |
| 2 | `app.set('trust proxy', 1)` | — | detrás de Nginx |
| 3 | `express.json` y `urlencoded` con **límite de 200 MB** | 53 | |
| 4 | `morgan('dev')` | — | |
| 5 | CORS manual: `Access-Control-Allow-Origin: *`, OPTIONS responde 200 | 66-77 | sin lista de orígenes |
| 6 | `helmet` con CSP: `'unsafe-inline'`, `frame-src *` | — | CSP pensada para las vistas web |
| 7 | Estáticos `/assets` y `/.well-known` | — | App Links y Universal Links |
| 8 | Límite de 1000 peticiones cada 15 min por IP en `/api/` | 109-119 | el comentario dice 100 |
| 9 | Vistas EJS: `/`, `/termsandconditions`, `/privacypolicy`, `/deleteaccount` | — | |
| 10 | Middleware de depuración para `DELETE` de workout | 145-153 | existe por la colisión de la sección 3.4 |
| 11 | Rutas: `help`, `user`, `horse`, `trend`, `workout`, `test`, `utilities`, `migration` | — | |
| 12 | `contact` con su propio límite de 5 cada 15 min | 170-177 | |
| 13 | 404 `app.use('*')` → `{success:false, message:'Route not found'}` | — | |
| 14 | Manejador de errores: oculta el mensaje en producción | — | |

### Patrones comunes de los controladores

- Respuesta: `{success, message, data?, total?, errors?}` con mensajes en inglés y **sin `code`**. La app decide buscando el
  número del estado dentro del texto del error.
- `sendResponseWithTokenCheck` (horse:88, user:233, workout:208, trend:102, utilities:68) añade `newToken` al cuerpo si
  `checkauth` dejó uno renovado.
- Identidad: unos handlers usan `req.user.id`; otros, `idUser` o `id` del cuerpo (ver defectos).
- Transacciones: `pool.query('START TRANSACTION')` sobre el pool, sin conexión dedicada (sección 10).

---

## 3. Rutas

### 3.1 Conteo

| Grupo | Archivo de rutas | Rutas |
|---|---|---:|
| contact | `contact.routes.js` | 1 |
| help | `help.routes.js` | 1 |
| test | `test.routes.js` | 1 |
| migration | `migration.routes.js` | 5 |
| user | `user.routes.js` | 28 |
| horse | `horse.routes.js` | 26 |
| workout | `workout.routes.js` | 49 |
| trend | `trend.routes.js` | 20 |
| utilities | `utilities.routes.js` | 10 |
| **Total API** | | **141** |
| Vistas EJS | `app.js` | 4 |
| **Total** | | **145** (más estáticos) |

De las 141, **la app 2.3.1 llama 48**; otras 2 las usan el correo de verificación y el sitio web. Las 91 restantes son legadas, duplicadas, de prueba o sin llamador.

### 3.2 Leyenda de las tablas

- **Auth:** `JWT` = `checkauth`; `opc` = `optionalAuth`; `—` = sin autenticación.
- **Val.:** nombre del esquema Joi; `—` = sin validación.
- **Identidad:** `tok` = `req.user.id`; `cuerpo` = `idUser` o `id` del cuerpo (IDOR); `param` = de la URL.
- **Permiso:** `O/T` = `checkHorsePermission` o `checkWorkoutPermission` con `['Owner','Trainer']`; `existe` = el helper sin
  requisitos, que devuelve verdadero si el registro existe (horse:120, workout:256-297); `—` = ninguno.
- **Tx:** `F` = transacción falsa sobre el pool; `—` = sin transacción. **No hay ninguna transacción real en el API.**
- **Llama:** archivo de la 2.3.1, `muerta` = método de `ApiDataBase` sin llamador, `nadie` = ni siquiera hay método.
- **Estado:** `OK`, `rota`, `tapada` (otra ruta definida antes la intercepta), `410`, `dup` (alias de otra), `legado`.

Las líneas de handler son del controlador del droplet.

### 3.3 user (`/api/user`, `user.routes.js`)

| Método | Ruta | Handler | Auth | Val. | Identidad | Permiso | Tablas | Tx | Respuesta | Códigos | Llama | Estado |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| POST | `/signin` | user:349 `singIn` | — | `singInSchema` | correo | — | user, v1.user, accesslog | — | `{token, user, needsInitialSync}` | 200, 400, 401, 403, 500 | `user_provider.dart:618` | OK; ver 4 |
| POST | `/signup` | user:480 `singUp` | — | `userSchema` | `id` del cliente | — | user, accesslog | — | `{token, user}` | 201, 400, 409, 500 | `user_provider.dart:735` | OK; BCC [correos omitidos] |
| POST | `/forgotpassword` | user:624 | — | `emailSchema` | correo | — | user, v1.user | — | `{success}` | 200, 404, 500 | `user_provider.dart:790, 803` | **inseguro** (4) |
| GET | `/email` | user:2469 `verifyEmail` | — | token en query | token | — | user | — | página EJS | 200, 400 | enlace del correo | OK |
| POST | `/resend-verification` | user:2266 | JWT | — | tok | — | user | — | `{success}`, 429 `retryAfterSeconds` | 200, 429 | `user_provider.dart:1271` | OK; límite en `Map` |
| POST | `/change-email` | user:2363 | JWT | `changeEmailSchema` | tok | contraseña | user | — | `{success}` | 200, 401, 409 | `user_provider.dart:1308` | OK |
| GET | `/verify-token` | user:1607 | JWT | — | tok | — | — | — | `{valid, user}` | 200 | muerta | sin uso |
| POST | `/refresh-token` | user:1637 | JWT | — | tok | — | user | — | `{token}` | 200 | muerta | renueva sin fin |
| POST | `/fetchuser` | user:766 | JWT | `idSchema` | **cuerpo** | — | user | — | `{data: user}` | 200, 404 | nadie | **IDOR** |
| PUT | `/profileuser` | user:841 | JWT | `profileUpdateSchema` | tok | — | user | — | `{success}` | 200 | nadie | **rota** (870) |
| DELETE | `/deleteaccount` | user:1068 | JWT | `idSchema` | **cuerpo** | — | accesslog, usertoken, notification | F | — | 500 | nadie | **crítica** |
| GET | `/me` | user:807 `fetchCurrentUser` | JWT | — | tok | — | user | — | `{success, user}` | 200, 404 | arranque, descarga inicial | OK |
| PUT | `/me` | user:947 `updateCurrentUserProfile` | JWT | `profileUpdateSchema` | tok | — | user | — | `{success, user}` | 200, 400 | cola `user` | OK; acepta `__KEEP_CURRENT_PASSWORD__` |
| DELETE | `/me` | user:1145 `deleteCurrentUserAccount` | JWT | contraseña | tok | contraseña | user y dependientes | F (1205) | `{success}` | 200, 401 | `user_provider.dart:1112` | borrado físico |
| POST | `/setusertoken` | user:1262 | JWT | `tokenSchema` | **cuerpo** | — | usertoken (`device`) | — | `{success}` | 200 | nadie | **IDOR** |
| POST | `/setuseraccesslog` | user:1521 | JWT | `setUserAccessLogSchema` | **cuerpo** | — | accesslog | — | `{success}` | 200 | muerta | IDOR |
| POST | `/device-token` | user:1328 `setCurrentUserToken` | JWT | `tokenSchema` | tok | — | usertoken | — | `{success}` | 200 | muerta | dup de fcm-token |
| PUT | `/fcm-token` | user:1408 `updateFcmToken` | JWT | `fcmTokenSchema` | tok | — | usertoken (`fcm`) | — | `{success}` | 200, 201 | `push_notification_service.dart:151` | no deduplica entre usuarios |
| PUT | `/setartgallery` | user:1697 | JWT | `artGallerySchema` | **cuerpo** | — | artgallery | — | `{success}` | 200 | `artgallery_provider.dart:227` | IDOR |
| POST | `/fetchartgalleryrating` | user:1783 | JWT | `artGallerySchema` | cuerpo | — | artgallery | — | `{data[]}` | 200 | `artgallery_provider.dart:163` | OK salvo identidad |
| POST | `/fetchnotification` | user:1868 | JWT | `notificationSchema` | cuerpo | — | notification | — | `{data}` | 200, 404 | muerta | **rota**: usa `value.id`, que el esquema quita |
| POST | `/fetchallnotifications` | user:1907 | JWT | `searchNotificationSchema` | **cuerpo** (1924) | — | notification | — | `{total, data[]}` | 200 | PULL cada 5 min | **IDOR** |
| POST | `/fetchtotalnotification` | user:2039 | JWT | — | **cuerpo** (2050) | — | notification | — | `{total}` | 200 | insignia | IDOR |
| PUT | `/setstatusnotification` | user:1976 | JWT | `notificationSchema` | **cuerpo** (1990-2006) | — | notification | — | `{success}` | 200, 400 | cola `notification` | IDOR |
| DELETE | `/deletenotification` | user:2071 | JWT | `notificationSchema` | — | — | notification, sharehorse, shareworkout | — | — | **siempre 500** | cola `notification` | **rota** (2093, 2099) |
| POST | `/sendemailsuggestions` | user:2144 | JWT | `emailSuggestionSchema` | **cuerpo** (2155) | — | user | — | `{success}` | 200 | `cmp_supportandsuggestions.dart:97` | BCC [correos omitidos] |
| GET | `/health` | `user.routes.js:96` | — | — | — | — | — | — | `{status}` | 200 | `connectivity_controller_service.dart:109` | OK |
| GET | `/protected` | `user.routes.js:105` | JWT | — | tok | — | — | — | eco | 200 | nadie | prueba |

### 3.4 horse (`/api/horse`, `horse.routes.js`)

| Método | Ruta | Handler | Auth | Val. | Identidad | Permiso | Tablas | Tx | Respuesta | Códigos | Llama | Estado |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GET | `/health` | routes:19 | — | — | — | — | — | — | `{status}` | 200 | nadie | prueba |
| POST | `/search` | horse:218 `searchHorses` | JWT | `unifiedSearchSchema` | **cuerpo** (226) | — | horse, userhorse, workout, workouttime | — | `{total, data[]}` con workouts y lapsos | 200, **404 si vacío** | `horse_repository.dart:1018` | **IDOR crítico** |
| GET | `/` | horse:218 | JWT | ídem (query) | tok o query | — | ídem | — | ídem | 200, 404 | descarga inicial, permisos | dup de search |
| GET | `/share` | horse:1117 `getSharedHorse` | opc | `ref` | `ref` | enlace | sharehorse, horse, userhorse | — | `{horse, accessType, sharedBy}` | 200, 404 | deep link `main.dart:935` | usa `horse.dam` (no existe) |
| POST | `/` | horse:426 `createHorse` | JWT | `createHorseSchema` | tok; `createdBy` y `updatedBy` del cliente (469-470) | — | horse, userhorse | F (448) | `{id}` | 201, 400, **500 si id duplicado** | fallback de la cola | no idempotente |
| GET | `/:horseId/basic` | horse:1536 | JWT | — | param | **ninguno** | horse | — | datos básicos | 200, 404 | `workout_carousel_page.dart:363` | sin permiso |
| GET | `/:horseId` | horse:530 | JWT | — | param | existe | horse, userhorse | — | `{data}` | 200, 403, 404 | muerta | OK |
| PUT | `/:horseId` | horse:600 `updateHorse` | JWT | `createHorseSchema` | tok | O/T | horse | — | `{success}` | 200, 403, 404 | cola `horse` | reemplaza todo; media a null |
| DELETE | `/:horseId` | horse:705 `deleteHorse` | JWT | — | tok | O/T | horse, userhorse, workout, workouttime | F (726) | `{success}` | 200, 403, 404 | cola `horse` | borrado físico; ver 10 |
| POST | `/:horseId/favorite` | horse:785 | JWT | `toggleFavoriteSchema` | tok | existe | userhorse | — | `{success}` | 200 | cola `userhorse` | OK |
| POST | `/:horseId/access-type` | horse:1584 | JWT | `updateAccessTypeSchema` | tok | Owner | userhorse | — | `{success}` | 200, 403 | cola `userhorse` | puede dejar sin Owner |
| POST | `/:horseId/share` | horse:850 `shareHorse` | JWT | `shareHorseSchema` | tok | O/T | userhorse, notification | F (953 en el flujo) | `{success}` | 200, 403 | cola y directo | Trainer concede Owner (888-900) |
| DELETE | `/:horseId/share/:userId` | horse:931 `unshareHorse` | JWT | — | tok | O/T | userhorse | — | `{success}` | 200, 403 | cola y directo | Trainer quita Owner |
| GET | `/:horseId/shared-users` | horse:987 | JWT | — | tok | existe | userhorse, user | — | `{data[]}` con correos | 200 | `horseusers_provider.dart:79`, GO LIVE | expone correos |
| POST | `/:horseId/shared-link` | horse:1037 `shareHorseLink` | JWT | — | tok | O/T | sharehorse | — | `{success}` | 200 | cola `sharehorse` | enlace sin vencimiento, puede dar Owner (1243-1274) |
| GET | `/stats/summary` | horse:1341 | JWT | — | tok | — | horse, workout | — | estadísticas | 200 | muerta | sin uso |
| GET | `/:horseId/stats` | horse:1409 | JWT | — | tok | existe | workout, workouttime | — | estadísticas | 200 | muerta | sin uso |
| POST | `/fetchallhorses` | horse:1493 (= searchHorses) | JWT | ídem | cuerpo | — | ídem | — | ídem | ídem | nadie | legado, IDOR |
| POST | `/sethorse` | horse:1496 | JWT | — | — | — | — | — | — | — | nadie | legado (create o update) |
| POST | `/sethorsefavorite` | horse:1518 | JWT | — | — | — | userhorse | — | — | — | nadie | legado |
| POST | `/sethorsenew` | routes:73 → createHorse | JWT | — | — | — | — | — | — | — | nadie | legado |
| DELETE | `/deletehorse` | routes:78 | JWT | — | — | — | — | — | — | — | nadie | **tapada** por `DELETE /:horseId` (46) |
| PUT | `/setsharehorse` | routes:86 | JWT | — | — | — | — | — | — | 410 | nadie | **tapada** por `PUT /:horseId` |
| POST | `/fetchallusers` | routes:94 → getSharedUsers | JWT | — | — | — | — | — | — | — | nadie | legado |
| POST | `/sethorseuser` | routes:100 | JWT | — | — | — | — | — | — | 410 | nadie | 410 |
| DELETE | `/deletehorseuser` | routes:108 | JWT | — | — | — | — | — | — | 410 | nadie | **tapada** y 410 |

### 3.5 workout (`/api/workout`, `workout.routes.js` y `workout_stream.controller.js`)

| Método | Ruta | Handler | Auth | Val. | Identidad | Permiso | Tablas | Tx | Respuesta | Códigos | Llama | Estado |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| GET | `/health` | routes:20 | — | — | — | — | — | — | — | 200 | nadie | prueba |
| POST | `/search` | workout:363 `searchWorkouts` | JWT | `unifiedSearchSchema` | **cuerpo** (371) | — | workout, userhorseworkout, workouttime | — | `{total, data[]}` | 200, 404 si vacío | muerta | **IDOR** |
| GET | `/` | workout:363 | JWT | ídem (query) | tok o query | — | ídem | — | ídem | 200, 404 | descarga inicial, PULL | solo pág. 1 de 100 en el PULL |
| POST | `/stream/start` | stream:69 | JWT | `startStreamSchema` | tok | caballo compartido (después de crear) | workout, workoutstream, notification | — | `{streamId}` | 200, 400 | `chronometer_provider.dart:722` | crea workout antes de validar |
| POST | `/stream/stop` | stream:242 | JWT | `stopStreamSchema` | tok | creador | workoutstream, workout | — | `{success}` | 200 | `chronometer_provider.dart:757` | no copia lapsos |
| GET | `/stream/:id/status` | stream:317 | JWT | — | — | **ninguno** | workoutstream, workout | — | `{status, isStoped, laps, media}` | 200, 404 | sondeo 2-3 s, push | sin permiso |
| POST | `/stream/:id/lap` | stream:392 | JWT | `lapSchema` | tok | creador | workoutstream | — | `{success}` | 200 | `chronometer_provider.dart:796` | OK |
| POST | `/stream/:id/guest/join` | stream:459 | JWT | — | tok | — | workoutstream | — | `{success}` | 200 | `workout_stream_repository.dart:82` | contador sin rastreo |
| POST | `/stream/:id/guest/leave` | stream:516 | JWT | — | tok | — | workoutstream | — | `{success}` | 200 | `workout_stream_repository.dart:93` | ídem |
| PUT | `/stream/:id/update` | stream:550 | JWT | `updateStreamSchema` | tok | creador | workoutstream | — | `{success}` | 200 | cronómetro, subida de media | reemplaza la media |
| GET | `/share` | workout:1857 `getSharedWorkout` | — | `ref` | `ref` | enlace | shareworkout, workout, workouttime | — | `{workout, sharedBy}` | 200, 404 | deep link `main.dart:1067` | ignora indicadores de compartir |
| POST | `/` | workout:776 `createWorkout` | JWT | `createWorkoutSchema` | tok | — | workout, userhorseworkout, workouttime, notification | F (807) | `{id}` | 201, 200 o 409 si duplicado, 400 | fallback de la cola | ver 5 |
| GET | `/:workoutId` | workout:927 | JWT | — | param | existe | workout, workouttime | — | `{data}` | 200, 403, 404 | muerta | OK |
| PUT | `/:workoutId` | workout:1004 `updateWorkout` | JWT | `createWorkoutSchema` | tok; `updatedBy` del cliente (1078-1080) | O/T (1042) | workout, notification | — | `{success}` | 200, 400, 403 | cola `workout` | **ignora `times`**; FCM en cada PUT |
| DELETE | `/:workoutId` | **workout:2477 `deleteWorkoutLegacy`** | JWT | — | `req.body.idWorkout` o regex del path | O/T | workout, workouttime, userhorseworkout | F (1196) | `{success}` | 200, 403, 404 | cola y directo | **colisión de export** (2941) |
| POST | `/:workoutId/status` | workout:1239 `toggleWorkoutStatus` | JWT | `toggleStatusSchema` | tok | existe | userhorseworkout | — | `{success}` | 200 | cola `userhorseworkout` | OK |
| GET | `/:workoutId/times` | workout:1325 | JWT | — | param | **existe** | workouttime | — | `{data[]}` | 200 | muerta | sin permiso real |
| POST | `/:workoutId/times` | workout:1372 | JWT | `createTimeSchema` | tok | O/T | workouttime | — | `{id}` | 201, 200 si existía | cola `workouttime` | sin unicidad (idWorkout, lap) |
| PUT | `/:workoutId/times/:timeId` | workout:1429 | JWT | `createTimeSchema` | tok | O/T | workouttime | — | `{success}` | 200 | muerta | sin uso |
| DELETE | `/:workoutId/times/:timeId` | workout:1491 | JWT | — | tok | O/T | workouttime | — | `{success}` | 200 | muerta | sin uso |
| POST | `/:workoutId/horse` | workout:1547 `assignHorseToWorkout` | JWT | — | tok | O/T | workout, userhorseworkout | F (1590) | `{success}` | 200 | muerta | sin uso |
| POST | `/:workoutId/share` | workout:1659 `shareWorkout` | JWT | `shareWorkoutSchema` | tok | O/T | shareworkout | — | `{success}` | 200 | muerta | `targetUserIds` fuera del esquema (1690) |
| GET | `/:workoutId/shared-users` | workout:1727 | JWT | — | tok | **existe** | shareworkout, user | — | `{data[]}` con correos | 200 | muerta | expone correos |
| POST | `/:workoutId/shared-link` | workout:1779 `shareWorkoutLink` | JWT | `shareWorkoutSchema` | tok | O/T | shareworkout | — | `{success}` | 200 | cola `shareworkout` | `idUserShared` NULL (1810) |
| POST | `/:workoutId/notify` | workout:2095 `sendNotification` | JWT | `notificationSchema` | tok | **ninguno** | user, usertoken | — | `{success}` | 200 | muerta | relevo de correo libre |
| GET | `/stats/summary` | workout:2241 | JWT | — | tok | — | workout | — | estadísticas | 200 | muerta | sin uso |
| GET | `/:workoutId/stats` | workout:2322 | JWT | — | tok | existe | workout, workouttime | — | estadísticas | 200 | muerta | sin uso |
| GET | `/:workoutId/stream` | workout:2611 `streamWorkout` | JWT | — | **cuerpo** | `uhw.idUserHorse` (no existe) | workoutstream (esquema B) | — | SSE | 500 | nadie | **rota** |
| POST | `/:workoutId/events` | workout:2713 | JWT | — | cuerpo | ídem | workoutstream | — | — | 500 | muerta | **rota** |
| GET | `/:workoutId/events` | workout:2819 | JWT | — | cuerpo | ídem | workoutstream | — | — | 500 | nadie | **rota** |
| POST | `/fetchallworkouts` | workout:2415 (= searchWorkouts) | JWT | ídem | cuerpo | — | ídem | — | ídem | ídem | nadie | legado, IDOR |
| POST | `/setworkout` | workout:2418 | JWT | — | — | — | — | — | — | — | muerta | legado |
| POST | `/setworkoutstatus` | workout:2440 | JWT | — | — | — | — | — | — | — | nadie | legado |
| POST | `/setworkoutevent` | workout:2459 | JWT | — | tok | O/T | workout | — | — | — | nadie | **borra campos**: llama a `updateWorkout` solo con `date` e `isCalendar` |
| DELETE | `/deleteworkout` | workout:2477 | JWT | — | — | — | — | — | — | — | nadie | tapada por `/:workoutId`; funciona por la colisión |
| POST | `/fetchlapstimesbyworkout` | workout:2491 | JWT | — | — | — | — | — | — | — | nadie | legado |
| POST | `/setworkoutlapstimesbyworkout` | workout:2505 | JWT | — | — | — | — | — | — | — | nadie | legado |
| POST | `/setworkouthorse` | workout:2528 | JWT | — | — | — | — | — | — | — | nadie | legado |
| POST | `/addworkouthorse` | workout:2543 | JWT | — | — | — | — | — | — | — | nadie | legado |
| PUT | `/setshareworkout` | workout:2560 | JWT | — | — | — | — | — | — | — | nadie | **tapada** por `PUT /:workoutId` |
| POST | `/sendemailnotification` | workout:2584 | JWT | — | — | — | — | — | — | — | nadie | legado de `sendNotification` |
| POST | `/setworkoutnew` | routes:126 → createWorkout | JWT | — | — | — | — | — | — | — | nadie | legado |
| GET | `/fetchworkoutbyid` | routes:131 | JWT | — | — | — | — | — | — | — | nadie | **tapada** por `GET /:workoutId` (71) |
| POST | `/getalluserworkouts` | routes:137 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |
| POST | `/getfavoriteworkouts` | routes:142 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |
| POST | `/getworkoutsbyhorses` | routes:148 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |
| POST | `/getworkoutsbysurface` | routes:153 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |
| POST | `/getworkoutsbytype` | routes:158 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |
| POST | `/getworkoutsbydate` | routes:163 → search | JWT | — | cuerpo | — | — | — | — | — | nadie | legado, IDOR |

**La colisión de `DELETE /:workoutId`.** `workout.controller.js:2941` exporta `deleteWorkout: deleteWorkoutLegacy` después de
`deleteWorkout`, así que la ruta moderna recibe el handler legado. Ese handler toma `req.body.idWorkout`. Para que funcione
cuando la app no manda cuerpo, `deleteWorkout` (1160-1171) extrae el UUID del path con un regex, y `app.js:145-153` tiene un
middleware de depuración para seguirlo.

### 3.6 trend (`/api/trend`, `trend.routes.js`)

Ninguna tiene llamador vivo: la 2.3.1 calcula las tendencias en SQLite local. Las 8 `fetch*` tienen método muerto en
`ApiDataBase`.

| Método | Ruta | Handler | Auth | Val. | Identidad | Estado |
|---|---|---|---|---|---|---|
| GET | `/health` | routes:19 | — | — | — | prueba |
| GET | `/protected` | routes:28 | JWT | — | tok | prueba |
| POST | `/fetchbesttimefirstxmts` | trend:211 | JWT | `trendTimePerformanceSchema` | **cuerpo** (223) | parámetros desalineados (223-266), deducido |
| POST | `/fetchbesttimelastxmts` | **trend:409 `fetchBestTimePlusXmts`** | JWT | ídem | cuerpo | **cruzada** (routes:42) |
| POST | `/fetchbesttimeplusxmts` | **trend:303 `fetchBestTimeLastXmts`** | JWT | ídem | cuerpo | **cruzada** (routes:43) |
| POST | `/fetchbesttimebydistance` | trend:514 | JWT | `simpleTrendSchema` | **cuerpo** (526) | IDOR |
| POST | `/fetchworkoutperformance` | trend:629 | JWT | `basicTrendSchema` | **cuerpo** (641) | IDOR |
| POST | `/fetchtotalhorsesbyaccesstype` | trend:758 | JWT | `simpleBasicTrendSchema` | **cuerpo** (783) | IDOR |
| POST | `/fetchtotalworkoutsbysurfacetype` | trend:820 | JWT | ídem | **cuerpo** (832) | IDOR |
| GET | `/best-times/first` | trend:941 | JWT | `advancedStatsSchema` | tok | sin uso |
| GET | `/best-times/by-distance` | trend:1024 | JWT | ídem | tok | sin uso |
| GET | `/performance/analytics` | trend:1255 | JWT | ídem | tok | sin uso |
| GET | `/progress/analysis` | trend:1366 | JWT | ídem | tok | sin uso |
| GET | `/horses/statistics` | trend:1113 | JWT | ídem | tok | sin uso |
| POST | `/horses/compare` | trend:1472 | JWT | `compareSchema` | tok | sin uso |
| GET | `/surfaces/statistics` | trend:1179 | JWT | ídem | tok | sin uso |
| GET | `/trainers-jockeys/statistics` | trend:1589 | JWT | ídem | tok | sin uso |
| GET | `/monthly` | trend:1698 | JWT | ídem | tok | sin uso |
| GET | `/distance/analysis` | trend:1792 | JWT | ídem | tok | sin uso |
| GET | `/weather/impact` | trend:1899 | JWT | ídem | tok | sin uso |

En todas: tablas `horse`, `userhorse`, `workout` y `workouttime`; sin transacción; respuesta `{success, data}`; códigos 200, 400
y 500. Las rutas CRUD de configuración de tendencias están comentadas (routes:83-93).

### 3.7 utilities (`/api/utilities`, `utilities.routes.js`)

| Método | Ruta | Handler | Auth | Val. | Tablas o servicio | Llama | Estado |
|---|---|---|---|---|---|---|---|
| GET | `/health` | utilities:480 | — | — | DB, S3 | muerta (`healthCheck`) | OK |
| GET | `/protected` | routes:23 | JWT | — | — | nadie | prueba |
| POST | `/uploadfile` | multer + utilities:140 | JWT | `fileUploadSchema` | Spaces `public-read` | subida de media, perfil y caballo | **clave = `originalname`** |
| POST | `/files` | multer + utilities:140 | JWT | ídem | ídem | nadie | dup de uploadfile |
| GET | `/files/:key` | utilities:265 | opc | `fileKeySchema` | Spaces | muerta | OK |
| DELETE | `/files/:key` | utilities:433 | JWT | `fileKeySchema` | — | muerta | **simulado** (no borra) |
| DELETE | `/files` | utilities:381 | JWT | `fileDeleteSchema` | — | nadie | **simulado** (400-415) |
| POST | `/validate-file` | utilities:307 | opc | `fileValidationSchema` | — | muerta | sin uso |
| GET | `/file-types` | utilities:520 | — | — | — | muerta | sin uso |
| GET | `/fileinfo/:key` | utilities:218 | opc | `fileKeySchema` | Spaces | nadie | dup de `/files/:key` |

### 3.8 help, contact, test y migration

| Método | Ruta | Handler | Auth | Val. | Identidad | Tablas | Llama | Estado |
|---|---|---|---|---|---|---|---|---|
| GET | `/api/help/fetchallhelp` | help:29 | — | — | — | help | `help_provider.dart:75` | OK |
| POST | `/api/contact/` | contact:193 | — (reCAPTCHA v3) | `contactSchema` | — | contact_messages, correo | sitio web Equitime | OK; destinatarios por defecto [correos omitidos] (254, 257) |
| POST | `/api/test/fcm-by-user` | test.routes:7 | **—** | — | cuerpo | usertoken, FCM | nadie | **crítica**: push a cualquiera |
| POST | `/api/migration/check` | migration:20 | **—** | — | correo | v1.user, user | nadie | revela el id por correo |
| POST | `/api/migration/migrate` | migration:72 | **—** | — | `userId` del cuerpo | v1 y v2 completas | PULL de caballos `sync_service.dart:1661` | **crítica**: devuelve todo de cualquier usuario (84-95) |
| GET | `/api/migration/stats/:userId` | migration:126 | **—** | — | param | v1 y v2 | nadie | fuga de cifras |
| DELETE | `/api/migration/clean/:email` | migration:338 | **—** | — | param | todas, con `FOREIGN_KEY_CHECKS=0` (362-384) | nadie | **crítica**: borra cualquier cuenta |
| POST | `/api/migration/migrate-notifications` | migration:412 | **—** | — | cuerpo | notification | nadie | escribe sin auth |

---

## 4. Autenticación y sesión

### JWT (`middleware/checkauth.js`)

- **Contenido:** la fila completa de `user` menos `password` y `emailVerificationToken`: correo, teléfono,
  `password_type` y demás (`user.controller.js:451, 589, 1662`; `checkauth.js:48-51`). Viaja en claro dentro del token.
- **Vida:** 60 días. Si faltan menos de 14 días, `checkauth` emite uno nuevo y lo manda en la cabecera `X-New-Token` y en
  el cuerpo como `newToken`.
- **`POST /refresh-token`:** con un token válido emite otro, sin límite. No hay refresh token aparte, ni rotación, ni
  revocación.
- **Validación:** `checkauth` verifica la firma y que el usuario exista con `status=1`. **No consulta `usertoken`**: borrar
  el token desde el panel no cierra la sesión, contra lo que dice la documentación vieja.
- **`optionalAuth`:** igual, pero deja `req.user` vacío si no hay token o falla.
- **No existe:** `deviceId`, ranuras por teléfono, versión mínima de la app ni control de sesión por aparato.
- **Verificación de correo:** el servidor fija `emailGraceUntil` pero **no la aplica**; solo el cliente bloquea.

### Contraseñas

- `hashPassword` (user:153) cae en MD5 si el usuario no es bcrypt. `verifyPassword` (175) acepta los dos.
- Al iniciar sesión con MD5 **no se migra a bcrypt**.
- `profileUser` (user:870) hashea el marcador `'••••••••'` o `__KEEP_CURRENT_PASSWORD__` como contraseña nueva. `PUT /me`
  sí respeta el marcador.

### Flujos

- **signin (user:349-473):** si el correo no está en la base v2, lo busca en la v1 y emite un token con el id legado.
  Luego `checkauth` falla con `USER_NOT_FOUND` hasta que se ejecuta `/migration/migrate`. Todo usuario MD5 recibe
  `needsInitialSync=true`. Registra la entrada en `accesslog` con IP y geolocalización (ip-api.com).
- **signup (user:480):** acepta el `id` que manda el cliente, fuerza bcrypt, crea el token de verificación (7 días), fija
  `emailGraceUntil` y manda el correo de bienvenida con BCC fijo [correos omitidos] (572).
- **forgotPassword (user:624-755):** **cambia la contraseña de inmediato, sin token ni confirmación,** y la manda en claro
  por correo. Devuelve 404 si el correo no existe, lo que permite enumerar cuentas. Para usuarios v1 escribe en la base
  legada.
- **verifyEmail, resendVerification y changeEmail:** correctos. El límite diario de reenvío vive en un `Map` en memoria
  (2226): se pierde al reiniciar y no se comparte entre procesos.

### Tokens de push (tres rutas para lo mismo)

| Ruta | Identidad | `tokenType` | Nota |
|---|---|---|---|
| `POST /setusertoken` (1262) | `idUser` del cuerpo | `device` | IDOR |
| `POST /device-token` (1328) | token | `device` | sin llamador |
| `PUT /fcm-token` (1408) | token | `fcm` | la única viva; no quita el token a otro usuario que lo tuviera ni lo asocia a un aparato |

### Credenciales en el código

- `libs/nodemailer.js:20-21`: usuario y contraseña SMTP como valores por defecto si falta la variable de entorno.
  [credencial omitida]
- `cleanup_fcm.js:4-7`: contraseña de MySQL root escrita en el archivo. [credencial omitida]
- Ya están en la lista de rotación (`memory/proyecto-rotacion-credenciales.md`).

---

## 5. Lógica de sincronización

El API **no tiene sincronización como tal**: es CRUD con identificadores que pone el cliente. La sincronización vive en la
app (`sync_service.dart`), que adapta su comportamiento a lo que el servidor responde.

### Escritura (PUSH)

- **Caballo:** la cola hace `PUT /api/horse/:id`; si da 403 o 404, `POST /api/horse/`. `createHorse` **no es idempotente**:
  un reintento con el mismo id da 500 por clave duplicada y la cola reintenta para siempre.
- **Workout:** la cola hace `PUT /api/workout/:id` con `times[]`; si da 403 o 404, `POST /api/workout/`.
  - `updateWorkout` (1004-1135) **no lee `times`**: no inserta ni reemplaza lapsos. Solo los usa para disparar el FCM de
    «ejecutado» (1102), y lo dispara **en cada PUT** que traiga lapsos. Deducido: al ejecutar un workout programado que ya
    existía en el servidor, el PUT tiene éxito, la app marca los lapsos como sincronizados y el servidor se queda sin ellos.
    Falta certificarlo contra la base.
  - `createWorkout` (776-925) sí inserta los lapsos. Si el id ya existe (`ER_DUP_ENTRY`), `reconcileDuplicateWorkout`
    (678-774) compara lapsos por número y media por `filename`:
    - el creador completa los lapsos que falten y recibe 200;
    - si no falta nada, 200;
    - si faltan lapsos de otro usuario o media, responde **409 «pending data needs review»** y lo registra como
      `[STUCK-FOREIGN-LAPS]`. La app reintenta los 409 para siempre.
  - Un Guest que edita un workout ajeno recibe 403 en el PUT (permiso O/T en 1042), la app lo interpreta como «no existe» y
    hace POST, que termina en el 409 anterior.
- **Lapsos sueltos:** `POST /:id/times` crea o devuelve 200 si ya existía. No hay índice único (idWorkout, lap). El trigger
  `tr_workouttime_calculate_speed` (BEFORE INSERT) recalcula la velocidad e ignora la del cliente.
- **Campos de auditoría:** `createdBy` y `updatedBy` se aceptan del cliente (horse:469-470, workout:1078-1080).
- **Reemplazo completo:** `updateHorse` y `updateWorkout` escriben todas las columnas; lo que no viene queda en su valor por
  defecto y la media pasa a null. No hay parches parciales ni control de versión (`updatedAt` o `rowVersion`): gana el
  último en escribir.
- **Borrados:** físicos y sin lápida. Otro aparato no se entera; su PULL solo deja de recibir el registro y la 2.3.1 no lo
  borra en local. `deleteHorse` del último Owner o Trainer borra los workouts de **todos** los usuarios del caballo
  (738-742).

### Lectura (PULL)

- `GET /api/workout/` y `GET /api/horse/` paginan con `pageNumber` y `pageSize`; **no hay «cambios desde»**
  (`updatedSince`) ni cursor. La app pide los últimos 30 días, solo la primera página de 100.
- El PULL de caballos va por `POST /api/migration/migrate {userId, entities:['horses']}`, una ruta **sin autenticación**.
- Las búsquedas devuelven **404 cuando no hay resultados**; la app debe tratar ese 404 como lista vacía.
- Fechas como texto (`dateStrings`), sin zona horaria declarada. `toLocaleDateString` en los correos usa la zona del
  servidor.

### Lo que falta para «local primero»

No hay `deviceId`, lápidas, «cambios desde», versión por fila, idempotencia uniforme, códigos de error estables ni
reconocimiento por elemento de un lote.

---

## 6. FCM

- **Inicialización:** `libs/firebase-admin.js` con credencial de servicio tomada de variables de entorno. [credencial
  omitida]
- **Servicios:**
  - `services/fcm.service.js` (347): `notifyWorkoutScheduled`, `notifyWorkoutExecuted`, avisos de caballo compartido y
    de transmisión. Escribe la fila en `notification` y luego envía con `sendEachForMulticast`.
  - `services/push-notification.service.js` (208): envío genérico. **En el droplet** usa badge fijo y **no limpia los
    tokens inválidos**. La Mac tiene una versión más nueva, sin desplegar (sección 11).
- **Destinatarios:** todos los usuarios con `userhorse` sobre el caballo menos quien actúa. **No filtra** cuentas
  bloqueadas ni suspendidas.
- **Tokens:** tabla `usertoken`, con `tokenType` `device` o `fcm`. Un token puede quedar en dos usuarios a la vez: el
  teléfono que cambió de cuenta sigue recibiendo los avisos de la anterior.
- **Duplicados:** «workout ejecutado» se envía en el POST y en **cada** PUT con lapsos (workout:1102).
- **Hilos:** `threadId` usa `typeElement` `'stream_start'` en un lugar y `'stream_workout'` en otro; los avisos de la misma
  transmisión no se agrupan.
- **Ruta de prueba abierta:** `POST /api/test/fcm-by-user`, sin autenticación, envía un push a cualquier usuario.
- **`cleanup_fcm.js`** (raíz): script suelto para purgar tokens, con la contraseña de root dentro [credencial omitida].

---

## 7. Archivos

- **Subida:** `libs/multer.js` con `multer-s3` hacia DigitalOcean Spaces, ACL `public-read`.
  - La clave del objeto es `file.originalname` (57-59): **dos subidas con el mismo nombre se pisan**, y cualquier usuario
    autenticado puede sobrescribir el archivo de otro si conoce el nombre.
  - El filtro de tipo existe, pero el límite de tamaño es amplio y el cuerpo JSON admite 200 MB.
- **Respuesta:** `{success, data:{location, key}}`. La app guarda `location`, una URL pública permanente, dentro del JSON
  `media` del workout, caballo o perfil.
- **Borrado:** `deleteFile` y `deleteFileByKey` son **simulados** (utilities:400-415): responden éxito sin borrar. No se
  borra nada de Spaces al eliminar un workout, caballo o cuenta.
- **Referencias:** no hay tabla de archivos ni conteo de referencias; la media vive como JSON dentro de cada fila.

---

## 8. Transmisión en vivo y SSE

### Lo vivo: sondeo (`workout_stream.controller.js`)

- `startStream` (69): crea un `workout` con valores fijos en minúsculas y una fila en `workoutstream` **antes** de
  comprobar que el caballo esté compartido. No crea `userhorseworkout`. Notifica por FCM.
- `addStreamLap` (392) y `updateStream` (550): solo el creador. `updateStream` **reemplaza** la media; la documentación
  decía que añadía.
- `getStreamStatus` (317): **sin control de permiso**. Cualquier usuario autenticado que conozca el id ve los lapsos y la
  media. La app lo sondea cada 2-3 s.
- `guestJoin` y `guestLeave` (459, 516): suben y bajan `guestsOnline` sin registrar quién; un cierre abrupto deja el
  contador alto.
- `stopStream` (242): cierra la transmisión pero **no copia los lapsos** al `workout` ni limpia `workoutstream`.

### Lo muerto: SSE (`workout.controller.js:2606-2890`)

- `streamWorkout`, `addWorkoutEvent` y `getWorkoutEvents` usan otro esquema de `workoutstream` y la columna
  `uhw.idUserHorse`, que no existe, e `idUser` del cuerpo. Fallan con 500.
- Los clientes SSE se guardan en un `Map` en memoria (`sseClients`, 2606): no funcionaría con más de un proceso.
- La 2.3.1 tiene el servicio SSE también muerto.

---

## 9. Tendencias

- 20 rutas, 2028 líneas, **ningún llamador vivo**: la 2.3.1 calcula las tendencias en SQLite local.
- Defectos que impedirían reutilizarlas:
  - **Rutas cruzadas:** `/fetchbesttimelastxmts` llama a `fetchBestTimePlusXmts` y viceversa (routes:42-43).
  - **Parámetros desalineados** en `fetchBestTimeFirst`, `Last` y `Plus`: los `?` del `CASE` del SELECT se enlazan antes que
    los del WHERE (trend:223-266). Deducido.
  - `ORDER BY time`, `MIN` y `MAX` sobre texto `mm:ss.cc`; `TIME_TO_SEC` sobre ese formato da valores errados.
  - Joins que exigen `a.idHorse = b.idHorse` y dejan fuera los workouts sin caballo.
  - Lapsos en dos formatos (`'01'` y `'Lap nº 01'`); `CAST(lap AS UNSIGNED)` da 0 para el segundo.
  - Unidades contradictorias de velocidad (mph contra km/h) entre el trigger y los cálculos.
  - Constantes de superficie y tipo en minúsculas (trend:40-41) contra Title Case en workout (53-54).
  - 7 rutas POST con `idUser` del cuerpo (IDOR).

---

## 10. Defectos

### Crítico

| # | Defecto | Dónde |
|---|---|---|
| C1 | **Migración sin autenticación:** `/migrate` devuelve todos los datos de cualquier `userId`; `DELETE /clean/:email` borra cualquier cuenta con `FOREIGN_KEY_CHECKS=0`; `/check` revela el id; `/stats/:userId` y `/migrate-notifications` también abiertas | `migration.routes.js:24-58`; `migration.controller.js:84-95, 362-384` |
| C2 | `migrateWorkoutTimes` hace `DROP` y `CREATE` del trigger en producción | `migration.service.js:487, 517` |
| C3 | **IDOR por `idUser` del cuerpo:** `searchHorses` devuelve caballos, workouts y lapsos de cualquiera; también `searchWorkouts`, 7 tendencias, notificaciones, galería, sugerencias, token y bitácora | horse:226; workout:371; trend:49, 65, 223, 526, 641, 783, 832; user:1274, 1554, 1709, 1924, 1990-2006, 2050, 2155 |
| C4 | `deleteAccount` borra `accesslog`, `usertoken` y `notification` del `id` que mande el cuerpo; luego `ReferenceError` (`userId`) y ROLLBACK falso | user:1068-1138, 1087 |
| C5 | `POST /api/test/fcm-by-user` sin autenticación envía push a cualquier usuario | `test.routes.js:7` |
| C6 | **Transacciones falsas:** `pool.query('START TRANSACTION')` sobre el pool; cada consulta puede ir a otra conexión y el ROLLBACK no deshace nada | horse:448, 726, 953; workout:807, 1196, 1590; user:1080, 1205 |
| C7 | `PUT /api/workout/:id` ignora `times[]`; los lapsos de un programado que se ejecuta se pierden en el servidor (deducido) | workout:1004-1135 |
| C8 | Borrados físicos sin lápidas; `deleteHorse` del último Owner o Trainer borra los workouts de todos | horse:705-780, 738-742; workout:1140-1230 |
| C9 | Subida con clave `originalname` y `public-read`: sobrescritura de archivos ajenos | `libs/multer.js:57-59` |
| C10 | `forgotPassword` cambia la contraseña sin token, la manda en claro y permite enumerar cuentas | user:624-755 |
| C11 | Credenciales escritas en el código [credencial omitida] | `libs/nodemailer.js:20-21`; `cleanup_fcm.js:4-7` |

### Alto

| # | Defecto | Dónde |
|---|---|---|
| A1 | `deleteNotification` siempre da 500 (`userId` no definido); si se arreglara así, borraría `sharehorse` y `shareworkout` | user:2093, 2099 |
| A2 | `profileUser` guarda el marcador `'••••••••'` o `__KEEP_CURRENT_PASSWORD__` como contraseña | user:870 |
| A3 | `sendNotification` sin permiso y con destinatarios libres: relevo de correo | workout:2095-2232 |
| A4 | Lecturas sin permiso real: estado de transmisión, lapsos, usuarios compartidos con correos, perfil por id, datos básicos del caballo | stream:317; workout:1325, 1727, 256-297; user:766; horse:1536 |
| A5 | Escalamiento de rol: un Trainer concede o quita Owner; el Owner puede dejar el caballo sin Owner; el enlace concede Owner sin vencimiento | horse:888-900, 931, 1584, 1243-1274 |
| A6 | Cuentas bloqueadas o suspendidas pasan el permiso «existe», reciben `uhw` y FCM | horse:120; workout:330 |
| A7 | `updateHorse` y `updateWorkout` reemplazan todo; los campos omitidos se pierden | horse:600; workout:1004 |
| A8 | `createdBy` y `updatedBy` aceptados del cliente | horse:469-470; workout:1078-1080 |
| A9 | `createHorse` no idempotente: id duplicado da 500 y la cola reintenta para siempre | horse:426-528 |
| A10 | FCM «ejecutado» en cada PUT con lapsos | workout:1102 |
| A11 | `setWorkoutEvent` llama a `updateWorkout` solo con `date` e `isCalendar` y borra el resto | workout:2459 |
| A12 | Colisión del export: `DELETE /:workoutId` usa el handler legado | workout:2941, 1160-1171; `app.js:145-153` |
| A13 | 409 de reconciliación sin salida: la app reintenta para siempre | workout:678-774 |
| A14 | JWT de 60 días renovable sin fin, sin revocación, sin aparato, con datos personales en el token | `checkauth.js:48-51`; user:1637 |
| A15 | Límite de cuerpo de 200 MB y CORS `*` | `app.js:53, 66-77` |
| A16 | MD5 sin migración a bcrypt al iniciar sesión | user:153-190, 349 |

### Medio

| # | Defecto | Dónde |
|---|---|---|
| M1 | `shareWorkout` y `shareWorkoutLink` usan `targetUserIds`, que no está en el esquema: `idUserShared` queda NULL | workout:1690, 1810 |
| M2 | `getSharedWorkout` ignora los indicadores de compartir; usa `commentsVisible`, que no existe | workout:1857-2090 |
| M3 | Caballo compartido usa `horse.dam` (la columna es `dame`) | horse:1117-1340 |
| M4 | Búsquedas devuelven 404 si no hay resultados | horse:218; workout:363 |
| M5 | `fetchNotification` usa `value.id`, que el esquema elimina | user:1868 |
| M6 | SSE roto: otro esquema de `workoutstream`, `uhw.idUserHorse`, `idUser` del cuerpo | workout:2611-2890 |
| M7 | Rutas de tendencias cruzadas y parámetros desalineados | `trend.routes.js:42-43`; trend:223-266 |
| M8 | Lapsos en dos formatos, sin unicidad (idWorkout, lap); el trigger ignora la velocidad del cliente | workout:1372; trigger en la base |
| M9 | `startStream` crea el workout antes de validar; contadores de invitados sin rastreo; `stopStream` no consolida | stream:69, 242, 459, 516 |
| M10 | Tres rutas para el token de push; el token no se desasocia de la cuenta anterior | user:1262, 1328, 1408 |
| M11 | `shareworkout` busca con `LIKE` sobre una lista CSV | workout:1659-1860 |
| M12 | Estado en memoria (`sseClients`, `resendAttempts`) | workout:2606; user:2226 |
| M13 | `multipleStatements: true` en el pool | `database/database.js` |
| M14 | Verificación de correo no aplicada en el servidor | `checkauth.js`; user:480 |
| M15 | `signin` emite token para usuarios v1 que `checkauth` rechaza hasta migrar | user:349-473 |

### Bajo

| # | Defecto | Dónde |
|---|---|---|
| B1 | Rutas tapadas por otras definidas antes: `deletehorse`, `setsharehorse`, `deletehorseuser`, `fetchworkoutbyid`, `setshareworkout`, `deleteworkout` | horse.routes:46, 78-108; workout.routes:71-73, 117-131 |
| B2 | Tres rutas que responden 410 | horse.routes:86, 100, 108 |
| B3 | Rate limit con comentario equivocado (dice 100, son 1000) | `app.js:109-119` |
| B4 | Logs de depuración con tokens parciales, IP y cuerpos completos | workout:1140-1185; createWorkout |
| B5 | `toLocaleDateString` con la zona del servidor | correos de user y workout |
| B6 | `push-notification` del droplet no limpia tokens inválidos | `services/push-notification.service.js` |
| B7 | Mensajes sin `code` estable; la app decide por el número dentro del texto | todos los controladores |
| B8 | Constantes de superficie y tipo con mayúsculas distintas entre módulos | trend:40-41; workout:53-54 |
| B9 | 91 rutas sin llamador (legadas, duplicadas, de prueba y tendencias) | sección 3 |

---

## 11. Diferencias entre el droplet y la Mac

Comparadas por md5, archivo por archivo, el 7-dic-2026.

| Archivo | Situación | Qué cambia |
|---|---|---|
| `src/app.js` | difiere | el droplet monta `contact`, su limitador y amplía la CSP para style, font y connect |
| `src/routes/horse.routes.js` | difiere | el droplet tiene `optionalAuth` en `/share` y la ruta `POST /:horseId/access-type` |
| `src/routes/user.routes.js` | difiere | el droplet tiene `resend-verification` y `change-email` |
| `src/services/push-notification.service.js` | difiere, **la Mac es más nueva** | la Mac calcula el badge por usuario (`sendEach` y `unreadCount`); **no está desplegada** |
| `src/libs/recaptcha.js` | solo en el droplet | |
| `src/controllers/contact.controller.js` | solo en el droplet | |
| `src/routes/contact.routes.js` | solo en el droplet | |
| Todos los demás `.js` de `src` | iguales | incluidos los cinco controladores grandes |

Consecuencia: la Mac no sirve como fuente. Lo único que tiene de más (el badge dinámico) hay que decidir si se rescata para
el API 2.0.

---

## 12. Lo que el API 2.0 debe hacer distinto

**Es una propuesta. Decide Luis.** Cada punto cita el convenio de `api_eauction_v2` que lo resuelve (archivos en su `src/`).

### Base

1. **Node 24 y TypeScript compilado,** con la estructura de módulos de eAuction 2.0 (`routes`, `controller`, `service`,
   `repository`) en lugar de controladores de 3000 líneas.
2. **Validación con zod `.strict()`** (`middleware/validate.ts`): rechaza campos desconocidos en lugar de quitarlos en
   silencio. Termina con `targetUserIds` fuera del esquema y con `value.id` borrado.
3. **Errores con `{error:{code, message, details}}`** (`errorHandler.ts`): códigos en inglés y mayúsculas, la app traduce
   por `code`. Nunca 404 para una lista vacía.
4. **Transacciones reales** con conexión dedicada (`this.transaction(async connection => …)` de `workouts.repository.ts`,
   `beginTransaction` de `shared/refreshTokens.ts`). Sin `multipleStatements`.
5. **Identidad solo del token.** Ningún `idUser`, `id`, `createdBy` ni `updatedBy` del cuerpo.
6. **Permisos centralizados** (`shared/permissions.ts`, `shared/activeUser.ts`): una sola función por recurso con la matriz
   Owner, Trainer y Guest, que también rechaza cuentas bloqueadas o suspendidas. Reglas explícitas: solo el Owner concede o
   quita Owner, y el caballo nunca queda sin Owner.

### Sesión y aparatos (una cuenta, un teléfono)

7. **Sesión por aparato** (`authenticate.ts`, `shared/sessions.ts`): token de acceso corto con `idUser` y `deviceId`,
   verificado contra `user_session`; refresh token rotativo y revocable (`shared/refreshTokens.ts`). Nada de datos
   personales en el token.
8. **Ranuras** como eAuction: una por cuenta, con la excepción por usuario para dueños y testers. Liberar una ranura nunca
   borra datos.
9. **Política de versión** (`shared/versionPolicy.ts`): versión mínima y recomendada por plataforma.
10. **Límite de intentos persistente** (`shared/attemptLimiter.ts`) en lugar de `Map` en memoria.
11. **Bitácora de acceso con `deviceId`** (`shared/accessLog.ts`).
12. **Contraseñas:** bcrypt; MD5 solo para verificar y migrar al primer inicio de sesión. Recuperación con token de un solo
    uso y vencimiento; nunca contraseña en claro, y la misma respuesta exista o no el correo.

### Sincronización local primero

13. **Escrituras idempotentes por id del cliente:** `PUT /:id` crea o actualiza (upsert), y un reintento idéntico es éxito.
    Se acaba el baile PUT 403/404 → POST.
14. **Lapsos dentro del workout, siempre:** el PUT reemplaza o fusiona `times[]` en la misma transacción, con índice único
    (idWorkout, lapNumber) y un solo formato de lapso numérico.
15. **Parches parciales** o, si se mantiene el reemplazo completo, control de concurrencia con `updatedAt` o `rowVersion`
    y respuesta `CONFLICT` con la versión del servidor.
16. **Lápidas** (`deletedAt`) en caballos, workouts, lapsos, permisos y notificaciones, para que los demás aparatos se
    enteren.
17. **Lectura por cambios:** `GET /sync/changes?since=<cursor>` que devuelva altas, cambios y lápidas por entidad, en lugar
    de «últimos 30 días, página 1». La descarga completa al cambiar de teléfono es el mismo endpoint con cursor vacío.
18. **Lote con reconocimiento por elemento:** la cola sube varios cambios y recibe `ok`, `conflict` o `rejected` por cada
    uno, con su `code`, para no reintentar para siempre.
19. **Fechas en UTC ISO 8601** y la zona del usuario aparte.

### Push, archivos y transmisión

20. **Tokens de push por aparato** (`shared/pushTokens.ts`): una ruta, ligada a `deviceId`; al iniciar sesión en otra
    cuenta el token se mueve; limpieza de tokens inválidos al enviar. Rescatar el badge dinámico de la Mac.
21. **Un aviso por evento:** «ejecutado» se envía una vez, al pasar de programado a ejecutado, no en cada PUT.
22. **Archivos** (`shared/fileStorage.ts`, `shared/fileRefs.ts`): clave generada por el servidor (UUID con prefijo por
    usuario), lectura con URL firmada o pública según decida Luis, conteo de referencias y borrado real.
23. **Transmisión:** permiso de lectura por caballo compartido; invitados registrados por usuario con vencimiento; al detener,
    los lapsos pasan al workout. Decidir entre sondeo (como hoy) o SSE con estado compartido (no en memoria).

### Lo que no pasa

24. **Sin rutas legadas, duplicadas, de prueba ni de migración abiertas.** La migración v1 → v2 queda como script de
    mantenimiento, no como endpoint.
25. **Tendencias:** la 2.3.1 las calcula en el teléfono. Propuesta: seguir calculándolas en local y no portar el módulo; si
    se necesitan en el servidor, reescribirlas sobre lapsos numéricos.
26. **Sin credenciales en el código:** todo por variables de entorno, sin valores por defecto.
27. **Cuerpo JSON** con límite de unos pocos MB y CORS restringido; los archivos van por su propia ruta.

### Abierto para Luis

- Si el endpoint de cambios (17) y el lote (18) se hacen como en eAuction o con un diseño propio de eWorkout, porque
  eAuction no es local primero.
- Si los archivos son públicos permanentes o con URL firmada (22).
- Si las tendencias se quedan en el teléfono (25).
- Si se rescata el badge dinámico que solo está en la Mac (20).
- Qué hacer con los workouts marcados `[STUCK-FOREIGN-LAPS]` en los logs del droplet antes de migrar.
