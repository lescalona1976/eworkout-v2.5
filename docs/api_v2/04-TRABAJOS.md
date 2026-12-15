# API 2.0, tramo 4: Trabajos

> **Estado:** documentado el 8-Dic-2026 (17:19). **La 003 y la 003b están aplicadas en `echronometer_test`** (17:49, con el sí
> de Luis): verify 21 de 21, los 5 triggers creados por root, y Caballos (89/89) y Más (83/83) siguen pasando (sección 10).
> **El módulo `workouts` está hecho y certificado** (18:45): 85 de 85 y la comparación de tiempos con el API 1 (sección 10).
> **Compartir (4.7) y el aviso al crear (4.2), hechos** (19:05): 128 de 128. Siguen Postman y la página `/w/` con su maqueta.
>
> **Sale de:**
> - `sesiones/360_TRABAJOS_20261208.md` (§ 5, 6, 11, 12, 13 y 23);
> - las decisiones de Luis del 8-Dic (`01-DECISIONES.md`): N1 a N10, el carrusel, los tipos de la 2.3.1 y el bloqueado en solo
>   lectura;
> - el molde de `03-CABALLOS.md`.
>
> **Regla de oro:** cada endpoint lleva su par del API actual y su comparación con cifras.
>
> **Fuera de este documento:** el cronómetro en vivo (`workoutstream`, la parte 2), las estadísticas (Tendencias) y el calendario.

## 1. Fuentes leídas

**El droplet** (`~/api_echronometer/src`, leído el 8-Dic, solo lectura):
- `controllers/workout.controller.js`, copiado para leer. Leídos completos:
  - las constantes y los esquemas Joi (43-207);
  - `checkWorkoutPermission` (256-297);
  - `createUserWorkoutRelationships` (324-361);
  - la consulta de `searchWorkouts` (363-662);
  - `reconcileDuplicateWorkout` (678-775) y `createWorkout` (776-925);
  - `updateWorkout` (1004-1138) y `deleteWorkout` (1140-1237);
  - `toggleWorkoutStatus` (1239-1323);
  - `assignHorseToWorkout` (1547-1657);
  - `shareWorkoutLink` (1779-1855) y `getSharedWorkout` (1857-2093).
- Solo buscado: quién escribe en `workouttime` en todo `src/`. Hay 9 lugares (sección 7.3). Dos borran con una subconsulta sobre
  `workout` (`horse.controller.js:739`, `migration.controller.js:365`), y eso decide los triggers (sección 7.2).

**La base `echronometer_test`** (copia de producción del 7-Dic, solo lectura):
- `SHOW CREATE TABLE` de `workout`, `workouttime`, `userhorseworkout` y `shareworkout`;
- los 4 triggers de velocidad y la función `calculate_lap_speed_mph`;
- las cifras de la sección 6.

**La 2.3.1** (`../../v2.0/eworkout`, solo lectura):
- `services/api_database_service.dart:1450-1759`: las 15 rutas de trabajos que usa;
- `services/sync_service.dart:683-1454`: la cola;
- `features/workouts/data/workout_repository.dart:982-1070`: los lapsos;
- `features/workouts/chronometer_page.dart:4040-4095`: ejecutar un trabajo agendado;
- `models/mdl_media.dart`: `visibility`.

**eAuction 2.0** (`api_eauction_v2`): `src/modules/workouts/` (`routes`, `schema` y `service`). Es el precedente de los acumulados,
de los lapsos que no se editan y del borrado de un archivo.

**El API 2.0 de eWorkout:** `src/modules/horses/` (el molde del módulo y de `/sync/changes`), `src/modules/files/` (las subidas,
hechas en el tramo de Más) y `src/modules/me/me.repository.ts` (el borrado de cuenta).

## 2. Qué cambia frente al API actual

| Tema | API actual (`/api/workout/*`) | API 2.0 (`/v2/...`) | Por qué |
|---|---|---|---|
| Bajar | `GET /` y `POST /search`: 20 por página, tope de 100, sin bajas | `GET /sync/changes`, con los tipos `workout` y `comment` y las bajas | Doc 06, § 4.2 |
| Quién ve | El Guest ve **todos** los trabajos del caballo. El bloqueado ve los anteriores a `registerDate`, que el API pisa, **y también los posteriores**: el reparto de `userhorseworkout` le da fila y con fila se ve todo (`searchWorkouts`, líneas 509-516; comprobado, sección 10) | Ventana por acceso: el Guest desde `firstAccessAt`; el bloqueado hasta `accessChangedAt` | Luis, 8-Dic (360, § 11.1 y 11.3) |
| Crear | `POST /` acepta el id del teléfono, pero **no comprueba el acceso al caballo**. La «transacción» va sobre el pool (línea 807) | `PUT /workouts/:id`: solo el Owner y el Trainer del caballo, en una transacción real | 360, § 11.6 |
| Lapsos | Van con el alta o con `POST /:id/times`, de a uno. El PUT los ignora | Viajan con el trabajo, como acumulados. Se escriben **una sola vez** | eAuction; 2.3.1 |
| Editar | `PUT /:id` reemplaza **todo**, también `media`. `updatedBy` viene del cliente. Edita cualquier Owner o Trainer, o el creador | Solo lo que cambia, con `baseVersion` y 409. Edita el Owner, cualquiera; el Trainer, los suyos | N1 (Luis, 8-Dic) |
| Borrar | El creador borra **de verdad**. Un Owner o Trainer que no lo creó solo quita su fila de `userhorseworkout`; el Guest recibe 403 (comprobado, sección 10) | El Owner, cualquiera; el Trainer, los suyos. Borra de verdad, con la baja para todos los aparatos | Luis, 8-Dic (360, § 11.1) |
| Comentarios | Uno por trabajo; la 2.3.1 lo muestra aunque sea privado | El del creador sigue en `workout.comments`; cada otra persona, el suyo en `workoutcomment`. El privado solo le llega a quien lo escribió | N2 |
| Archivos | La app manda el JSON `media` entero en el PUT | Se suben con `/files/uploads` y el servidor los anota. Cada uno lleva `audience` | N3, N4; eAuction |
| Asignar caballo | `POST /:id/horse` con **cualquier** acceso al caballo, también bloqueado | En el `PUT`, solo a un trabajo sin caballo y solo si soy Owner o Trainer del caballo | 360, § 12 |
| Enlace | `POST /:id/shared-link` con el id del teléfono; muestra **todos** los archivos | El servidor genera el código y guarda su huella. Solo archivos públicos. Se reutiliza | N6, N7 |
| Errores | `{success, message}` | `{error:{code, message, details?}}` | Regla del API 2.0 |

## 3. Quién ve y quién hace qué

**La ventana** (Luis, 8-Dic; 360, § 11.3). Se mide con `workout.date`, la fecha del trabajo, como el API actual
(`searchWorkouts`, línea 514):

| Mi acceso al caballo | Veo los trabajos |
|---|---|
| Owner o Trainer | Todos |
| Guest | Con `date` desde mi `firstAccessAt` |
| Bloqueado o suspendido | Con `date` anterior a mi `accessChangedAt`. Solo lectura |
| Sin acceso | Ninguno |
| Trabajo sin caballo | Solo su creador, con todo |

**Sin caballo** es cualquiera de estas tres formas, que el API 2.0 entrega como `idHorse: null` sin tocar la base:
- `idHorse` vacío (581 hoy);
- el UUID de ceros (1.528);
- un caballo que ya no existe (6).

**La matriz** (360, § 11.6, con N1 a N10 aprobadas):

| Acción | Owner | Trainer | Guest | Bloqueado |
|---|---|---|---|---|
| Recibirlo en `/sync/changes` | ✅ | ✅ | En su ventana | En su ventana |
| Crear en el caballo | ✅ | ✅ | — | — |
| Editar, asignar caballo y subir archivos | ✅, todos | Los suyos | — | — |
| Borrar | ✅, todos | Los suyos | — | — |
| Favorito y «Nuevo» | ✅ | ✅ | ✅ | — |
| Comentario propio | ✅ | ✅ | ✅ | — |
| Ver un comentario ajeno | Si es visible | Si es visible | Si es visible | Si es visible |
| Ver un archivo `public` o `team` | ✅ | ✅ | ✅ | ✅ |
| Ver un archivo `private` | Siempre | Si lo subió | Si lo subió | — |
| Cambiar quién ve un archivo, o borrarlo | ✅ | Si lo subió | — | — |
| Compartir por enlace | ✅ | Los suyos | — | — |

- «Los suyos» es `createdBy` = yo. El permiso sale del acceso que tengo **hoy**: un Trainer que pasa a Guest ya no edita lo que hizo.
- En un trabajo sin caballo, el creador hace todo.
- **El servidor manda; el teléfono solo esconde botones.**

## 4. Los endpoints

Igual que en Caballos:
- Todos van con sesión y vuelven a leer la fila del usuario (`requireActiveUser`).
- Los cuerpos se validan con zod `.strict()`.
- Los ids nacen en el teléfono.

**Códigos nuevos:**

| Código | HTTP | Cuándo |
|---|---|---|
| `WORKOUT_NOT_FOUND` | 404 | El trabajo no existe o no lo veo. No se distingue |
| `PARENT_NOT_FOUND` | 404 | Creo un trabajo en un caballo que el servidor aún no tiene. El teléfono espera a que suba el caballo (doc 06, § 4.1) |
| `LAPS_LOCKED` | 409 | Mando lapsos distintos a un trabajo que ya tiene lapsos |
| `HORSE_LOCKED` | 409 | Quiero cambiar el caballo de un trabajo que ya tiene uno |
| `FILE_NOT_FOUND` | 404 | El archivo no está en ese trabajo |

