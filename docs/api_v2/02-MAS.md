# API 2.0, tramo 2: «Más»

> **Estado:** implementado y certificado el 8-Dic-2026 (sección 10): 83 de 83 casos (con la limpieza de `idUserShared`, 10:47) contra `echronometer_test`, 116 pruebas unitarias y Postman 35 de 35. Sale de `sesiones/360_MAS_20261208.md`, de las 6
> recomendaciones que Luis aprobó el 8-Dic y de su decisión del mismo día: **el correo es de solo lectura**, sin
> endpoint para cambiarlo. Sigue la regla de oro: cada endpoint, con su par del API actual y sus cifras.

## 1. Fuentes leídas

**eAuction 2.0, la plantilla.** Leídos completos:
- `src/modules/me/`: `me.routes.ts`, `me.schema.ts` y `me.service.ts`;
- `src/modules/files/`: `files.purposes.ts`, `files.schema.ts`, `files.routes.ts`, `files.tickets.ts` y `files.service.ts`;
- `src/shared/`: `activeUser.ts`, `accountFiles.ts` y `fileStorage.ts`;
- de `auth.repository.ts`, `deleteUser` y su lista `ROWS_WITHOUT_USER_KEY`.

Solo buscados: `files.repository.ts` (`setAvatar`), `fileRefs.ts` (`keyUrl`) y la sección `spaces` de `config.ts`.

**El droplet** (`~/api_echronometer/src`, el código vivo, leído el 8-Dic). Leídos completos:
- `controllers/user.controller.js`:
  - `deleteCurrentUserAccount` (1145-1250);
  - `sendEmailSuggestions` (2144-2210) y su esquema `emailSuggestionSchema` (141-144);
  - `userSchema` y `profileUpdateSchema` (60-100);
- `libs/multer.js`, cómo sube los archivos.

Solo buscadas: las rutas de `routes/user.routes.js` (`/me`, `/sendemailsuggestions`) y `routes/utilities.routes.js` (`/uploadfile`), y quién toca `preferences`.

**La 2.3.1:** `lib/src/components/cmp_preferences.dart` (las claves y sus valores por defecto) y quién las lee (`chronometer_provider.dart:219-223`, `chronometer_page.dart`).

**La base `echronometer`**, en producción, solo lectura, 8-Dic: el mapa de columnas y llaves que apuntan a `user`, `workout` y `horse`, y las cifras de la sección 6. **`echronometer_test`:** las llaves de las tablas de la migración 001 y el tipo de `user.preferences`.

## 2. Qué cambia frente al API actual

| Tema | API actual (`/api/user/*`) | API 2.0 (`/v2/me/*`) | Por qué |
|---|---|---|---|
| Perfil | `PUT /me` exige `email` y `password` en cada guardado, con placeholders (`'••••••••'`) | `PATCH /me` solo con lo cambiado, **sin correo** | eAuction. El correo es el ID de entrada (Luis, 8-Dic) |
| Clave | Va dentro de `PUT /me` | `POST /me/password` con la actual, el freno de intentos y el cierre de los demás teléfonos | eAuction |
| Foto | `POST /api/utilities/uploadfile`: el teléfono sube por el API, con el nombre que manda, y se publica | Subida directa firmada: el API firma, la app sube y el API verifica y anota | eAuction, fase 4 |
| Preferencias del cronómetro | Solo en el teléfono | También en la nube, en `user.preferences` | Luis, 8-Dic (recomendación 3) |
| Soporte | `POST /sendemailsuggestions` con `idUser` en el cuerpo: **cualquiera con sesión escribe en nombre de otro** (IDOR) y las copias van escritas en el código | `POST /me/support`: el usuario sale del token y la copia oculta sale de `SUPPORT_BCC` | Defecto corregido |
| Borrar la cuenta | 403 con la clave mala, sin freno. Borra 7 tablas, los caballos solo suyos y el usuario. **No borra los trabajos.** Falla con 500 si algún caballo suyo lo usa otro (llave `RESTRICT`) | Borra **todo** lo suyo, los trabajos incluidos, sin tocar lo que otros usan (sección 3.8) | Luis, 8-Dic (recomendación 4); eAuction |
| Errores | `{success, message}` | `{error:{code, message, details?}}` | Regla del API 2.0 |

