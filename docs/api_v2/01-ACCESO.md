# API 2.0, tramo 1: acceso

> **Estado:** aprobado por Luis el 7-Dic-2026, con sus 4 puntos abiertos resueltos (sección 9). **No está implementado.**
> Sigue la regla de oro: cada endpoint se documenta y se certifica con cifras antes de programarlo, con su par del API actual.
> Sale de `sesiones/360_ACCESO_20261207.md` y de la maqueta 4 aprobada.

## 1. Fuentes leídas

**eAuction 2.0, que es la plantilla.** Leídos completos:
- `api_eauction_v2/src/modules/auth/`: `routes`, `schema`, `service` y `repository`;
- `shared/`: `sessions.ts`, `refreshTokens.ts`, `tokens.ts`, `passwords.ts` y `attemptLimiter.ts`;
- `middleware/authenticate.ts`;
- `migrations/001_sessions_and_refresh_tokens.sql`.

Leídos por partes: `eauction/docs/09-ARBOL_API_V2.md` (sección 2, `/auth`) y `equivalencia/01-USUARIO_COMPARTIR_ADMIN.md` (filas de acceso).

**El droplet** (`~/api_echronometer/src`, el código vivo, leído el 7-Dic). Leídos completos:
- `middleware/checkauth.js` (313 líneas);
- de `controllers/user.controller.js`:
  - `hashPassword` y `verifyPassword` (153-187);
  - `singIn` (349-473), `singUp` (480-617) y `forgotPassword` (624-755);
  - `verifyToken` y `refreshTokenEndpoint` (1607-1686);
  - la verificación de correo (2226-2586).

Solo buscadas: `routes/user.routes.js` y quién usa `password_resets`; nadie la usa.

**La 2.3.1:** `docs/inventario_231/01_arranque_cuenta.md`, secciones 3.3 a 3.7, y `v2.0/eworkout/docs/PLAN_EMAIL_VERIFICATION.md`, secciones 4 y 8-bis.

**La base `echronometer`**, en producción, solo lectura, 7-Dic. Cifras en la sección 6.

## 2. Qué cambia frente al API actual

| Tema | API actual (`/api/user/*`) | API 2.0 (`/v2/auth/*`) | Por qué |
|---|---|---|---|
| Sesión | Un JWT de **60 días** con **toda la fila del usuario** dentro, que `checkauth` renueva sin fin (`X-New-Token`) | **Token de acceso de 1 hora**, que solo lleva `idUser` y `deviceId`, más una **renovación rotativa** de 90 días guardada solo como huella | eAuction 2.0. Un token robado deja de valer y se puede cerrar la sesión |
| Ranuras | No existen | **Una cuenta, un teléfono.** La excepción por usuario va en `user_device_limit` | Decisiones del 7-Dic (filas 14 y 15) |
| Versión mínima | Solo el aviso de la tienda en la 2.3.1 | 426 `UPDATE_REQUIRED` desde `app_version_policy` | eAuction y el doc 06 |
| Clave olvidada | **Cambia la clave al instante, sin confirmación, y la manda en claro.** También escribe en la base v1 | **Clave temporal de 24 h** en tabla aparte. La clave real no se toca hasta que se usa la temporal | eAuction. Corrige el defecto C10: hoy cualquiera puede cambiarle la clave a otro |
| Claves md5 | Se quedan en md5 para siempre: `hashPassword` respeta `password_type` | **Al entrar bien, la clave md5 pasa a bcrypt** y se marca `password_type='bcrypt'` | El API actual ya lee bcrypt por `password_type` (`verifyPassword`, :175), así que la 2.3.1 sigue entrando. Ver 4.1 |
| Verificación de correo | Un enlace que vale 7 días, más un plazo de gracia que vigila la app | **Un código de 6 cifras, sin gracia.** Sin verificar no hay sesión | Luis, 7-Dic |
| Base v1 (`eWorkout`) | `singIn` y `forgotPassword` la consultan si el correo no está en la v2 | **No se consulta** | Ver la pregunta abierta 1 |
| Errores | `{success, message}` con texto libre | `{error:{code, message, details?}}`. La app traduce por `code` | Regla del API 2.0 |

