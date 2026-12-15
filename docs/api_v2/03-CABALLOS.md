# API 2.0, tramo 3: Caballos y la base de la sincronización

> **Estado:** documentado, implementado y **certificado** el 8-Dic-2026 (12:30): la migración 002 se aplicó en `echronometer_test`
> con el sí de Luis. Resultados en la sección 10: 90 de 90 casos, Postman 53 de 53 y 137 pruebas unitarias. Los triggers de la
> 002b también se aplicaron en la copia (89/89 con triggers).
>
> **Sale de:**
> - `sesiones/360_CABALLOS_20261208.md`;
> - la maqueta de la entrega 2;
> - las decisiones de Luis del 8-Dic (`01-DECISIONES.md`).
>
> **Regla de oro:** cada endpoint lleva su par del API actual y su comparación con cifras.

## 1. Fuentes leídas

**El droplet** (`~/api_echronometer/src`, el código vivo, leído el 8-Dic, solo lectura). Leídos completos:
- `routes/horse.routes.js`;
- de `controllers/horse.controller.js`:
  - los esquemas Joi (28-85) y `checkHorsePermission` (120-140);
  - `createHorse` (426-528) y `updateHorse` (600-703);
  - `deleteHorse` (705-783) y `toggleFavorite` (785-848);
  - `shareHorse` (850-929) y `unshareHorse` (931-985);
  - `getSharedUsers` (987-1035) y `shareHorseLink` (1037-1115);
  - `getSharedHorse` (1117-1340) y `updateAccessType` (1584-1625);
- de `services/migration.service.js`, el alta de `userhorse` (315-345).

Solo buscado: quién escribe en `horse`, `userhorse` y `sharehorse` en todo `src/`. Hay 6 lugares, todos listados en la sección 7.3.

**La base `echronometer_test`** (copia de producción del 7-Dic, solo lectura):
- `SHOW CREATE TABLE` de `horse`, `userhorse` y `sharehorse`;
- las llaves que apuntan a `horse`;
- los triggers que ya existen: 4, de velocidad, en `workouttime` y `workouttimestream`;
- los permisos del usuario de la copia y `@@log_bin`;
- las cifras de la sección 6.

**eAuction 2.0** (`api_eauction_v2`): `src/modules/shares/` (`routes`, `schema` y `service`) y `migrations/004_shares.sql`, que es el
precedente del enlace de 72 horas con huella y «Aceptar».

**El API 2.0 de eWorkout:** `src/modules/me/` y `scripts/certify-more.mjs`, como molde del módulo y de la certificación.

## 2. Qué cambia frente al API actual

| Tema | API actual (`/api/horse/*`) | API 2.0 (`/v2/...`) | Por qué |
|---|---|---|---|
| Bajar la lista | `GET /` y `POST /search` con tope de 100; `POST /api/migration/migrate` sin autenticación y con `idUser` del cuerpo | `GET /sync/changes`: solo lo de quien entra, los cambios desde un cursor y **las bajas** | Doc 06, § 4.2; 360, § 5.4 |
| Crear | `POST /`, no idempotente: reintentar da 500 para siempre. `createdBy` y `updatedBy` vienen del cliente | `PUT /horses/:id` con el id del teléfono: crea o actualiza. El usuario sale del token | Doc 06, § 4.1 |
| Editar | `PUT /:id` reemplaza todo, también `media`; sin control de versión | `PUT /horses/:id` con `baseVersion` y solo los campos que cambian; 409 con la copia del servidor | Doc 06, § 5 |
| Favorito y «Nuevo» | `POST /:id/favorite`; «Nuevo» nunca se limpia (172 filas) | `PUT /horses/:id/me` con `isFavorite` y `isNew` | 360, § 4.2 |
| Borrar | `DELETE /:id`: quita solo mi acceso, salvo que yo sea el último Owner o Trainer. En ese caso borra **todo**, sin transacción real | Dos endpoints: `DELETE /horses/:id/me` (quitar de mi lista) y `DELETE /horses/:id` (borrar para todos, solo el Owner) | Luis, 8-Dic |
| Usuarios del caballo | `GET /:id/shared-users` lo ve cualquiera con acceso, **con los correos** | `GET /horses/:id/users`, solo el Owner, sin correos | Luis, 8-Dic |
| Cambiar el acceso | `POST /:id/access-type` cambia **el propio** acceso y solo si eres Owner. La 2.3.1 quita y vuelve a dar, con 500 ms en medio | `PUT /horses/:id/users/:idUser`, una sola llamada. Nunca deja el caballo sin Owner | 360, § 4.5 |
| Quitar un usuario | `DELETE /:id/share/:userId`: un Trainer puede quitar a un Owner | `DELETE /horses/:id/users/:idUser`, solo el Owner | Luis, 8-Dic |
| Enlace | `POST /:id/shared-link`: Owner o Trainer, cualquier nivel, el id lo manda el teléfono y **no vence** | `POST /horses/:id/share-links`: solo el Owner. El servidor genera un código de 128 bits, guarda su huella y vence a las 72 horas | eAuction, `shares`; Luis, 8-Dic |
| Recibir | `GET /share?ref=` **acepta al abrir**, sube el nivel por prioridad y **desbloquea** | `GET` muestra qué llega; `POST …/accept` aplica. Nunca baja un nivel ni desbloquea | eAuction; 360, § 4.6 |
| Agregar por correo | `POST /:id/share` con `targetUserId` | **Se retira** | Luis, 8-Dic (abierto 8) |
| Errores | `{success, message}` | `{error:{code, message, details?}}` | Regla del API 2.0 |

