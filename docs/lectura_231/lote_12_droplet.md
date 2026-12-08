# Lectura 2.3.1 — lote 12: droplet de producción (panel PHP eWorkout, API api_echronometer, verificación de correo, scripts de migración v1→v2)

> Fuente: droplet de producción, **solo lectura** (autorizado por Luis). Lectura hecha el 07-dic-2026 en 3 conexiones SSH (`cat`, `find`, `md5sum`, `grep`); no se ejecutó mysql ni se escribió nada en el servidor. Comparación contra la copia local de la Mac en `/Users/lescalona/Development/APIs/api_echronometer/`.

## Archivos leídos completos

| Archivo (droplet) | Fecha mtime | Líneas | Qué es |
|---|---|---:|---|
| `/var/www/apps/eworkout/CLAUDE.md` | 2026-12-02 22:45 | 495 | Contexto maestro del panel web PHP «Equitime Chronometer Control Panel»: stack, rutas, RBAC, tablas, avisos críticos, módulos, API Node, reglas de documentación. **Contiene credenciales en claro** (contraseña de BD, access key de Spaces, PAT embebido en el remote): omitidas aquí. |
| `/var/www/apps/eworkout/CHANGELOG.md` | 2026-12-02 22:45 | 708 | Historial del panel del 09-mar-2026 al 02-dic-2026. |
| `/var/www/apps/eworkout/docs/01_PROYECTO_OVERVIEW.md` | 2026-03-10 11:05 | 160 | Visión general del ecosistema (app, API, panel, BD), cookies, hashes, SMTP. **Contiene contraseña SMTP (App Password Gmail) en claro**: omitida. |
| `/var/www/apps/eworkout/docs/02_PLAN_IMPLEMENTACION.md` | 2026-03-10 11:05 | 251 | Plan por fases (1 base+login, 2 permisos, 3 gestión), DDL de `group`/`module`/`task`/`access`. |
| `/var/www/apps/eworkout/docs/03_SISTEMA_PERMISOS.md` | 2026-03-09 19:10 | 322 | Detalle del RBAC del panel (no de la app), funciones PHP, matriz de permisos. |
| `/var/www/apps/eworkout/docs/04_VERIFICACION_CORREO.md` | 2026-08-28 12:56 | 418 | Verificación de correo (build 150), modelo de datos, estados, migración del 13-ago, diagnóstico post-vencimiento del 28-ago. |
| `/home/lescalona/api_echronometer/README.md` | 2025-07-18 | 16 | README plantilla de Flutter («eworkout — Your Ultimate App for Horse Workouts!»); no documenta nada del API. |
| `/home/lescalona/api_echronometer/scripts/README.md` | 2025-10-05 | 265 | Scripts de migración masiva BD legacy v1.0 (`eWorkout`) → v2.0 (`echronometer`). |

Leídos 8 de 8. Búsqueda de otros `*.md` fuera de `node_modules`/`vendor`/`.git` en ambos árboles: **no hay ninguno más**; `~/api_echronometer/docs` **no existe**. Existe además `docs/AUDIT_TIPOGRAFIA_VS_EAUCTION_20261202.html` (HTML, no .md; no leído, es un audit visual del panel).

Además: árbol de `/var/www/apps/eworkout` (sin `vendor/`, `.git`) y de `~/api_echronometer/src`; md5 de `src/routes/*.js`, `src/controllers/*.js` y de otros módulos (`app.js`, `middleware`, `libs`, `services`, `database`, `index.js`); contenido de `user.routes.js` y `horse.routes.js` del droplet para el diff.

## Funciones y comportamiento de la app y del API