Se reusan `FORBIDDEN`, `ACCESS_BLOCKED`, `VERSION_CONFLICT`, `HORSE_NOT_FOUND`, `SHARE_LINK_NOT_FOUND` y `VALIDATION_FAILED`.

### 4.1 `GET /v2/sync/changes`: los tipos nuevos

Se amplía el mismo endpoint de Caballos (03-CABALLOS, § 4.1), con el mismo cursor y el mismo margen de 2 segundos.

```json
{ "kind": "workout", "id": "…", "at": "…", "workout": { … }, "laps": [ … ], "me": { "isFavorite": false, "isNew": true } }
{ "kind": "comment", "id": "…", "at": "…", "comment": { "id", "idWorkout", "idUser", "comments", "isVisibleComments", "updatedAt", "firstName", "lastName" } }
{ "kind": "removed", "id": "…", "at": "…", "idWorkout": "…", "reason": "workout" }
```

**El trabajo:**

```json
"workout": { "id", "idHorse", "date", "utcOffset", "trainer", "jockey", "racecourse", "surface", "distance", "workoutType", "workoutTime",
             "trackCondition", "weatherData", "media", "customColor", "isCalendar", "comments", "isVisibleComments",
             "sessionId", "actualDistanceFurlongs", "registerDate", "createdBy", "updatedBy", "version", "updatedAt" }
```

- **`date`** sale como está: la hora del teléfono sin zona, como la guarda la 2.3.1.
- **`utcOffset`:** el desfase con UTC de `date`, en minutos, o `null` en los trabajos viejos (§ 7.5). Agregado el 9-Dic.
- **`comments`** viaja solo si es visible o si soy el creador. Si no, sale vacío.
- **`createdByName`:** el nombre de quien lo hizo, sin correo, para su comentario y su galería en la app. Agregado el 8-Dic al construir las pantallas.
- **`media`** sale filtrado: un archivo `private` solo me llega si lo subí o si soy Owner. Cada archivo lleva:
  - `audience`: si falta, `public`, que es como se comportan hoy (N3);
  - `moment`: `during` o `after`, sacado de `visibility` con la regla de la sección 6.4.
- **`laps`:** `[{ "lap": 1, "timeMs": 6530, "totalMs": 6530, "speedMph": 68.51 }, …]`, de la vuelta 1 en adelante. El teléfono
  los muestra al revés (Luis, 8-Dic).
  - Se normalizan al leer, con la regla de la sección 7.4.
  - La velocidad la calcula el servidor a 200 m por lapso, con la misma cifra que el trigger de la base. `calculate_lap_speed_mph`
    redondea en DECIMAL: millas = round(200 / 1609,34; 6) y horas = round(s / 3600; 6). Con 13,00 s da 34,416 mph, no 34,414. Si el lapso dura menos de 5 s, sale
    `null` y el teléfono muestra «—» (N8).
- **`me`:** mis marcas, de `userhorseworkout`. Sin fila, `isFavorite: false` e `isNew: false`.

**De dónde sale cada cambio:**
- **`workout`:** su `at` es el mayor de tres horas:
  - la del trabajo (`workout.updatedAt`, que también mueven los lapsos nuevos, con la 003b);
  - la de mi acceso al caballo (`userhorse.updatedAt`), porque cuando mi ventana crece entran trabajos que no cambiaron;
  - la de mis marcas (`userhorseworkout.updatedAt`).
- **Cuando mi ventana se achica** (me bloquean, o paso de Owner a Guest), el teléfono recibe el cambio del caballo con mi acceso
  nuevo y **borra él mismo** los trabajos que quedaron fuera. Tiene `date` y la regla, así que no hace falta una baja por cada uno.
- **`comment`:** un comentario ajeno que veo, o uno mío. Si pasa a privado, llega con `comments` vacío y el teléfono lo quita.
- **`removed` con `reason: "workout"`:** una baja de `sync_tombstone` que me nombra. Sale de:
  - el borrado, del API 2.0 o del trigger;
  - el cambio de caballo, si no tengo acceso al nuevo (trigger).
  - la baja del panel, que pone `status = 0` y deja la fila (trigger de la 007, 14-Dic).
- **`removed` con `reason: "comment"`:** un comentario ajeno que se borró. Trae `idComment`, el id del comentario. Se agregó el 8-Dic al construir la app, porque sin él el teléfono no sabría cuál quitar; certificado 131/131 junto con el nombre del autor del comentario (`firstName` y `lastName`, sin correo) y `createdByName`.

**Cifras:** el que más trabajos ve tiene 991 y 5.400 lapsos (doc 06, § 4.1). Su descarga completa son 5 páginas de 200.

**Par del API actual:** `GET /api/workout/` y `POST /search`. Lo que corrige:
- el tope de 100;
- la falta de bajas;
- la descarga que pisaba lo pendiente;
- la ventana del Guest y del bloqueado.

### 4.2 `PUT /v2/workouts/:id`

**Para qué:** crear o editar un trabajo. Es idempotente.

**Entrada:**

```json
{ "baseVersion": 0, "idHorse": "…", "date": "2026-12-08T06:42:10", "utcOffset": -360, "laps": [6.53, 7.73, 8.27],
  "trainer": "…", "jockey": "…", "racecourse": "…", "surface": "Dirt", "distance": "05 Furlongs", "workoutType": "Breezing",
  "trackCondition": "good", "weatherData": { … }, "customColor": "4292927712", "isCalendar": 0,
  "comments": "…", "isVisibleComments": 1, "sessionId": null, "actualDistanceFurlongs": null }
```

- **`baseVersion`:** 0 si el teléfono nunca lo subió; si no, la `version` que vio.
- **`laps`:** los acumulados desde la raya, en segundos con centésimas, cada uno mayor que el anterior. El servidor deriva:
  - el parcial;
  - `workoutTime`, que es el último acumulado;
  - los formatos de la 2.3.1: `lap = "01"`, y `time` y `total` como `HH:MM:SS.CC`;
  - la velocidad, que la pone el trigger de la base.
- **Validación**, con los valores del API actual (líneas 53-66):
  - `surface`: `Artificial`, `Dirt` o `Turf`;
  - `distance`: de `01 Furlongs` a `10 Furlongs`, `Gate A`, `Gate B` o `02 Furlongs Plus`, que es salir en la raya (12-Dic; el API 1 no la aceptaba: `360_DATOS_231`);
  - `workoutType`: `Gallop`, `Handily`, `Breezing` o `Work` (Luis, 8-Dic: los de la 2.3.1);
  - `trackCondition`: `fast`, `good`, `yielding`, `soft`, `heavy` o `frozen`;
  - `date`: fecha y hora local sin zona;
  - `utcOffset`: entero de −720 a 840, o `null` (§ 7.5);
  - `laps`: de 1 a 30. El máximo de la base es 18;
  - `comments`: hasta 999;
  - `actualDistanceFurlongs`: de 1 a 10 o `null`;
  - `weatherData`: el esquema estricto de eAuction.
- **No admite:** `media`, `status`, `speed`, `createdBy`, `updatedBy` ni `registerDate`.

**Qué hace:**

| Caso | Respuesta |
|---|---|
| No existe, `baseVersion` 0, con caballo y soy Owner o Trainer | **Crea** el trabajo, sus lapsos y las filas de `userhorseworkout` de todos los usuarios del caballo, como el API actual (`createUserWorkoutRelationships`). Pone `isNew = 0` en mi acceso al caballo. 201 |
| No existe, `baseVersion` 0, sin caballo | Crea el trabajo; solo lo veo yo. 201 |
| No existe y el caballo no está en el servidor | 404 `PARENT_NOT_FOUND` |
| No existe y en el caballo soy Guest o estoy bloqueado | 403 `FORBIDDEN` o `ACCESS_BLOCKED` |
| No existe y `baseVersion` > 0 | 404 `WORKOUT_NOT_FOUND`: lo borraron. El teléfono lo manda a cuarentena |
| Existe y no lo veo | 404 `WORKOUT_NOT_FOUND` |
| Existe y no lo puedo editar | 403 `FORBIDDEN` o `ACCESS_BLOCKED` |
| Existe y `baseVersion` = `version` | Escribe solo lo que vino, `updatedBy` = yo. 200 |
| Reintento del alta: `baseVersion` 0, lo creé yo y es igual a lo guardado | 200 con la copia del servidor, sin escribir |
| Otra `baseVersion` | 409 `VERSION_CONFLICT`, con la copia del servidor |

**Los lapsos se escriben una sola vez,** como en eAuction (`workouts.schema.ts`, «todo menos las vueltas») y la 2.3.1, que no tiene
pantalla para editarlos:
- al crear el trabajo;
- o al ejecutar uno agendado, que no tiene lapsos (`chronometer_page.dart:4084`: `isCalendar` pasa de 1 a 0).

Si el trabajo ya tiene lapsos, mandar los mismos es un reintento y da 200; mandar otros da 409 `LAPS_LOCKED`.

**El caballo:**
- **Asignar** un trabajo sin caballo («Asignar», Luis, 8-Dic) lo puede hacer quien sea Owner o Trainer en el caballo. Se crean las filas de `userhorseworkout` de los usuarios del caballo.
- **Cambiarlo a otro caballo** (Luis, 9-Dic; doc 01) lo puede hacer quien edita el trabajo, y solo hacia un caballo donde sea Owner o Trainer. Va en 4.2b.
- **Dejarlo sin caballo** no se permite: 409 `HORSE_LOCKED`.

