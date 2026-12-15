# Sincronización: local primero

Cómo guarda la 2.5 en el teléfono y cómo se pone de acuerdo con la nube. Es propio de eWorkout y no tiene par en eAuction:
eAuction trabaja en línea y solo guarda «Sin subir» lo que no pudo enviar (`pending_workouts.dart`). Aquí todo pasa
primero por el teléfono.

Escrito el 7-Dic-2026. **Fuentes:**
- las decisiones de Luis del 7-Dic ([01-DECISIONES.md](01-DECISIONES.md));
- los 15 principios de la lectura ([sesiones/TRABAJO_20261207.md](sesiones/TRABAJO_20261207.md));
- [inventario_231/05_datos_sync_api_push.md](inventario_231/05_datos_sync_api_push.md), con los 40 defectos de la 2.3.1;
- [inventario_backend/02_base_y_panel.md](inventario_backend/02_base_y_panel.md) § 7, con los cambios aditivos y la normalización;
- [inventario_backend/01_api_codigo.md](inventario_backend/01_api_codigo.md) § 5, la sincronización del API 1.

**Estado: propuesta.** Lo que resuelve un precedente se aplica; lo de «Abierto» lo decide Luis.

## 1. Las reglas (de Luis)

1. **Todo se guarda primero en el teléfono,** y la app sincroniza sola. El usuario no elige.
2. **La nube es el respaldo y el puente entre aparatos.** Al cambiar de teléfono, se entra y se descarga.
3. **Nunca se pierde lo que el usuario hizo:** ni por falta de red, ni por un 401, ni al liberar una ranura, ni al cambiar de cuenta.
4. **Una cuenta, un teléfono.** Los dueños y testers (Luis, Iván y Karelis) tienen varios aparatos sincronizados entre sí.
5. **Un teléfono guarda la data de una sola cuenta.** Si entra otra, lo del anterior primero se sube completo y después se borra.
6. **La base solo crece.** No se borran ni se renombran tablas ni columnas. La 2.3.1 y el API 1 siguen funcionando mientras convivan.

## 2. Las piezas

```
 pantalla ──escribe──▶ drift (tablas de negocio) ──misma transacción──▶ outbox (una fila por entidad pendiente)
                                ▲                                              │
                                │ aplica cambios                    motor de envío (cuando hay red)
                                │ (nunca sobre lo pendiente)                   ▼
                     motor de descarga ◀── GET /v2/sync/changes ──  API 2.0  ◀── PUT /v2/<entidad>/:id
                                                                              ▲
                     cola de media (un archivo por fila) ── URL firmada ──▶ Spaces
```

| Pieza | Qué hace | Corrige de la 2.3.1 |
|---|---|---|
| **Base drift** | Tablas con **los mismos nombres de columna que la base** (`idUser`, `idHorse`, `isVisibleComments`), más las columnas de sincronización. Llaves foráneas activas, índices `(idUser, idHorse)` y `(idUser, idWorkout)`, y UNIQUE donde la 2.3.1 confiaba en un convenio | Llaves foráneas que no se cumplían, dos formatos de lapso, nombres distintos (`dame`/`dam`, `commentsPublic`/`isVisibleComments`) |
| **Outbox** | Una sola puerta de encolado, en la **misma transacción** que la escritura. **Una fila por entidad**: un segundo cambio no se apila, se fusiona. Al enviar, **lee la fila actual**, no una copia | `sync_queue` con copias viejas, sin tope, sin purga y con la clave en claro |
| **Motor de envío** | Manda por orden de dependencia: caballo, después acceso, después trabajo con sus lapsos. Decide por **código HTTP y `code`**, nunca por el texto del error | Buscar «404» dentro del mensaje; 403 tratado como «no existe» |
| **Motor de descarga** | Pide los cambios desde su cursor y **nunca aplica nada sobre una entidad con cambios pendientes**. Aplica las bajas | Descargas que pisaban lo pendiente; bajas que nunca llegaban |
| **Cola de media** | Una fila por archivo, con reintentos. El trabajo se guarda y sube **sin esperar** su media | Media que fallaba una vez y se perdía para siempre |
| **Sesión** | Abre con la sesión guardada, sin red. Renueva el token con refresh rotativo. Un 401 pausa la cola y pide entrar **al mismo usuario**, sin borrar nada | Abrir sin red cerraba la sesión; el refresh nunca se llamaba |

## 3. Identidad de los datos

