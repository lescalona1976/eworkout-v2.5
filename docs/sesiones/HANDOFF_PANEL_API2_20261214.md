# Panel PHP de eWorkout · Qué cambia con la app 2.5 y el API 2.0

14-Dic-2026. Para la sesión que mantiene el panel (`/var/www/apps/eworkout`).

**Qué se te pide ahora: un plan, no código.** Lee esto, haz tu propio 360 sobre el panel y entrega el plan en
`docs/06_PLAN_PANEL_API2.md`. Luis lo valida con la sesión de la app 2.5 antes de que cambies nada. **Cada cambio en producción
necesita el sí de Luis**, con respaldo previo y vuelta atrás.

Las líneas citadas son del commit `b6e1c43`. Si el archivo cambió, busca el código, no la línea.

## 1. Qué pasó

- Desde el 13-Dic corre un API nuevo, el **API 2.0**, contra la **misma base `echronometer`** que usa el panel. Lo usa la app 2.5,
  que aún no está en las tiendas. La 2.3.1 sigue con el API 1.
- La 2.5 **guarda primero en el teléfono** y después sincroniza. Lo que el panel cambia en la base tiene que llegar a esos teléfonos.
- **Una cuenta, un teléfono:** cada cuenta tiene un número máximo de aparatos (1, salvo excepción).
- Las migraciones solo agregaron tablas, columnas, índices y triggers. Ninguna columna que usa el panel se quitó ni cambió de nombre.

**En producción el 14-Dic, 13:58:** 862 usuarios (848 activos), 499 caballos, 3601 trabajos, 271 avisos y 672 filas en `usertoken`.
De esas, 2 son de la 2.5. Hay 2 sesiones de la 2.5, 3 excepciones de aparatos y 0 bloqueos.

**Para consultar, en `docs/api_v2/`:** los contratos del API 2.0 y, en `migraciones/`, el SQL exacto. Son copias del 14-Dic: si algo no
coincide, manda la base. No hace falta leerlos completos; cada punto de abajo se entiende solo.

| Archivo | Para qué puntos |
|---|---|
| `01-ACCESO.md`, `001_access.sql` | A3, B2, C1, C2 |
| `02-MAS.md` | B1, B5 (perfil, aparatos, borrar la cuenta) |
| `03-CABALLOS.md`, `002*.sql` | B3 |
| `04-TRABAJOS.md`, `003*.sql`, `004_workout_utc_offset.sql` | B5, C3 |
| `08-AVISOS.md`, `005*.sql` | A1, A2 |
| `09-EN_VIVO.md`, `006_live.sql` | C3 |

## 2. Resumen de cambios

| # | Qué | Prioridad |
|---|---|---|
| A1 | El envío de avisos no llega a la 2.5 | **Antes de que prueben la 2.5** |
| A2 | Un aviso repetido por cada aparato de la persona | **Antes de que prueben la 2.5** |
| A3 | «Quitar el gate» no sirve para la 2.5 | **Antes de que prueben la 2.5** |
| B1 | Borrar un usuario: dice que lo borró aunque falle, y deja datos sueltos | Antes de publicar la 2.5 |
| B2 | Cambiar la contraseña no cierra las sesiones de la 2.5 | Antes de publicar la 2.5 |
| B3 | Un caballo creado en el panel no le llega a nadie | Antes de publicar la 2.5 |
| B4 | Tres escrituras pisan el último acceso del usuario | Antes de publicar la 2.5 |
| B5 | El panel arma mal la dirección de algunos archivos | Antes de publicar la 2.5 |
| C1 | Ver y liberar aparatos, y dar excepciones | Antes de publicar la 2.5 |
| C2 | Versión mínima de la app | Después |
| C3 | Trabajos: comentarios, agendados, hora del lugar | Después |
| C4 | Tablero y reportes | Después |

## 3. Fase A: avisos y verificación

### A1. El aviso tiene dos tipos de destino

**Por qué.** La 2.5 registra en `usertoken` un **FID** (Firebase Installation ID): 22 caracteres `[A-Za-z0-9_-]`, sin «:». La 2.3.1
registra el token clásico, más largo y con «:». Los dos llevan `tokenType = 'fcm'`. Firebase pide el FID en `message.fid`, y el
token clásico, en `message.token`. El panel lo manda todo en `token`.

**Dónde.** `src/common/function.php`, en `sendFCMNotification` (línea 420).

**Cómo.** Es el mismo cambio que ya funciona en el panel de eAuction desde el 16-Nov:

```php
(preg_match('/^[A-Za-z0-9_-]{22}$/', $token) ? 'fid' : 'token') => $token,
```

**Sonido, a decidir en tu plan:** el panel no manda sonido. En iPhone el aviso llega callado; en Android usa el canal de la app. El
API 2.0 manda en iOS `apns.payload.aps.sound = 'first_call.caf'`. Para la 2.5 en Android, el canal es `equitime_avisos`; para la
2.3.1, `equitime_chronometer_id`.

### A2. Una fila por persona, no por aparato

**Por qué.** `notification.php` (150–200) recorre `usertoken` y guarda una fila en `notification` por cada envío que salió bien. Quien
tiene tres aparatos ve el mismo aviso tres veces en la bandeja de la 2.5.

**Cómo.**
- Agrupa por `idUser`: un envío por destino y **una sola fila** por persona si al menos un envío salió bien.
- Genera **un** `idNotification` por envío del panel. Guárdalo en todas sus filas y mándalo también en `data.idNotification`. Así lo
  hace el API 2.0. No hay índice único en esa columna: las filas de distintas personas pueden compartirlo.
- Filtra `t.tokenType = 'fcm'`, como los dos API. La columna vale `device` si no se indica.
- No repitas un destino que esté en dos cuentas. Compara distinguiendo mayúsculas: la columna no lo hace.
- Conserva `payload.type = 'manual_notification'` e `imageUrl`: la bandeja de la 2.5 muestra el título, el texto y esa foto.
- Cuando Firebase responda que un destino ya no existe (`UNREGISTERED`), propón si se borra esa fila. No borres por otros errores.

**Columna nueva:** `notification.archivedAt`. La persona archiva, no borra. El historial puede mostrar Leído, Sin leer y Archivado.
`status = 1` es leído. El 13-Dic se marcaron como leídas las filas viejas: ese estado no prueba que alguien las leyera.

### A3. En la 2.5 solo cuenta `emailVerified`

**Por qué.** El API 2.0 no mira `emailGraceUntil`. Con `emailVerified = 0`, la 2.5 no abre sesión: manda un código al correo y lo pide.
Por eso, para alguien que usa la 2.5:

| Botón del panel | 2.3.1 | 2.5 |
|---|---|---|
| Clear gate | Entra | **No cambia nada** |
| Extend grace | Entra durante 7 días | **No cambia nada** |
| Mark verified | Entra | Entra |

**Cómo.** Que la pantalla lo diga y que «Mark verified» sea la salida para la 2.5. No quites los otros dos mientras viva la 2.3.1.

**Cuidado con la tarjeta de bloqueados del tablero:** cuenta 571. Para la 2.5 no son bloqueos; esas personas reciben un código al entrar.

**Al cambiar el correo** desde el panel, `emailVerified` se queda en 1 con una dirección sin confirmar. Propón qué hacer.

## 4. Fase B: lo que el panel escribe

### B1. Borrar un usuario

**Dónde.** `src/security/user.php`, 437.

**Por qué.**
- `horse.createdBy` y `horse.updatedBy` impiden borrar a quien creó o editó un caballo (122 usuarios han creado alguno). El `DELETE` falla y el
  panel responde «User deleted successfully», porque no revisa el resultado.
- Si no falla, deja trabajos y enlaces sueltos, y sus archivos en la nube.
- Al borrar en cascada MySQL no ejecuta los triggers, así que los teléfonos no se enteran. La 2.5 tampoco sabe que la cuenta se
  borró: cree que le liberaron el aparato.

**Cómo, propuesto:** que el panel **desactive** (`status = 0`) en vez de borrar. *(Corregido el 14-Dic, 15:23: el API 2.0 revisa el
estado al entrar y al renovar la sesión, no en cada petición; el efecto puede tardar hasta una hora.)* El borrado completo lo hace la persona desde la app. Si el panel lo necesita, pídelo: se haría una ruta en el
API 2.0, que ya reparte los caballos compartidos y borra en orden. **No lo copies en PHP.**

### B2. Contraseña nueva

**Dónde.** `user.php` (337), `profile.php` (102) y `reset-password.php` (88).

**Por qué.** La 2.5 mantiene la sesión con una llave que se renueva (`user_refresh_token`). Cambiar la contraseña en el panel no la
anula: quien ya estaba adentro sigue adentro.

**Cómo.** En la misma transacción que la contraseña:

```sql
UPDATE user_refresh_token SET revokedAt = NOW() WHERE idUser = ? AND revokedAt IS NULL;
DELETE FROM user_password_reset WHERE idUser = ?;
```