## 3. Los endpoints

Todos van con sesión (`authenticate`): sin token, 401 `UNAUTHORIZED`; vencido, 401 `TOKEN_EXPIRED`; liberada la ranura, 401 `SESSION_KICKED`. El usuario sale siempre del token.

**El usuario activo.** Cada endpoint vuelve a leer la fila, como `requireActiveUser` de eAuction:
- si ya no existe → 401 `UNAUTHORIZED`;
- si está desactivado (`status <> 1`) → 403 `ACCOUNT_DISABLED`.

Los cuerpos se validan con zod `.strict()`: un campo de más o mal formado → 400 `VALIDATION_FAILED`, con `details`.

### 3.1 `GET /v2/me`

Responde 200 con el perfil, con la misma forma que el `user` del login (01-ACCESO, sección 3), **sin** `password`, `password_type`, `language` ni datos de los códigos:

```json
{ "id": "…", "firstName": "…", "lastName": "…", "email": "…", "phoneNumber": "…", "profileMedia": null, "emailVerified": 1, "status": 1, "registerDate": "…", "lastAccessDate": "…" }
```

### 3.2 `PATCH /v2/me`

**Entrada:** al menos uno de:
- `firstName`, `lastName`: de 1 a 255, sin espacios a los lados;
- `phoneNumber`: hasta 255; vacío lo borra;
- `profileMedia: null`: solo para **quitar** la foto. Ponerla es cosa de `/files` (3.7), que verifica el archivo y su dueño.

**No admite `email`** (Luis, 8-Dic): → 400 `VALIDATION_FAILED`. Responde 200 con el perfil actualizado.

### 3.3 `POST /v2/me/password`

**Entrada:** `currentPassword` (1-255) y `newPassword` (6-255).

1. **Freno:** 5 fallos en 15 minutos por usuario (`PASSWORD_CHECK_RULES`, el mismo de eAuction, compartido con 3.8) → 429 `TOO_MANY_ATTEMPTS`.
2. **La actual**, con bcrypt o md5 según `password_type`, como el login. Mala → 401 `INVALID_CREDENTIALS` y cuenta un fallo.
3. Guarda la nueva en bcrypt (`password_type='bcrypt'`) y borra la temporal de `user_password_reset`, si había.
4. **Revoca la renovación de los demás teléfonos,** no la de este. Al vencer su token de 1 hora, vuelven al login.

Responde 200 `{ "changed": true }`.

### 3.4 `GET /v2/me/devices` y `GET /v2/me/logins`

- **`devices`:** las ranuras de `user_session`, de la más reciente a la más vieja, cada una con `current: true|false`.
  `{ devices: [{ deviceId, platform, deviceBrand, deviceModel, osVersion, userAgent, city, country, lastSeenAt, current }] }`.
- **`logins`:** las entradas de `accesslog` de los **últimos 30 días**, hasta 20, de la más reciente.
  `{ logins: [{ registerDate, deviceId, city, regionName, country, isp }] }`.

### 3.5 `GET /v2/me/preferences` y `PUT /v2/me/preferences`

Las preferencias del cronómetro de la 2.3.1 (`cmp_preferences.dart`). **Son 12, no 11:** el 360 y la D-25 no contaban la superficie.

| Clave | Tipo | Por defecto (2.3.1) |
|---|---|---|
| `workoutSurface` | `Artificial` · `Dirt` · `Turf` | `Dirt` |
| `unassignedHorseColor` | `Unassigned` · `Black` · `Chestnut` · `Brown / Dark Brown` · `Grey / Roan` · `White` | `Unassigned` |
| `workoutColor` | entero ARGB de 0 a 4294967295 | 4278190080 (negro) |
| `lapFontColor`, `partialFontColor`, `totalFontColor`, `speedFontColor` | entero ARGB | 4278190080 |
| `isFirstCall`, `isPaddock`, `isHorseRunning`, `isSaveOnStop` | booleano | `false` |
| `useVolumeButtons` | booleano | `true` |

La 2.3.1 las guarda como texto; el API, con su tipo. La app 2.5 convierte al importarlas.