## 3. Los niveles de acceso

Los valores de `userhorse.accessType` en la base: Owner 491, Trainer 47, Guest 16, Blocked 3 y Suspended 2. **Blocked y Suspended
se tratan igual: bloqueado.**

| Acción | Owner | Trainer | Guest | Bloqueado |
|---|---|---|---|---|
| Recibir el caballo en `/sync/changes` | completo | completo | completo | solo `id`, `name` y `media` |
| Favorito y «Nuevo» (`PUT /horses/:id/me`) | ✅ | ✅ | ✅ | — |
| Editar los datos (`PUT /horses/:id`) | ✅ | ✅ | — | — |
| Ver y cambiar usuarios | ✅ | — | — | — |
| Generar un enlace | ✅, cualquier nivel | — | — | — |
| Borrar para todos | ✅ | — | — | — |
| Quitar de mi lista | ✅, salvo el último Owner | ✅ | ✅ | ✅ |

- **El servidor manda; el teléfono solo esconde botones.**
- **Los trabajos del Guest, desde su fecha de acceso hacia adelante:** el corte es `firstAccessAt`, la fecha estable del primer
  acceso (sección 7.1). Se aplica en el tramo de Trabajos. Aquí solo se guarda y se entrega.
- **Un caballo sin Owner** (46 hoy, abierto 5 del 360) no lo puede gestionar nadie desde la 2.5 hasta que se corrija con script.
  Su Trainer sigue entrenando y editando.

## 4. Los endpoints

Todos van con sesión (`authenticate`). Sin token, 401 `UNAUTHORIZED`; vencido, 401 `TOKEN_EXPIRED`; liberada la ranura, 401
`SESSION_KICKED`. **Cada endpoint vuelve a leer la fila del usuario** (`requireActiveUser`): si no existe, 401 `UNAUTHORIZED`; si
está desactivado, 403 `ACCOUNT_DISABLED`. Los cuerpos se validan con zod `.strict()`: 400 `VALIDATION_FAILED` con `details`.

**Códigos nuevos** (en inglés y mayúsculas; la app traduce por `code`):

| Código | HTTP | Cuándo |
|---|---|---|
| `HORSE_NOT_FOUND` | 404 | El caballo no existe o no tengo acceso. No se distingue, para no revelar caballos ajenos |
| `FORBIDDEN` | 403 | Tengo acceso, pero mi nivel no alcanza |
| `ACCESS_BLOCKED` | 403 | Estoy bloqueado en ese caballo |
| `VERSION_CONFLICT` | 409 | Mi `baseVersion` no es la del servidor. `details` trae la copia del servidor |
| `LAST_OWNER` | 409 | El cambio dejaría el caballo sin Owner |
| `ACCESS_NOT_FOUND` | 404 | El usuario no tiene acceso a ese caballo |
| `SHARE_LINK_NOT_FOUND` | 404 | El enlace no existe, o quien lo generó ya no es Owner |
| `SHARE_LINK_EXPIRED` | 410 | El enlace venció |

### 4.1 `GET /v2/sync/changes?cursor=&limit=`

**Para qué:** bajar lo que cambió desde la última vez, en una sola lista ordenada. Con el cursor vacío es la descarga completa.

**Entrada:**
- `cursor`: el `nextCursor` de la respuesta anterior, o vacío;
- `limit`: de 1 a 500; por defecto 200.

**Devuelve,** ordenados por (`at`, `kind`, `id`):

```json
{
  "changes": [
    { "kind": "horse", "id": "…", "at": "2026-12-08T15:59:15.123Z", "horse": { … }, "access": { … } },
    { "kind": "removed", "id": "…", "at": "…", "idHorse": "…", "reason": "access" }
  ],
  "nextCursor": "…",
  "hasMore": false,
  "serverTime": "…"
}
```

**De dónde sale cada cambio:**
- **`horse`:**
  - un acceso mío que cambió (alta, nivel, favorito, «Nuevo»), con su caballo;
  - o un caballo que veo y que cambió, con mi acceso.

  Siempre viajan juntos, para que el teléfono nunca tenga un caballo sin su acceso.
- **`removed`:** una baja de `sync_tombstone` que me nombra:
  - `reason: "access"` si me quitaron el acceso o me quité;
  - `reason: "horse"` si el caballo se borró.

  El teléfono saca el caballo de la lista. Si tenía cambios sin subir, van a cuarentena, nunca se borran en silencio.

**El caballo y el acceso:**