- **Todo id nace en el teléfono como UUID v4,** también el de cada lapso. Así reintentar nunca duplica. Precedente: eAuction,
  `POST /workouts` idempotente (doc 01, 8-Nov); el API 1 ya acepta el id del cliente desde el 1-Dic-2026.
- **El lapso se guarda normalizado:** `lapNumber` entero (1, 2, 3…), `timeMs` y `totalMs` en milisegundos. Para el API 1
  también se escriben `lap = "01"`, `time` y `total` en `HH:MM:SS.CC`. La pantalla muestra «Lap nº 01». Las tendencias ordenan
  por `timeMs`, nunca por texto.
- **Los accesos** (`userhorse`) se identifican por la pareja `(idUser, idHorse)`, con UNIQUE en la base y en el teléfono.
- **Las notificaciones** usan el `idNotification` del servidor como única clave.

## 4. El contrato con el API 2.0

### 4.1 Subir: una entidad por llamada, idempotente

`PUT /v2/<entidad>/:id`. Crea si no existe y actualiza si existe. Lleva `baseVersion`, la versión que el teléfono vio por última vez.

| Respuesta | Qué hace el teléfono |
|---|---|
| 200 / 201 | Guarda la `version` y el `updatedAt` del servidor, marca la entidad como sincronizada y borra su fila del outbox |
| 409 `VERSION_CONFLICT` (trae la copia del servidor) | Fusiona por campos (§ 5) y reintenta con la nueva versión |
| 403 `FORBIDDEN` | **Cuarentena**: no reintenta, conserva la data y la muestra en «Por subir» con su motivo. Nunca crea otra cosa en su lugar |
| 404 `PARENT_NOT_FOUND` | Espera a que suba el padre (el caballo antes que el trabajo) |
| 422 `VALIDATION_ERROR` | Cuarentena con el motivo. Es un defecto nuestro: se registra |
| 426 `UPDATE_REQUIRED` | Pausa todo y pide actualizar la app (política de versión de eAuction) |
| 401 | Intenta renovar el token. Si no se puede, pausa y pide entrar al mismo usuario |
| Sin red, 5xx, tiempo agotado | Reintento con espera creciente: 30 s, 2 min, 10 min… hasta 6 h. **Sin tope**: la red siempre vuelve |

- **El trabajo viaja con sus lapsos,** como una sola pieza. El servidor reemplaza el conjunto de lapsos en una transacción real.
  Corrige el defecto del API 1, donde `PUT /api/workout/:id` ignoraba los lapsos y dejó 27 trabajos ejecutados sin ninguno.
- **El servidor toma el usuario del token,** nunca del cuerpo. Así se cierra el IDOR del API 1.

### 4.2 Bajar: un solo endpoint de cambios

`GET /v2/sync/changes?cursor=&limit=`, autenticado.

- Devuelve, ordenado por `(updatedAt, id)`:
  - los caballos que el usuario ve;
  - sus accesos;
  - los trabajos con sus lapsos;
  - las notificaciones;
  - **las bajas**;
  - `nextCursor` y `hasMore`.
- **Con el cursor vacío es la descarga completa** del cambio de teléfono. El caso más grande de hoy son 991 trabajos y 5.400 lapsos,
  unos 1,1 MB de texto (inventario backend 02, § 3.9). Va paginado y se puede reanudar.
- **Una sola regla de visibilidad:** el usuario ve un trabajo si lo creó o si tiene acceso no bloqueado al caballo. Detalles en el
  bloque A de permisos, pendiente de Luis.
- **Reemplaza a `/api/migration/migrate`,** al tope de 100 caballos, a la ventana de 30 días y a los tres caminos de permisos de
  la 2.3.1.

### 4.3 Media

Se sube directo a Spaces con URL firmada y un ticket HMAC, como `api_eauction_v2` (`files.service.ts`).
- La clave la genera el servidor, nunca el nombre original del archivo. Corrige el defecto del API 1, donde un archivo pisaba al de otro.
- Al confirmar la subida, el archivo queda referido en el trabajo con su `key`.
- El formato de media es uno solo: `[{type, key, uploadedAt, uploadedBy}]`. Los tres de la 2.3.1 se normalizan (backend 02, § 7.2, paso 8).

## 5. Conflictos