**Dónde se guardan:** en la columna que ya existe, `user.preferences` (JSON, NULL en los 854 usuarios). **No hace falta migración.** Se escribe con `JSON_SET`, así que cualquier otra clave que tenga la columna se conserva:

```json
{ "chronometer": { "workoutSurface": "Dirt", "…": "…" }, "chronometerUpdatedAt": "2026-12-08T15:00:00.000Z" }
```

**`GET`** responde 200 `{ chronometer, updatedAt }`. Sin nada guardado, son los valores por defecto con `updatedAt: null`. Si alguna clave guardada no vale, se toma su valor por defecto.

**`PUT`** recibe `{ chronometer: {las 12}, updatedAt }`. `updatedAt` es la hora del **teléfono** en que el usuario hizo el cambio (ISO 8601).
- **Regla de conflicto, local primero:** gana la marca más reciente. Si la guardada es más nueva, no se escribe y la respuesta trae lo guardado, para que el teléfono lo adopte.
- La comparación y la escritura van en una transacción con `SELECT … FOR UPDATE`: dos teléfonos a la vez no se pisan.
- Una marca de más de 24 horas en el futuro → 400 `VALIDATION_FAILED`, porque bloquearía todos los cambios posteriores.
- Responde 200 `{ chronometer, updatedAt, applied: true|false }`.

### 3.6 `POST /v2/me/support`

**Entrada:** `message`, de 10 a 1000 caracteres, sin espacios a los lados (los mismos topes del API actual).

1. **Freno:** 5 mensajes por hora por usuario → 429 `TOO_MANY_ATTEMPTS`.
2. **El correo:** va al propio usuario, con su mensaje y un número de solicitud, en su idioma (`user.language`). **La copia oculta sale de `SUPPORT_BCC`;** ninguna dirección va en el código ni en `docs/`.
3. Si el servidor de correo falla → 503 `MAIL_UNAVAILABLE`. **Requiere red** (Luis, 8-Dic): sin red, la app no lo ofrece.

Responde 200 `{ "sent": true, "requestNumber": 1765206000 }`.

**Fuera de producción no sale ningún correo** (`MAIL_ENABLED=false`): solo se anota qué se habría enviado.

### 3.7 La foto de perfil: `POST /v2/files/uploads` y `POST /v2/files/uploads/complete`

Igual que eAuction, solo con el destino `avatar`:

1. **`uploads`** recibe `{ purpose: "avatar", contentType, size }`.
   - Admite `image/jpeg`, `image/png` e `image/webp`, hasta 10 MB.
   - Responde 201 con `{ ticket, key, upload: { method: "PUT", url, headers }, expiresAt }`.
   - El enlace dura 15 minutos y el ticket 2 horas. El ticket va firmado con el secreto del JWT y un contexto propio.
2. **La app sube** el archivo directo al bucket con ese enlace.
3. **`complete`** recibe `{ ticket }`:
   - comprueba que el archivo está y que su tamaño y tipo son los firmados; si no, lo borra;
   - lo publica y escribe `user.profileMedia`.

   Responde 200 `{ profileMedia }`.

**`profileMedia` conserva el formato que ya lee la 2.3.1** (una lista JSON con un elemento):
`[{ type, filename, uploadedAt, uploadedBy, visibility: "public", description: "Profile picture", syncStatus: 1 }]`.

**La clave del archivo:** `<prefijo><carpeta del usuario>/avatar/<uuid>.<ext>`. La carpeta es un HMAC del id, para no revelarlo, como eAuction.

**El almacenamiento va detrás de una interfaz** (`FileStore`, la de eAuction).
- **En este tramo no hay ninguna implementación real:** `uploads` responde 503 `STORAGE_UNAVAILABLE`.
- Las pruebas usan un doble en memoria que cubre el flujo entero.
- **Nada se sube a Spaces sin el sí de Luis** (abierto 1).

Errores:
- tipo no admitido o tamaño de más → 400 `VALIDATION_FAILED`;
- ticket ajeno, vencido o alterado → 400 `VALIDATION_FAILED`;
- archivo que no se subió o no coincide → 400 `VALIDATION_FAILED`;
- sin almacenamiento → 503 `STORAGE_UNAVAILABLE`.