```json
"horse": { "id", "name", "registrationNumber", "gender", "color", "breed", "sire", "dame", "dob", "weight", "height",
           "media", "status", "registerDate", "createdBy", "updatedBy", "version", "updatedAt" },
"access": { "id", "accessType", "isNew", "isFavorite", "firstAccessAt", "accessChangedAt", "version", "updatedAt" }
```

- **Bloqueado:** el caballo solo trae `id`, `name` y `media`, para la tarjeta «Bloqueado desde {accessChangedAt}».
- **`status = 0`** (1 caballo hoy, el «Unassigned» de ceros, sin accesos) viaja igual, y el teléfono lo esconde.
- `media` sale como está en la base: la lista JSON de la 2.3.1, que el teléfono lee con la regla del bucket.

**El cursor:**
- Es opaco: `base64url` de `{at, kind, id}` del último cambio entregado.
- **Margen de 2 segundos:** solo se entregan cambios con `at` anterior a `NOW(3) − 2 s`. Así una transacción que confirma un poco
  después con una hora anterior no se pierde. El teléfono ya tiene lo suyo, porque lo escribió él.
- Un cursor mal formado → 400 `VALIDATION_FAILED`.

**Par del API actual:**
- `POST /api/migration/migrate`: sin autenticación y con el `idUser` del cuerpo (IDOR);
- `GET /api/horse/` y `POST /search`: con tope de 100 y sin bajas.

**Cifras:** el que más caballos tiene, tiene 47. Su descarga completa cabe en una página de 200.

### 4.2 `PUT /v2/horses/:id`

**Para qué:** crear o editar un caballo. Es idempotente: reintentar nunca duplica.

**Entrada:**

```json
{ "baseVersion": 0, "idAccess": "…", "name": "…", "registrationNumber": "…", "gender": "colt", "color": "Chestnut",
  "breed": "…", "sire": "…", "dame": "…", "dob": "2023-03-14", "weight": 480, "height": 15.2 }
```

- `:id` es un UUID que nace en el teléfono.
- **`baseVersion`:**
  - 0 si el teléfono nunca lo subió;
  - si no, la `version` que vio por última vez.
- **`idAccess`:** el id del `userhorse` del Owner, también nacido en el teléfono. Solo al crear; es opcional.
- **Los campos son todos opcionales al editar:** solo se escriben los que vienen.
- **Al crear:** `name` y `gender` son obligatorios.
- **Validación:**
  - `name`: de 2 a 255, sin espacios a los lados. El más corto de la base tiene 3;
  - `gender`: una de las 6 de la base (`unassigned`, `stallion`, `mare`, `gelding`, `colt`, `filly`);
  - `color`: hasta 255 (texto libre en la base);
  - `breed`: hasta 100;
  - `sire`, `dame`: hasta 255;
  - `registrationNumber`: hasta 100;
  - `dob`: fecha o `null`;
  - `weight`: de 0 a 9999,99 o `null`;
  - `height`: de 0 a 99,99 o `null`. Son los topes de la base; los datos van de 15 a 900 y de 1 a 16.
- **No admite:** `media`, `status`, `createdBy`, `updatedBy`, `registerDate` ni `accessType`. La foto espera al almacenamiento
  (decisión del 8-Dic). Quien crea siempre queda como Owner.

**Qué hace:**

| Caso | Respuesta |
|---|---|
| No existe y `baseVersion` 0 | **Crea** el caballo y mi acceso Owner (`isNew = 0`, `firstAccessAt` ahora), en una transacción. 201 |
| No existe y `baseVersion` > 0 | 404 `HORSE_NOT_FOUND`: lo borraron. El teléfono lo manda a cuarentena |
| Existe y no tengo acceso | 404 `HORSE_NOT_FOUND` |
| Existe y soy Guest | 403 `FORBIDDEN` |
| Existe y estoy bloqueado | 403 `ACCESS_BLOCKED` |
| Existe, soy Owner o Trainer y `baseVersion` = `version` | Escribe solo lo que vino, `updatedBy` = yo, `version + 1`. 200 |
| `baseVersion` 0, lo creé yo y lo que mando es igual a lo guardado | **Reintento del alta:** 200 con la copia del servidor, sin escribir |
| Otra `baseVersion` | 409 `VERSION_CONFLICT`, con `details: { horse, access }` del servidor |

**Responde** el caballo y mi acceso, con la forma de 4.1.

**Par del API actual:** `POST /api/horse/` y `PUT /api/horse/:id`.

**Qué corrige:**
- el POST no idempotente;
- el reemplazo total que borraba `media`;
- `createdBy` y `updatedBy` del cliente;
- la falta de control de versión.

### 4.3 `PUT /v2/horses/:id/me`

**Para qué:** mi marca sobre el caballo.

**Entrada:** `{ "isFavorite": true, "isNew": false }`, al menos uno.

**Quién:** Owner, Trainer o Guest. Bloqueado → 403 `ACCESS_BLOCKED`. Sin acceso → 404 `HORSE_NOT_FOUND`.

**Responde** el caballo y mi acceso. Es idempotente: mandar lo mismo dos veces da lo mismo.

**Par del API actual:** `POST /:id/favorite`. «Nuevo» no tenía endpoint: nunca se limpiaba.