El acceso ya emitido dura hasta una hora. **No borres `user_session`** por un cambio de contraseña.

**El formato de la contraseña no cambia.** El API 2.0 guarda bcrypt `$2b$` y pasa de md5 a bcrypt al entrar. Se comprobó con el PHP
7.4.3 del servidor: `password_verify` acepta `$2b$` y `$2a$`. `password_resets` sigue siendo del panel; el API 2.0 usa sus propias tablas.

### B3. Un caballo creado en el panel

**Dónde.** `src/management/horse.php`, 238.

**Por qué.** El panel inserta en `horse`, pero no en `userhorse`. En la app, el acceso sale solo de `userhorse`: ese caballo no lo ve
nadie. Hoy hay 28 caballos activos sin ningún acceso (no se midió cuántos vienen del panel).

**Cómo.** Al crear, pide el dueño e inserta las dos filas en una transacción, como el API 2.0:

```sql
INSERT INTO userhorse (id, idUser, idHorse, accessType, isNew, isFavorite, createdBy, firstAccessAt)
VALUES (?, ?, ?, 'Owner', 0, 0, ?, NOW());
```

Hay una sola fila por usuario y caballo (índice único). Nunca dejes un caballo sin ningún `Owner`.

**Editar y cambiar la foto ya funcionan:** un trigger sube la versión y el teléfono lo recibe. No escribas `version` ni `updatedAt`.
**Desactivar un caballo** también llega: la 2.5 lo esconde. **Borrarlo** deja constancia para los teléfonos, pero el panel solo cuenta
los trabajos con `status = 1`: revisa también los demás antes de borrar.

### B4. Último acceso

`user.lastAccessDate` cambia sola en cada `UPDATE`. `profile.php` (54 y 102) y `reset-password.php` (88) no llevan la guarda
`lastAccessDate = lastAccessDate` que ya usa `user.php`. Agrégala.

### B5. Archivos

Los archivos se guardan en un arreglo JSON, con varias formas en `filename`:

| Forma | Ejemplo |
|---|---|
| Solo la clave | `horses/abc.jpg`, `app/…/abc.jpg` |
| Dirección completa | `https://eworkoutspace.sfo3.digitaloceanspaces.com/app/…/abc.jpg` |
| Dirección con `:443` o sin `https://` | Trabajos viejos |
| Varios nombres separados por comas | 215 casos viejos |

- **Al mostrar:** `horse.php` y `workout.php` siempre anteponen el dominio. Con una dirección completa, la imagen no abre. Usa una
  sola función para todos los casos. **Los archivos de los trabajos de la 2.5 traen la dirección completa** en `filename` y la clave en `key`.
- **Al escribir:** conserva el arreglo `[{…}]`. `profile.php` (40) escribe `{"media":[…]}`: la 2.5 lo entiende, pero pásalo al arreglo.
- **No borres objetos del almacenamiento.** Un mismo archivo puede estar en otra fila.

### Dar de baja un trabajo: no lo cambies

`workout.php` (251) pone `status = 0`. Está bien así, pero **hoy el teléfono con la 2.5 no se entera** y lo sigue mostrando. Eso se
corrige en la base, desde nuestro lado. No pases a `DELETE`. Hoy no hay ningún trabajo dado de baja.

## 5. Fase C: pantallas nuevas

Propón cada una con su maqueta. Todas leen tablas que ya existen.

### C1. Aparatos (la más útil para soporte)

En la ficha del usuario:
- **Sus aparatos** (`user_session`): marca, modelo, sistema, versión de la app, ciudad y última vez. **No muestres `fcmToken`.**
- **Su máximo:** `user_device_limit.maxDevices` si tiene fila; si no, `default_max_devices` de `device_limit_config` (hoy, 1).
- **Intentos rechazados** (`user_device_block_log`).
- **Dar o quitar una excepción:** una fila en `user_device_limit`, con `notes` para el motivo. Bajar el máximo no saca a nadie.
- **Liberar un aparato.** En una transacción y **en este orden**:

```sql
UPDATE user_refresh_token SET revokedAt = NOW() WHERE idUser = ? AND deviceId = ? AND revokedAt IS NULL;
DELETE t FROM usertoken t JOIN user_session s ON s.idUser = t.idUser AND s.fcmToken = t.token
 WHERE s.idUser = ? AND s.deviceId = ?;
DELETE FROM user_session WHERE idUser = ? AND deviceId = ?;
```

El teléfono liberado no pierde lo que tenía sin subir: lo sube cuando esa persona vuelve a entrar en él.