### 3.9 `PUT /v2/me/push-token` (8-Dic-2026, con Trabajos)

**Entrada:** `{ "fcmToken": "…" }`, de 1 a 255 caracteres. Es la ruta de eAuction 2.0, con su `PushTokens.save`.
- Guarda el token en `usertoken` con `tokenType = 'fcm'`. Es explícito porque la columna vale `'device'` por omisión, y el envío del
  API 1, el panel y el aviso de Trabajos (04, 4.2) solo leen los de `fcm` (los 672 de hoy).
- Deja el token anotado en la sesión del aparato. Si el token cambió, borra el anterior. Si el token pasa a otra cuenta, deja de
  avisarle a la anterior.
- **Responde** `{ "saved": true }`.

### 3.8 `DELETE /v2/me`

**Entrada:** `currentPassword`. **Comprobaciones:**
- el mismo freno de 3.3 → 429 `TOO_MANY_ATTEMPTS`;
- la clave mala → 401 `INVALID_CREDENTIALS`.

Responde 200 `{ "deleted": true }`.

**Todo en una transacción.** Si algo falla, no se borra nada. El orden:

1. **Sus trabajos:** los de `workout.createdBy` que **ningún otro usuario tiene** en `userhorseworkout`.
2. **Sus caballos:** los de `horse.createdBy` que **ningún otro usuario usa**. Usarlo es tenerlo en `userhorse`, en `userhorseworkout`, en `sharehorse` o tener un trabajo suyo en ese caballo.
3. `shareworkout` donde comparte él o el trabajo es uno de los suyos que se borran.
4. `userhorseworkout` suyos, y los de los trabajos que se borran.
5. Los trabajos que se borran, con su `workouttime`.
6. `workoutstream` de `createdBy`, con su `workouttimestream`.

   Aunque estas dos tienen llave en cascada, se borran a la vista, como eAuction, para que cada tabla quede contada.
7. `sharehorse` suyos, y los de los caballos que se borran.
8. `userhorse` suyos, y los de los caballos que se borran.
9. **Los caballos que se quedan** y lo nombran en `createdBy` o en `updatedBy`. Las dos llaves son `RESTRICT`, y sin esto el borrado del usuario falla, como hoy en el API 1 (sección 6):
   - `createdBy` pasa al primer otro usuario que lo tiene, por fecha (`userhorse`, `userhorseworkout`, `sharehorse` o su trabajo);
   - `updatedBy` pasa a su `createdBy`.
10. Los caballos que se borran.
11. `accesslog`, `usertoken`, `galleryrating` y `notification`.
12. `user_session`, `user_device_limit`, `user_device_block_log`, `user_password_reset`, `user_refresh_token` y `email_verification_code`.
13. `password_resets`, por su correo (la tabla vieja, sin uso).
14. **El usuario.**

**Paso 10 b (decisión 3, Luis 8-Dic): su id sale de las listas `idUserShared` de los demás.**
- Se buscan con `FIND_IN_SET`, que compara el id completo y nunca un pedazo de otro.
- Lo demás de la lista queda igual y en su orden.
- Si la lista se queda sin nadie, pasa a `NULL`. El API 1 la lee como lista vacía (`idUserShared ? … : []` en `workout.controller.js:2020` y `horse.controller.js:1278` del droplet).
- Las listas son ids separados por comas, sin espacios: 1 de 95 en `shareworkout` y 21 de 41 en `sharehorse` tienen ids. Así estaban el 8-Dic en `echronometer_test`, y ninguna nombraba a un usuario borrado.

**Lo que se queda, a propósito:**
- **Los trabajos suyos que otro usuario tiene:** son de ese otro también, porque los ve y los califica. Quedan con `createdBy` apuntando al id borrado. La columna no tiene llave; hoy ya hay 8 trabajos así.
- **Las referencias sin llave** en filas de otros: `userhorse.createdBy`, `workout.updatedBy` y `workoutstream.updatedBy`. Las listas `idUserShared` ya no: se limpian en el paso 10 b.
- **Las copias `user_backup_*`**, que son respaldos de migraciones de Luis (abierto 4).
- **Los archivos que otra fila todavía nombra** (pasos 15 y 16).