**El comentario del creador:** si lo manda el creador, va a `workout.comments`, que lee la 2.3.1. Si lo manda otra persona, da 400:
el suyo va por 4.4.

**El aviso:** el alta de un trabajo ejecutado o agendado avisa a los usuarios del caballo, como el API actual (`notifyWorkoutScheduled`
y `notifyWorkoutExecuted`, líneas 867 y 879; `updateWorkout` también avisa al ejecutar un agendado, línea 1104). Así no se pierde esa función mientras convivan las dos apps.
**Implementado el 8-Dic** (`workouts.notices.ts` y `shared/push.ts`), leyendo `fcm.service.js` y `push-notification.service.js` de la
copia del droplet:
- **Igual que el API 1:**
  - una fila en `notification` por destinatario;
  - el mismo título («Workout Scheduled» o «Workout Completed») y el mismo cuerpo, con la fecha M/D/YYYY;
  - el mismo `payload`: `typeElement`, `workoutId`, `idHorse` y `horseName`, que es lo que lee la 2.3.1 (`main.dart:431-562`);
  - el mismo mensaje de FCM: sonido `first_call`, canal `equitime_chronometer_id`, un hilo por caballo y la imagen.
- **Lo que corrige:**
  - **destinatarios:** quien ve el trabajo según la sección 3, con la cuenta activa y sin quien lo hizo. El API 1 avisaba a todo el caballo, también al bloqueado y al Guest que no lo ve;
  - **una sola vez:** al crearlo y al ejecutar un agendado. El API 1 avisaba en cada PUT con lapsos;
  - **la imagen:** solo de los archivos públicos.
- **Lo viejo no avisa (Luis, 12-Dic; hecho el 13-Dic):** ni fila en la bandeja ni push. El trabajo se guarda igual.
  - **No avisa:** uno hecho hace más de 24 horas, ni un agendado cuya hora ya pasó. Es lo que sube tarde: días sin señal o la importación de la 2.3.1.
  - **Un agendado que se cronometra** cuenta con la fecha de los lapsos, no con la de cuando se agendó: cronometrado hoy, avisa.
  - **La hora** es la del lugar con su `utcOffset` (§ 7.5). Sin él, la zona de la base (−300).
  - **Dónde:** `isOldNews` (`workouts.model.ts`), que usa `workouts.notices.ts` al enviar.
- **Sin hacer esperar:** va después de responder, como el push del API 1. Un error solo queda en el registro.
- **El push real se enciende solo en producción**, como el correo:
  - `PUSH_ENABLED=true` y `FIREBASE_SERVICE_ACCOUNT_PATH`, la ruta de la cuenta de servicio que ya está en el droplet;
  - fuera de producción el API se niega a arrancar con el push encendido.
- **Los tokens:** la 2.5 registra el suyo con `PUT /v2/me/push-token` (02, 3.9, como eAuction).
- **El token viejo del mismo teléfono (11-Dic, API `6d01958`):** al guardar un FID, se borra de `usertoken` el token clásico que empieza con ese FID y «:», que es el de la 2.3.1 en esa misma instalación; si no, el teléfono recibiría cada aviso dos veces. Comparación binaria. Certificado en `certify-workouts.mjs` (194/194).
- **El canal Android (11-Dic, API `9d37947`):** el FID de la 2.5 va con `equitime_avisos`, que la 2.5 crea con `first_call`; el token clásico de la 2.3.1 sigue con `equitime_chronometer_id`. La 2.3.1 creó ese canal con el sonido del sistema y un canal no cambia después de creado (`sesiones/360_PUSH_20261211.md`, hallazgo 2).

**Responde** el trabajo, sus lapsos y mis marcas, con la forma de 4.1.

**Par del API actual:**
- `POST /api/workout/` y `PUT /api/workout/:id`;
- `POST /:id/times` y `POST /:id/horse`.

Lo que corrige:
- crear en un caballo sin acceso;
- el reemplazo total que borraba `media`;
- `updatedBy` del cliente;
- los lapsos ignorados en el PUT;
- el 409 eterno de `reconcileDuplicateWorkout`;
- asignar caballo estando bloqueado.

### 4.2b Cambiar el caballo de un trabajo (Luis, 9-Dic)

Decisión del 9-Dic (doc 01; `sesiones/360_CABALLO_DEL_TRABAJO_20261209.md`; maqueta `sesiones/maqueta_cambiar_caballo_entrega1_20261209.html`).
Sirve para corregir un trabajo mal asignado.

**Quién ve el trabajo sale de su caballo** (sección 3: mi acceso al caballo del trabajo). Al moverlo de A a B:
- los usuarios de A que con B ya no lo ven **dejan de verlo**;
- los de B lo ven según su acceso;
- quien está en los dos no nota nada.

**Escritura: `PUT /v2/workouts/:id` con `idHorse` de otro caballo.**
- **Permiso:**
  - quien edita el trabajo (sección 3: el Owner, cualquiera; el Trainer, los suyos);
  - y en B, Owner o Trainer.
  - Sin acceso a B: 404 `HORSE_NOT_FOUND`; bloqueado en B: 403 `ACCESS_BLOCKED`; Guest en B: 403 `FORBIDDEN`.
- **En la misma transacción, después del `UPDATE` con su versión:**
  1. **Una baja por cada usuario de A que con B ya no lo ve** (`sync_tombstone`, `entity = 'workout'`, con su `idUser`). Así su teléfono lo quita en el siguiente `/sync/changes`, como si lo hubieran borrado. Sin esto se quedaría con una copia vieja para siempre: `CHANGES` solo manda bajas desde `sync_tombstone`.
  2. **`userhorseworkout`:** se borran las filas de esos usuarios que no tienen acceso a B; las demás pasan a B, y se suman los usuarios de B que faltan, como al asignar.
- **Sin aviso:** asignar tampoco avisa (doc 01, 9-Dic).
- **El orden de `/sync/changes`:** la baja nunca va a quien sigue viéndolo. La baja y el trabajo tienen la misma hora, y `removed` va después de `workout` en el orden `(at, kind, id)`: una baja a quien lo sigue viendo se lo borraría.

**Antes de confirmar: `GET /v2/workouts/:id/horse-change?idHorse=<B>`.**
- **Para qué:** la hoja de confirmar de la app dice quién deja de verlo (maqueta, cuadro 3).
- **Permiso:** el mismo de la escritura. No escribe nada.
- **Responde:** `{ "losing": { "count": 2, "users": [{ "idUser", "firstName", "lastName" }] } }`.
  - `count` cuenta las cuentas activas de A que lo ven hoy y con B ya no.
  - **`users` solo va si soy Owner de A.** La lista de usuarios de un caballo solo la ve su Owner (03, 4.7, `listUsers`). Un Trainer recibe `users: null` y la app dice cuántas personas son.
- **Mismo caballo:** `count` en 0.

**Par del API 1:**
- **`PUT /api/workout/:id`** escribe el `idHorse` que le manden, sin revisar el caballo nuevo y sin tocar `userhorseworkout` (`workout.controller.js:1081-1100`).
- **`POST /:id/horse`** (`assignHorseToWorkout`, línea 1550) tampoco revisa que el trabajo no tenga caballo: mueve **todas** las filas de `userhorseworkout` al caballo nuevo (también las de quien deja de verlo) y suma los usuarios que faltan.
- **Lo que corrige el 2.0:**
  - el permiso en el caballo nuevo;
  - las filas de quien deja de verlo;
  - las bajas para sus teléfonos.
- **La 2.3.1:** su pantalla nunca lo permitió («una vez asignado, solo lectura», `lote_08`). Un teléfono con la 2.3.1 de quien deja de verlo conserva su copia, porque la 2.3.1 no borra lo que baja. Si la edita, el API 1 le responde 403 (`checkWorkoutPermission` mira su acceso al caballo del trabajo) y cae en el bucle conocido `PUT 403 → POST` (`lote_11`, punto 1). Es un caso raro: se dice en las novedades.

### 4.2c Cronometrar un agendado de otro (Luis, 12-Dic)

La regla del agendador (doc 01; `sesiones/360_EN_VIVO_20261212.md`). No es un endpoint nuevo: es 4.2 con `isCalendar: 0` y `laps`.

- **Quién:** cualquier Owner o Trainer del caballo. Antes, un Trainer recibía 403 en uno ajeno y el trabajo se quedaba en su teléfono.
- **Qué cambia:** `createdBy` pasa a ser de quien lo cronometró, también cuando es el Owner. Así edita el trabajo y sube sus archivos.
- **Los comentarios:**
  - el de quien agendó pasa a su fila de `workoutcomment`, con su visibilidad;
  - el de quien cronometra va en `comments`. Si no manda uno y ya había comentado el agendado, ese pasa al trabajo, y su fila se borra con su baja.
- **Solo ejecutar:** sin lapsos, o sin `isCalendar: 0`, un Trainer sigue recibiendo 403 en uno ajeno. El Guest, 403; el bloqueado, `ACCESS_BLOCKED`.
- **Si otro ya lo cronometró:** 409 `VERSION_CONFLICT` con la copia, nunca 403. El teléfono guarda sus lapsos en un trabajo nuevo.
- **El reintento:** si se perdió la respuesta, el mismo cuerpo da 200 sin escribir ni avisar, también al ejecutar uno propio. Antes daba 409 y el teléfono creaba un segundo trabajo con los mismos lapsos.
- **El aviso** de «ejecutado» llega a los demás, también a quien agendó.

### 4.3 `PUT /v2/workouts/:id/me`

**Para qué:** mis marcas sobre el trabajo.