### 4.4 `DELETE /v2/horses/:id/me`

**Para qué:** quitar el caballo de mi lista. Los demás lo siguen teniendo.

**Quién:** cualquiera con acceso, también el bloqueado. **El último Owner no puede:** 409 `LAST_OWNER`, y debe borrarlo para todos
o dar Owner a otro.

**Qué borra, en una transacción:**
- mi `userhorse` de ese caballo;
- mis filas de `userhorseworkout` de ese caballo, como el API actual (`deleteHorse`, línea 754);
- y anota la baja en `sync_tombstone`.

**Responde** 200 `{ "removed": true }`. Si ya no tenía acceso, 200 `{ "removed": false }`: reintentar es seguro.

**Par del API actual:** `DELETE /api/horse/:id`, cuando no eres el último Owner o Trainer.

### 4.5 `GET /v2/horses/:id/impact`

**Para qué:** la hoja roja de «Borrar para todos» dice cuánto se pierde.

**Quién:** solo el Owner.

**Responde:** `{ "users": 3, "workouts": 12 }`. Los usuarios son todos los que tienen acceso, yo incluido. Los trabajos son los del
caballo con `status = 1`.

**Par del API actual:** no existe; el API actual borraba sin avisar.

### 4.6 `DELETE /v2/horses/:id`

**Para qué:** borrar el caballo para todos.

**Quién:** solo el Owner. Trainer o Guest → 403 `FORBIDDEN`.

**Qué borra, en una sola transacción real** (el API actual usaba `pool.query('START TRANSACTION')`, que no lo es):
1. anota una baja en `sync_tombstone` por cada usuario con acceso, más una copia JSON del caballo para poder recuperarlo;
2. `shareworkout` y `userhorseworkout` de los trabajos del caballo, y `workouttime` y `workout` del caballo;
3. `workouttimestream` y `workoutstream` del caballo;
4. `sharehorse`, `userhorse` y `horse`.

Todo se borra **a la vista**, sin depender de las cascadas: los triggers no ven las cascadas (sección 7.2).

**Responde** 200 `{ "deleted": true, "rows": { "workout": 12, … } }`. Si ya no existe, 200 `{ "deleted": false }`.

**Par del API actual:** `DELETE /api/horse/:id`, cuando eres el último Owner o Trainer. Borraba también los trabajos de todos.

### 4.7 `GET /v2/horses/:id/users`

**Quién:** solo el Owner (Luis, 8-Dic: el Trainer no ve la lista).

**Responde:**

```json
{ "users": [ { "idUser": "…", "firstName": "…", "lastName": "…", "profileMedia": …, "accessType": "Trainer",
               "firstAccessAt": "…", "accessChangedAt": "…", "isYou": false } ] }
```

- **Sin correos.**
- Ordenados por nivel (Owner, Trainer, Guest, bloqueado) y nombre.
- Solo cuentas con `status = 1`, como el API actual.

**Par del API actual:** `GET /:id/shared-users`. Lo veía cualquiera con acceso y traía el correo.

### 4.8 `PUT /v2/horses/:id/users/:idUser`

**Entrada:** `{ "accessType": "Owner" | "Trainer" | "Guest" | "Blocked" }`.

**Quién:** solo el Owner. También puede cambiarse a sí mismo.

**Reglas:**
- Si el usuario no tiene acceso → 404 `ACCESS_NOT_FOUND`.
- Si deja el caballo sin Owner → 409 `LAST_OWNER`.
- Es un solo `UPDATE`:
  - conserva `registerDate` (`registerDate = registerDate`);
  - pone `accessChangedAt = NOW()`;
  - sube la `version`.
- Si el nivel ya era ese, responde igual y no escribe.

**Responde** el usuario con la forma de 4.7.

**Par del API actual:** `POST /:id/access-type`, que solo cambia el acceso propio, más quitar y volver a dar desde la 2.3.1.

### 4.9 `DELETE /v2/horses/:id/users/:idUser`

**Quién:** solo el Owner.

**Reglas:**
- Si el usuario es el último Owner → 409 `LAST_OWNER`.
- Borra su `userhorse` y su `userhorseworkout` de ese caballo, y anota la baja.

**Responde** 200 `{ "removed": true }`, o `false` si ya no tenía acceso.

**Par del API actual:** `DELETE /:id/share/:userId`, donde un Trainer podía quitar a un Owner.

### 4.10 `POST /v2/horses/:id/share-links`

**Entrada:** `{ "accessType": "Owner" | "Trainer" | "Guest" }`.

**Quién:** solo el Owner (Luis, 8-Dic).

**Qué hace,** como eAuction:
- genera un código de 128 bits (`base64url`, 22 caracteres) y guarda **solo su huella** SHA-256;
- vence a las **72 horas**;
- sirve para **varias personas** mientras tanto.

**Quien lo abre en el navegador** ve la página `GET /v2/h/<código>` (14-Dic; [05-PAGINAS.md](05-PAGINAS.md), § 6b): el caballo y el nivel, sin cambiar nada. Se acepta en la app.