**Pasos 15 y 16 (13-Dic): las copias y los archivos.** En producción; el paso 16, **apagado** hasta el sí de Luis (`SPACES_ACCOUNT_DELETE_ENABLED=false`).
- **15.** Las copias de sus caballos y trabajos borrados (`sync_tombstone.payload`) quedan vacías, también las que dejan los triggers en este borrado. La fila se queda: con ella los demás teléfonos quitan el trabajo. Esto no depende del interruptor.
- **16.** Antes de borrar, se anotan los archivos que nombran las filas que se van: perfil, caballos, trabajos, `workoutstream`, `shareworkout.surfaceUrl`, `livefile` y las copias. Con las filas ya borradas, se conserva todo archivo que nombre alguna fila de las que quedan. Los demás se borran del bucket, y la transacción se confirma al final.
- **También la carpeta de la 2.5** (`app/<HMAC del usuario>/`): las fotos que cambió o quitó y que ya no nombra ninguna fila.
- **Si el bucket falla:** 503 `STORAGE_UNAVAILABLE`, y la cuenta sigue viva.
- **No se borra** lo que no tiene forma de archivo de usuario. `galleryrating.photo` no entra: son números del catálogo de la galería (`46.jpg`).
- **Fuera de producción** el API se niega a borrar algo que no esté en `app/qa-v2/`: la base de prueba nombra archivos reales.
- **Con el interruptor apagado,** el registro anota cuántos se habrían borrado.
- **Lotes de 100, diez a la vez:** Spaces borra de uno en uno por dentro. Mil archivos tardan 1,3 s; en un solo lote, 9 s.
- Código: `modules/me/accountFiles.ts`. Certificación: `scripts/certify-account-files.mjs`, 37/37 con el bucket real. Ensayo: `scripts/rehearse-account-files.mjs`.

**Los teléfonos de la cuenta (13-Dic):** queda una fila `account` en `sync_tombstone` por sesión abierta. Quien la presenta recibe 401 `ACCOUNT_DELETED` y quita su copia (`sesiones/360_PROMESAS_LEGALES_20261213.md`, § 9).

## 4. Equivalencia con el API 1: qué borra cada uno

| Tabla | API 1 (`DELETE /api/user/me`) | API 2.0 (`DELETE /v2/me`) |
|---|---|---|
| `accesslog`, `usertoken`, `galleryrating` | sí | sí |
| `sharehorse`, `shareworkout` donde comparte él | sí | sí, más los de sus trabajos y caballos que se borran |
| `userhorseworkout`, `userhorse` suyos | sí | sí, más los de sus trabajos y caballos que se borran |
| `horse` | `createdBy` y sin otro en `userhorse` | `createdBy` y sin otro en `userhorse`, `userhorseworkout`, `sharehorse` ni trabajos |
| `horse` que se queda | **la llave `RESTRICT` hace fallar todo el borrado** | `createdBy` y `updatedBy` pasan a otro dueño |
| `workout` (+ `workouttime`) | **no** | sí, los que solo él tiene |
| `workoutstream` (+ `workouttimestream`) | **no** | sí |
| `notification` | en cascada | sí, explícito |
| Tablas de la 2.0 (`user_session`, `user_refresh_token`…) | en cascada (si existen) | sí, explícito |
| `password_resets` | no | sí, por correo |
| `user` | sí | sí |

## 5. El precedente de eAuction y las diferencias

**Se copia tal cual:**
- las rutas `GET`, `PATCH` y `DELETE /me`, `POST /me/password`, `GET /me/devices` (con `current`) y `GET /me/logins`;
- quitar la foto con el campo de la foto y ponerla solo por `/files`;
- el freno compartido de la clave y `requireActiveUser`;
- la subida firmada (tickets, carpeta HMAC, verificar, publicar);
- `{ deleted: true }`.

**Diferencias, con su porqué:**