### API echronometer (Node/Express, PM2 proceso `api_echronometer`, ID 2)
- **Montaje de rutas** (`src/app.js` droplet, líneas 159-177): `/api/help`, `/api/user`, `/api/horse`, `/api/trend`, `/api/workout`, `/api/test`, `/api/utilities`, `/api/migration`, y **`/api/contact` con `contactLimiter`** (solo en el droplet). Límite de cuerpo `200mb` (json y urlencoded), `helmet`, `morgan`, rate limiter global en `/api/`, estáticos `/assets` y `/.well-known` (App Links / Universal Links), catch-all `*` y manejador de errores.
- **`user.routes.js` (droplet)**, todas bajo `/api/user`:
  - Públicas: `POST /signin` (`singIn`), `POST /signup` (`singUp`), `POST /forgotpassword`, `GET /email` (`verifyEmail`; el UUID del token es la credencial; **respuesta dual**: HTML al navegador, JSON si `Accept: application/json`), `GET /health`.
  - Con `checkauth`: `POST /resend-verification`, `POST /change-email`, `GET /verify-token`, `POST /refresh-token`, `POST /fetchuser`, `PUT /profileuser`, `DELETE /deleteaccount`, `GET|PUT|DELETE /me` (`fetchCurrentUser`, `updateCurrentUserProfile`, `deleteCurrentUserAccount`), `POST /setusertoken`, `POST /setuseraccesslog`, `POST /device-token` (`setCurrentUserToken`), `PUT /fcm-token` (`updateFcmToken`, «FCM Phase 2»), `PUT /setartgallery`, `POST /fetchartgalleryrating`, `POST /fetchnotification`, `POST /fetchallnotifications`, `POST /fetchtotalnotification`, `PUT /setstatusnotification`, `DELETE /deletenotification`, `POST /sendemailsuggestions`, `GET /protected`.
  - Hay **rutas duplicadas «originales» y «simplificadas»** (`/fetchuser` vs `GET /me`, `/profileuser` vs `PUT /me`, `/deleteaccount` vs `DELETE /me`, `/setusertoken` vs `/device-token` vs `/fcm-token`) mantenidas por compatibilidad.
- **`horse.routes.js` (droplet)**: `GET /share` con `optionalAuth` (vista pública/compartida de caballo, responde también a usuarios logueados), `POST /:horseId/favorite`, `POST /:horseId/access-type` (`updateAccessType`, cambiar el tipo de acceso Owner/Trainer/Guest de un caballo compartido).
- **Access log** (`CLAUDE.md` § API echronometer; `CHANGELOG.md` 10-mar y 25-mar-2026): `getClientIp(req)` (maneja `x-forwarded-for`) y `logUserAccessInternal(userId, req)` en `user.controller.js`; se invoca *fire-and-forget* en `singIn()`, `singUp()` (desde 25-mar-2026), `fetchCurrentUser()` / `GET /me` (desde 25-mar-2026, «cuando el usuario abre la app con token guardado») y `refreshTokenEndpoint()`. Geolocaliza con ip-api.com, omite IPs locales y guarda en tabla `accesslog` (país, código, región, ciudad, zip, lat/lon, timezone, ISP, org, IP). El endpoint `setUserAccessLog` existía pero la app no lo llamaba.
- **Verificación de correo** (`04_VERIFICACION_CORREO.md`): al alta se crea token + `emailVerificationExpires` (+7 d) y `emailGraceUntil` (+7 d, una sola vez); correo de bienvenida con botón «Verify my email»; el enlace abre **el navegador, no la app** (a propósito, para que funcione sin app, en otro aparato o sin sesión): `GET /api/user/email?ref=<token>` (parámetro **`ref`**, no `token`) → `emailVerified=1`, token a NULL. `resend-verification` y `change-email` renuevan token +7 d pero **no tocan `emailGraceUntil`**. `sanitizeUser` borra el token en **dos** sitios (controlador y middleware `checkauth`).
- **Vistas EJS** en el API (árbol `src/views`): `deleteaccount`, `email_verified`, `error`, `horse_share`, `workout_share`, `index`, `privacypolicy`, `termsandconditions`, `partials/header|footer`. Indica que compartir caballo/workout se hace con página web pública renderizada por el API.
- **Otros módulos visibles por árbol**: `workout_stream.controller.js` (streaming en vivo de workout, con ~40 backups de oct-2025 por fixes de laps/FCM/coherencia), `fcm.service.js` y `push-notification.service.js` (APNs `pushtype`, `content-available`, sonido, imagen), `migration.service.js` + `database_legacy.js` (sync con BD v1), `libs/recaptcha.js`, `libs/nodemailer.js` (rediseño 16-ago-2026), migración SQL `2026-05-20_contact_messages.sql`, backup `workout.controller.js.backup_pre_idempotencia_20261201` (cambio de **idempotencia** en workouts el 01-dic-2026) y `backup_unassigned_log_20260527`, `backup_distance_confirm_20260206`, `backup_unification_20260206`.

### Panel PHP
Ver sección propia al final.