La fila va en `sharehorse` (`tokenHash` y `expiresAt`, columnas nuevas). Así el panel, las estadísticas y la limpieza de
`idUserShared` siguen viéndolo.

**Responde** 201:

```json
{ "url": "https://api.echronometer.gelfensteinfarm.com/v2/h/<código>", "accessType": "Guest", "expiresAt": "…",
  "horse": { "id": "…", "name": "…" } }
```

El código solo viaja en esta respuesta. La página pública `/h/:código`, el AASA y `assetlinks.json` son escritura en el droplet y van
aparte, con el sí de Luis (sección 9).

**Par del API actual:** `POST /:id/shared-link`.

**Qué corrige:**
- el Trainer generaba;
- el nivel era libre;
- el id lo ponía el teléfono;
- el enlace no vencía.

### 4.11 `GET /v2/share-links/:token` y `POST /v2/share-links/:token/accept`

**`GET`:** lo que la app muestra antes de preguntar «Te compartieron {caballo} como {nivel}. ¿Aceptar?»:

```json
{ "horse": { "id", "name", "gender", "color", "dob", "sire", "dame", "media" }, "accessType": "Trainer",
  "sharedBy": { "firstName": "…", "lastName": "…" }, "expiresAt": "…", "expired": false,
  "myAccess": "Guest" | null, "outcome": "new" | "upgrade" | "same" | "blocked" | "expired" }
```

**`POST …/accept`:** aplica en una transacción.

| Mi acceso | Qué pasa |
|---|---|
| Ninguno | Crea mi acceso con ese nivel, `isNew = 1`, `firstAccessAt` ahora y `createdBy` = quien generó |
| Menor que el del enlace | Lo sube. `firstAccessAt` no cambia |
| Igual o mayor | No cambia nada: **nunca baja un nivel** |
| Bloqueado | 403 `ACCESS_BLOCKED`: **nunca desbloquea** |
| Enlace vencido | 410 `SHARE_LINK_EXPIRED` |

- Mi id se agrega a `idUserShared` (la lista CSV del API actual), si no estaba.
- **Quien generó tiene que seguir siendo Owner** al aceptar; si no, 404 `SHARE_LINK_NOT_FOUND`.
- Quien acepta su propio enlace no cambia nada.

**Responde** `{ "outcome": "new" | "upgrade" | "same", "horse": …, "access": … }`, con la forma de 4.1.

**Par del API actual:** `GET /api/horse/share?ref=`, que aceptaba al abrir, subía el nivel por prioridad, **desbloqueaba** y leía
`horse.dam`, una columna que no existe.

### 4.12 Los enlaces viejos: `GET /v2/share-links/legacy/:ref` y `POST /v2/share-links/legacy/:ref/accept`

**Para qué:** los enlaces `…/api/horse/share?ref={uuid}` que los usuarios de la 2.3.1 ya mandaron. La 2.5 los abre con el mismo
«Aceptar» mientras viva la 2.3.1 (360, § 4.6).

**Reglas:**
- Solo filas de `sharehorse` **sin** `tokenHash`, es decir, de la 2.3.1.
- No vencen, como hoy.
- **Nunca dan más de lo que tiene hoy quien lo generó:**
  - el nivel es el menor entre el del enlace y el actual de quien lo generó;
  - si quien lo generó ya no es Owner ni Trainer, 404 `SHARE_LINK_NOT_FOUND`.
- Lo demás, igual que 4.11.

**Cifras:** 41 enlaces viejos, del 6-Oct-2025 al 1-Dic-2026. 29 los generó un Owner y 12 un Trainer.

### 4.12b La foto del caballo (tramo de archivos, 9-Dic)

Usa el mismo mecanismo que la foto del perfil (02-MAS 3.7) y que los archivos del trabajo (04 §4.6). El detalle está en [360_ARCHIVOS_20261209.md](../sesiones/360_ARCHIVOS_20261209.md).

- **Subir:**
  1. `POST /v2/files/uploads` con `{ purpose: "horse", contentType, size, idHorse }` (jpg, png o webp, hasta 10 MB);
  2. el teléfono sube directo a Spaces;
  3. `POST /v2/files/uploads/complete` con `{ ticket }`.
- **Al confirmar:**
  - `horse.media` queda con una sola foto, en el formato de la 2.3.1: `[{ type, filename: <clave>, uploadedAt, uploadedBy, visibility: "public", description: "Horse photo", syncStatus: 1 }]`;
  - la versión sube una y responde `{ horse, access }`;
  - confirmar dos veces no escribe otra vez.
- **Quitar:** `DELETE /v2/horses/:id/photo` deja `media` en `[]`. Repetirlo no escribe.
- **Quién:** el Owner y el Trainer. El Guest recibe 403, el bloqueado 403 `ACCESS_BLOCKED` y quien no tiene acceso 404.
  - El permiso se vuelve a mirar al confirmar.
- **El objeto no se borra del bucket** mientras viva la 2.3.1 (`SPACES_DELETE_ENABLED` apagado).
- **Par del API actual:** la 2.3.1 sube con `POST /api/utilities/uploadfile`, en la raíz del bucket, y manda `media` en el PUT. El `PUT /v2/horses/:id` sigue sin aceptar `media`.