| eAuction 2.0 | Aquí | Por qué |
|---|---|---|
| `PATCH /me` cambia el correo con la clave | Sin correo | Luis, 8-Dic: el correo es el ID de entrada |
| `photoUrl: ''` | `profileMedia: null` | La columna manda: aquí es `profileMedia`, JSON, y su vacío es `NULL` |
| La clave se guarda en md5 (`legacyHash`) | bcrypt, como el login del tramo 1 | El API 1 de eWorkout ya lee bcrypt por `password_type` |
| `logins`: las 20 últimas | Las 20 últimas **de los últimos 30 días** | Lo pidió el 360 |
| `devices`: todas las ranuras | Igual, todas | Una ranura vieja sigue ocupada: ocultarla confundiría al liberar |
| `deleteUser` borra **todos** los `workout` de `createdBy` | Solo los que ningún otro tiene | En eWorkout los trabajos se comparten: 790 trabajos ajenos están en la lista de otro (sección 6) |
| Borra los archivos exclusivos antes que la cuenta | No borra archivos | No hay almacenamiento real todavía (abierto 1) |
| Sin preferencias ni soporte | `GET`/`PUT /me/preferences` y `POST /me/support` | Propios de eWorkout |

## 6. Cifras de producción (solo lectura, 8-Dic-2026)

**Usuarios:**
- **854 usuarios.** Tienen foto en `profileMedia` 30: 20 como lista JSON y 10 como texto con la lista dentro, que el API 1 convierte al leer.
- **`preferences` está NULL en los 854.** Es una columna JSON, como `profileMedia`; en `echronometer_test` también es JSON y está NULL en los 862.

**Filas por tabla:**

| Tabla | Filas |
|---|---|
| `workout` | 3.597 |
| `workouttime` | 18.283 |
| `userhorseworkout` | 5.309 |
| `horse` | 499 |
| `userhorse` | 559 |
| `accesslog` | 748 |
| `usertoken` | 672 |
| `workouttimestream` | 496 |
| `notification` | 269 |
| `workoutstream` | 150 |
| `shareworkout` | 95 |
| `galleryrating` | 46 |
| `sharehorse` | 41 |
| `password_resets` | 0 |

**Llaves hacia `user`:**
- en cascada: `accesslog`, `galleryrating`, `notification`, `sharehorse`, `userhorse`, `userhorseworkout` y `usertoken`;
- `RESTRICT`: `horse.createdBy` y `horse.updatedBy`;
- sin llave: `workout.createdBy`, `workoutstream.createdBy`, `shareworkout.idUser` y `userhorse.createdBy`.

En `echronometer_test`, las 6 tablas de la migración 001 tienen llave a `user`, junto con `email_verification_code`.

**Lo que se comparte, y por qué importa al borrar:**
- **63 caballos** los usa alguien que no es su creador (13 creadores). Para esos 13, el borrado del API 1 hoy **falla con 500** por la llave `RESTRICT`.
- **13 caballos** tienen un `updatedBy` distinto del creador (4 usuarios), con el mismo efecto.
- **790 trabajos** (1.539 filas de `userhorseworkout`) están en la lista de un usuario que no los creó. Borrar todos los trabajos del que se va se los quitaría a esos otros.
- **1.861 trabajos** son de un caballo que creó otro usuario.
- **587 trabajos** apuntan a un caballo que ya no existe.
- **Sobran en las listas:** 8 trabajos con un `createdBy` que ya no existe y 2 `shareworkout` de trabajos borrados.
- **Las listas `idUserShared`:** 1 en `shareworkout` y 3 en `sharehorse` tienen más de un id.

**Cómo sube los archivos el API 1:** `libs/multer.js`, con `multer-s3` al bucket de su `.env` (`BUCKET_NAME`).
- Los sube a la raíz, con el nombre que manda el teléfono, y públicos.
- En la base, la foto es `profile_<uuid>_<marca>.jpg` en la 2.3.1 reciente y `<uuid>_<marca>.jpg` en las más viejas.

## 7. Base

**Sin migración.** `user.preferences` ya existe y es JSON. Todo lo demás usa tablas que ya existen.

## 8. Resuelto por precedente