## Reglas de negocio y del dominio

- **Caballos (`horse`)**: `id` UUID, `name`, `registrationNumber`, `gender` enum (`stallion`, `mare`, `gelding`, `colt`, `filly`, `unassigned`), `breed`, `color`, `sire`, `dame` (sic, por «dam»), `dob`, `weight` (kg), `height` (m), `media` (JSON), `createdBy`, `updatedBy`, `status`. 498 activos (10-mar-2026). Registro especial **`00000000-0000-0000-0000-000000000000` = «Unassigned Horse»**, excluido de listados (destino de workouts sin caballo).
- **Media JSON (formato app)**: `[{"type":"image/jpeg","filename":"horses/uuid.jpg","syncStatus":1,...}]`; el panel escribe `{"media":[{type,filename,url}]}` en `profileMedia`. `profileMedia` de la app viene **doblemente codificado** (JSON string dentro de JSON). Carpetas del bucket S3 `eworkoutspace` (DO Spaces sfo3): `profiles/`, `notifications/`, `horses/`.
- **Workouts (`workout`)**: `id` UUID, `idHorse`, `date`, `trainer`, `jockey`, `racecourse`, `surface`, `distance` (**01–06 Furlongs**), `workoutType` (**Breezing / Handily**), `workoutTime`, `speed` (mph en reportes), `trackCondition` (`fast/good/yielding/soft/heavy`, y `frozen` en colores de reporte), `weatherData` JSON (`humidity`, `pressure` hPa, `condition` clear/cloudy/partlyCloudy/lightRain/overcast, `windSpeed`, `windDirection`, `visibility`, `temperature` °C, `recordedAt`), `media`, `comments`. Se crean **solo desde la app**; el panel es de lectura + soft delete. 3.395 activos: Breezing 3.364, Handily 7, vacío 24; good 3.360, fast 34, heavy 1.
- **Lapsos (`workouttime`)**: `idWorkout`, `lap`, `time` (split), `total` (acumulado), `speed`. Hay tiempos `00:00:00` reales en datos (el «Best Time» filtra `workoutTime > '00:00:01'`).
- **Accesos compartidos (`userhorse`)** (`scripts/README.md`): tabla «MÁS IMPORTANTE»; cada fila liga usuario↔caballo con rol **Owner / Trainer / Guest**; si falta, el usuario no ve el caballo compartido. Tablas relacionadas: `userhorseworkout`. Orden de FK para borrar: `userhorseworkout → workouttime → workout → userhorse → horse → user`.
- **Usuarios**: misma tabla `user` para app y panel; `password_type` `md5` (legacy) o `bcrypt`; PHP genera `$2y$` y el panel lo convierte a `$2a$` para Node bcrypt. `status=0` → el login de la app responde «Invalid email or password» (sin explicar desactivación). `lastAccessDate` tiene `ON UPDATE CURRENT_TIMESTAMP`.
- **Verificación de correo — 4 estados** (`04_VERIFICACION_CORREO.md`): Verificado (`emailVerified=1`); En gracia (`emailGraceUntil > NOW()`); **BLOQUEADO** (`emailVerified=0 AND emailGraceUntil IS NOT NULL AND emailGraceUntil < NOW()`); Sin plazo (`emailGraceUntil IS NULL`, gate inerte). El gate ofrece tres salidas: «Ya verifiqué», «Reenviar correo», «Cambiar correo».
- **Dispositivos**: `usertoken` guarda tokens FCM (476+ en mar-2026); borrar el token desde el panel «fuerza logout del dispositivo».
- **Notificaciones (`notification`)**: `idNotification`, `idUser`, `title`, `body`, `payload` JSON (`sentBy`, `imageUrl`, `type`), `status` 0=unread/1=read, `registerDate`.

## Decisiones de Luis (con fecha y fuente)