**Entrada:** `{ "isFavorite": true, "isNew": false }`, al menos uno.

**Quién:** quien lo ve, salvo el bloqueado (403 `ACCESS_BLOCKED`).

**Qué hace:** escribe en **todas** mis filas de ese trabajo (hay 195 repetidas). Si no tengo ninguna, crea una. Es idempotente.

- **`rating`** no entra: la 2.3.1 no tiene pantalla para calificar. Las 3.618 calificaciones quedan en la base y no se tocan.
- El favorito solo se usa hoy en el calendario de la 2.3.1.

**Par del API actual:** `POST /:id/status`.

### 4.4 `PUT /v2/workouts/:id/comments/me` y `DELETE /v2/workouts/:id/comments/me`

**Para qué:** mi comentario en un trabajo que no creé (N2).

**Entrada:** `{ "id": "…", "comments": "…", "isVisibleComments": 0 }`. El `id` nace en el teléfono. **Privado por defecto.**

**Quién:** quien ve el trabajo, también el Guest. El bloqueado no comenta. El creador escribe el suyo con 4.2.

**Qué hace:** crea o reemplaza mi fila de `workoutcomment`. Gana el último: es solo mío. `DELETE` la borra y anota la baja.

**Par del API actual:** no existe. Hoy hay un solo comentario por trabajo.

### 4.5 `DELETE /v2/workouts/:id`

**Para qué:** borrar el trabajo para todos.

**Quién:** el Owner, cualquiera; el Trainer, los suyos; en un trabajo sin caballo, el creador.

**Qué borra, en una transacción real:**
- `shareworkout` y `userhorseworkout` del trabajo;
- el trabajo, con sus lapsos y comentarios en cascada;
- y anota una baja para cada usuario que lo veía, con la copia del trabajo y sus lapsos.

Los archivos de Spaces **no se borran**, como en eAuction: el borrado de archivos tiene su interruptor (`SPACES_DELETE_ENABLED`).

**Responde** 200 `{ "removed": true }`. Si ya no existía, 200 `{ "removed": false }`: reintentar es seguro.

**Par del API actual:** `DELETE /api/workout/:id`. Lo que corrige:
- el no creador que creía borrar y solo se lo quitaba a sí mismo;
- el Trainer que borraba trabajos de otro Trainer;
- la baja que no llegaba a los otros aparatos.

### 4.6 Los archivos del trabajo

El mecanismo de subida ya existe (02-MAS, foto del perfil). Se suma el destino `workout`, como hizo eAuction el 8-Nov:
foto de 25 MB, video de 500 MB y audio de 50 MB, sin HEIC.

1. **`POST /v2/files/uploads`** con `{ purpose: "workout", contentType, size, idWorkout }`. Solo quien puede editar el trabajo.
2. El teléfono sube directo a Spaces.
3. **`POST /v2/files/uploads/complete`** con `{ ticket, audience, moment }`. El servidor anota el archivo en `workout.media`:

   ```json
   { "filename": "https://…/app/<carpeta>/workout/<uuid>.m4a", "key": "app/…", "type": "audio/mp4",
     "visibility": "team", "audience": "team", "uploadedAt": "…", "uploadedBy": "<yo>", "description": "" }
   ```

   - `filename` lleva la URL completa, que es lo que lee la 2.3.1.
   - `visibility` se escribe con el sentido de la 2.3.1: `team` si es `during` y `additional` si es `after`. Fotos y videos, `public`.
   - `audience`: `team` por defecto (N4).

4. **`PUT /v2/workouts/:id/files/audience`** con `{ ref, audience }`: quien lo subió o el Owner.
5. **`DELETE /v2/workouts/:id/files?ref=`**: quien lo subió o el Owner. Lo quita de `media`, como eAuction (`DELETE /:id/files`).

Cada cambio en `media` sube la versión del trabajo, y el teléfono lo recibe por 4.1.

**Implementado el 9-Dic (tramo de archivos, [360](../sesiones/360_ARCHIVOS_20261209.md)):**
- **Tipos:**
  - jpg, png y webp, hasta 25 MB;
  - mp4 y mov, hasta 500 MB;
  - m4a (`audio/mp4`), aac, mp3 y wav, hasta 50 MB.
- **Clave:** `app/<HMAC del usuario>/workout/<uuid>.<ext>`. Fuera de producción va a `app/qa-v2/`.
- **Tope:** 60 archivos por trabajo.
- **`moment`** solo se escribe en los audios; sin él, vale `after`.
- **Quién:**
  - **agrega** quien edita el trabajo;
  - **cambia o quita** quien subió el archivo o el Owner;
  - en un trabajo sin caballo, el creador.
- **`ref`** puede ser la clave (`key`), la URL (`filename`) o, desde el 13-Dic, uno de los nombres de un `filename` con varios separados por comas (215 en la copia): sale ese y los demás se quedan. Quitar algo que ya no está responde 200 `{ removed: false, … }`.
- **Al quitar, solo se manda a borrar del bucket lo que subió la 2.5** (bajo `app/`), y con el borrado apagado eso solo se anota. Antes de encender `SPACES_DELETE_ENABLED` hay que agregar la comprobación de eAuction de que ninguna otra fila nombre el archivo.
- **El almacenamiento** es `SpacesFileStore`, el de eAuction sin réplica, con la llave propia del API 2.0 que pone Luis.
- **Certificado el 9-Dic, 11:08, con el sí de Luis** (`scripts/certify-files.mjs`, 55/55), contra `echronometer_test` y el bucket real, en `app/qa-v2/`:
  - el objeto es privado (403) antes de confirmar, público (200) después y trae los mismos bytes;
  - la URL que arma la 2.3.1 lo abre;
  - Spaces rechaza un tamaño distinto del firmado;
  - los permisos de Owner, Trainer y Guest;
  - la versión sube y `/sync/changes` lo entrega;
  - lo de los demás no cambia;
  - la limpieza deja 0 cuentas y 0 objetos.

**Par del API actual:** la 2.3.1 sube con `POST /api/utilities/uploadfile` y manda el `media` entero en el PUT. Lo que corrige: la clave
pisada, el tipo forzado y el archivo que nunca se borraba de la lista.

### 4.7 `POST /v2/workouts/:id/share-links` y `GET /v2/share-links/workout/:code`

**Para qué:** mandar el trabajo a alguien sin cuenta (N6, N7).

**Entrada:** `{ "photos": true, "videos": false, "audios": false, "details": true }`. Son los interruptores de la 2.3.1:
`sharePhoto`, `shareVideo`, `shareAudio` y `shareMoreI`. `shareBasicI` va siempre en 1.

**Quién:** el Owner, cualquiera; el Trainer, los suyos. El Guest no comparte (Luis).

**Qué hace:**
- Si yo ya generé un enlace con la misma combinación, **devuelve el mismo** (N7).
- Si no, crea una fila en `shareworkout`, con `tokenHash` y un `id` nuevo.
- El código es un HMAC de 128 bits sobre el trabajo, el usuario y los interruptores. Así se repite sin guardarlo en claro, y se busca
  por su huella, como en eAuction.
- **No vence**, como en la 2.3.1: es un trabajo terminado que se manda al dueño o al cliente.
- Responde `{ "url": "…/v2/w/<código>" }`.

**El `GET` es público** (sin sesión). Devuelve:
- los datos básicos del trabajo, y los detalles si se pidieron;
- los lapsos;
- **solo los archivos con `audience = public`** de los tipos elegidos.

**Par del API actual:**
- `POST /:id/shared-link` y `GET /share?ref=`;
- los enlaces viejos siguen sirviendo por el API actual.

Lo que corrige:
- los `ref` repetidos;
- los archivos privados y de equipo que se veían por el enlace.

**Implementado el 8-Dic:**
- **`POST /v2/workouts/:id/share-links`** responde 201 con un enlace nuevo, o 200 con el mismo si ya existía.
  - El código son 128 bits de un HMAC con la llave del JWT, como los archivos.
  - La fila guarda `tokenHash`, `shareBasicI = 1`, `surfaceUrl` vacío e `idUserShared` vacío.
  - La URL es `${PUBLIC_BASE_URL}/w/<código>`.
- **`GET /v2/share-links/workout/:code`**, sin sesión, con `no-store` y `noindex`, devuelve:
  - siempre: el trabajo (fecha, distancia y tiempo), los lapsos y el caballo (nombre, raza, sexo, color, nacimiento, padre y madre);
  - quién lo compartió, sin el correo;
  - con «Más información»: entrenador, jinete, tipo, hipódromo, pista y su estado (textos de la 2.3.1);
  - los archivos públicos de los tipos elegidos;
  - nunca los comentarios ni el clima.
- **Como Caballos (`resolveLink`), el enlace deja de servir** si quien lo generó ya no puede compartirlo: perdió el nivel, lo bloquearon o desactivó su cuenta.
- **Como el API 1, un agendado no se muestra** hasta ejecutarse. Borrar el trabajo borra sus enlaces.
- **La página `/w/:código`** que verá quien lo recibe va aparte, con maqueta y el sí de Luis, como `/h/` en Caballos (sección 9).
  - La página del API 1 no mostraba ningún archivo, aunque la 2.3.1 ofrecía fotos, videos y audios.
  - Solo enseñaba la imagen de la pista (`surfaceUrl`, una captura que sube el teléfono), los lapsos, el entrenador, el jinete y el caballo.

### 4.7b Recibir un trabajo en la app (14-Dic-2026)