**Rutas:** nginx quita el `/v2` y el API monta las rutas en la raíz, como en eAuction. Aquí se escriben con `/v2` para que se lean igual que en la app.

## 3. Los endpoints

Los datos del aparato (`device`) son los mismos campos del login de eAuction y van en todo lo que abre sesión:

- `deviceId`: lo genera la app una vez y lo guarda en el almacenamiento seguro;
- `platform` (`android` o `ios`), `deviceBrand`, `deviceModel`, `appVersion` y, si se conoce, `osVersion`.

Todo lo que abre sesión responde con la misma forma (`LoginResult`):

```json
{ "token": "…", "refreshToken": "…", "expiresIn": 3600, "user": { "id": "…", "firstName": "…", "lastName": "…", "email": "…", "phoneNumber": "…", "profileMedia": null, "emailVerified": 1, "status": 1, "registerDate": "…", "lastAccessDate": "…" } }
```

`user` nunca lleva `password`, `password_type`, `emailVerificationToken` ni la información de los códigos.

### 3.1 `POST /v2/auth/login` [público]

**Entrada:** `email`, `password` (de 6 a 255 caracteres), `device…` y `language` (`es` o `en`, opcional; solo decide el idioma del correo con el código).

**Orden de las comprobaciones.** Sigue el de eAuction, más la del correo:
1. **Freno por IP:** 20 fallos en 15 minutos. Solo cuentan los fallos. → 429 `TOO_MANY_ATTEMPTS`.
2. **Versión mínima.** Va antes que la clave, para no revelar si era buena. → 426 `UPDATE_REQUIRED` con `minBuild`.
3. **Credenciales:**
   - la clave real, con bcrypt o md5 según `password_type`;
   - o la temporal vigente de `user_password_reset`.

   Si no coincide → 401 `INVALID_CREDENTIALS`.
4. **Cuenta desactivada** (`status <> 1`) → 403 `ACCOUNT_DISABLED`. Solo lo sabe quien ya dio la clave correcta.
5. **Ajustes de la clave:**
   - si entró con la temporal, la temporal pasa a ser su clave en bcrypt y su fila se borra;
   - si entró con una clave md5, se reescribe en bcrypt.

   Si alguno de los dos falla, el usuario entra igual.
6. **El correo.** Si `emailVerified = 0`:
   - se manda un código, salvo que haya uno vigente enviado hace menos de 2 minutos;
   - responde 403 `EMAIL_NOT_VERIFIED`, con `details: { email, resendAfterSeconds }`;
   - la app abre «Verifica tu correo»;
   - **excepción:** quien entró con la clave temporal ya demostró que el buzón es suyo, así que se marca verificado y sigue (ver 3.5).
7. **Ranura:**
   - el aparato que ya tiene ranura siempre entra;
   - si no, se cuentan las ranuras ocupadas contra el máximo del usuario (1 por defecto). Lleno → 409 `DEVICE_LIMIT`, con `maxDevices`, `activeDevices` y `devices` (marca, modelo, ciudad y último uso);
   - en modo `report`, solo se anota y deja entrar.
8. Se registra la sesión en `user_session` y se emite la renovación.
9. Responde 200 con `LoginResult`.
10. **Después de responder:** `accesslog` (con `deviceId` y la ubicación) y `user.lastAccessDate`.

**Sin red,** la app no llama: con la sesión guardada abre directo (doc 06).

### 3.2 `POST /v2/auth/register` [público]

**Entrada:** `firstName`, `lastName`, `email`, `password` (mínimo 6), `phoneNumber` (opcional), `device…` y `language`.