- **02-dic-2026** — «Documentar SIEMPRE»: toda actividad lleva entrada en `CHANGELOG.md` + `Estado Actual` de `CLAUDE.md` en la misma sesión, antes del commit (`CLAUDE.md`, regla firme).
- **02-dic-2026** — Regla de 35.000 caracteres para `CLAUDE.md`/`CHANGELOG.md`, con históricos en `docs/history/context/` y `docs/history/changelog/` (espejo de eAuction; `CLAUDE.md`).
- **02-dic-2026** — Homologación visual del panel con eAuction (base `html{font-size:0.906rem}`, Masiva, sidebar 225 px, logo `equitime_landscape.png`); validado visualmente por Luis. Generó PAT nuevo fine-grained (solo `eworkout-panel`, Contents R/W); el viejo quedó expuesto y **debe revocarse** (`CHANGELOG.md` [2026-12-02]).
- **13-ago-2026** — Activar verificación de correo obligatoria (build 150) con migración: 270 indultados, 507 en gracia hasta 20-ago, 14 desactivados; respaldo `user_backup_pre_migracion_20260813` (791 filas), **no borrar** (`04_VERIFICACION_CORREO.md`).
- **Diseño verificación** — el enlace abre el navegador a propósito; `emailGraceUntil` se fija una vez y nadie la mueve, para que no se pueda posponer la verificación (`04_VERIFICACION_CORREO.md`).
- **Mar-2026** — Panel en PHP 7.4 sin framework ni Docker, patrón eAuction, misma BD y tabla `user`, cookies `GF_EWORKOUT*`, UUIDs reales (`02_PLAN_IMPLEMENTACION.md`, Notas).
- **Oct-2025** — Migración masiva v1→v2 antes de lanzar la app v2.0, idempotente (`ON DUPLICATE KEY UPDATE`), con validación obligatoria de `userhorse` (`scripts/README.md`, 05-oct-2025).

## Defectos encontrados, causa y cómo se resolvieron

| Fecha | Defecto | Causa | Resolución | Fuente |
|---|---|---|---|---|
| 13-ago-2026 | Migración de verificación borró `lastAccessDate` de **788 usuarios** | `ON UPDATE CURRENT_TIMESTAMP` en `user.lastAccessDate` | Restaurado desde respaldo del día; regla: todo `UPDATE user` lleva `SET lastAccessDate = lastAccessDate` primero | `04_VERIFICACION_CORREO.md` |
| 16-ago-2026 | `save` del panel también pisaba `lastAccessDate` | Misma causa | Guarda añadida en add/update y en las 3 acciones nuevas | `CHANGELOG.md` [2026-08-16] |
| 14-abr / 16-ago-2026 | Listado de usuarios duplicaba filas | LEFT JOIN con `accesslog` y dos entradas con igual `registerDate` | Subconsulta correlacionada con desempate `id DESC` (backup `user.controller.js.backup_dedup_20260414`) | `CHANGELOG.md` |
| ago-2026 | Riesgo de fuga de `emailVerificationToken` | Token devuelto en usuario | `sanitizeUser` en controlador **y** middleware (backups `*_pre_tokenleak_20260810`); panel nunca lo selecciona | `04_VERIFICACION_CORREO.md` |
| Diseño inicial verificación | Con una sola fecha no existía estado en que gate y enlace funcionaran a la vez; «Reenviar» empujaba el plazo 7 d indefinidamente | Una columna para dos relojes | Separar `emailVerificationExpires` (token) y `emailGraceUntil` (gracia) (backup `backup_gracecol_20260811`) | `04_VERIFICACION_CORREO.md` |
| 25-mar-2026 | No se registraba ubicación/IP al registrarse ni al abrir la app con token guardado | Solo se logueaba en signin y refresh | `logUserAccessInternal` en `singUp` y `fetchCurrentUser`; 10 registros recuperados desde logs nginx con `scripts/migrate_accesslog.php` (5→15 filas) | `CHANGELOG.md` |
| 10-mar-2026 | DataTables de workouts vacío | `ORDER BY  DESC` por `$columns[0]` vacío | Índice 0 mapeado a `w.date` | `CHANGELOG.md` |
| 10-mar-2026 | Best Time = 00:00:00 | Workouts con tiempo cero | Filtro `workoutTime > '00:00:01'` | `CHANGELOG.md` |
| 10-mar-2026 | Error 500 en reportes | `use Dompdf\...` dentro de condicional + autoload duplicado | Mover `use` arriba, quitar require duplicado | `CHANGELOG.md` |
| 10-mar-2026 | KPI Active Devices fallaba | `usertoken` no tiene `registerDate` | Usar `DATE(lastAccessDate)` | `CHANGELOG.md` |
| 09-mar-2026 | Foto de perfil no se leía | `profileMedia` doblemente codificado por la app | Doble `json_decode` en `profile.php` y `navbar.php` | `CHANGELOG.md` |
| 02-dic-2026 | Panel desbordaba la pantalla (+10,4 %) | No había tamaño base | `html{font-size:0.906rem}` | `CHANGELOG.md` |