- **Cada fila lleva `version`** (A3). El servidor solo escribe si `baseVersion` coincide.
- **Fusión por campos:** el teléfono recuerda qué campos cambió. Ante un 409:
  - si el servidor no tocó esos campos, se aplican sobre la copia del servidor y se reintenta;
  - si los tocaron los dos, gana el cambio más reciente por `updatedAt`, y el otro queda en el registro.
- **Es raro por diseño:** solo los dueños y testers usan varios aparatos.
- **Una baja contra una edición pendiente:**
  - si el usuario todavía tiene permiso, gana la edición y el trabajo vuelve;
  - si ya no lo tiene, va a cuarentena con su motivo.

  En los dos casos, nada se borra en silencio.

## 6. La sesión y la cuenta en el teléfono

| Caso | Qué pasa |
|---|---|
| Abrir sin red | Entra con la sesión guardada. La franja dice «Sin señal. Todo se guarda en el teléfono» |
| 401 | Renueva el token. Si no puede, pide entrar **al mismo usuario**. La cola espera y nada se borra |
| Cerrar sesión a propósito | Sube lo pendiente, da de baja el token de push y deja el teléfono como recién instalado. Precedente: eAuction, 10-Nov |
| Entra otra cuenta | Hoja «Este teléfono tiene datos de…» (maqueta del 7-Dic): sube lo del anterior completo y después lo borra. Sin señal, no se cambia de cuenta |
| Liberar la ranura desde otro teléfono | El teléfono liberado pierde la sesión, pero **conserva su cola** y la sube cuando ese usuario vuelva a entrar en él |
| Cambiar de teléfono | Entra, ocupa la ranura (409 `DEVICE_LIMIT` con hoja para liberar) y hace la descarga completa. Una marca `initialSyncCompleted` por usuario decide si falta descargar |
| Dueños y testers con varios aparatos | Cada aparato sube lo suyo y baja lo de los demás con el mismo cursor. Para que el cambio llegue enseguida, más adelante un push silencioso «hay cambios» |
| Credenciales | **Nunca entran al outbox.** Cambiar la clave o el correo es en línea, con su pantalla |

## 7. Cuándo sincroniza

- Al guardar, si hay red.
- Al volver la señal.
- Al abrir la app o volver a ella.
- **Al entrar a Caballos, Trabajos o Calendario,** como la 2.3.1 (`syncNow()` al abrir cada pantalla), no más de una vez cada 30 segundos (`SyncController.pullOnOpen`). Se agregó el 14-Dic, a pedido de Luis: un caballo editado en otro teléfono tardaba hasta 5 minutos en verse.
- Cada 5 minutos con la app abierta.
- En segundo plano, con WorkManager en Android y BGTaskScheduler en iOS. iOS decide cuándo corre: es un extra, no la garantía.

**Lo que ve el usuario:**
- un chip «N por subir»;
- una pantalla «Por subir», con cada pendiente y la cuarentena con su motivo, más el botón «Reintentar»;
- la franja de conectividad.

## 8. La base en la nube: solo aditiva

Son los cambios A1 a A10 de `inventario_backend/02` § 7.1:
- `updatedAt` automático;
- `version`;
- `lapNumber`, `timeMs` y `totalMs`;
- `deviceId` en `usertoken`;
- índices;
- UNIQUE después de limpiar.

Ninguno rompe la 2.3.1 ni el API 1. **Un daño colateral obliga a uno más:**

- **A11, el registro de bajas por trigger.** Mientras conviva la 2.3.1, el API 1 y el panel PHP **borran físicamente**. Sin aviso,
  los aparatos de la 2.5 nunca se enterarían. La solución es una tabla `sync_tombstone`, llenada por triggers `AFTER DELETE` en
  `workout`, `workouttime`, `horse`, `userhorse` y `userhorseworkout`. Guarda la entidad, el id, la fecha y una **copia JSON de la
  fila borrada**, para poder recuperar algo borrado por error. Es aditivo y transparente para los viejos.
- **Consecuencia:** la 2.5 también puede borrar en físico. Así la 2.3.1 no vuelve a mostrar lo que la 2.5 borró, cosa que pasaría
  con un `deletedAt` que el API 1 no conoce. Ver «Abierto», punto 3.

El plan de normalización de datos dañados (backend 02, § 7.2) va antes de la primera descarga de la 2.5. Cada paso lleva su
script revisado y el sí de Luis.

## 9. Pasar de la 2.3.1 a la 2.5 en el mismo teléfono

Es el mismo id de app, así que la 2.5 encuentra `eworkout_local.db`, sqflite v13 (inventario 05, «Esquema local v13»).