1. Freno por IP: 10 altas por hora, y cuentan todos los intentos → 429. Versión → 426.
2. **Alta:**
   - el `id` lo genera el servidor (en la 2.3.1 lo mandaba la app);
   - la clave va en bcrypt, con `password_type='bcrypt'`;
   - `emailVerified=0`;
   - `emailGraceUntil=NOW()`, sin gracia. Así, si esa cuenta abre la 2.3.1, su pantalla de bloqueo sale de inmediato;
   - `language` queda guardado.
   - El correo tiene índice único (`email_UNIQUE`), así que un correo repetido → 409 `EMAIL_ALREADY_USED`.
3. Manda el código y responde **201 `{ "verificationRequired": true, "email": "…", "resendAfterSeconds": 120 }`**. **No abre sesión.**
4. El correo de bienvenida sale **al verificar**, no al registrarse. Si el correo falla, el alta no se deshace: «Reenviar código» lo resuelve.

### 3.3 `POST /v2/auth/email/verify` [público]

**Entrada:** `email`, `code` (6 cifras) y `device…`.

1. Freno por IP, el mismo del login, y versión.
2. **Busca el código** del usuario en `email_verification_code`:
   - si no existe o venció (15 minutos) → 410 `CODE_EXPIRED`;
   - si es distinto → 400 `INVALID_CODE`, con `attemptsLeft`;
   - **al quinto fallo, el código muere** → 429 `TOO_MANY_ATTEMPTS`, y hay que pedir otro.
3. **Si es correcto, en una transacción:**
   - `user.emailVerified=1`, `emailVerificationToken=NULL` y `emailVerificationExpires=NULL`, como hace el API actual al verificar;
   - se borra la fila del código.
4. Sigue igual que el login desde el paso 7 (ranura, sesión y renovación) y responde **200 `LoginResult`**: **verifica y entra en un solo paso.**
5. Después de responder: el correo de bienvenida, si la cuenta es nueva, y `accesslog`.

### 3.4 `POST /v2/auth/email/code` [público]: reenviar el código

**Entrada:** `email` y `language`.

1. **Límites guardados en la base,** no en memoria como el API actual:
   - 1 envío cada 2 minutos → 429 `RESEND_TOO_SOON`, con `retryAfterSeconds`;
   - 5 al día por usuario → 429 `RESEND_DAILY_LIMIT`;
   - 10 por hora por IP.
2. Correo inexistente → 404 `EMAIL_NOT_FOUND`. Ya verificado → 409 `EMAIL_ALREADY_VERIFIED`. Desactivado → 403 `ACCOUNT_DISABLED`.
   - Distinguir los casos sigue el precedente de eAuction: Luis lo aceptó el 23-Sep, porque el alta ya revela si un correo existe.
3. Genera un código nuevo, que anula el anterior y reinicia los intentos, y lo manda. Responde **200 `{ "sent": true, "resendAfterSeconds": 120 }`**.

### 3.5 `POST /v2/auth/email/change` [público, con la clave]: «¿Correo equivocado? Cámbialo»

**Entrada:** `email` (el actual), `password`, `newEmail` y `language`.

- Es para quien escribió mal su correo y aún no tiene sesión. Por eso pide la clave y no el token, como `devices/release` de eAuction y E3 de la 2.3.1.
- Comparte el freno del login.
- Si la clave no coincide → 401 `INVALID_CREDENTIALS`.
- Si es el mismo correo → 400 `SAME_EMAIL`. Si el nuevo está tomado → 409 `EMAIL_ALREADY_USED`.
- Solo para cuentas **sin verificar**. Una verificada → 409 `EMAIL_ALREADY_VERIFIED`. Esas cambian el correo desde Perfil, con sesión, en su tramo.
- Cambia `email`, deja `emailVerified=0`, manda el código al correo nuevo y responde **200 `{ "email": "…", "resendAfterSeconds": 120 }`**.

### 3.6 `POST /v2/auth/password/forgot` [público]

**Entrada:** `email` y `language`.

- Es igual al de eAuction:
  - freno de 10 por hora por IP y 3 por hora por correo;
  - una clave temporal de 16 caracteres que vale 24 horas, en `user_password_reset` y solo su huella;
  - la clave real no se toca.