## Pendientes y deuda que quedaron abiertos

1. **ABIERTO (dx 28-ago-2026): el auto-desbloqueo del gate no funciona.** 508 bloqueados (gmail 384, hotmail 61, icloud 17, yahoo 8, outlook 5, resto 33; solo 5 con typo evidente). Del backlog de 507, solo 2 usuarios reales se auto-verificaron (16-ago); **0 verificaciones desde el 17-ago y 0 resend requests desde el 12-ago**; 0 fallos SMTP en logs; solo 52 de los 507 recibieron aviso previo, 455 se toparon con el gate sin aviso. Altas posteriores también quedan bloqueadas a los 7 días (2 de 4 nuevas). Hipótesis: (1) los bloqueados no vuelven a abrir la app; (2) el botón «Reenviar» de Flutter no llega al API; (3) el correo del 13-ago cayó en spam (CTR ~4 %). Única palanca real: botón **Remove Gate** del panel (`CLAUDE.md`, `04_VERIFICACION_CORREO.md`).
2. **Las rutas `resend-verification` y `change-email` no están en la copia de la Mac** (ver Diferencias): la Mac no es fuente fiable del API en producción.
3. PAT viejo de GitHub expuesto → revocar (02-dic-2026). Credenciales de BD (usuario root), Spaces y SMTP en claro en `CLAUDE.md` y `01_PROYECTO_OVERVIEW.md` → rotar y sacar de la doc.
4. Checklist pre-release v2.0 de `scripts/README.md` sin marcar (incluye «Modificar `migration.service.js` para sync incremental»); `migration.routes.js` y `database_legacy.js` siguen montados en producción (`/api/migration`).
5. `verifyEmail` no borra `emailGraceUntil` (se usa como señal de «auto-verificado»).
6. Cientos de archivos `*.backup_*`/`.bak` dentro de `src/` del API en producción (sin control de versiones claro en el droplet); el panel ya los limpió y añadió `*.backup*` al `.gitignore` (16-ago-2026), el API no.
7. `status=0` da «Invalid email or password»: mensaje engañoso para cuentas desactivadas.
8. 24 workouts con `workoutType` vacío; `trackCondition` casi siempre `good` (3.360/3.395), lo que sugiere un valor por defecto que nadie cambia.
9. Cambio de grupo en panel exige re-login (cookie `GF_EWORKOUT_GROUPUSERID`).

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**
- Separación de dos relojes en verificación de correo (vigencia del token vs. plazo de gracia) y que reenviar no extienda la gracia.
- Enlace de verificación por navegador con respuesta dual HTML/JSON; páginas públicas `horse_share`/`workout_share` con `optionalAuth`.
- `sanitizeUser` en todas las salidas; nunca exponer tokens de verificación.
- Access log en login, signup, refresh y apertura de app (`GET /me`) como base para «sesión y aparatos».
- Registro «Unassigned Horse» (UUID cero) como destino de workouts sin caballo — o sustituirlo explícitamente en el modelo local.
- Panel de rescate (clearGate / extendGrace / markVerified) bajo RBAC `USER+UPDATE`.
- Idempotencia en creación de workouts (backup `pre_idempotencia_20261201`): **imprescindible** en local-primero, donde la app reintenta la sincronización; la API 2.0 debe aceptar el mismo UUID generado en el teléfono sin duplicar.

**Mejorar**
- **Gate de verificación y modo desconectado**: la 2.5 es local primero; un gate bloqueante con app sin conexión es incoherente y la experiencia de 2.3.1 dejó 508 usuarios atrapados sin auto-rescate. Recomendado: no bloquear el uso local; exigir verificación solo para sincronizar/recuperar en otro teléfono, con aviso previo y reenvío probado de punta a punta (con log en el API).
- **Un usuario por equipo / aparatos**: hoy hay tres rutas para el token del aparato (`/setusertoken`, `/device-token`, `/fcm-token`) y `usertoken` sin fecha de alta; la API 2.0 debe tener una sola ruta, con `deviceId`, fecha de alta y revocación (el panel ya «fuerza logout» borrando el token).
- **Media**: unificar formato (`profileMedia` doblemente codificado vs. `{"media":[...]}` del panel); conservar `syncStatus` por archivo, que encaja con local-primero.
- **Notificaciones**: el panel envía FCM en lote con pausa 100 ms cada 10; la 2.5 debería registrar resultado por token y limpiar tokens inválidos.
- `lastAccessDate` con `ON UPDATE CURRENT_TIMESTAMP`: no repetir en el esquema 2.0; usar columnas explícitas (`updatedAt` vs. `lastSeenAt`).
- Desactivación de cuenta con mensaje claro.