### 4.13 Sin equivalente en el API 2.0

| Ruta del API actual | Por qué |
|---|---|
| `GET /:id`, `GET /:id/basic` | Se resuelve en el teléfono, con `/sync/changes` |
| `POST /:id/share` (agregar por correo) | Se retira (Luis, 8-Dic) |
| `POST /:id/access-type` | Lo cubre 4.8 |
| `GET /stats/summary`, `GET /:id/stats` | Van con Trabajos y Tendencias |
| `/fetchallhorses`, `/sethorse`, `/sethorsefavorite`, `/sethorsenew`, `/deletehorse`, `/setsharehorse`, `/fetchallusers`, `/sethorseuser`, `/deletehorseuser` | Rutas legadas, tapadas o sin uso |

## 5. El precedente de eAuction y las diferencias

| Punto | eAuction 2.0 | Aquí |
|---|---|---|
| Enlace | Tabla `share` propia, con huella, 72 h, `GET` y `accept` | Igual, pero en `sharehorse` con dos columnas nuevas: así lo siguen viendo el API actual, el panel y la limpieza de cuentas |
| Qué se comparte | Lotes de HIPs o caballos, con interruptores | Un caballo, con un nivel |
| Aceptar | Mezcla aditiva; dos veces da lo mismo | Igual: nunca baja ni desbloquea |
| Lista | En línea, 20 por página | Local primero: `/sync/changes` con cursor (doc 06) |

## 6. Cifras de `echronometer_test` (copia del 7-Dic, leídas el 8-Dic)

- **Caballos:** 499 (498 activos). Por usuario, el máximo es 47. El nombre más corto tiene 3 caracteres; peso de 15 a 900; alzada de 1 a 16;
  el nacimiento más viejo es de 1993.
- **Accesos:** 559:
  - Owner 491, Trainer 47, Guest 16, Blocked 3 y Suspended 2;
  - **0 duplicados** de (`idUser`, `idHorse`) y 0 sin `registerDate`.
- **Enlaces:** 41, todos con un UUID de 36 caracteres como `id`.
- **Llaves hacia `horse`:** `userhorse` y `sharehorse`, en cascada. Hacia `workout`: `userhorseworkout` y `workouttime`, en cascada.
  `workout.idHorse` **no tiene llave**.

## 7. La base: migración 002

**Archivos:**
- `migrations/002_horses.sql`: la puede aplicar el usuario de la copia;
- `migrations/002b_horses_triggers.sql`: los triggers.
- `scripts/check-002.mjs` hace dos cosas:
  - `dry-run`: solo lee; dice qué cambiaría y si se puede;
  - `verify`: después de aplicar, comprueba cada pieza.

**Todo es aditivo:** columnas, índices y una tabla nuevas. Nada se borra ni se renombra.

### 7.1 `002_horses.sql`

| # | Cambio | Para qué | Efecto en el API actual |
|---|---|---|---|
| 1 | `horse`: `updatedAt DATETIME(3)` automático, `version INT DEFAULT 1` y el índice (`updatedAt`, `id`) | El cursor y los conflictos | Ninguno: no los conoce y los llena la base |
| 2 | `userhorse`: `updatedAt` automático, `version`, `firstAccessAt DATETIME NULL` y `accessChangedAt DATETIME NULL` | El cursor, los conflictos, el corte del Guest y «Bloqueado desde» | Ninguno |
| 3 | `userhorse`: UNIQUE (`idUser`, `idHorse`) | Un acceso por usuario y caballo (doc 06, § 3) | Sus altas ya preguntan si existe; `shareHorse` usa `ON DUPLICATE KEY UPDATE` y ahora **actualiza en vez de duplicar**. Una carrera rara daría error en lugar de una fila doble |
| 4 | `userhorse`: índice (`idUser`, `updatedAt`, `id`) | La consulta de cambios | Ninguno |
| 5 | `sharehorse`: `tokenHash CHAR(64) NULL` UNIQUE, `expiresAt DATETIME NULL` y `updatedAt` automático | Los enlaces del API 2.0 | Sus filas quedan con `NULL`: son los enlaces viejos |
| 6 | Tabla `sync_tombstone` | Las bajas para `/sync/changes`, con la copia JSON de lo borrado | Ninguno |
| 7 | Relleno: `firstAccessAt = registerDate` y, en los bloqueados, `accessChangedAt = registerDate`, sin pisar `registerDate` | Las fechas de hoy | Ninguno |

**Sobre las fechas del relleno:**
- `registerDate` tiene `ON UPDATE`: el API actual la pisa en cada cambio del acceso. Es la mejor fecha que existe, pero puede ser
  posterior al primer acceso real. Para un Guest, eso solo puede **esconder** trabajos viejos, nunca mostrar de más.
- En un bloqueado, `registerDate` es la fecha del bloqueo, porque el API actual la pisó al bloquear.