- Correo inexistente → 404 `EMAIL_NOT_FOUND`. Desactivado → 403 `ACCOUNT_DISABLED`. Correo caído → 503 `MAIL_UNAVAILABLE`.
- Responde **200 `{ "sent": true }`**.
- **No escribe en la base v1**, como sí hace el API actual.
- La temporal se usa en el login (3.1, paso 5). Como prueba el buzón, también deja el correo verificado.

### 3.7 `POST /v2/auth/refresh`, `POST /v2/auth/logout` y `POST /v2/auth/devices/release`

**Son iguales a los de eAuction:**
- **refresh** (`refreshToken`, `platform`, `appVersion`):
  - comprueba la versión;
  - rota la renovación, con 30 segundos de gracia para el reintento que deja una caída de señal;
  - cuenta desactivada → 403 `ACCOUNT_DISABLED`;
  - ranura liberada desde otro aparato → 401 `SESSION_KICKED`.
- **logout** (`refreshToken`): siempre responde; revoca la renovación, borra el token de push del aparato y libera la ranura.
- **devices/release** (`email`, `password`, `releaseDeviceId`): con credenciales y comparte el freno del login. La clave se comprueba con bcrypt o md5, igual que en el login.

**Lo propio de eWorkout:**
- **logout:** la app solo lo llama con la cola vacía. Si hay pendientes sin señal, es la pregunta 1 abierta del doc 06.
- **devices/release:** el teléfono liberado no pierde su cola. La sube cuando ese usuario vuelve a entrar en él (doc 06, sección 6).

### 3.8 El candado de las rutas con sesión (`authenticate`)

Es igual a eAuction:
- token vencido → 401 `TOKEN_EXPIRED`, y la app renueva sola;
- token malo → 401 `UNAUTHORIZED`;
- sesión inexistente → 401 `SESSION_KICKED`;
- **si la base no responde, deja pasar**, para no tumbar la app.

## 4. Convivencia con la 2.3.1

La tabla `user` es la misma para los dos API.

### 4.1 Lo que el API 2.0 escribe y cómo lo lee el API actual

| Escritura del 2.0 | ¿La 2.3.1 la tolera? | Comprobado en |
|---|---|---|
| `password` en bcrypt + `password_type='bcrypt'` | **Sí.** `singIn` usa `verifyPassword(…, user.password_type)`, y `changeEmail` y `forgotPassword` (`hashPassword`) leen el mismo campo | `user.controller.js:175-187`, `:417`, `:644`, `:2390` |
| `emailVerified=1` y el token en `NULL` | **Sí.** Es lo mismo que hace `verifyEmail` del API actual | `:2544-2549` |
| `emailGraceUntil=NOW()` en altas nuevas | **Sí.** La pantalla de bloqueo de la 2.3.1 sale enseguida, y su «Reenviar» manda el enlace de siempre | `PLAN_EMAIL_VERIFICATION.md`, 8-bis |
| Tablas nuevas | El API actual ni el panel las leen | La base solo crece |
| `accesslog.deviceId` (columna nueva, nula) | Sí: `logUserAccessInternal` no la nombra | Igual que en eAuction (migración 001) |

### 4.2 Lo que no se cubre, con su porqué

- **Un usuario con la 2.3.1 en un teléfono y la 2.5 en otro ocupa dos aparatos** hasta que la 2.3.1 se apague. El API actual no sabe de ranuras. Es lo mismo que aceptó eAuction mientras convivían la 1.0 y la 2.0.
- **Quien pide la temporal en la 2.5 no puede usarla en la 2.3.1.** El API actual solo mira `user.password`. Basta con entrar una vez en la 2.5: la temporal pasa a ser su clave y ya sirve en las dos.

## 5. Base: la migración 001 (aditiva)

Se aplica primero en la copia de desarrollo. En producción, solo con script auditado y el sí de Luis.