**No repetir**
- Divergencia entre código de producción y copia local (rutas en el droplet que no existen en la Mac, `contact.*` solo en el droplet). La 2.0 debe desplegarse desde git.
- Backups como archivos sueltos dentro de `src/`.
- Credenciales en documentos Markdown.
- Rutas duplicadas «originales» y «simplificadas» indefinidamente.
- Migraciones masivas sobre `user` sin proteger columnas automáticas.

## Contradicciones entre documentos

1. **Remote de GitHub del panel**: `CHANGELOG.md` [2026-03-10] dice remote **SSH** (`git@github.com:...`); `CLAUDE.md` (02-dic-2026, más reciente) dice **HTTPS con PAT embebido** porque «SSH no funciona desde este droplet». Vale `CLAUDE.md`.
2. **Logo del sidebar**: `CHANGELOG.md` [2026-03-09] lo cambió de imagen a texto «EQUITIME CHRONOMETER»; [2026-12-02] lo devolvió a imagen `equitime_landscape.png`. Vale el de diciembre.
3. **Árbol de docs**: `01_PROYECTO_OVERVIEW.md` (10-mar) lista solo docs 01-03 y marca `management/` «(pendiente)» en el árbol aunque la tabla de abajo lo da por «Completado»; existe 04 desde ago-2026. El árbol de `CLAUDE.md` tampoco lista `scripts/` ni `backup/`.
4. **Estado del gate**: `04_VERIFICACION_CORREO.md` §«Descripción general» y «Trabajo pendiente» dicen que el panel «todavía no permite ni verlo ni intervenir» y que los UPDATE de `user.php` «hoy no llevan la guarda»; el mismo documento (diagnóstico 28-ago) y `CHANGELOG.md` [2026-08-16] confirman que ya se implementó todo. La parte superior del doc quedó desactualizada.
5. **Cifras de bloqueados**: 506 (CHANGELOG 21-ago) vs. 508 (doc 04 y CLAUDE.md, corte 28-ago). Son cortes distintos; vale 508 al 28-ago.
6. **`README.md` del API** es la plantilla de Flutter («This project is a starting point for a Flutter application»): no describe el API; no tomarlo como dato.
7. **`scripts/README.md`** muestra ejemplos de salida (150 usuarios, 250 caballos, 380 userhorse) que son ilustrativos, no reales: en 2026 la BD tiene ~791 usuarios y 498 caballos. Referencia además `/Users/lescalona/Development/MobileApps/eworkout/v2.0/eworkout/docs/MIGRATION_PLAN_V1_TO_V2.md` (fuera de este lote).
8. **`trackCondition`**: CLAUDE.md lista 5 valores (fast/good/yielding/soft/heavy) pero los colores del reporte incluyen `frozen`.
9. **Workouts «solo lectura»** en el panel (`CLAUDE.md`) pero el panel sí hace soft delete de workouts.

## Diferencias droplet vs Mac

Comparación md5 (`md5sum` en el droplet vs. `md5 -q` en `/Users/lescalona/Development/APIs/api_echronometer/src/`), 07-dic-2026.

**`src/routes/*.js`**

| Archivo | Resultado |
|---|---|
| `contact.routes.js` | **Solo en droplet** (no existe en la Mac) |
| `help.routes.js` | igual |
| `horse.routes.js` | **DIFIERE** |
| `migration.routes.js` | igual |
| `test.routes.js` | igual |
| `trend.routes.js` | igual |
| `user.routes.js` | **DIFIERE** |
| `utilities.routes.js` | igual |
| `workout.routes.js` | igual |

**`src/controllers/*.js`**