- Perfil, clave, ranuras, accesos, foto y borrado: eAuction 2.0, `me` y `files`.
- La clave en bcrypt: 01-ACCESO, 4.1.
- Soporte: el par del API 1, con sus topes de 10 a 1000. La copia oculta, por variable de entorno, como `ADMIN_SIGNUP_BCC`.
- Preferencias: las claves y los valores por defecto de la 2.3.1. La regla «gana el más reciente», por el local primero (doc 01).
- Lo que se queda al borrar: «nunca se pierde lo que el usuario hizo» (CLAUDE.md), aplicado también a los demás usuarios.

## 9. Abierto, para Luis

> **Decidido el 8-Dic-2026 a las 10:05 (Luis aprobó las cinco recomendaciones; ver `01-DECISIONES.md`).** 1: mismo bucket con prefijo `app/`. 2: se quedan. 3: se limpian (pendiente en `DELETE /me`). 4: se vacían luego con script auditado. 5: al retirar el API 1.

1. **El almacenamiento de las fotos.** Propuesta:
   - el mismo bucket del API 1, para que la 2.3.1 vea la foto que suba la 2.5;
   - el prefijo `app/`, como eAuction: `app/<carpeta>/avatar/<uuid>.<ext>`.

   Falta comprobar cómo arma la 2.3.1 la URL desde `filename`. Mientras tanto, `uploads` responde 503. Lo mismo vale para borrar los archivos de una cuenta borrada.
2. **Los trabajos compartidos de quien borra su cuenta.** Se quedan para los otros usuarios que los tienen (790 hoy). ¿Así, o se borran también?
3. **Las listas `idUserShared`.** Se quedan con el id borrado, como hoy. ¿Se limpian?
4. **Las tablas `user_backup_*`** (tres, del 10 al 13 de agosto) guardan copias de todos los usuarios, con su clave. ¿Se borran o se vacían, para que el borrado de una cuenta sea completo?
5. **Las páginas legales.** La app apunta a `/privacypolicy`, `/termsandconditions` y `/deleteaccount` del API 1, y siguen allí. Pasarlas al 2.0 se decide al retirar el API 1 (como `public/infoPages` de eAuction).

## 10. Certificación (8-Dic-2026, 09:29)

**Código:** `api_echronometer_v2`:
- `src/modules/me/`: `routes`, `schema`, `service`, `repository` y `preferences`;
- `src/modules/files/`: `routes`, `schema`, `service`, `purposes` y `tickets`;
- `src/shared/`: `activeUser.ts`, `fileStorage.ts` y el correo de soporte en `mail.ts`;
- el límite de 30 días de `accessLog.recent`.

**Configuración:** `SUPPORT_BCC` y `UPLOAD_PREFIX` (por defecto `app/`), documentadas en `.env.example`.

**Pruebas unitarias** (vitest, con dobles en memoria):
- 112 en verde: las 86 del tramo 1, 24 de `tests/me.test.ts` y 2 del correo de soporte en `tests/mail.test.ts`;
- `npm run check` (lint, typecheck, pruebas y build) pasa limpio.

**Certificación empírica:** `node scripts/certify-more.mjs`, contra `echronometer_test` y con un túnel propio, cerrado al terminar.
- Crea 4 cuentas `cert-…@example.invalid`: la principal con 2 ranuras, una en bcrypt, la que se borra y su compañero.
- Les arma 3 caballos, 3 trabajos con tiempos, un cronómetro en vivo y una fila en cada tabla de la cuenta.
- Al final borra todo y comprueba que no queda nada de la corrida. No sale ningún correo.
- **80 de 80 casos correctos.**