**Para qué:** con la app instalada, el enlace de un trabajo abre la app (regla de Luis del 14-Dic). Quien ya lo ve lo abre directo; quien no, lo agrega a su cuenta como «compartido».
**Fuentes:** `sesiones/360_ENLACE_TRABAJO_20261214.md`, las cinco reglas del 8-Dic y las cinco decisiones del 14-Dic (doc 01), y la maqueta aprobada (`sesiones/maqueta_recibir_trabajo_entrega1_20261214.html`).
**Par del API actual:** ninguno. La 2.3.1 guardaba el trabajo solo en el teléfono.

**La base, migración 008 (`workout_received`):**
- Una fila por persona y enlace: `idUser`, `idShare` (la fila de `shareworkout`), `idWorkout`, `isFavorite`, `createdAt` y `updatedAt`.
- Clave (`idUser`, `idShare`); índices por `idWorkout` y por (`idUser`, `idWorkout`).
- **El favorito vive aquí, no en `userhorseworkout`.** Esa tabla decide qué trabajos se conservan al borrar una cuenta (`me.repository`); una marca ajena no debe mantener vivo un trabajo.

**Cuándo vale lo recibido:** las mismas condiciones del enlace público (4.7):
- quien compartió tiene la cuenta activa y todavía puede editar el trabajo;
- el trabajo está activo y no es un agendado sin correr.

Además, solo cuenta si quien lo recibió **no lo ve por la vía normal** (regla del 8-Dic) y **no está bloqueado** en el caballo (decisión 2 del 14-Dic). Si deja de valer, desaparece del teléfono en la siguiente sincronización. La fila queda, y si vuelve a valer, vuelve.

#### `GET /v2/share-links/workout/:code/me` (con sesión)

Lo que la app muestra antes de «Agregar». No cambia nada.

| `outcome` | Cuándo | La app |
|---|---|---|
| `open` | Lo ve por la vía normal (lo creó, Owner, Trainer, Guest en su ventana), o ya lo había agregado | Abre el trabajo |
| `new` | No tiene el caballo, o el trabajo no tiene caballo | «Agregar» |
| `before` | Es Guest y el trabajo es anterior a su entrada (decisión 1) | «Agregar», con el aviso |
| `blocked` | Está bloqueado en el caballo (decisión 2) | Aviso en rojo, «Agregar» apagado |

**Responde:** `{ outcome, idWorkout, horse: { name } | null, workout: { date, utcOffset, distance, actualDistanceFurlongs, workoutTime }, sharedBy: { firstName, lastName }, options }`, donde `options` son los cuatro interruptores del enlace. Un enlace que no sirve da 404 `SHARE_LINK_NOT_FOUND`, como el público.

#### `POST /v2/share-links/workout/:code/accept` (con sesión)

- **Bloqueado:** 403 `ACCESS_BLOCKED`.
- **Lo ve por la vía normal:** no guarda nada y responde `{ outcome: "open" }`.
- **En los demás casos:** guarda la fila de este enlace (repetir es seguro) y responde `{ outcome: "added", received }`, con la forma de la lista de abajo.
  - Si ya lo había agregado con otro enlace, este suma sus interruptores (decisión 4).

#### `GET /v2/workouts/received` (con sesión)

La lista completa de lo recibido que vale. La app la pide en cada sincronización y la usa para reemplazar lo suyo. Es pequeña: en producción hay 96 enlaces en total.

Cada elemento: `{ workout, laps, me: { isFavorite }, horse: { name } | null, sharedBy, options }`; `horse` lleva el nombre, porque quien lo recibe puede no tener el caballo en el teléfono. `workout` tiene la forma de 4.1, con lo que eligió quien compartió:
- los archivos públicos de los tipos elegidos;
- «Más información» (entrenador, jinete, tipo, hipódromo, pista y su estado) solo si se eligió;
- **nunca** comentarios, el comentario del creador ni el clima.

Con varios enlaces del mismo trabajo, `options` es la suma de los que valen, y `sharedBy` es quien compartió primero.

#### `DELETE /v2/workouts/:id/received` (con sesión)

«Quitar de mi cuenta»: borra mis filas de ese trabajo. Repetirlo es seguro. Responde `{ removed: true | false }`.

#### El favorito: `PUT /v2/workouts/:id/me`

Si el trabajo no se ve por la vía normal pero está recibido y vale, `isFavorite` se guarda en `workout_received`. `isNew` no aplica a lo recibido.

**Lo que se limpia solo:**
- **Borrar un trabajo** borra lo recibido de ese trabajo.
- **Borrar una cuenta** borra lo que recibió y lo que otros recibieron por sus enlaces.

**Archivo de Apple y Android:** `/v2/w/*`, con su script, como `/v2/h/*`. Los enlaces viejos `?ref=` siguen en la página del API 1 (decisión 3).

### 4.8 Sin equivalente en el API 2.0

| Ruta del API actual | Por qué |
|---|---|
| `GET /:id`, `GET /:id/times` | Se resuelve en el teléfono, con `/sync/changes` |
| `PUT` y `DELETE /:id/times/:timeId` | Los lapsos no se editan (4.2). La 2.3.1 nunca encola esas llamadas |
| `POST /:id/share`, `GET /:id/shared-users` | Compartir con un usuario: 94 de las 95 filas no tienen destinatario |
| `POST /:id/notify` | El aviso lo da el servidor al crear (4.2) |
| `GET /stats/summary`, `GET /:id/stats` | Van con Tendencias |
| `/stream/*` | Van con el cronómetro (parte 2) |
| `/fetchallworkouts`, `/setworkout`, `/setworkoutstatus`, `/deleteworkout` y las demás legadas | Rutas viejas o sin uso |

## 5. El precedente de eAuction y las diferencias

| Punto | eAuction 2.0 | Aquí |
|---|---|---|
| Lapsos | La app manda los acumulados; el servidor deriva parcial, velocidad y etiqueta. No se editan | Igual, y además se pueden poner una vez en un trabajo agendado |
| Crear | `POST /` con el id del teléfono | `PUT /:id` con `baseVersion`, como Caballos (doc 06) |
| Editar | `PATCH /:id`, todo menos las vueltas | Igual, dentro del `PUT` y con 409 |
| Distancias | 9 salidas | Las 12 del API actual |
| Archivos | Columnas CSV de 999 caracteres | El JSON `media`, que no tiene tope |
| Comentario | Uno, del dueño del workout | Uno por persona (N2) |
| Lista | En línea, por subasta | Local primero: `/sync/changes` |

## 6. Cifras de `echronometer_test` (copia del 7-Dic, leídas el 8-Dic)

### 6.1 Trabajos
- **3.597 trabajos**, todos con `status = 1`: el API actual borra de verdad.
- 163 agendados (`isCalendar = 1`); 27 ejecutados sin lapsos.
- **Sin caballo:** 581 vacíos, 1.528 con el UUID de ceros y 6 de un caballo que no existe: **2.115 (59 %)**.
- 8 de un creador que ya no existe.
- 17 con sesión de varios caballos y 68 con `actualDistanceFurlongs`.
- 649 con clima, 1.380 con archivos y 237 con comentario (184 visibles).
- `workoutType`:
  - Breezing 3.565 (la 2.3.1 lo fija al ejecutar un agendado: `chronometer_page.dart:4063`);
  - vacío 25;
  - Handily 7.
- `surface`: Dirt 2.146, Artificial 779, Turf 636 y vacío 36.
- `distance`:
  - 05 Furlongs 2.458, 04 Furlongs 472, 03 Furlongs 205, 02 Furlongs 138 y 01 Furlongs 97;
  - Gate A 94 y Gate B 83;
  - 06 Furlongs 33, 08 Furlongs 1 y vacío 16.
- `trackCondition`: good 3.556, fast 40 y heavy 1.
- El que más creó tiene 680.

### 6.2 Lapsos
- **18.283 lapsos** en 3.408 trabajos. El número de vuelta más alto es 18.
- Formato de `lap`: `"01"` en 3.749; `"Lap nº 01"` o vacío en 14.534.
- `time`: `HH:MM:SS.CC` en 18.277 y 6 negativos (como `00:00:00.-24`).
- 20 sin número de vuelta.
- **399 grupos repetidos** de (trabajo, vuelta), en 81 trabajos: 359 son copias exactas y 40 tienen otro tiempo.
- La velocidad del trigger es 200 m por lapso: 6,53 s dan 68,5 mph. Es la decisión de Luis.

### 6.3 Marcas, enlaces y comentarios
- `userhorseworkout`: 5.309 filas.
  - **El origen de las repetidas:** al crear, el API 1 da una fila a cada usuario del caballo **y otra al creador**, sin regla
    única. El creador queda con dos (comprobado, sección 10).
  - 195 repetidas de (`idUser`, `idWorkout`).
  - 120 favoritos y 3.618 con calificación.
  - 22 trabajos sin fila de su creador.
- `shareworkout`: 95 enlaces de 49 trabajos; 94 sin destinatario.
- Comentarios: 3.413 con `isVisibleComments = 0` (56 con texto) y 184 visibles (181 con texto).

### 6.4 Archivos
- 2.004 trabajos con `media`, todos como lista JSON.
- `visibility`: `public` 1.795, `team` 765 y `additional` 187.
- **`moment`, la regla para lo viejo** (360, § 23):
  - `team` = durante;
  - `additional` guardado a menos de 5 s de otro archivo del mismo trabajo = durante (23);
  - el resto de `additional` = después (164);
  - fotos y videos no llevan momento.
- En 10 archivos quien subió no es el creador.

## 7. La base: migración 003