**Borrar un token** (`user.php`, 537) no cierra la sesión de la 2.5: solo deja de recibir avisos. Que el botón lo diga.

### C2. Versión mínima

`app_version_policy`: `mode` (`force` u `off`), `min_build_android` y `min_build_ios` (hoy 250) y `block_unknown_version`. Solo rige
para la 2.5. Un número equivocado deja a todos afuera en un minuto: primero **solo lectura**. Lo mismo para `enforcement_mode`.

### C3. Trabajos

- **Comentarios de otras personas** (`workoutcomment`). `isVisibleComments = 0` es privado: propón quién puede verlo en el panel.
- **Agendados:** `isCalendar = 1` es un trabajo agendado que no se ha hecho (hoy, 164). La lista los mezcla con los hechos.
- **Hora:** `workout.date` es la hora del lugar del trabajo: muéstrala tal cual, sin convertir. `utcOffset` son los minutos respecto a
  UTC (Costa Rica, −360), o `NULL` en los viejos.
- **Distancia nueva:** `02 Furlongs Plus` es salir en la raya; la app muestra «2F+». Puede aparecer en filtros y reportes.
- **En vivo** (`live`, `livehorse`, `liveviewer`, `livefile`), solo lectura: hoy no hay datos. `endedAt` puede quedar vacío si el
  teléfono perdió la señal: el API la da por terminada a los 10 minutos de `receivedAt`.

### C4. Tablero y reportes

- **Error actual, fácil de corregir:** `index.php` (61) filtra por `createdAt`, que no existe en `workout`. La tarjeta de los últimos 30
  días queda siempre en su valor inicial. La columna es `registerDate` (cuándo se guardó) o `date` (cuándo fue).
- `index.php` y `report.php` cuentan los agendados como hechos. Para los hechos: `isCalendar = 0`.
- «Dispositivos activos» sale de `usertoken`. Para la 2.5, la fuente es `user_session.lastSeenAt`.

## 6. Lo que el panel no debe hacer

1. Escribir en `sync_tombstone`, `user_session` (salvo liberar), `live*`, `email_verification_code`, ni en las columnas `version`, `updatedAt`, `firstAccessAt`
   o `accessChangedAt`.
2. Borrar o recrear triggers. Los de `horse`, `userhorse`, `workout` y `workouttime` avisan a los teléfonos.
3. Mostrar `tokenHash`, `codeHash`, `fcmToken` ni ningún token.
4. Vaciar o importar tablas enteras sin hablarlo antes: cada cambio se descarga en todos los teléfonos.
5. Cambiar la base. Si hace falta una columna o un índice, pídelo en el plan: las migraciones salen del API 2.0.

## 7. Pruebas mínimas del plan

| Prueba | Debe pasar |
|---|---|
| Aviso a una persona con la 2.5 y a otra con la 2.3.1 | Llega a las dos, una vez por aparato |
| Aviso a una persona con varios aparatos | Una fila en `notification` |
| Cambiar la contraseña de una cuenta de prueba | En una hora como máximo, la 2.5 pide entrar de nuevo |
| Desactivar y reactivar una cuenta de prueba | La 2.5 la rechaza y luego la acepta |
| Crear un caballo con dueño | Aparece en la 2.5 al sincronizar |
| Liberar un aparato | Ese teléfono vuelve al ingreso; otro puede entrar |
| Abrir el usuario, el caballo y el trabajo con cada forma de archivo | La foto abre |
| Entrar al panel con una cuenta `$2b$`, `$2a$` y md5 | Las tres entran |

Usa cuentas de prueba acordadas con Luis. Un aviso real solo se manda con su sí.

## 8. Qué debe traer el plan

1. Lo que leíste completo y lo que solo buscaste.
2. Por cada punto A1 a C4: archivos y líneas, cambio propuesto, riesgo, prueba y vuelta atrás. Si no estás de acuerdo con algo, dilo.
3. El orden y qué se puede hacer sin esperar.
4. Las decisiones que debe tomar Luis.
5. Las preguntas para la sesión de la app 2.5.

**Decisiones de Luis ya identificadas:**
- Desactivar en vez de borrar usuarios (B1).
- El sonido de los avisos del panel (A1).
- Quién puede ver los comentarios privados (C3).
- Si el panel puede cambiar la versión mínima (C2).

Escribe el plan en `.md`, sin credenciales. **No pongas `.html` en `docs/`:** esa carpeta se puede ver desde internet y solo están
cerradas algunas extensiones. `AUDIT_TIPOGRAFIA_VS_EAUCTION_20261202.html` hoy abre sin contraseña: propón sacarlo de ahí.