| Tabla o cambio | Para qué | Origen |
|---|---|---|
| `device_limit_config` (`configKey`, `configValue`) | `enforcement_mode` (`off`/`report`/`enforce`) y `default_max_devices` (1) | Igual que en eauction |
| `user_device_limit` (`idUser`, `maxDevices`) | La excepción multi-equipo para Luis, Iván y Karelis | Igual que en eauction |
| `user_session` | Una fila por cuenta y aparato: marca, modelo, versión, IP, ciudad, `lastSeenAt` | Igual que en eauction, más `deviceBrand` y `deviceModel` (su migración 001) |
| `user_device_block_log` | Cada bloqueo por ranura, para medir | Igual que en eauction |
| `user_refresh_token` | Las renovaciones, guardadas solo como huella | Migración 001 de eAuction |
| `user_password_reset` (`idUser` PK, `tempHash`, `expiresAt`, `createdAt`) | La clave temporal | Igual que en eauction. `password_resets` (0 filas, sin uso) no se toca |
| **`email_verification_code`** (`idUser` PK, `codeHash`, `expiresAt`, `attempts`, `sentCount`, `sentDay`, `lastSentAt`, `createdAt`) | El código y sus límites, guardados en la base | **Nueva:** no hay precedente. El código se guarda como HMAC con una clave del servidor; un hash simple de 6 cifras se adivina en segundos |
| `app_version_policy` | La versión mínima por plataforma | Igual que en eauction. La lee `versionPolicy` del esqueleto |
| `accesslog` + `deviceId` (nula) e índice | Los accesos por aparato | Migración 001 de eAuction |

Las tablas de eAuction se copian con su `SHOW CREATE TABLE` exacto al escribir el script. Lo que se pega aquí no es la definición.

## 6. Cifras de producción (solo lectura, 7-Dic-2026)

| Dato | Cifra |
|---|---:|
| Usuarios en `echronometer.user` | 854 (activos: 840) |
| `password_type` md5 / bcrypt | 578 / 276. Ningún md5 mide distinto de 32 |
| Clave vacía | 1, bcrypt. Ya estaba en el inventario |
| Correos repetidos o con mayúsculas | 0 y 0. `email_UNIQUE` existe |
| Sin verificar, con la gracia vencida | 559: 534 sin datos y 471 fantasmas. Se quedan como están (decisión del 7-Dic) |
| Verificados | 277 |
| `password_resets` | 0 filas. Nadie la usa en el API |
| Usuarios solo en la base v1 (`eWorkout`) | **8** de 587 (la última alta es del 28-Oct-2025) |
| Accesos en 90 días | 202, de 64 usuarios |
| Usuarios con más de un token de push | 23 |

## 7. Certificación, antes y después de programar

Por la regla de oro, cada endpoint se prueba con cuentas de la copia de desarrollo y se compara, cifra contra cifra, con el API actual.

1. **Login:**
   - md5 correcto, bcrypt correcto, clave mala, cuenta desactivada, sin verificar, temporal;
   - después de entrar con md5, el API actual también acepta la clave (ya en bcrypt).
2. **Alta:** correo nuevo, correo repetido (409 en los dos API) y alta en la 2.5 que luego entra por el API actual (sale el bloqueo de la 2.3.1).
3. **Código:**
   - correcto;
   - incorrecto, hasta el quinto fallo;
   - vencido;
   - reenvío en 2 minutos y los cinco del día;
   - cambio de correo.
4. **Clave olvidada:** la clave real sigue sirviendo hasta usar la temporal (en el API actual, no). La temporal vence a las 24 h.
5. **Ranuras:** segundo aparato → 409; liberar y volver a entrar; refresh del liberado → `SESSION_KICKED`; un usuario con excepción → varias sesiones.
6. **El candado:** vencido → `TOKEN_EXPIRED`; base caída → deja pasar.
7. **Versión:** build menor que el mínimo → 426 en login, alta, verificación y refresh.

## 8. Resuelto por precedente