**El API 2.0 nunca depende de la cascada:**
- conserva `registerDate` en cada `UPDATE`;
- usa `COALESCE(firstAccessAt, registerDate)` y `COALESCE(accessChangedAt, registerDate)` para las filas que el API actual cree
  después.

### 7.2 `002b_horses_triggers.sql`: los triggers

**Necesitan `root`:** la base tiene el binlog encendido (`@@log_bin = 1`, `log_bin_trust_function_creators = 0`) y el usuario de la
copia no tiene `SUPER`. Lo ejecuta Luis, o se le pide el permiso. Los 4 triggers que ya existen son de `root@localhost`.

| Trigger | Qué hace |
|---|---|
| `trg_horse_version` (BEFORE UPDATE) | `version + 1` en cada cambio, también los del API actual y del panel |
| `trg_userhorse_version` (BEFORE UPDATE) | `version + 1`, y `accessChangedAt = NOW()` si cambia `accessType` |
| `trg_userhorse_first_access` (BEFORE INSERT) | `firstAccessAt = registerDate` (o ahora), si no viene |
| `trg_userhorse_tombstone` (AFTER DELETE) | Anota la baja del acceso, con su copia |
| `trg_horse_tombstone` (BEFORE DELETE) | Anota la baja del caballo, una por usuario que lo tenía, **antes** de la cascada |

**Por qué hacen falta:**
- **Sin `trg_*_version`,** un cambio de la 2.3.1 no sube la versión, y un teléfono de la 2.5 podría pisarlo sin 409.
- **Sin los de bajas,** los teléfonos de la 2.5 no se enteran de lo que borran el API actual o el panel.

**El API 2.0 funciona sin ellos:** sube la versión, pone las fechas y anota sus propias bajas. Si los triggers existen, la versión
sube lo mismo, y una baja puede quedar dos veces, cosa que el teléfono tolera.

### 7.3 Quién escribe hoy en estas tablas, y cómo le afecta la 002

Los 6 lugares del API actual (droplet, leído el 8-Dic) que escriben en `horse`, `userhorse` o `sharehorse`:

| Dónde | Qué hace | Con la 002 |
|---|---|---|
| `createHorse` | `INSERT` del caballo y de un `userhorse` Owner | Igual. Sin la 002b, el acceso queda sin `firstAccessAt`: el API 2.0 lee `registerDate` |
| `shareHorse` (agregar por correo) | `INSERT … ON DUPLICATE KEY UPDATE` | Con la regla única, **actualiza en vez de duplicar** |
| `shareHorseLink` | `INSERT` en `sharehorse` con el id del teléfono | Igual. Queda sin `tokenHash`: es un enlace viejo (4.12) |
| `getSharedHorse` | Pregunta si existe y después inserta o sube el nivel, pisando `registerDate` | Igual. Una carrera entre la pregunta y el `INSERT` da error en lugar de una fila doble |
| `updateAccessType`, `unshareHorse`, `deleteHorse` | `UPDATE` y `DELETE` | Igual. Sin la 002b, no suben la versión ni anotan la baja |
| `services/migration.service.js` | Pregunta si existe y después inserta `userhorse` | Igual |

**Cuidado:** MySQL no dispara triggers en las cascadas. El de `horse` es BEFORE DELETE para ver los accesos antes de que se borren. La
cascada desde `user` no se cubre, y no hace falta: esa cuenta ya no existe.

## 8. Resuelto por precedente

| Punto | Se aplica | Fuente |
|---|---|---|
| Ids del teléfono, `PUT` idempotente, `baseVersion` y 409 con la copia | Igual | Doc 06, § 3, 4.1 y 5 |
| Un endpoint de cambios con cursor y bajas | Igual | Doc 06, § 4.2 |
| Enlace de 128 bits con huella, 72 h, vista previa y «Aceptar» | Igual | eAuction, `shares` (7-Nov) |
| Compartir nunca da más de lo que tengo | El enlace viejo se recorta al nivel actual de quien lo generó | eAuction, decisión del 1-Nov |
| Transacción real y borrado a la vista | Como «Más» (`deleteAccount`) | 02-MAS, § 3.8 |
| Listas vacías en `IN (...)` | Nunca se rellenan con `''`; esa parte no se ejecuta | Revisión de Claude, 8-Dic |
| Los usuarios del caballo sin correos | Sí | 360, § 4.5 |
| La base solo crece | Columnas, índices y una tabla | Doc 01, 7-Dic |

## 9. Abierto, para Luis

1. ~~Aplicar la migración 002 en `echronometer_test`~~: **hecho el 8-Dic con el sí de Luis** (sección 10). En producción, solo al
   lanzar, con script auditado y su sí.