| Archivo | Resultado |
|---|---|
| `contact.controller.js` | **Solo en droplet** |
| `backup_user_controller_20260325_144302.js`, `backup_user_controller_20260325_153045.js` | Solo en droplet (backups) |
| `help`, `horse`, `migration`, `trend`, `user`, `utilities`, `workout`, `workout_stream` `.controller.js` | **iguales** (incluido `workout.controller.js` con idempotencia del 01-dic y `user.controller.js` con verificación de correo) |

**Otros módulos (comprobación adicional)**: `src/app.js` **difiere** (el droplet importa `contact.routes.js` y monta `app.use("/api/contact", contactLimiter, contactRoutes)`; la Mac no); `src/libs/recaptcha.js` **difiere**; `src/services/push-notification.service.js` **difiere**; iguales: `middleware/checkauth.js`, `libs/firebase-admin.js`, `libs/multer.js`, `libs/nodemailer.js`, `services/fcm.service.js`, `services/migration.service.js`, `database/database.js`, `database/database_legacy.js`, `index.js`.
**Diff de `user.routes.js`** (`<` Mac, `>` droplet):

```diff
28a29,33
> // Reenvio y cambio de correo — REQUIEREN sesion (checkauth). Se usan desde el
> // gate de verificacion, donde el usuario ya inicio sesion pero aun no verifico.
> router.post("/resend-verification", checkauth, userController.resendVerification);
> router.post("/change-email", checkauth, userController.changeEmail);
>
113c118
< export default router;
\ No newline at end of file
---
> export default router;
```

(La diferencia del salto de línea final puede ser artefacto de la extracción con `cat`; la diferencia de contenido es real.) Consecuencia: el controlador de la Mac **sí** contiene `resendVerification` y `changeEmail` (md5 idéntico), pero la Mac **no los monta**. Si alguien desplegara desde la Mac, los botones «Reenviar» y «Cambiar correo» del gate darían 404 — relevante para la hipótesis 2 del diagnóstico del 28-ago.

**Diff de `horse.routes.js`** (`<` Mac, `>` droplet):

```diff
10c10
< import checkauth from "../middleware/checkauth";
> import checkauth, { optionalAuth } from "../middleware/checkauth";
41c41
< router.get("/share", horseController.getSharedHorse);
> router.get("/share", optionalAuth, horseController.getSharedHorse);
49c49,50
> router.post("/:horseId/access-type", checkauth, horseController.updateAccessType);  // Update access type
```

El droplet añade `optionalAuth` al enlace público de caballo y la ruta para cambiar el tipo de acceso (Owner/Trainer/Guest), cuyo controlador ya existe idéntico en la Mac pero sin ruta montada (backups `horse.routes.js.backup_accesstype_20251223_183601` y `backup_optionalauth_20251128` en el droplet confirman que el cambio se hizo directo en producción en nov–dic 2025).

**Conclusión**: la fuente de verdad del API en producción es el droplet, no la Mac. Antes de diseñar la API 2.0 hay que tomar como base `src/routes/*.js`, `app.js`, `recaptcha.js`, `push-notification.service.js` y `contact.*` del droplet.

## Panel PHP de eWorkout: qué es y qué hace

**Qué es**: «Equitime Chronometer Control Panel», panel web interno de administración en `https://apps.gelfensteinfarm.com/eworkout/` (código en `/var/www/apps/eworkout/`, repo `lescalona1976/eworkout-panel`, rama `main`). PHP 7.4 sin framework, MySQL directo (mysqli) sobre la **misma BD `echronometer`** que usa el API de la app, Bootstrap 5 + jQuery + DataTables + Select2, Chart.js (CDN), dompdf 3.1.5, PHPMailer (Gmail SMTPS 465, fallback `mail()`), `google/apiclient ^2.14` para FCM v1, vlucas/phpdotenv, fuente Masiva local. Sigue el patrón del panel de eAuction. Construido en marzo de 2026 (Fases 1–3 completadas el 09–10 de marzo), ampliado en marzo, agosto y diciembre de 2026.

**Autenticación**: `login.php` contra la tabla `user` (md5 o bcrypt según `password_type`); cookies `GF_EWORKOUT` (estado), `GF_EWORKOUT_USERID`, `GF_EWORKOUT_USERLOGIN`, `GF_EWORKOUT_USERPASSWORD` (hash de la contraseña en cookie), `GF_EWORKOUT_USERNAME`, `GF_EWORKOUT_GROUPUSERID`, `GF_EWORKOUT_GROUPUSERNAME`. `forgot-password.php`/`reset-password.php` con tabla `password_resets`, token de 1 h; el reset siempre guarda bcrypt y convierte `$2y$`→`$2a$` para el API Node.