- Sesión, renovación, ranuras, frenos, temporal de 24 h, cierre y candado: **eAuction 2.0**, tal cual.
- Pantalla de bloqueo con salida (reenviar y cambiar el correo con la clave) y límites de 2 minutos y 5 al día: **la 2.3.1** (E1, E3 y el flujo 3).
- Código de 6 cifras sin gracia y cuentas fantasma sin tocar: **Luis, 7-Dic**.
- md5 → bcrypt al entrar: **el API actual** ya guarda las altas nuevas en bcrypt (`:500`) y lee las dos.

## 9. Resuelto por Luis (7-Dic): «Sí a todo»

Las cuatro propuestas quedan aprobadas. Los 8 de la v1 y `echronometer_test` se hacen con `scripts/droplet/echronometer_test_y_usuarios_v1.sh`, paso por paso y con el sí de Luis antes de cada `--apply`.

Lo que se había planteado:

1. **Los 8 usuarios que solo están en la base v1:** hoy el API actual los encuentra y los migra al entrar. Propuesta: copiarlos a `echronometer` una vez, con un script auditado y aditivo, antes de publicar la 2.5. Así el API 2.0 no tiene que leer la base vieja. La otra opción es dejarlos fuera.
2. **La copia oculta de las altas:** el API actual manda una copia de cada correo de bienvenida a Luis y a Rogel, con las direcciones escritas en el código. Propuesta: conservar el aviso, pero con la lista en la configuración del servidor (`.env`), no en el código.
3. **El modo de las ranuras al publicar:** propongo `enforce` desde el primer día, por la decisión «una cuenta, un teléfono». La otra opción es una semana en `report` para medir primero, como hizo eAuction.
4. **La base de desarrollo:** el nombre de la copia de `echronometer` para programar y probar, por ejemplo `echronometer_test`, como `eauction_test`.

## 10. Certificación (7-Dic-2026, 19:30)

**Código:** `api_echronometer_v2`, módulo `src/modules/auth` más `src/shared/` (sesiones, renovación, frenos, código de correo, correo y claves) y `src/middleware/authenticate.ts`. Es la copia del de eAuction 2.0 con lo propio de esta sección 3.

**Migración 001** aplicada solo en `echronometer_test`, como `eChronometerTest`: 11 sentencias, las 8 tablas, `accesslog.deviceId` con su índice y las semillas. `user_device_limit` queda sin filas: faltan los ids de Iván y Karelis.

**Pruebas unitarias** (vitest, con dobles en memoria): 86 en verde. `npm run check` (lint, typecheck, pruebas y build) pasa limpio.

**Certificación empírica:** `node scripts/certify-access.mjs`. Levanta el API compilado contra `echronometer_test` y crea 6 cuentas `cert-…@example.invalid` (md5, bcrypt, sin verificar, desactivada, temporal y alta nueva). Al final las borra; lo que cuelga de ellas se va en cascada. No sale ningún correo. **83 de 83 casos correctos.**