| § | Caso | Esperado y obtenido |
|---|---|---|
| 3.1 | Perfil / sin token | 200 sin `password`, `password_type` ni `language` / 401 `UNAUTHORIZED` |
| 3.2 | Nombre, teléfono vacío y quitar la foto | 200; en la base, `profileMedia` NULL y el correo igual |
| 3.2 | Con `email` / foto con valor / vacío | 400 `VALIDATION_FAILED` |
| 3.3 | Actual mala / nueva corta | 401 `INVALID_CREDENTIALS` / 400 |
| 3.3 | Cambio con una clave md5 | 200; queda `bcrypt $2b$12$`, la lee el API 1 y la temporal se borra |
| 3.3 | Renovar en el otro teléfono / en este | 401 `INVALID_REFRESH_TOKEN` / 200 |
| 3.3 | Cinco fallos con bcrypt, y la buena | 401 ×5 y luego 429 `TOO_MANY_ATTEMPTS`; `DELETE /me` también 429 (freno compartido) |
| 3.4 | Ranuras | 2, con la actual marcada |
| 3.4 | Accesos de hoy y de hace 40 días | solo el de hoy |
| 3.5 | Sin nada guardado | 12 claves por defecto, `updatedAt: null` |
| 3.5 | Guardar | `applied: true`; en la base `chronometer` y `chronometerUpdatedAt`, y la clave ajena `other` se conserva |
| 3.5 | Un cambio de 10 minutos antes | `applied: false`, devuelve lo guardado |
| 3.5 | Desde el segundo teléfono | ve lo mismo |
| 3.5 | Incompleto / marca a 25 horas en el futuro | 400 `VALIDATION_FAILED` |
| 3.6 | Mensaje | 200; el «correo» va al usuario, en `es`, con el número de solicitud |
| 3.6 | Corto / con `idUser` de otro / el sexto en la hora | 400 / 400 / 429 |
| 3.7 | Pedir subida / tipo HEIC / ticket falso | 503 `STORAGE_UNAVAILABLE` / 400 / 400 |
| 3.8 | Clave mala / sin clave | 401 / 400, y no se borra nada (las 21 comprobaciones siguen iguales) |
| 3.8 | Clave buena | 200 `{deleted:true}`. Las 26 filas suyas, en las 21 comprobaciones, quedan en 0 |
| 3.8 | El caballo que el compañero también tiene | se queda; `createdBy` y `updatedBy` pasan al compañero |
| 3.8 | El caballo del compañero que él editó | `updatedBy` vuelve al creador |
| 3.8 | Su trabajo que el compañero tiene en su lista | se queda, con sus 2 tiempos y su `createdBy` |
| 3.8 | El compañero | conserva sus 2 caballos, sus 2 trabajos en la lista y su trabajo |
| 3.8 | El token del borrado / entrar otra vez | 401 `SESSION_KICKED` / 401 `INVALID_CREDENTIALS` |

**Lo de los demás usuarios no cambió.** Antes y después del borrado se tomó la huella de cada una de las 21 tablas que toca, sin las filas de la corrida: cuántas filas y un XOR de su CRC32. Las 21 son idénticas, entre ellas:

| Tabla | Filas |
|---|---:|
| `user` | 862 |
| `workouttime` | 18.283 |
| `userhorseworkout` | 5.309 |
| `workout` | 3.597 |

Tras la limpieza, las huellas también coinciden.

**Postman:** 16 peticiones nuevas, de la 19 a la 34, cada una con su `pm.test`:
- entrar;
- el perfil, cambiarlo y el correo de solo lectura;
- los teléfonos y los accesos;
- las preferencias: por defecto, guardar y el cambio más viejo;
- soporte;
- la foto, que responde 503;
- la clave mala y la buena;
- borrar con la clave vieja, borrar y el perfil ya borrado.

El ejecutor `postman-e2e.mjs` ahora llena también las variables de las cabeceras (el token). **`npm run postman:e2e`: 35 de 35.** Publicada en Postman el 8-Dic a las 10:00, con el sí de Luis: `postman:sync` actualizó la colección `d00f…`, que ya tiene 35 peticiones (de la 0 a la 34), y conservó el entorno «Equitime Chronometer Local». Antes se borró el duplicado `39f9…`.

### Recertificación con la limpieza de `idUserShared` (8-Dic-2026, 10:47)

- **Tres casos nuevos en `certify-more.mjs`:**
  - en caballos, una lista del compañero con su id y otro: sale el suyo y queda el otro;
  - un id que contiene el suyo como pedazo no se toca;
  - en trabajos, una lista con solo su id queda `NULL`, y ninguna lista de la base lo nombra.
- **`npm run check`:** 116 pruebas, con 4 nuevas en `tests/meRepository.test.ts`.
- **Resultado: 83 de 83.** Las huellas de las 21 tablas de los demás usuarios quedaron iguales. La limpieza dejó cero cuentas y cero caballos de la corrida, y el túnel propio se cerró.