2. ~~Los triggers (`002b`) necesitan `root`~~: **aplicados en `echronometer_test` el 8-Dic a las 12:54**, a pedido de Luis, con el
   método de eAuction 2.0: `~/.my.cnf` (root) del droplet por SSH, sin que la clave salga de allí. Script auditado
   `scripts/droplet/m002b_triggers_test.sh` (app), con ensayo en seco y la suma del archivo revisado. Con los triggers, `certify-horses`
   da **89 de 89** y los 5 casos de la sección 7.2 pasan. **Pendiente técnico:** con los triggers, una baja que hace el API 2.0 queda
   anotada dos veces (la suya y la del trigger). Al teléfono no le afecta (borrar dos veces es lo mismo), pero se corrige: con la
   002b obligatoria en el lanzamiento, el API deja de escribir sus propias bajas de accesos. Sin ellos, el API 2.0 funciona, pero no ve
   las versiones ni las bajas que hacen el API actual y el panel.
3. **La página pública `/h/:código`,** y las rutas nuevas en el AASA y en `assetlinks.json`, son escritura en el droplet y van con el
   tramo de la app. Hasta entonces, el enlace se prueba con Postman.
4. **El dominio de los enlaces:** se propone `https://api.echronometer.gelfensteinfarm.com/v2/h/<código>`. Es configurable con
   `PUBLIC_BASE_URL`.

## 10. Pruebas y certificación

- **Unitarias** (`tests/horses.test.ts`, con dobles en memoria): permisos por nivel, crear, reintento del alta, 409, favorito,
  quitar, `LAST_OWNER`, borrar, usuarios, enlaces nuevos y viejos, aceptar (nuevo, sube, igual, bloqueado y vencido) y el cursor.
- **Certificación** (`scripts/certify-horses.mjs`): está lista. Corre contra `echronometer_test` una vez aplicada la 002, con las
  huellas de los demás usuarios, como `certify-more`, y correos solo `@example.invalid`.

### Certificación (8-Dic-2026, 12:30, con el sí de Luis)

1. **`check-002.mjs dry-run`:** 28 de 28.
   - 0 duplicados.
   - El usuario de la copia tiene los permisos que necesita la 002; los triggers no, y esos los corre root.
   - El relleno toca 559 accesos, 5 de ellos bloqueados.
2. **`test-db.mjs migrate migrations/002_horses.sql`:** 6 sentencias aplicadas, sin errores.
3. **`check-002.mjs verify`:** 25 de 25. Ninguna `registerDate` se pisó: la huella de las 559 filas es igual antes y después.
4. **`certify-horses.mjs`:** **90 de 90**.
   - Los 5 casos de triggers salen omitidos hasta que se aplique la 002b.
   - Las huellas de las tablas de los demás usuarios no cambiaron.
   - Al final no quedó ninguna cuenta `cert-*`.
5. **`postman:e2e`:** **53 de 53.**
6. **`certify-more.mjs`,** repetida porque la 002 toca tablas del borrado de cuenta: **83 de 83**.

Se usó un túnel propio y se cerró al terminar; los puertos 33306 y 4400 quedaron libres.

## 11. La implementación (`api_echronometer_v2`, 8-Dic)

**Archivos:**
- `src/modules/horses/`:
  - `horses.model.ts`: los tipos, los niveles, las vistas y la interfaz `HorsesStore`;
  - `horses.schema.ts`: los esquemas zod;
  - `horses.repository.ts`: MySQL, con las transacciones;
  - `horses.service.ts`: las reglas;
  - `horses.routes.ts`: tres routers, montados en `/horses`, `/share-links` y `/sync`.
- `migrations/002_horses.sql` y `migrations/002b_horses_triggers.sql`;
- `scripts/check-002.mjs` (`dry-run` y `verify`) y `scripts/certify-horses.mjs`;
- `PUBLIC_BASE_URL` en la configuración, con el dominio de 9.4 por defecto;
- 18 peticiones nuevas en la colección local de Postman (32-49), antes del borrado de la cuenta. **No se publicó** (`postman:sync`).

**Detalles que fija el código:**
- **Las horas:** la base guarda la hora del servidor (`@@time_zone = SYSTEM`, EST). Salen con `UNIX_TIMESTAMP` y se entregan en ISO
  UTC. El cursor guarda la hora tal como la escribe la base, para compararla sin pasar por zonas.
- **El orden de las bajas:** su `id` en `/sync/changes` es el número de `sync_tombstone`, con ceros a la izquierda (20 cifras).
- **Las condiciones de carrera:**
  - quitar un acceso o cambiar un nivel bloquea antes las filas Owner del caballo (`FOR UPDATE`): dos Owner que se quitan a la vez
    no dejan el caballo sin ninguno;
  - aceptar un enlace decide con mi acceso bloqueado;
  - editar escribe con `WHERE version = baseVersion`.
- **Las listas vacías** nunca van a un `IN (...)`: esa consulta no se ejecuta.

**Cifras:**
- `npm run check` limpio: lint, tipos, 137 pruebas (21 nuevas) y build.
- `check-002.mjs dry-run` en `echronometer_test`: 28/28:
  - 0 duplicados de (`idUser`, `idHorse`);
  - las piezas nuevas no existen todavía;
  - el usuario de la copia tiene ALTER, CREATE, INDEX y UPDATE, pero no puede crear triggers;
  - el relleno toca 559 accesos, 5 de ellos bloqueados.
- `certify-horses.mjs`: escrito y revisado. Sin la 002, se detiene antes de escribir nada, comprobado.