| §7 | Caso | Esperado y obtenido |
|---|---|---|
| 1 | md5 correcta | 200, y la clave queda en `bcrypt $2b$12$` |
| 1 | `verifyPassword` del API actual sobre la clave reescrita | acepta |
| 1 | bcrypt correcta / clave mala / desactivada | 200 / 401 `INVALID_CREDENTIALS` / 403 `ACCOUNT_DISABLED` |
| 1 | Sin verificar | 403 `EMAIL_NOT_VERIFIED` (`resendAfterSeconds` 120), crea el código y no abre sesión. El segundo intento antes de 2 minutos no reenvía |
| 1 | Temporal vigente | 200. La clave pasa a bcrypt, el correo queda verificado y la fila de la temporal se borra |
| 2 | Correo nuevo | 201. Queda en bcrypt, sin verificar, con `emailGraceUntil = registerDate` (el bloqueo de la 2.3.1 sale de inmediato) y sin sesión |
| 2 | Correo repetido, también en mayúsculas | 409 `EMAIL_ALREADY_USED` |
| 3 | Código incorrecto, del 1.º al 4.º | 400 `INVALID_CODE`, con `attemptsLeft` de 4 a 1 |
| 3 | Quinto fallo, y luego el correcto | 429 `TOO_MANY_ATTEMPTS`, y después 410 `CODE_EXPIRED` |
| 3 | Reenvío antes de 2 minutos / del 2.º al 5.º del día / el 6.º | 429 `RESEND_TOO_SOON` / 200 / 429 `RESEND_DAILY_LIMIT` |
| 3 | Vencido (15 minutos) / al día siguiente | 410 `CODE_EXPIRED` / 200 |
| 3 | Correcto | 200 con `LoginResult`, `emailVerified=1` y la fila del código borrada. La bienvenida sale solo si la cuenta la creó el 2.0 |
| 3 | Cambio de correo: clave mala / mismo / tomado / ya verificada / bien | 401 / 400 `SAME_EMAIL` / 409 `EMAIL_ALREADY_USED` / 409 `EMAIL_ALREADY_VERIFIED` / 200. El código viejo ya no sirve |
| 4 | Clave olvidada | 200. La clave real no cambia, la temporal se guarda como huella y en el API actual la real sigue sirviendo |
| 4 | Temporal vencida (24 h) | 401 `INVALID_CREDENTIALS` |
| 5 | Segundo aparato | 409 `DEVICE_LIMIT`, con el aparato ocupado y una fila en `user_device_block_log` |
| 5 | Liberar con clave mala / bien / volver a entrar | 401 / 200 `released:true` / 200 |
| 5 | Refresh del liberado / ranura borrada sin revocar | 401 `INVALID_REFRESH_TOKEN` / 401 `SESSION_KICKED` |
| 5 | Rotación y reintento del token gastado antes de 30 s | 200 y 200. La renovación se guarda solo como huella |
| 5 | Usuario con excepción de 3 | entran 3 aparatos y el 4.º recibe 409 |
| 5 | Logout, y repetirlo | 200 `released:true`, y luego 200 `released:false` |
| 6 | Token válido / vencido / sin token / del aparato liberado | 200 / 401 `TOKEN_EXPIRED` / 401 `UNAUTHORIZED` / 401 `SESSION_KICKED` |
| 6 | Base caída | deja pasar: 200 |
| 7 | Build 249 en login, alta, verificación y refresh | 426 `UPDATE_REQUIRED` en los cuatro |

**Filas** (antes → durante → después de limpiar):

| Tabla | Antes | Durante | Después |
|---|---:|---:|---:|
| `user` | 862 | 868 | 862 |
| `user_session` | 0 | 5 | 0 |
| `user_refresh_token` | 0 | 12 | 0 |
| `email_verification_code` | 0 | 0 | 0 |
| `user_password_reset` | 0 | 1 | 0 |
| `user_device_block_log` | 0 | 2 | 0 |
| `user_device_limit` | 0 | 1 | 0 |
| `accesslog` | 748 | 748 | 748 |

### `devCode`: el código en la respuesta, solo fuera de producción (Luis, 7-Dic)

- Para probar desde Postman sin buzón, cuando `NODE_ENV` no es `production` estas respuestas llevan `devCode` con el código de 6 cifras:
  - las de `register`, `email/code` y `email/change`;
  - el 403 `EMAIL_NOT_VERIFIED` del login, dentro de `details`.
- **En producción el campo no existe nunca.** Lo decide `exposesDevCode(env)` en `app.ts`, y lo vigila la prueba «never exists in production». La certificación comprueba que `devCode` coincide con el código enviado.
- La app no debe leerlo: es solo para pruebas.

### Diferencias con el documento, y su porqué