1. **No se toca el archivo viejo.** Se lee una copia. Se borra 90 días después de que suba todo lo pendiente (doc 01, 12-Dic).
2. **Se entra una vez.** El token del API 1 no sirve en el API 2.0. Precedente: eAuction conserva `ea_deviceId` para no ocupar otra ranura.
3. **Lo ya sincronizado no se importa: se descarga del API 2.0.** Así llega limpio y normalizado, sin los dos formatos de lapso.
4. **Lo pendiente de la cuenta que entra se importa:**
   - **primero se baja todo de la nube y después se compara por id** (corregido el 12-Dic: la 2.3.1 no actualiza `syncStatus` al subir). Los casos, en `sesiones/360_DATOS_231_20261212.md`, § 2;
   - la media marcada en error que todavía está en el teléfono pasa a la cola de media;
   - la cola envenenada (`workoutEvent`, 400 y 409 eternos) va a cuarentena, con su registro.
5. **Lo pendiente de otras cuentas** que pasaron por ese teléfono se queda en el archivo viejo, intacto. Se importa si esa cuenta entra en ese teléfono.
6. **Se borra del Keychain la clave en claro** de la biometría de la 2.3.1, como eAuction con `ea_password`.

**Hecho en la app el 13-Dic** (`lib/features/legacy/`); cómo quedó, en el 360, § 8 y 9.

## 10. 360

- **Aguas arriba:** todas las pantallas escriben por los repositorios de drift. Ninguna llama directo al API, salvo las que son en
  línea por naturaleza (compartir, ver usuarios del caballo, cambiar clave o correo), que avisan «Necesita conexión».
- **Aguas abajo:** el API 2.0 (§ 4), la base (§ 8) y el panel PHP, que no cambia gracias a los triggers. Pruebas: unitarias del
  outbox y del motor con red simulada (sin red, 401, 403, 409, 5xx), migraciones de drift probadas y equivalencia con cifras
  contra `api_echronometer`.
- **Daños colaterales:**
  - la convivencia con el API 1 lleva a A11;
  - los 27 trabajos sin lapsos y los datos dañados se normalizan antes de la primera descarga;
  - la ranura liberada no debe perder la cola (§ 6).
- **Permisos y perfil:** la visibilidad depende del bloque A (Trainer, Guest, bloqueado), pendiente de Luis. El servidor manda;
  el teléfono solo esconde botones.
- **Sin red:** es el caso base de todo el documento.
- **Android e iOS:** la sincronización en segundo plano es distinta en cada uno (§ 7). Lo demás es igual.

## Resuelto por precedente

| Punto | Se aplica | Fuente |
|---|---|---|
| Ids del teléfono e idempotencia | UUID del cliente; reintentar no duplica | eAuction doc 01, 8-Nov; `pending_workouts.dart` |
| Errores por `code` | La app decide y traduce por `code` | Regla del API de eAuction |
| Sesión | Token corto con refresh rotativo; biometría sin clave | `api_eauction_v2`; eAuction doc 01, 10-Nov |
| Ranuras | 409 `DEVICE_LIMIT` con hoja; excepción por usuario | `user_device_limit` de eAuction |
| Media | URL firmada y ticket HMAC; la clave la pone el servidor | `api_eauction_v2/src/modules/files` |
| «Sin subir» visible | Marca y contador en pantalla | eAuction doc 01, galería y audios |
| Versión mínima | 426 `UPDATE_REQUIRED` | eAuction |

## Abierto: lo decide Luis

1. **Cerrar sesión sin señal con cosas por subir:** propongo no dejar salir hasta subir, con el aviso «Tienes N sin subir; conéctate
   para salir». La alternativa es salir y conservarlas en el teléfono hasta que esa cuenta vuelva.
2. **Después de actualizar desde la 2.3.1, entrar una vez:** propongo que sí, como eAuction. Evitarlo exigiría que el API 2.0
   acepte tokens del API 1.
3. **Borrar:** propongo borrado físico más el registro de bajas por trigger (A11) mientras conviva la 2.3.1. La copia JSON guardada
   permite recuperar.
4. **«Sin caballo»:** hoy hay dos formas, el UUID de ceros (1.528) y `''` (581). Hay que elegir una sola: vacío, NULL o un caballo
   «Sin asignar» por usuario.
5. **Los permisos del bloque A:** sin ellos no se cierra la regla de visibilidad de § 4.2.