**Archivos** (`api_echronometer_v2`):
- `migrations/003_workouts.sql`: la puede aplicar el usuario de la copia;
- `migrations/003b_workouts_triggers.sql`: los triggers, con root;
- `scripts/check-003.mjs`: `dry-run` (solo lee) y `verify` (después de aplicar);
- `scripts/droplet/m003b_triggers_test.sh` (app): aplica la 003b con el método de la 002b.

**Todo es aditivo:** columnas, índices y una tabla nuevas. **No hay relleno:** ninguna fila existente cambia de valor.

### 7.1 `003_workouts.sql`

| # | Cambio | Para qué | Efecto en el API actual |
|---|---|---|---|
| 1 | `workout`: `updatedAt DATETIME(3)` automático, `version INT DEFAULT 1` y los índices (`updatedAt`, `id`) y (`createdBy`, `updatedAt`, `id`) | El cursor, los conflictos y los trabajos sin caballo | Ninguno: no los conoce y los llena la base |
| 2 | `userhorseworkout`: `updatedAt` automático y el índice (`idUser`, `idWorkout`) | El cursor de mis marcas | Ninguno |
| 3 | `shareworkout`: `tokenHash CHAR(64) NULL` UNIQUE, `updatedAt` y el índice (`idWorkout`, `idUser`) | Los enlaces del API 2.0 y su reutilización | Sus filas quedan con `NULL`: son los enlaces viejos |
| 4 | Tabla `workoutcomment`: (`idWorkout`, `idUser`) UNIQUE, llaves en cascada a `workout` y a `user` | Un comentario por persona (N2) | Ninguno. Se borra solo con el trabajo y con la cuenta |

**Por qué no hay regla única** en `userhorseworkout` (195 repetidas) ni en `workouttime` (399 grupos): ponerla exige borrar filas,
y la base solo crece. El API 2.0 vive con ellas (4.3 y 7.4).

### 7.2 `003b_workouts_triggers.sql`: los triggers

| Trigger | Qué hace |
|---|---|
| `trg_workout_version` (BEFORE UPDATE) | `version + 1` en cada cambio, también los del API actual y del panel |
| `trg_workouttime_touch_insert` (AFTER INSERT en `workouttime`) | Mueve `workout.updatedAt`: la 2.3.1 sube los lapsos en llamadas aparte, a veces mucho después |
| `trg_workouttime_touch_update` (AFTER UPDATE en `workouttime`) | Lo mismo, para un lapso cambiado |
| `trg_workout_tombstone` (BEFORE DELETE) | Anota la baja con la copia del trabajo **y de sus lapsos**, y una por cada usuario del caballo y el creador |
| `trg_workout_horse_change` (AFTER UPDATE) | Si el trabajo cambia de caballo, anota la baja a quienes tenían el caballo anterior y no el nuevo |
| `trg_workout_status_off` (AFTER UPDATE, **migración 007**, 14-Dic) | Si `status` pasa de 1 a otro valor (la baja del panel), anota la baja, sin copia, a los del caballo y al creador. Recuperarlo (`status = 1`) lo vuelve a entregar después de su baja. En `echronometer_test` y en producción (14-Dic, 18:28) |

- **No hay trigger en la baja de un lapso, a propósito.** El API actual borra lapsos con
  `DELETE FROM workouttime WHERE idWorkout IN (SELECT id FROM workout …)` (`horse.controller.js:739`, `migration.controller.js:365`).
  Un trigger que tocara `workout` ahí haría fallar el borrado del caballo y de la cuenta (error 1442 de MySQL). La 2.3.1 nunca borra
  un lapso suelto: su cola solo encola altas (`workout_repository.dart:1056`).
- **Efecto colateral de los de lapsos:** al mover `workout`, también se mueve `lastAccessDate`, que tiene `ON UPDATE`. El API actual
  la devuelve, pero no ordena ni filtra por ella.
- **Necesitan root**, como la 002b. Sin ellos, el API 2.0 funciona, pero no ve las versiones, los lapsos tardíos ni las bajas que
  hacen el API actual y el panel.

### 7.3 Quién escribe hoy en estas tablas, y cómo le afecta la 003

| Dónde (API actual) | Qué hace | Con la 003 y la 003b |
|---|---|---|
| `createWorkout` | `INSERT` del trabajo, sus lapsos y `userhorseworkout` | Igual. Con la 003b, cada lapso mueve el trabajo: la versión sube de 1 a 1 + lapsos |
| `updateWorkout`, `assignHorseToWorkout` | `UPDATE` | Igual. Con la 003b, suben la versión y avisan del cambio de caballo |
| `createWorkoutTime`, `updateWorkoutTime`, `migration.service.js:497` | `INSERT` o `UPDATE` de un lapso | Igual; mueven el trabajo |
| `deleteWorkoutTime` | `DELETE` de un lapso | Igual; sin trigger. Nadie lo llama |
| `deleteWorkout`, `deleteHorse`, borrado de cuenta | `DELETE` | Igual. Con la 003b, anotan la baja para la 2.5 |
| `toggleWorkoutStatus` | `UPDATE` o `INSERT` de `userhorseworkout` | Igual; mueve mis marcas |
| `shareWorkoutLink` | `INSERT` en `shareworkout` | Igual. Queda sin `tokenHash`: es un enlace viejo |

**El API 2.0 ya escrito** (Caballos y Más) borra lapsos con una lista de ids (`horses.repository.ts:283`, `me.repository.ts:250`), no
con subconsulta, así que tampoco choca. Al implementar Trabajos, borra el trabajo y deja que la cascada borre los lapsos, para que la
baja guarde su copia.

### 7.4 Los lapsos se normalizan al leer

Como eAuction, que convierte al leer (`toHundredths`), y sin columnas nuevas que solo un trigger mantendría al día:

1. El número de vuelta sale de los dígitos de `lap` (`"Lap nº 03"` → 3).
2. Las copias exactas (mismo número, `time` y `total`) se cuentan una vez: son los 359 grupos.
3. El orden es el del acumulado (`total`). Así se ordenan las 20 vueltas sin número y los 40 grupos con otro tiempo, y las vueltas se
   numeran 1, 2, 3…
4. `timeMs` se recalcula como diferencia de acumulados. Así se corrigen los 6 negativos sin tocar la base.

La certificación pasa la regla por los 18.283 lapsos y lista los 81 trabajos con repetidos, para que Luis vea unos cuantos.

### 7.5 `004_workout_utc_offset.sql`: la zona horaria (Luis, 8-Dic)

- **La decisión** (doc 01, 8-Dic): la hora principal sigue siendo la del lugar; si quien mira está en otra zona, ve las dos.
- **La columna:** `workout.utcOffset SMALLINT NULL`, en minutos (Costa Rica: −360). La toma el teléfono al cronometrar y no cambia después.
  - **Hora exacta:** `date − utcOffset`. Sirve para el orden, el «Hoy» y la ventana del Guest.
  - **Trabajos viejos:** quedan en NULL y se muestran como hoy.
- **Qué afecta:**
  - **la base:** el ALTER no toca filas, así que no dispara `trg_workout_version` ni mueve `updatedAt`. No lleva triggers y la aplica el usuario de la copia;
  - **el API actual:** no conoce la columna y no cambia;
  - **el API 2.0:** la valida (entero de −720 a 840) en el alta y la devuelve en `/sync/changes`.
- **Orden:**
  1. `scripts/check-004.mjs dry-run`;
  2. `scripts/test-db.mjs migrate migrations/004_workout_utc_offset.sql`;
  3. `scripts/check-004.mjs verify`, con la misma huella de `workout`.
- **En el API 2.0** (9-Dic):
  - **4.2** la acepta como un campo más. El teléfono la manda al cronometrar, junto con `date`;
  - **4.1** la devuelve;
  - **la ventana** (`VISIBLE`, en `workouts.repository.ts`): con desfase compara los segundos UTC del trabajo (`date − utcOffset`) contra `UNIX_TIMESTAMP` de `firstAccessAt` o `accessChangedAt`, que la base guarda en su zona (EST, −300). Sin desfase, la regla de siempre. Vale igual para el aviso, que usa la misma ventana;
  - **la baja** guarda `utcOffset` en su copia del trabajo.
- **En el teléfono** (9-Dic):
  - el alta (`WorkoutsRepository.create`) guarda el desfase del teléfono al cronometrar, y viaja en el PUT como un campo más. Se fusiona en un 409 y cambia junto con la fecha;
  - **la hora exacta** (`workoutInstant`) ordena el carrusel y decide el filtro de días y la ventana local del Guest y del bloqueado, contra las fechas del acceso, que llegan en UTC. Sin desfase, como siempre;
  - **las dos horas:** si quien mira está en otra zona, «Hoy · 6:42 a. m., hora del lugar (7:42 a. m. aquí)». Si aquí ya es otro día, la hora de aquí lleva su fecha. El «Hoy» y el «Ayer» del texto son los del lugar, para que la fecha y la hora mostradas no se contradigan.

## 8. Resuelto por precedente