- **Llaves en cascada hacia `user` en las 7 tablas por usuario.** En eAuction solo la lleva `user_refresh_token`. El API actual borra cuentas en físico (`DELETE /api/user/me`) y no conoce estas tablas: sin la llave quedarían filas huérfanas.
- **El código de una cuenta nueva** (3.3 paso 5, «si la cuenta es nueva»): se reconoce por `emailGraceUntil = registerDate`, que solo deja el alta del 2.0. Las altas de la 2.3.1 llevan 7 días de gracia y ya recibieron su bienvenida.
- **Al quinto fallo, la fila del código no se borra: se marca vencida.** Así los topes de reenvío (2 minutos y 5 al día) siguen contando.
- **El cambio de correo no espera los 2 minutos:** el código anterior fue a un buzón equivocado. El tope de 5 al día sí aplica, y se comprueba antes de cambiar nada. Además, el cambio anula el enlace viejo de la 2.3.1 (`emailVerificationToken=NULL`), porque verificaría el correo nuevo sin probarlo.
- **`email/verify` con un correo inexistente** responde 404 `EMAIL_NOT_FOUND`. Con un correo ya verificado responde 409 `EMAIL_ALREADY_VERIFIED`. El documento no lo decía.
- **La temporal se guarda en sha256, no en bcrypt.** Es aleatoria de 64 bits y se busca por igualdad, como en eAuction (allí en md5).
- **bcrypt con `bcryptjs` 3.0.3**, en JavaScript puro, sin compilar nada en el droplet. Escribe `$2b$12$`, que el `bcrypt` nativo del API actual lee igual. Cuesta unos 200 ms por comparación en la Mac.
- **Correo:** el logo en línea queda pendiente (falta el archivo de la marca para correo). La marca va en texto, con el dorado `#DAA520`.

### Pendiente

- **Comparar con el API actual en vivo,** «cifra contra cifra». Aquí la compatibilidad se comprobó replicando su `verifyPassword` sobre lo guardado, no llamándolo, porque el API actual solo corre contra producción.
- **Sembrar `user_device_limit`** con los ids de Luis, Iván y Karelis.
- **Aplicar la migración 001 en producción** al publicar, con script auditado y el sí de Luis.

## 11. Postman (7-Dic-2026)

Igual que en eAuction 2.0: la colección vive en el repositorio y se publica en la cuenta de Luis.

- **La colección:** `api_echronometer_v2/postman/equitime-chronometer-api-v2.postman_collection.json`, con el nombre **«Equitime Chronometer API 2.0»**.
  - Son 19 peticiones en orden. Cada corrida crea una cuenta nueva `qa-…@example.invalid` en `echronometer_test` y recorre el flujo completo:
    - el alta;
    - el login sin verificar, el reenvío antes de tiempo y un código incorrecto;
    - verificar y entrar;
    - el login y una clave mala;
    - el segundo teléfono, renovar, liberar y renovar con la sesión liberada;
    - el cambio de correo de una cuenta verificada;
    - la clave olvidada y un correo inexistente;
    - una app vieja;
    - cerrar sesión dos veces.
  - Cada petición comprueba su código HTTP (`pm.test`) y guarda sola el token, la renovación y `devCode`.
- **El entorno:** «Equitime Chronometer Local», con `baseUrl` en `http://127.0.0.1:4400`, `password` (secreta, generada en el `.env`) y `deviceId`. No toca «Equitime Chronometer» (la del API actual) ni los entornos de eAuction.
- **`npm run postman:sync`:** publica la colección en el espacio `eAuction_v2`. Con `--dry-run` no escribe.
- **`npm run postman:e2e`:**
  - corre la colección de punta a punta ejecutando sus propios scripts, y borra la cuenta al terminar;
  - **resultado del 7-Dic: 19 de 19**;
  - con `--clean` borra las cuentas `qa-…` que dejen las corridas hechas a mano en Postman.
- **Para usarla, Luis necesita:**
  1. correr `scripts/dev.sh` en `api_echronometer_v2`, igual que en eAuction: abre el túnel (y lo reabre si se cae) y arranca el API en el puerto 4400; Ctrl+C apaga los dos. Si el túnel de eAuction está abierto, el script avisa y no arranca, porque usan el mismo puerto 33306;
  2. elegir el entorno «Equitime Chronometer Local» y correr la colección en orden, con el Runner o petición por petición.