**RBAC (solo del panel, no de la app)**: tablas `group`, `module` (8: DASHBOARD, USER, GROUP, TASK, HORSE, WORKOUT, NOTIFICATION, REPORT), `task` (globales LIST/ADD/UPDATE/DELETE; `idModule NULL` = global) y `access` (idGroup+idModule+idTask). Funciones `getAccessToModuleAndTask()`, `requireAccess()` (redirige a `index.php?error=access_denied`), `getModulePermissions()`. Menú lateral filtrado por permisos; matriz módulo×tarea en `group.php`. Se borraron tablas Laravel/Spatie huérfanas (`admin_users`, `jobs`, `roles`, `sessions`, `users`…). Grupo Administrator con todos los permisos.

**Módulos**:
- **Dashboard** (`index.php`): conteos de usuarios/caballos/workouts; workouts hoy/semana; altas de usuarios hoy/semana/mes; tarjetas «Blocked» (roja si > 0) e «In grace»; gráficos: línea 7 días, dona por tipo, top 5 caballos (30 días), últimos 5 workouts.
- **Users** (`src/security/user.php`): CRUD con DataTables; orden por defecto Last Access DESC; columnas Last Access y Last Location (tooltip con fecha, región, IP, ISP, timezone desde `accesslog`); columna **Verification** ordenable (`verificationSort` 1=blocked…4=verified); filtros Status y Verification; búsqueda incluye ciudad/país/IP/ISP. Modal con tabs **User Info / Devices / Access Log**: `fetchTokens`, `deleteToken` (forzar logout del aparato), `fetchAccessLog`, `deleteAccessLog`; acciones de rescate `clearGate`, `extendGrace` (+7 d), `markVerified`.
- **Groups / Tasks / Profile**: grupos con matriz, tareas, perfil propio (datos, contraseña, foto a S3 `profiles/`).
- **Horses** (`src/management/horse.php`): `list`, `get`, `save`, `delete` (soft delete `status=0` si tiene workouts, hard delete si no), `uploadPhoto` (S3 `horses/`, formato media de la app); filtros por género/estado; orden Registered DESC.
- **Workouts** (`workout.php`): lectura server-side con filtros (caballo vía Select2 `getHorses`, distancia, tipo, rango de fechas), modal con lapsos de `workouttime` y clima de `weatherData`, columna Created By, soft delete.
- **Notifications** (`notification.php`): envío push masivo FCM v1 (proyecto `eworkout-push-notifications`) con imagen opcional subida a S3 `notifications/`, selección por grupo, Select All, pausa 100 ms cada 10 envíos, timeout 5 min; historial; guarda en tabla `notification`.
- **Reports** (`report.php`): 6 KPIs (Total, Unique Horses, This Month, Avg Speed mph, Best Time, Most Active Horse), 4 gráficos (tendencia, distancia, top 10, condición de pista), agrupación diaria/semanal/mensual, export TSV («Excel») y PDF; sección User Analytics (`getUserKPIStats`, `getUserTrends`, `getUsersByGroup`).
- **Script** `scripts/migrate_accesslog.php` (dry-run): reconstruye `accesslog` desde logs de nginx por `registerDate` ±2 min.

**Papel respecto a la app**: el panel es la herramienta de soporte y operación (rescate de usuarios bloqueados, revocación de aparatos, mantenimiento de caballos, consulta de workouts, push masivos, métricas). Escribe directamente en tablas que la app y el API también usan (`user`, `horse`, `workout`, `usertoken`, `accesslog`, `notification`), sin pasar por el API. Para la 2.5/API 2.0 esto implica: (a) cualquier cambio de esquema rompe el panel; (b) escrituras del panel sobre `horse`/`workout` no generan eventos de sincronización hacia los teléfonos (en local-primero, el teléfono no se enteraría de un soft delete hecho desde el panel salvo que la API 2.0 exponga un `updatedAt`/cambios incrementales que cubran también esas escrituras); (c) conviene que el panel pase a consumir el API 2.0 o, como mínimo, actualice las mismas marcas de versión que use la sincronización.