| Punto | Se aplica | Fuente |
|---|---|---|
| Ids del teléfono, `PUT` idempotente, `baseVersion` y 409 con la copia | Igual | Doc 06; Caballos |
| El trabajo viaja con sus lapsos, y el servidor deriva parcial y velocidad | Igual | eAuction, `workouts.schema.ts`; doc 06, § 4.1 |
| Los lapsos no se editan | Una sola vez, también al ejecutar un agendado | eAuction; `chronometer_page.dart:4084` |
| Borrado físico, con baja | Igual | API actual (`deleteWorkout`); doc 06, abierto 3 |
| Sin caballo: tres formas, una sola en la 2.5 (`null`) | Sin tocar la base | Doc 06, abierto 4; 360, § 11.5 |
| Ventana del bloqueado por la fecha del trabajo | `workout.date` | API actual, `searchWorkouts`, línea 514 |
| Las filas de `userhorseworkout` de todos los usuarios del caballo al crear | Se siguen escribiendo: la 2.3.1 las usa para «Nuevo» | API actual, `createUserWorkoutRelationships` |
| El aviso al crear | Se conserva, también al ejecutar un agendado | API actual, líneas 867, 879 y 1104; no perder funciones de la 2.3.1 |
| `rating` | No entra: la 2.3.1 no tiene pantalla | Lectura de la 2.3.1 |
| Enlace con huella y código de 128 bits | Igual, sin vencimiento y reutilizable | eAuction, `shares`; N7 |
| Archivos: el mecanismo de Más, un destino más; el JSON `media` con `filename` y `key` | Igual | eAuction (8-Nov); 360, § 4.2 |
| La base solo crece | Columnas, índices y una tabla; sin relleno | Doc 01, 7-Dic |

## 9. Abierto, para Luis

1. ~~Aplicar la 003 en `echronometer_test`~~: **hecho el 8-Dic con el sí de Luis** (sección 10). En producción, solo al lanzar,
   con script auditado y su sí.
2. ~~Aplicar la 003b~~: **hecho el 8-Dic** con `scripts/droplet/m003b_triggers_test.sh --apply` (root, método de la 002b).
3. **Las bajas dobles.** Como en Caballos (03, § 9.2), con los triggers una baja del API 2.0 queda anotada dos veces. Al teléfono no le
   afecta. Se corrige en el lanzamiento, con la 003b obligatoria.
4. **La página `/w/:código`** de quien recibe el enlace: maqueta antes del código, como eAuction (`/s/`) y Caballos (`/h/`). Su
   imagen de la pista (`surfaceUrl`) necesita el almacenamiento.
5. **El push en producción:** apuntar `FIREBASE_SERVICE_ACCOUNT_PATH` a la cuenta de servicio que ya usa el API 1 en el droplet.
   Es escritura en el droplet: va con el sí de Luis.

## 10. Pruebas y certificación

**Postman (8-Dic, 20:04):** la colección «Equitime Chronometer API 2.0» tiene 15 peticiones nuevas de Trabajos (46 a 60), antes de borrar el caballo y la cuenta:
- agendar con el id del teléfono, el reintento, y correrlo cuando llegan los lapsos;
- `LAPS_LOCKED`, `VERSION_CONFLICT` con la copia del servidor y `PARENT_NOT_FOUND`;
- editar, el favorito y el comentario propio por la ruta ajena (400);
- el enlace, el mismo enlace otra vez, la vista pública sin sesión (sin comentarios, clima ni correo), borrar dos veces y el enlace del trabajo borrado (404).

La versión se toma de la respuesta, porque los lapsos la suben en la base (003b). Resultado: **68/68 de punta a punta** con `scripts/postman-e2e.mjs` contra `echronometer_test`. Publicada con `postman-sync.mjs`.

### Ensayo en seco (8-Dic-2026, 17:19)

`check-003.mjs dry-run` en `echronometer_test`: **27 de 27**, sin escribir nada.
- `sync_tombstone` existe (la 002 está aplicada).
- Ninguna pieza de la 003 existe todavía.
- `workout.id` y `user.id` son `varchar(36)` con la misma intercalación, así que las llaves de `workoutcomment` se pueden crear.
- El usuario de la copia tiene ALTER, CREATE, INDEX y REFERENCES. No puede crear triggers: la 003b la corre root.
- Lo que hay:
  - 3.597 trabajos;
  - 5.309 marcas, 195 repetidas;
  - 95 enlaces;
  - 18.283 lapsos.
- Huellas de `workout`, `userhorseworkout` y `shareworkout`, para comparar con `verify`: `3597/1348707629`, `5309/721402496` y
  `95/966141034`.
- Triggers que ya hay: los 2 de velocidad de `workouttime`.

### Aplicación (8-Dic-2026, de 17:30 a 17:49, con el sí de Luis)

1. **`check-003.mjs dry-run`** otra vez: 27 de 27.
2. **`test-db.mjs migrate migrations/003_workouts.sql`:** 4 sentencias aplicadas, sin errores.
3. **`check-003.mjs verify`:** **21 de 21.**
   - Las piezas tienen el tipo esperado; `workoutcomment` nace vacía y sus llaves van en cascada.
   - Las huellas de `workout`, `userhorseworkout` y `shareworkout` son **idénticas** a las del ensayo: no se pisó ni `lastAccessDate`.
4. **`m003b_triggers_test.sh`:** en seco, y después `--apply`.
   - Quedaron los 5 triggers, de `root@localhost`, junto a los 2 de velocidad, que no se tocaron.
5. **Sin regresiones.** Se repitieron las certificaciones que borran caballos y cuentas con trabajos, que es donde los triggers
   podían chocar:
   - `certify-horses.mjs` **89 de 89**;
   - `certify-more.mjs` **83 de 83**.
   - En esos borrados, `trg_workout_tombstone` anotó 3 copias de trabajo, cada una con sus lapsos, y 4 bajas por usuario.
   - No quedó ninguna cuenta `cert-*`.

Se usó un túnel propio y se cerró al terminar.

### Línea de base del API 1 (8-Dic-2026, 18:17)

**El método es el de eAuction (`scripts/compare-v1/`):**
- una copia local del API 1 en el puerto 4901, contra `echronometer_test`;
- la copia se trajo del droplet sin `.env`, `config/` (`.p8`, `.p12` ni la cuenta de servicio de Firebase) ni respaldos;
- el correo es un simulador y Firebase no arranca: no sale nada;
- las cuentas son `cert-*@example.invalid`, y se borran al final.

**`workouts.mjs v1`: 38 de 38.** Lo que el API 1 hace de verdad:

| Caso | API 1 |
|---|---|
| Crear con 3 lapsos | Guarda `"01"` y `HH:MM:SS.CC`. La velocidad la pone el trigger (34,416 mph en 13,00 s). Con la 003b, la versión queda en 4 |
| Reparto de `userhorseworkout` | 5 filas para 4 accesos: el creador, repetido |
| Crear sin acceso al caballo | **201** (fallo) |
| Crear siendo Guest | **201** (fallo) |
| El Guest ve un trabajo anterior a su acceso | **Sí** (fallo) |
| El bloqueado ve uno posterior a su bloqueo | **Sí**, por la fila del reparto (fallo) |
| Comentario privado y archivo privado | **Le llegan al Guest** (fallo) |
| El Owner edita el del Trainer | 200 |
| El Guest edita | 403 |
| PUT sin `media` | **Borra los archivos** de la lista |
| PUT con otros lapsos | Los ignora |
| El bloqueado marca favorito | 200 |
| El bloqueado asigna caballo a su trabajo sin caballo | **200** (fallo) |
| Enlace del Owner y del Guest | 200 y 403 |
| `GET /share?ref=` | 200 en HTML. En esta prueba no mostró el archivo privado |
| El Guest borra | 403 |
| El Owner borra el del Trainer | 200, pero el trabajo **sigue** |
| El creador borra | Lo borra. La copia de la baja sale **sin lapsos**: los borra antes (línea 1202) |

**Tiempos del API 1,** mediana de 5 con el túnel:

| Operación | API 1 |
|---|---|
| Crear con 3 lapsos | 2.984 ms |
| Editar | 1.693 ms |
| Favorito | 407 ms |
| Borrar | 1.176 ms |
| Una página de 100 | 1.173 ms |
| **Descarga completa del que más ve:** 1.001 trabajos, 11 páginas y 2,6 MB | **12.696 ms** |

### API 2.0: `certify-workouts.mjs` (8-Dic-2026, 18:45)

**El módulo** (`src/modules/workouts/`):
- `PUT /workouts/:id`: crear, editar, reintentar, ejecutar un agendado y asignar caballo (4.2);
- `PUT /workouts/:id/me`: las marcas (4.3);
- `PUT` y `DELETE /workouts/:id/comments/me`: los comentarios (4.4);
- `DELETE /workouts/:id`: el borrado (4.5);
- Trabajos y comentarios viajan en `/sync/changes` junto con Caballos (`ChangeSource`, mezcla ordenada por `at`, tipo e id).

**Certificación contra `echronometer_test`: 85 de 85.** Con los triggers de la 003b, cuentas `cert-*` y huellas de las 9 tablas
que toca. Lo de los demás no cambió, ni durante la prueba ni después de limpiar. Cubre:
- la matriz de la sección 3: Owner, dos Trainers, Guest (5 días), bloqueado (10 días) y un usuario sin acceso;
- las ventanas del Guest y del bloqueado, el trabajo sin caballo y el Guest que pasa a Owner y recibe los trabajos viejos;
- lapsos `"01"` y `HH:MM:SS.CC`, y las 3 velocidades del API 2.0 iguales a las del trigger (34,416 mph en 13 s);
- reparto de 5 filas para 5 usuarios, **sin el creador repetido**;
- reintento del alta sin escribir, 409 con la copia del servidor, `LAPS_LOCKED`, `HORSE_LOCKED`, el agendado que recibe sus lapsos;
- editar sin `media` **no** borra los archivos; el Owner ve el archivo privado del Trainer;
- comentario privado que al Owner le llega vacío, visible después, uno por persona y su baja;
- borrado: trabajo, lapsos, marcas y comentarios fuera; la copia de la baja **con sus 3 lapsos**; una baja por cada uno de los 5;
- **ninguna** baja de caballo ni de acceso al borrar un trabajo: la corrección de Caballos (`entity IN ('horse','userhorse')`).

**Regresión por la mezcla en `/sync/changes`:** Caballos **89/89** y Más **83/83**.

**Lo que el API 2.0 corrige del API 1** (misma prueba, otro resultado):

| Caso | API 1 | API 2.0 |
|---|---|---|
| Crear sin acceso al caballo | 201 | 404 `PARENT_NOT_FOUND` |
| Crear siendo Guest | 201 | 403 `FORBIDDEN` |
| El Guest ve un trabajo anterior a su acceso | Sí | No |
| El bloqueado ve uno posterior a su bloqueo | Sí | No |
| Comentario privado ajeno | Le llega al Guest | Le llega vacío |
| PUT sin `media` | Borra los archivos | Los conserva |
| PUT con otros lapsos | Los ignora en silencio | 409 `LAPS_LOCKED` |
| El bloqueado marca favorito o asigna caballo | 200 | 403 `ACCESS_BLOCKED` |
| El Owner borra el del Trainer | 200, y el trabajo sigue | 200, y se borra |
| Copia de la baja | Sin lapsos | Con sus lapsos |
| Reparto | El creador, repetido | Una fila por usuario |

**Tiempos,** mediana de 5 por el mismo túnel (una ida a la base cuesta 121 ms):

| Operación | API 1 | API 2.0 | |
|---|---|---|---|
| Crear con 3 lapsos | 2.984 ms | 1.573 ms | −47 % |
| Editar | 1.693 ms | 1.053 ms | −38 % |
| Favorito | 407 ms | 528 ms | +30 % |
| Borrar | 1.176 ms | 1.568 ms | +33 % |
| Descarga completa del que más ve | 12.696 ms (1.001 trabajos, 11 páginas de 100, 2,6 MB, por HTTP) | 6.289 ms (990 trabajos y 5.366 lapsos, 6 páginas de 200, 1,6 MB, sin HTTP) | −50 % |

- **Primera medición:** favorito tardaba 1.577 ms y la descarga 8,2 s.
  - **El arreglo:**
    - el contexto de un trabajo hace sus 3 consultas a la vez;
    - la cuenta y el trabajo se leen a la vez (precedente: eAuction, `workouts.service`);
    - favorito responde con lo ya leído;
    - `setMarks` es un UPDATE directo.
  - **Sin cambiar ningún resultado:** 85/85 antes y después.
- **Favorito, +121 ms:**
  - el API 2.0 comprueba la sesión, la cuenta y la ventana de acceso;
  - el API 1 solo escribe.
  - Es una ida más, el precio de la regla de visibilidad.
- **Borrar, +392 ms:**
  - el API 2.0 anota las bajas que el API 1 no anota;
  - mientras la 003b no sea obligatoria, las anota dos veces (sección 9.3);
  - al lanzar, con la 003b obligatoria, salen dos idas.
- **Por qué son tiempos de túnel:** las cifras salen de la Mac, a 121 ms por ida. En el droplet, con la base al lado, cada ida cuesta
  menos de 1 ms. Allí pesa el número de idas, no su costo.
- **La descarga se compara con cautela:**
  - el API 2.0 no se puede llamar con la sesión del usuario real, así que se midió dentro del proceso;
  - los 11 trabajos de diferencia son los que la ventana del 04 ya no le muestra.

### Compartir y el aviso: `certify-workouts.mjs` (8-Dic-2026, 19:05)

**128 de 128.** El push va a un simulador que anota los tokens: no sale nada. Caballos sigue en 89/89 y Más en 83/83. Lo nuevo:
- **El token de push:**
  - los 6 usuarios lo registran con `PUT /me/push-token` y queda como `fcm`;
  - antes no existía la ruta, y `PushTokens.save` lo habría guardado como `device`, que el envío no lee.
- **Destinatarios del aviso:**
  - el trabajo de hace 30 días llega a Owner, el otro Trainer y el bloqueado, que sí lo ve; no al Guest;
  - el de ayer llega a los dos Trainers y al Guest; no al bloqueado;
  - el push va a los tokens de esos mismos tres;
  - uno sin caballo no avisa a nadie.
- **Cuándo avisa:**
  - el reintento del alta no avisa otra vez;
  - agendar y ejecutar avisan una vez cada uno;
  - editar después no avisa.
- **Lo que lee la 2.3.1:** el título, el cuerpo y el `payload` son los del API 1.
- **Crear el enlace:**
  - quién puede, quién no y con qué código;
  - el mismo enlace y una sola fila;
  - la fila queda como la de la 2.3.1 y el código no está en la base.
- **La vista pública:**
  - sin sesión, sin caché y sin indexado;
  - el audio privado no sale, ni los comentarios ni el correo;
  - el enlace muere si quien lo generó baja a Guest y vuelve con su permiso;
  - un trabajo borrado ya no se abre y se lleva sus enlaces;
  - los enlaces de Caballos siguen pidiendo sesión.
- **Otros usuarios:** la tabla `notification` (269 filas) quedó con la misma huella.

### Zona horaria: `certify-workouts.mjs` (9-Dic-2026, 07:58)

**152/152**, con la sección «7.5 zona horaria» nueva (16 casos). La base corre en −300 (EST). Cada caso cae de un lado u otro de la ventana según traiga o no desfase:
- uno 30 min después del primer acceso del Guest, en −240, es 30 min **antes** en hora exacta: el Guest no lo ve; sin desfase, sí;
- uno 30 min antes, en −360 (Costa Rica), es 30 min **después**: el Guest lo ve;
- el bloqueado no ve el de Costa Rica que en hora exacta es posterior a su bloqueo;
- en −300, igual que siempre;
- 841 y −360,5 dan 400;
- `/sync/changes` trae el desfase, o `null`;
- las huellas de los demás no cambian (`workout` 3597).

Pruebas del API: 169/169.

### Cambiar el caballo: `certify-workouts.mjs` (9-Dic-2026, 13:40)

**189/189**, con las secciones «4.2b» nuevas (37 casos), con los triggers de la 003b presentes. El caso: el Trainer crea un trabajo de
ayer en el primer caballo y lo pasa a un segundo caballo del Owner donde él también es Trainer. El otro Trainer y el Guest no están
en el segundo.
- **Vista previa:**
  - el Owner del caballo actual recibe 2 con nombre (`guest`, `trainer2`);
  - el Trainer recibe 2 con `users: null`;
  - al mismo caballo, 0; y si se devolviera al primero, 0.
  - Rechazos: Guest y otro Trainer, 403 `FORBIDDEN`. Caballo sin acceso, 404 `HORSE_NOT_FOUND`; donde es Guest, 403 `FORBIDDEN`; donde está bloqueado, 403 `ACCESS_BLOCKED`. Sin `idHorse`, 400; trabajo inexistente, 404.
- **Rechazos del cambio:** los mismos códigos y 409 `HORSE_LOCKED` al quitarlo. Tras ellos, la misma versión, el mismo caballo y ninguna baja.
- **El cambio**, 200:
  - la respuesta y la base traen el caballo nuevo;
  - las marcas quedan solo para el Owner y el Trainer, todas en el caballo nuevo (el bloqueado también tenía la suya, como en el reparto de 4.2);
  - ninguna baja a quien lo sigue viendo;
  - el mismo caballo otra vez no escribe;
  - ningún aviso.
- **Las bajas:**
  - 5 filas para 3 usuarios: el otro Trainer y el Guest, dos veces cada uno (las bajas dobles de 9.3, la del API 2.0 y la del trigger `trg_workout_horse_change`);
  - y una al bloqueado, que pone el trigger aunque nunca tuvo el trabajo. Al teléfono no le afecta: quita lo que no tiene.
  - Sin la 003b serían 2 filas; el script espera una u otra cifra según los triggers.
- **Sincronía:** al Owner y al Trainer les llega el trabajo con el caballo nuevo y sin baja. Al otro Trainer y al Guest, la baja sin el trabajo. El que lo perdió, al marcarlo, recibe 404.
- **Tiempos de túnel:** vista previa, 763 ms; el cambio, 1864 ms (la transacción: actualizar, bajas, marcas y reparto).
- La limpieza deja 0 cuentas `cert-*`, y las huellas de los demás no cambian.

Primera corrida: 185/188. Los 3 fallos eran del script, que no contaba las bajas del trigger ni la marca del bloqueado; el API no cambió.

Pruebas del API: 184/184.

### La regla del agendador: `certify-workouts.mjs` (12-Dic-2026, 11:46)

**219/219** contra la base de copia, con 23 casos nuevos: «4.2c» (22) y el número del ícono (08-AVISOS, § 4). Las huellas de los
datos de otros usuarios, sin cambios. `npm run check`: 212/212.

### Lo viejo no avisa: `certify-workouts.mjs` (13-Dic-2026, 09:11)

**247/247** contra la base de copia, con la sección «4.2 viejos»: hechos de hace 30 días, 20 días y 25 horas, y un agendado vencido,
sin aviso; hechos de hace 20 y 23 horas y un agendado para dentro de una hora, con aviso. La misma hora de reloj cae de un lado u
otro según su desfase. `npm run check`: 235/235. Las huellas de los datos de otros usuarios, sin cambios.

### Lo que falta

1. La página `/w/:código`, con maqueta (sección 9.4), y el push en producción (sección 9.5).
2. Los archivos (4.6), cuando exista el almacenamiento: hoy la subida responde 503.
3. Las peticiones de Postman.
4. Al lanzar: la 003 y la 003b en producción con script auditado y el sí de Luis, y quitar las bajas dobles (sección 9.3).
