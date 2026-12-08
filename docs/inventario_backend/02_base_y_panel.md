# Inventario del backend 02 — Base `echronometer`, base vieja `eWorkout` y panel PHP

Leído en producción el **07-Dic-2026** (de 16:00 a 16:30, hora de Costa Rica), solo con lectura:
29 sentencias por `scripts/prod-read.sh` (sesión READ ONLY, tope de 30 s; una de ellas falló por sintaxis
y se repitió) y 11 conexiones SSH de lectura (`cat`, `grep`, `sed`, `ls`) al panel y al API. No se escribió
nada ni se leyó ningún archivo de credenciales. **No hay datos personales**: solo cifras, columnas y
ejemplos anonimizados.

Contexto previo leído completo: `docs/lectura_231/lote_12_droplet.md`. Por grep: `lote_05`, `lote_09`,
`lote_11_CLAUDE`. Formato modelo: `eauction/v2.0/eauction/docs/07-MODELO_DE_DATOS.md`.
Lo que es interpretación va marcado como tal. **Un documento viejo es dato, no verdad**: donde las
cifras de hoy contradicen la documentación, se dice.

---

## 0. Resumen en diez líneas

1. **24 tablas, 0 vistas, 4 triggers, 3 funciones, 10 procedimientos, 0 eventos.** Unos 28 MB.
2. **Sí hay llaves foráneas** (18), casi todas `ON DELETE CASCADE` hacia `user`. **`workout` no tiene
   ninguna**: ni hacia `horse` ni hacia `user`.
3. **Ninguna tabla tiene un `updatedAt` fiable.** El `lastAccessDate` con `ON UPDATE` de `workout` marca
   2.775 de 3.597 filas con el 05-oct-2025 (la migración). `workouttime` no tiene ninguna fecha.
4. **59 % de los workouts no tienen caballo** (1.528 con el UUID de ceros y 581 con `''`).
5. **54 % de los lapsos marcan una velocidad ≥ 100 mph** (máximo 41.425 mph). La aritmética es correcta;
   el dato no: el lapso dura en promedio 1,5 s. El supuesto «un lapso = un furlong de 200 m» no se cumple.
6. **Dos formatos de lapso vivos:** `Lap nº NN` (14.514) y `NN` (3.749), más 20 vacíos. Los tiempos
   sí traen centésimas en el 100 % de las filas; 6 tiempos son negativos.
7. **559 usuarios (65 %) están bloqueados por el gate de correo**; 46 de ellos abrieron la app en los
   últimos 90 días. 578 contraseñas siguen en md5.
8. **Lo que se descarga al cambiar de teléfono es pequeño:** mediana 1 workout, p99 756, máximo 991
   workouts y 5.400 lapsos (≈ 1,1 MB de texto). Solo 242 de 854 usuarios ven algún workout.
9. **El panel PHP escribe directo en 12 tablas** y su sesión es una cookie que se puede fabricar.
10. **Riesgo urgente, fuera del modelo:** `/api/migration/*` está montado **sin autenticación** en
    producción. `DELETE /api/migration/clean/:email` borra los datos de un usuario con las FKs apagadas,
    y `POST /api/migration/migrate` devuelve toda la data de cualquier `userId`. Ver § 6.1.

---

## 1. Esquema exacto de `echronometer`

MySQL 8, InnoDB, `utf8mb4_0900_ai_ci` (salvo `contact_messages`, `utf8mb4_unicode_ci`). Filas exactas
por `COUNT(*)` del 07-Dic-2026.

### 1.1 Tablas y tamaño

| Tabla | Filas | MB | Creada | Papel |
|---|---:|---:|---|---|
| `workouttime` | 18.283 | 11,6 | 2025-07-15 | Lapsos de un workout |
| `userhorseworkout` | 5.309 | 7,1 | 2025-07-15 | Metadatos usuario↔workout (favorito, nuevo, rating) y, de hecho, permiso |
| `workout` | 3.597 | 5,8 | 2026-02-06* | Trabajo cronometrado o programado |
| `user` | 854 | 0,6 | 2026-08-11* | Usuarios de la app y del panel |
| `accesslog` | 744 | 0,5 | 2025-07-10 | Bitácora de accesos con geolocalización |
| `usertoken` | 672 | 0,5 | 2025-10-17 | Tokens FCM por aparato |
| `userhorse` | 559 | 0,3 | 2025-07-10 | Acceso usuario↔caballo (Owner/Trainer/Guest/Blocked) |
| `horse` | 499 | 0,5 | 2026-02-06* | Caballos |
| `workouttimestream` | 496 | 0,2 | 2025-07-10 | Lapsos de la transmisión en vivo |
| `notification` | 269 | 0,2 | 2025-07-11 | Bandeja de notificaciones |
| `workoutstream` | 150 | 0,2 | 2025-10-26 | Transmisión en vivo |
| `shareworkout` | 95 | 0,1 | 2025-07-10 | Workouts compartidos |
| `access` | 54 | 0,1 | 2026-03-09 | RBAC del panel |
| `galleryrating` | 46 | 0,0 | 2025-07-13 | Votos de la Art Gallery |
| `sharehorse` | 41 | 0,1 | 2025-07-25 | Caballos compartidos |
| `help` | 16 | 0,0 | 2025-07-13 | Ayuda bilingüe |
| `module` / `task` / `group` | 8 / 4 / 2 | 0,0 | 2026-03-09 | RBAC del panel |
| `contact_messages` | 4 | 0,1 | 2026-08-26 | Formulario de contacto web |
| `password_resets` | 0 | 0,1 | 2026-03-09 | Recuperación de contraseña del panel |
| `user_backup_pre_emailverif_20260810` | 788 | 0,2 | 2026-08-10 | **Respaldo** |
| `user_backup_pre_gracecol_20260811` | 790 | 0,2 | 2026-08-11 | **Respaldo** |
| `user_backup_pre_migracion_20260813` | 791 | 0,2 | 2026-08-13 | **Respaldo** (Luis: no borrar) |

\* La fecha de creación es la de la última reconstrucción de la tabla (ALTER), no la del dato.

**Tablas de respaldo:** las tres `user_backup_*` contienen la tabla `user` completa, con correos y hashes
de contraseña. Luis decidió conservar la del 13-ago. **Tablas huérfanas:** ninguna en `echronometer`
(el panel ya borró las de Laravel/Spatie en marzo de 2026). Los 10 procedimientos almacenados no los usa
nadie (§ 1.5).

### 1.2 Columnas por tabla

Notación: `?` = admite NULL; `= x` = default; **`OU`** = `ON UPDATE CURRENT_TIMESTAMP`; `CT` =
`DEFAULT CURRENT_TIMESTAMP`. Todos los `id` son `varchar(36)` UUID salvo donde se indica.

**`user`** — PK `id` (`= uuid()`), UNIQUE `email`.
`firstName`, `lastName`, `email`, `password` varchar(255) no nulos `= ''`; `profileMedia` json?;
`phoneNumber` varchar(255) `= ''`; `timezone` varchar(50)? `= 'UTC'`; `language` varchar(5)? `= 'en'`;
`preferences` json?; `emailVerified` tinyint(1)? `= 0`; `status` int `= 1`; `registerDate` datetime? CT;
**`lastAccessDate` datetime? CT OU**; `password_type` enum('md5','bcrypt')? `= 'md5'`; `idGroup`
varchar(36)?; `emailVerificationToken` char(36)?; `emailVerificationExpires` datetime?;
`emailGraceUntil` datetime?.
Índices: `email_verif_token`, `email_verified`, `idGroup`, `status`, `password_type`. Sin FK de `idGroup`.

**`horse`** — PK `id` (`= uuid()`).
`name` varchar(255) `= ''`; `registrationNumber` varchar(100)? `= ''`; `gender`
enum('unassigned','stallion','mare','gelding','colt','filly') `= 'unassigned'`; `color` varchar(255)
`= ''`; `breed` varchar(100)? `= 'Thoroughbred'`; `sire`, `dame` varchar(255) `= ''`; `dob` date?;
`weight` decimal(6,2)?; `height` decimal(4,2)?; `media` json?; `status` int `= 1`; `registerDate` CT;
**`lastAccessDate` CT OU**; `createdBy`, `updatedBy` varchar(36) no nulos.
Índices: `name`, `registrationNumber` (no único), `gender`, `status`, `createdBy`, `updatedBy`.
FK: `createdBy`→`user.id` y `updatedBy`→`user.id`, **ON DELETE RESTRICT**.

**`userhorse`** — PK `id` (+ UNIQUE `id` redundante).
`idUser`, `idHorse` no nulos `= ''`; `customColor` varchar(255); `accessType` varchar(255) (texto libre,
sin enum); `isNew` int `= 1`; `isFavorite` int `= 0`; **`registerDate` datetime? CT OU** (la fecha de
alta se pisa en cada UPDATE); `createdBy` varchar(36) `= ''`.
**Sin UNIQUE (`idUser`,`idHorse`)** (hoy no hay duplicados). FK `idUser`→`user` y `idHorse`→`horse`,
ambas **CASCADE**.

**`workout`** — PK `id` (`= uuid()`) (+ UNIQUE `id` redundante).
`idHorse` varchar(36) no nulo (sin default; recibe `''` o el UUID de ceros); `date` datetime? CT;
`trainer`, `jockey`, `racecourse`, `surface` varchar(255) `= ''`; `distance` varchar(50) `= ''`;
`workoutType` varchar(255) `= ''`; `workoutTime` varchar(255) `= ''`; `speed` decimal(8,3)?;
`trackCondition` enum('fast','good','yielding','soft','heavy','frozen')? `= 'fast'`; `weatherData`
json?; `media` json?; `customColor` varchar(255); `isCalendar` int `= 0`; `comments` varchar(999)?;
`isVisibleComments` int? `= 0`; `status` int? `= 1`; `registerDate` CT; **`lastAccessDate` CT OU**;
`createdBy`, `updatedBy` varchar(36) `= ''`; `sessionId` varchar(36)?; `actualDistanceFurlongs` int?.
Índices: `createdBy`, `date`, `idHorse`, `updatedBy`, (`idHorse`,`status`,`date`), `sessionId`.
**Ninguna FK.**

**`workouttime`** — PK `id` (+ UNIQUE `id`).
`idWorkout` varchar(36) `= ''`; `lap` varchar(15) `= '01'`; `time` varchar(15)? `= ''`; `total`
varchar(15)? `= ''`; `speed` decimal(8,3)?. **Sin fechas.** Índices: (`idWorkout`,`lap`) no único,
`idWorkout`. FK `idWorkout`→`workout` **CASCADE**.

**`userhorseworkout`** — PK `id`.
`idUser` `= ''`; `idHorse` varchar(36)? `= ''`; `idWorkout` `= ''`; `isFavorite` int `= 0`; `isNew` int
`= 1`; `rating` tinyint?; `registerDate` CT. **Sin UNIQUE (`idUser`,`idWorkout`).** Índices: `idHorse`,
(`idUser`,`idHorse`,`idWorkout`), `idUser`, `idWorkout`. FK `idUser`→`user` y `idWorkout`→`workout`,
**CASCADE**. Sin FK de `idHorse`.

**`usertoken`** — PK `id` (`= uuid()`). `idUser` no nulo; `token` text; `tokenType`
enum('device','fcm')? `= 'device'`; **`lastAccessDate` CT OU** (no hay fecha de alta). UNIQUE
(`idUser`,`token`,`tokenType`). FK `idUser`→`user` **CASCADE**.

**`notification`** — PK `id` int AUTO_INCREMENT. `idUser`? `= ''`; `idNotification` varchar(45)?;
`title` varchar(250)?; `body` varchar(999)?; `payload` varchar(999)? (JSON en texto); `token`
varchar(999)?; `registerDate` CT; `lastAccessDate` CT OU; `status` int? `= 0`. FK `idUser`→`user` **CASCADE**.

**`shareworkout`** — PK `id` `= ''` (+ UNIQUE). `idUser`, `idWorkout` no nulos; `surfaceUrl`
varchar(999)?; `sharePhoto`, `shareVideo`, `shareAudio`, `shareBasicI`, `shareMoreI` int `= 0`;
`registerDate` CT; `idUserShared` varchar(9999)? (lista en texto). **Ninguna FK.**

**`sharehorse`** — PK `id` (+ UNIQUE). `idUser`?, `idHorse`?; `accessType` varchar(255)? `= 'Guest'`;
`registerDate` CT; `idUserShared` varchar(9999)?. FK `idUser`→`user`, `idHorse`→`horse` **CASCADE**.

**`workoutstream`** — PK `id` (+ UNIQUE). Mismas columnas de negocio que `workout` (todas con
`?`), más `guestsOnline`, `isRunning` tinyint(1), `isStoped` int, `totalGuests`, `startedAt`/`endedAt`
timestamp?, **`lastActivityAt` timestamp CT OU**, `startPoint` varchar(15) `= '0'`. Índices `date`,
`idHorse`. Sin FK.

**`workouttimestream`** — igual a `workouttime`. FK `idWorkout`→`workoutstream` **CASCADE**.

**`accesslog`** — PK `id` (+ UNIQUE). `idUser`?; `status`, `country`, `countryCode`, `regionName`,
`city`, `zip`, `timezone`, `query` varchar(50); `isp`, `org`, `alias` varchar(100); `lat`, `lon` double;
`registerDate` CT. FK `idUser`→`user` **CASCADE** (nombre heredado `extendedaccesslog_fk_idGroup_idx`).

**`galleryrating`** — PK `id` int AI. `photo` varchar(10)?, `idUser`?, `votes` int. FK `idUser`→`user` CASCADE.

**`help`** — PK `id` int (sin AI). `position`; `titleEn`/`titleEs` varchar(255); `descriptionEn`/`Es`,
`fileEn`/`Es` varchar(999).

**`group`, `module`, `task`, `access`** (RBAC del panel) — PK `id` varchar(36). `group(name, description,
status)`; `module(code, name, moduleUrl, icon, sortOrder, status)`; `task(idModule?, code, name, status)`;
`access(idGroup, idModule, idTask, status)`. Todas con `registerDate` CT y `lastAccessDate` CT OU.
FKs `access`→`group`/`module`/`task` y `task`→`module`, **CASCADE**. Índice
(`idGroup`,`idModule`,`idTask`,`status`).

**`contact_messages`** — PK `id` int AI. `site` varchar(20) `= 'equitime'`, `name`, `email`,
`organization`?, `subject`, `message` text, `locale` char(2), `ip`?, `user_agent`?, `recaptcha_score`
decimal(3,2)?, `status` enum('received','spam','responded'), `created_at` timestamp CT. Índices `created_at`,
`email`, `site`, `status`. Nombres en snake_case, distinto del resto.

**`password_resets`** — PK `id` int AI. `email`, `token` varchar(255), `expires_at`, `created_at`.
Índices `email`, `token`. Sin FK.

### 1.3 Llaves foráneas (18)

| Tabla.columna | → | ON DELETE |
|---|---|---|
| `accesslog.idUser`, `galleryrating.idUser`, `notification.idUser`, `sharehorse.idUser`, `userhorse.idUser`, `userhorseworkout.idUser`, `usertoken.idUser` | `user.id` | CASCADE |
| `horse.createdBy`, `horse.updatedBy` | `user.id` | **RESTRICT** |
| `sharehorse.idHorse`, `userhorse.idHorse` | `horse.id` | CASCADE |
| `userhorseworkout.idWorkout`, `workouttime.idWorkout` | `workout.id` | CASCADE |
| `workouttimestream.idWorkout` | `workoutstream.id` | CASCADE |
| `access.idGroup` / `idModule` / `idTask`, `task.idModule` | `group` / `module` / `task` | CASCADE |

**Sin FK:** `workout.idHorse`, `workout.createdBy`, `workout.updatedBy`, `userhorseworkout.idHorse`,
`shareworkout.*`, `workoutstream.*`, `user.idGroup`.

Consecuencia: **borrar un usuario borra en cascada sus accesos, metadatos, tokens y notificaciones, pero
deja sus workouts vivos con un `createdBy` que ya no existe** (hoy: 8). Si el usuario creó caballos, el
`RESTRICT` de `horse` impide el borrado.

### 1.4 Triggers (4)

| Trigger | Tabla | Momento | Creado |
|---|---|---|---|
| `tr_workouttime_calculate_speed` | `workouttime` | BEFORE INSERT | 2026-02-06 |
| `tr_workouttime_update_speed` | `workouttime` | BEFORE UPDATE (si cambia `time`) | 2026-02-06 |
| `tr_workouttimestream_calculate_speed` | `workouttimestream` | BEFORE INSERT | 2025-10-22 |
| `tr_workouttimestream_update_speed` | `workouttimestream` | BEFORE UPDATE (si cambia `time`) | 2025-10-22 |

Cuerpo de los de `workouttime` (resumido, literal en la lógica):

```sql
-- BEFORE INSERT ON workouttime (el de UPDATE es igual, envuelto en IF NEW.time != OLD.time)
SELECT actualDistanceFurlongs INTO v_actual_dist FROM workout WHERE id = NEW.idWorkout LIMIT 1;
IF v_actual_dist IS NOT NULL THEN
  SET time_in_seconds = 0;                         -- no toca speed: respeta la que mandó la app
ELSE
  IF NEW.time REGEXP '^[0-9]+:[0-9]+:[0-9]+' THEN  -- HH:MM:SS
    SET time_in_seconds = HOUR(..)*3600 + MINUTE(..)*60 + SECOND(STR_TO_DATE(SUBSTRING_INDEX(NEW.time,'.',1),'%H:%i:%s'));
  ELSEIF NEW.time REGEXP '^[0-9]+:[0-9]+' THEN     -- MM:SS
    SET time_in_seconds = min*60 + seg;
  ELSE SET time_in_seconds = SUBSTRING_INDEX(NEW.time,'.',1) + 0;
  END IF;
  IF LOCATE('.', NEW.time) > 0 THEN                -- centésimas
    SET time_in_seconds = time_in_seconds + CAST(CONCAT('0.', SUBSTRING_INDEX(NEW.time,'.',-1)) AS DECIMAL(8,3));
  END IF;
  IF time_in_seconds > 0 THEN SET NEW.speed = calculate_lap_speed_mph(time_in_seconds); END IF;
END IF;
```

Los de `workouttimestream` cuentan los dos puntos (`colon_count` 2, 1 o 0), arman horas, minutos y
segundos con `CAST(... AS DECIMAL(8,3))` y llaman a la misma función; no miran `actualDistanceFurlongs`.

**Defecto sutil del trigger:** con tiempo negativo (`00:00:00.-12`) el segundo se convierte en 0 y la
parte decimal en `0.-12`, que da 0; resultado `speed = 0`. Hay 6 filas así (§ 3.1).

### 1.5 Rutinas, vistas, eventos

- **Funciones (3):** `calculate_lap_speed_mph(time_seconds)` = `(200 m / 1609,34) / (s / 3600)`, o sea
  **447,387 / s**; `time_to_seconds(str)` (formatos `m:ss.xx`, `m:ss`, `ss.xx`; no la usa ningún trigger
  vivo); `uuid_v4()`.
- **Procedimientos (10, todos del 10/11-jul-2025):** `sp_assign_horse_to_workout` (UPDATE `workout` y
  `userhorseworkout`), `sp_share_workout_with_users` (INSERT IGNORE en `userhorse` y `userhorseworkout`),
  `sp_count_user_horses`, `sp_get_horse_workouts_complete`, `sp_get_unassigned_workouts`,
  `sp_get_user_horses_complete`, `sp_get_user_workouts_complete`, `sp_search_user_horses_paginated`,
  `sp_search_user_horses_with_count`, `sp_validate_user_permissions`.
  **Ningún `CALL sp_` en `~/api_echronometer/src` del droplet ni en el panel:** son código muerto.
- **Vistas:** 0. **Eventos:** 0.

---

## 2. Modelo de negocio y diagrama entidad-relación

### 2.1 La idea central

La base responde: **cuánto tardó un caballo en cada tramo de un trabajo, y quién puede verlo.**

| Eje | Tabla | Qué representa |
|---|---|---|
| Trabajo | `workout` + `workouttime` | Un cronometraje (o uno programado, `isCalendar=1`) y sus lapsos |
| Caballo | `horse` | El animal; uno especial, UUID de ceros, es «Unassigned Horse» |
| Acceso | `userhorse` | Quién ve un caballo y con qué rol: Owner, Trainer, Guest, Blocked/Suspended |

**Quién ve un workout** (regla del API, lote_05): lo creó (`createdBy`) **o** tiene `userhorse` no
bloqueado sobre su caballo. `userhorseworkout` debería ser solo metadatos (favorito, nuevo, rating), pero
el backend también la usa como permiso: de ahí los 403 de 2025.

**Sesión multicaballo:** un cronometraje con N caballos se guarda como N workouts con el mismo
`sessionId` y copia propia de los lapsos. Hoy solo 17 workouts tienen `sessionId`.

### 2.2 Diagrama

Continuas = FK reales. Punteadas = relación por convención: **la base no la protege**.

```mermaid
erDiagram
    user ||--o{ userhorse : "idUser (CASCADE)"
    horse ||--o{ userhorse : "idHorse (CASCADE)"
    user ||--o{ horse : "createdBy/updatedBy (RESTRICT)"
    user ||..o{ workout : "createdBy (sin FK)"
    horse ||..o{ workout : "idHorse (sin FK; '' o UUID ceros)"
    workout ||--o{ workouttime : "idWorkout (CASCADE)"
    workout ||--o{ userhorseworkout : "idWorkout (CASCADE)"
    user ||--o{ userhorseworkout : "idUser (CASCADE)"
    horse ||..o{ userhorseworkout : "idHorse (sin FK)"
    user ||..o{ shareworkout : "idUser (sin FK)"
    workout ||..o{ shareworkout : "idWorkout (sin FK)"
    user ||--o{ sharehorse : "idUser (CASCADE)"
    horse ||--o{ sharehorse : "idHorse (CASCADE)"
    user ||--o{ usertoken : "CASCADE"
    user ||--o{ notification : "CASCADE"
    user ||--o{ accesslog : "CASCADE"
    user ||--o{ galleryrating : "CASCADE"
    user ||..o{ workoutstream : "createdBy (sin FK)"
    workoutstream ||--o{ workouttimestream : "CASCADE"
    group ||--o{ access : "CASCADE"
    module ||--o{ access : "CASCADE"
    task ||--o{ access : "CASCADE"
    module ||--o{ task : "CASCADE"
    group ||..o{ user : "idGroup (sin FK, panel)"
```

En texto:

```
user ─┬─< userhorse >── horse ──< (sin FK) workout ──< workouttime
      │                   ▲                   │
      ├─< horse.createdBy ┘ (RESTRICT)        ├──< userhorseworkout >── user
      ├─< usertoken, notification, accesslog, galleryrating   (CASCADE)
      ├─< sharehorse >── horse                └··< shareworkout ··> user
      └··< workoutstream ──< workouttimestream
group ──< access >── module ──< task          (RBAC del panel; user.idGroup sin FK)
help, contact_messages, password_resets        (sueltas)
```

### 2.3 Los dominios

| Dominio | Tablas | Quién escribe |
|---|---|---|
| Cronómetro | `workout`, `workouttime`, `userhorseworkout`, `shareworkout` | API (app); panel: baja lógica de `workout` |
| Caballos y acceso | `horse`, `userhorse`, `sharehorse` | API; panel: alta, edición, foto y baja de `horse` |
| En vivo | `workoutstream`, `workouttimestream` | API (stream); al detener copia lapsos a `workouttime` |
| Usuario y sesión | `user`, `usertoken`, `accesslog` | API y panel |
| Mensajería | `notification` | API y panel (push masivo) |
| Contenido | `help`, `galleryrating` | API (galería); `help` sin editor conocido |
| Panel | `group`, `module`, `task`, `access`, `password_resets` | Solo panel |
| Web | `contact_messages` | API (`/api/contact`) |

---

## 3. Calidad de datos, con cifras

### 3.1 Lapsos (`workouttime`, 18.283 filas)

**Formato de `lap`:**

| Patrón | Filas | Nota |
|---|---:|---|
| `Lap nº NN` | 14.514 | Formato de la 2.x |
| `NN` (dos dígitos) | 3.749 | Formato de la migración y de la 1.x |
| `''` (vacío) | 20 | 20 workouts distintos, un lapso cada uno; el tiempo es válido |

El doc 11 citaba 14.534 / 3.726: casi igual; las diferencias son el crecimiento desde entonces.

**Formato de `time` y `total`:** el 100 % de `total` es `HH:MM:SS.cc`; `time` también, salvo **6 filas con
tiempo negativo** (`00:00:00.-12`, `00:00:-6.-83`…), todas con `speed = 0`. **No quedan tiempos sin
centésimas:** la truncación de la migración de oct-2025 (lote_05, defecto 3) ya no aparece. Solo 195
tiempos terminan en `.00` (1,07 %), lo que corresponde al azar (1 %); 2 workouts tienen todos los lapsos
en `.00`. Tiempos en cero (`00:00:00`): 0.

**Otros defectos de lapsos:**

| Hallazgo | Cifra |
|---|---:|
| Lapsos con nº > 8 (máximo 18) | 19 filas |
| Workouts con más de 8 filas de lapsos | 59 (casi todos de 2023 y de oct-2025) |
| Lapsos duplicados (mismo workout y mismo nº) | 399 grupos, **512 filas sobrantes** |
| — de ellos, duplicados exactos (mismo `time` y `total`) | 360 grupos, **470 filas sobrantes** |
| Workouts donde el último `total` ≠ suma de `time` (> 0,05 s) | 125 |

**Velocidad (`speed`, mph):**

| Rango | Lapsos |
|---|---:|
| = 0 | 6 |
| < 10 | 135 |
| 10–20 | 442 |
| 20–30 | 877 |
| 30–40 | 2.690 |
| 40–45 | 707 |
| 45–50 | 571 |
| 50–60 | 829 |
| 60–100 | 2.161 |
| **≥ 100** | **9.865** (máximo 41.425) |

Diagnóstico con cifras: en 18.056 de los 18.113 lapsos sin distancia confirmada, `speed` = 447,387 /
segundos del lapso **exactamente**: el trigger calcula bien. Lo que no cuadra es el lapso: los ≥ 100 mph duran en promedio
**1,5 s**. Por número de lapso, el 44–75 % dura menos de 5 s (lapso 1: 44 %; lapso 8: 76 %), y el total
promedio al lapso 5 es 33 s, cuando un breeze de 5 furlongs ronda los 60 s. **Interpretación:** el usuario
no toca un lapso por cada furlong (toques rápidos, dobles, pruebas o uso libre del cronómetro), así que la
velocidad por lapso con 200 m fijos no significa nada en la mitad de los datos. **Abierto para Luis.**

Por workout (3.597): 1.045 tienen todos sus lapsos ≥ 5 s, 1.230 los tienen todos < 5 s, 1.133 mixtos y
189 no tienen lapsos.
Con `actualDistanceFurlongs` (68 workouts) el trigger no calcula y deja la velocidad de la app: 127 de sus
170 lapsos no cuadran con 200 m.

**`workout.speed`: NULL en las 3.597 filas.** Nadie la llena.

### 3.2 Workouts (`workout`, 3.597 filas)

**Lapsos por workout:**

| Estado | isCalendar | Lapsos | Workouts |
|---|---|---|---:|
| Ejecutado | 0 | 0 | **27** (contra la regla «sin lapsos solo si es programado») |
| Ejecutado | 0 | 1–2 | 323 |
| Ejecutado | 0 | 3–4 | 716 |
| Ejecutado | 0 | 5–8 | 2.309 |
| Ejecutado | 0 | > 8 | 59 |
| Programado | 1 | 0 | 162 (ninguno a futuro: todos vencidos) |
| Programado | 1 | 3–4 | 1 (programado con lapsos) |

**`status`: 1 en las 3.597 filas.** No hay ni una baja lógica: el panel nunca la usó y el API borra
físicamente.

**Caballo:**

| `idHorse` | Workouts | Programados |
|---|---:|---:|
| Caballo real existente | 1.482 | 149 |
| UUID de ceros («Unassigned Horse», que sí existe en `horse`) | **1.528** | 14 |
| `''` | **581** | 0 |
| Apunta a un caballo que no existe | 6 | 0 |
| NULL | 0 | — |

**Valores de texto:**

| Campo | Valores (workouts) |
|---|---|
| `workoutType` | `Breezing` 3.565 · `''` 25 · `Handily` 7 |
| `surface` | `Dirt` 2.146 · `Artificial` 779 · `Turf` 636 · `''` 36 (21 programados) |
| `distance` | `05 Furlongs` 2.458 · `04` 472 · `03` 205 · `02` 138 · `01` 97 · `Gate A` 94 · `Gate B` 83 · `06` 33 · `''` 16 · `08 Furlongs` 1 |
| `trackCondition` | `good` 3.556 · `fast` 40 · `heavy` 1 (99 %: default que nadie cambia) |
| `actualDistanceFurlongs` | NULL 3.529 · 5→26 · 4→14 · 3→12 · 1→9 · 2→7 |
| `workoutTime` | `HH:MM:SS.cc` 3.455 · cero 142 (todos programados) |
| `weatherData` | presente en 649; sin doble codificación |
| `sessionId` | 17 con valor |

**Autoría:** `createdBy` = UUID de ceros («Deleted User» de la migración) en 24; `createdBy` que no existe
en `user`: 8; `updatedBy` vacío o inexistente: 8. Workouts sin ninguna fila en `userhorseworkout`: 10; sin
la fila de su creador: 22.

**Duplicados probables:** 3 grupos con igual creador, caballo, fecha y tiempo (3 sobrantes). Otros 11
grupos con igual creador, fecha y tiempo pero distinto caballo (12 filas): son sesiones multicaballo
anteriores a `sessionId`, legítimas.

**Fechas:** `date` ≠ día de `registerDate` en 293 workouts (programados y cargas tardías).

### 3.3 Media (JSON)

| Tabla.columna | NULL | `[]` | Arreglo de objetos | Doble codificación | `{media:[...]}` |
|---|---:|---:|---:|---:|---:|
| `workout.media` | 1.593 | 624 | 1.380 | 0 | 0 |
| `horse.media` | 299 | 53 | 147 | 0 | 0 |
| `user.profileMedia` | 824 | — | 20 | **10** (string JSON dentro de JSON) | 0 |
| `workoutstream.media` | 13 | 57 | 80 | 0 | 0 |
| `user.preferences` | 854 | — | — | — | — |

Forma de cada elemento:

| Forma | Workouts | Caballos | Usuarios |
|---|---:|---:|---:|
| `type, filename, syncStatus, uploadedAt, uploadedBy, visibility, description, localFilePath, isDuringWorkout` con `filename` = clave relativa | 1.215 (2.442 elementos) | 125 | 20 |
| Igual sin `syncStatus`/`localFilePath` (formato del panel o de la migración), clave relativa | 85 (166) | 21 | — |
| `filename` = URL completa | 80 (139) | 1 | — |

- Tipos en `workout.media`: `video/mp4` 1.101, `audio/mp3` 952, `image/jpeg` 694. Máximo 10 elementos
  en un workout; JSON más largo: 3.232 bytes.
- **`localFilePath` se guarda en el servidor** (1.361 filas: 1.215 workouts, 126 caballos, 20 usuarios): es la ruta del teléfono que lo subió; en otro aparato no
  sirve.
- El envoltorio `{media:[...]}` que escribe el `profile.php` del panel **no aparece hoy en ninguna fila**,
  y tampoco el formato viejo `{photos, videos, audios}`.

### 3.4 Huérfanos e integridad

| Chequeo | Filas |
|---|---:|
| Lapsos sin workout | 0 (FK) |
| `userhorseworkout` sin workout / sin usuario | 0 / 0 (FK) |
| `userhorseworkout.idHorse` vacío | **1.760** |
| `userhorseworkout.idHorse` que no existe | 5 |
| `userhorseworkout.idHorse` ≠ `workout.idHorse` | **1.200** |
| `userhorse` sin caballo | 0 (FK) |
| `shareworkout` sin workout | 2 |
| `sharehorse` sin caballo | 0 |
| Caballos sin ninguna fila `userhorse` | 29 |
| Caballos sin Owner | 47 |
| Caballos creados por el usuario de ceros | 31 |
| Workouts con creador inexistente | 8 |

### 3.5 Duplicados

| Tabla | Grupos | Filas sobrantes |
|---|---:|---:|
| `userhorse` (`idUser`,`idHorse`) | 0 | 0 |
| `userhorseworkout` (`idUser`,`idWorkout`) | 194 | 195 |
| `workouttime` (`idWorkout`, nº de lapso) | 399 | 512 (470 exactos) |
| `workout` (creador, caballo, fecha, tiempo) | 3 | 3 |
| `sharehorse` (`idUser`,`idHorse`) | 11 | 16 |
| `usertoken`: mismo token en más de un usuario | 18 | 18 |
| `horse.registrationNumber` repetido | 3 | 3 |
| `horse`: mismo nombre y mismo creador | 15 | 18 |

### 3.6 Usuarios (854)

| Estado | Usuarios |
|---|---:|
| `status=1`, verificado | 277 |
| `status=1`, en gracia | 4 |
| `status=1`, **BLOQUEADO** por el gate (`emailVerified=0` y `emailGraceUntil < NOW()`) | **559** |
| `status=0` (desactivados, sin plazo) | 14 |

- **Bloqueados que siguen abriendo la app:** 46 con acceso en los últimos 90 días.
- Token de verificación pendiente: 112.
- **`password_type`:** md5 578 (67,7 %, todos hash hex de 32) · bcrypt 276 (275 con `$2b$` y **1 con la
  contraseña vacía**). Ningún `$2a$`/`$2y$` en la base, aunque el panel convierte a `$2a$`.
- `idGroup` (usuarios del panel): 3. `language` = `en` y `timezone` = `UTC` en los 854: nunca se llenan.
- Altas por año: 2023 277 · 2024 125 · 2025 216 · 2026 236.

### 3.7 Accesos y aparatos

- `userhorse.accessType`: Owner 491 (123 usuarios) · Trainer 47 (15) · Guest 16 (8) · **Blocked 3** ·
  **Suspended 2**. Texto libre, sin enum. `sharehorse.accessType`: Owner 22 · Guest 13 · Trainer 6.
- `usertoken`: 672 tokens de 572 usuarios, **todos `tokenType='fcm'`** (el default `device` nunca se
  usa). Por usuario: 1 → 549 usuarios; 2 → 15; 3 → 2; 4 → 2; **5 o más → 4 usuarios (máximo 44)**. 282
  usuarios sin token. 18 tokens repetidos entre usuarios distintos (aparato que cambió de cuenta).
- `notification`: 269 filas de solo 9 usuarios, **todas `status=0`** (ninguna marcada leída en la base).
- `userhorseworkout`: rating 0 en 3.618 y NULL en 1.691 (nadie califica); favorito en 120.
- `workoutstream`: `status` 0 → 49, 3 → 79, **1 → 22** (en vivo sin cerrar).

### 3.8 Actividad

Workouts creados por mes (`registerDate`), últimos 12 meses:

| Mes | Workouts | Programados | Creadores | Sin caballo | Lapsos | Lapsos < 5 s |
|---|---:|---:|---:|---:|---:|---:|
| 2025-12 | 73 | 5 | 18 | 30 | 283 | 162 |
| 2026-01 | 59 | 1 | 12 | 47 | 293 | 166 |
| 2026-02 | 161 | 0 | 17 | 121 | 618 | 208 |
| 2026-03 | 53 | 3 | 15 | 41 | 250 | 145 |
| 2026-04 | 21 | 0 | 10 | 17 | 98 | 65 |
| 2026-05 | 42 | 2 | 16 | 28 | 231 | 158 |
| 2026-06 | 5 | 3 | 3 | 1 | 13 | 7 |
| 2026-07 | 6 | 0 | 1 | 0 | 24 | 0 |
| 2026-08 | 37 | 0 | 9 | 29 | 199 | 63 |
| 2026-09 | 25 | 0 | 12 | 22 | 125 | 90 |
| 2026-10 | 33 | 0 | 10 | 29 | 176 | 122 |
| 2026-11 | 35 | 0 | 9 | 27 | 161 | 99 |
| 2026-12 (al 7) | 4 | 0 | 3 | 4 | 31 | 21 |

El pico fue 2023 (426 workouts en jul-2023). Desde 2024 la app vive entre 20 y 80 workouts al mes, con
picos por migraciones (oct/nov-2025, feb-2026).

**Usuarios activos** (según la fuente disponible):

| Fuente | 30 días | 90 días | 365 días |
|---|---:|---:|---:|
| Crearon algún workout | 12 | 30 | 95 |
| `accesslog` (existe desde el 09-mar-2026) | 21 | 64 | 194* |
| `usertoken.lastAccessDate` | 21 | 63 | 267 |
| `user.lastAccessDate` | 18 | 64 | 267 |

\* `accesslog` solo cubre nueve meses.

### 3.9 Tamaño de la data por usuario (dimensiona la descarga al cambiar de teléfono)

Visibles = creados por el usuario **más** los de caballos con `userhorse` no bloqueado.

| Medida | p50 | p90 | p95 | p99 | Máximo |
|---|---:|---:|---:|---:|---:|
| Workouts visibles | 1 | 13 | 70 | 756 | **991** |
| Lapsos | 8 | 73 | — | 3.603 | **5.400** |
| Elementos de media | — | 3 | — | — | 1.629 |

- Solo **242 de 854** usuarios ven algún workout; 10 ven 100 o más y 4 ven 500 o más. El que más creó,
  680.
- Tamaño medio en texto: workout ≈ 490 bytes (con JSON), lapso ≈ 110 bytes. **El usuario más grande
  baja ≈ 1,1 MB de texto** sin contar caballos ni media. La respuesta actual de `/api/migration/migrate`
  pesa 1,8 MB (log de PM2).
- **Conclusión:** una descarga completa en una sola petición comprimida (gzip) es viable para todos; no
  hace falta paginar por necesidad, aunque conviene por robustez (§ 7.3). La media son archivos aparte en
  Spaces y se bajan bajo demanda.

---

## 4. Base vieja `eWorkout` (v1)

19 tablas, ≈ 14 MB. Última escritura de datos de negocio: **29-oct-2025**; `usertoken` hasta
**01-dic-2025**.

| Tabla | Filas | Último movimiento | Equivalente en v2 |
|---|---:|---|---|
| `workouttime` | 15.203 | — | `workouttime` |
| `userhorseworkout` | 3.987 | — | `userhorseworkout` |
| `workout` | 2.973 | 29-oct-2025 | `workout` |
| `workouttimestream` | 1.476 | — | `workouttimestream` |
| `notification` | 1.361 | alta 19-ago-2024 | `notification` |
| `workoutcomment` | 894 | 11-sep-2025 | **sin equivalente** (comentarios por audio, `commentsUrl`) |
| `accesslog` | 680 | 18-jul-2025 | `accesslog` |
| `user` | 587 | 28-oct-2025 | `user` (columna `photoUrl` → `profileMedia`) |
| `share` | 556 | — | `shareworkout` |
| `userhorse` | 517 | 19-oct-2025 | `userhorse` |
| `horse` | 458 | 19-oct-2025 | `horse` |
| `usertoken` | 345 | **01-dic-2025** | `usertoken` |
| `usertoken_backup_20251017` | 338 | — | respaldo |
| `workoutstream` | 273 | — | `workoutstream` |
| `workoutcommentsstream` | 152 | — | sin equivalente |
| `galleryrating` | 133 | — | `galleryrating` |
| `workouthorse` | 105 | — | sin equivalente (antecesor de la sesión multicaballo) |
| `help` | 16 | — | `help` |
| `sharehorse` | 10 | — | `sharehorse` |

**Qué sigue dependiendo de ella** (droplet, `~/api_echronometer/src`, sin backups):

1. **`user.controller.js` → `singIn`** (línea ~373): si el correo no existe en v2, **busca en la base vieja
   y autentica con su md5**; marca `needsInitialSync` y la app dispara la migración del usuario. Es la
   puerta de entrada de los usuarios de la v1 que nunca abrieron la 2.x.
2. **`migration.controller.js` / `migration.service.js`**: rutas `/api/migration/check`, `/migrate`,
   `/stats/:userId`, `/clean/:email`, `/migrate-notifications`. Copian de v1 a v2 con
   `INSERT … ON DUPLICATE KEY UPDATE` en `user`, `horse`, `userhorse`, `workout`, `userhorseworkout`,
   `workouttime`, `notification`.
3. **PM2:** en el droplet solo corren `api_eauction`, `api_echronometer` y `api_eauction_v2`. Existe el log
   `api-eworkout-out.log` (última escritura 05-abr-2026) de la API v1, que ya no está en la lista activa.
   La escritura del 01-dic-2025 en `usertoken` vieja cuadra con esa API todavía viva entonces.
4. Ni el panel ni otras apps de `/var/www` nombran la base `eWorkout`.

**Implicación para la 2.0:** decidir si se conserva el rescate de usuarios de la v1 (587 en la vieja,
579 migrados en oct-2025) o si se cierra con una migración final y se apaga la base vieja.

---

## 5. Panel PHP `/var/www/apps/eworkout`

**Qué es:** «Equitime Chronometer Control Panel», PHP 7.4 sin framework, mysqli con SQL armado por
concatenación (`escapeSQL`), misma base `echronometer`. Módulos: Dashboard, Users, Groups, Tasks,
Profile, Horses, Workouts, Notifications, Reports (detalle en `lote_12_droplet.md`). 10.522 líneas en 19
archivos PHP propios.

### 5.1 Cómo autentica

- `login.php` valida contra `user` (`verifyPassword`: `password_verify` para bcrypt, `md5()` para md5) y
  pone siete cookies: `GF_EWORKOUT='authenticated'`, `_USERID`, `_USERLOGIN`, **`_USERPASSWORD` (el
  hash)**, `_USERNAME`, `_GROUPUSERID`, `_GROUPUSERNAME`. No se ven `httponly`, `secure` ni `samesite`.
- `requireAuth()` (`function.php:93`) solo comprueba que la cookie `GF_EWORKOUT` valga
  `'authenticated'`. `requireAccess()` (`:182`) toma el grupo **de la cookie** `GF_EWORKOUT_GROUPUSERID`.
  **No hay sesión en el servidor ni firma: quien fabrique las cookies con el id del grupo administrador
  entra como administrador.** El id de grupo es un UUID, difícil de adivinar pero no secreto.
- Recuperación de contraseña: `password_resets`, token de 1 h; guarda bcrypt convertido a `$2a$`.

### 5.2 Escrituras directas sin pasar por el API

| Archivo:línea | Tabla | Operación | Física o lógica | Toca algo que vive en el teléfono |
|---|---|---|---|---|
| `src/management/horse.php:238` | `horse` | INSERT (alta) | — | **Sí** |
| `src/management/horse.php:264` | `horse` | UPDATE (edición) | — | **Sí** |
| `src/management/horse.php:312` | `horse` | UPDATE `status=0` si tiene workouts activos | **Lógica** | **Sí** |
| `src/management/horse.php:316` | `horse` | **DELETE** si no tiene workouts (cascada a `userhorse`, `sharehorse`) | **Física** | **Sí** |
| `src/management/horse.php:405` | `horse` | UPDATE `media` (foto a Spaces `horses/`) | — | **Sí** |
| `src/management/workout.php:251` | `workout` | UPDATE `status=0` | **Lógica** | **Sí** |
| `src/management/notification.php:188` | `notification` | INSERT por destinatario (push FCM) | — | Sí (bandeja) |
| `src/security/user.php:320` | `user` | INSERT | — | Sí (cuenta) |
| `src/security/user.php:328, 337` | `user` | UPDATE datos y contraseña (con guarda `lastAccessDate = lastAccessDate`) | — | Sí (perfil) |
| `src/security/user.php:377, 385, 393` | `user` | UPDATE `clearGate`, `extendGrace`, `markVerified` (con guarda) | — | Sí (gate) |
| `src/security/user.php:437` | `user` | **DELETE** (cascada a `userhorse`, `userhorseworkout`, `usertoken`, `notification`, `accesslog`, `galleryrating`, `sharehorse`; workouts quedan huérfanos; falla si creó caballos, y el panel responde «deleted» igual porque no revisa el resultado) | **Física** | **Sí** |
| `src/security/user.php:537` | `usertoken` | DELETE (forzar salida del aparato) | Física | Sí (sesión) |
| `src/security/user.php:633` | `accesslog` | DELETE | Física | No |
| `src/security/profile.php:54` | `user` | UPDATE `profileMedia` (formato `{media:[...]}`) **sin guarda de `lastAccessDate`** | — | Sí |
| `src/security/profile.php:102` | `user` | UPDATE nombre, correo, teléfono, contraseña **sin guarda** | — | Sí |
| `reset-password.php:88` | `user` | UPDATE contraseña bcrypt **sin guarda** | — | Sí |
| `forgot-password.php:53, 57`; `reset-password.php:93` | `password_resets` | DELETE / INSERT | Física | No |
| `src/security/group.php:176–240` | `group`, `access` | INSERT, UPDATE, DELETE | Física | No |
| `src/security/task.php:177–222` | `task` | INSERT, UPDATE, DELETE | Física | No |
| `scripts/migrate_accesslog.php:136` | `accesslog` | INSERT (script manual, dry-run por defecto) | — | No |

**Para local primero:** el panel cambia `horse`, `workout`, `userhorse` (por cascada) y `user` sin dejar
rastro que un teléfono pueda pedir: no hay `updatedAt`, el borrado de caballos y de usuarios es físico y la
baja de workouts no la ve nadie (hoy 0 bajas). La 2.0 necesita que **todo** cambio del panel deje marca
de versión y lápida (§ 7).

---

## 6. Riesgos y deuda del modelo

### 6.1 Urgente (seguridad, fuera del modelo pero sobre estos datos)

1. **`/api/migration/*` sin autenticación en producción** (`migration.routes.js` dice «Public (temporary
   - for development only)»; `app.js:166` lo monta sin `checkauth`):
   - `DELETE /api/migration/clean/:email` hace `SET FOREIGN_KEY_CHECKS = 0` y borra `workouttime`,
     `workout`, `horse` y `user` de cualquier usuario cuyo correo exista en la base vieja (587).
   - `POST /api/migration/migrate {userId}` devuelve toda la data del usuario (perfil con correo,
     caballos, workouts) y además **reescribe con `ON DUPLICATE KEY UPDATE` lo que venga de la v1**. Está
     en uso: 1.490 líneas en el log de PM2, respuestas de 1,8 MB.
   - No se pudo leer la configuración de nginx para ver si filtra `/api/migration`; el log prueba que
     `/migrate` llega a Node.
   - **Recomendación (decide Luis):** exigir `checkauth` y `req.user.id === userId` en `/migrate`, y
     retirar `/clean` ya. Es una escritura en producción: va con script, revisión y su sí.
2. **Cookie del panel fabricable** (§ 5.1) y el hash de la contraseña viaja en cookie.
3. **Tres respaldos de `user`** con correos y hashes dentro de la base viva.

### 6.2 Deuda del modelo

| # | Deuda | Cifra | Efecto en la 2.0 |
|---|---|---|---|
| 1 | `ON UPDATE CURRENT_TIMESTAMP` en `user.lastAccessDate` | 854 filas | Ya borró la fecha de 788 usuarios (13-ago-2026). `profile.php` y `reset-password.php` aún la pisan |
| 2 | `userhorse.registerDate` con `ON UPDATE` | 75 accesos Owner con fecha de alta posterior al caballo | La fecha de alta no es fiable |
| 3 | **Sin `updatedAt` fiable** en ninguna tabla | `workout.lastAccessDate` = 05-oct-2025 en 2.775 de 3.597 | No hay delta de sincronización posible con lo que existe |
| 4 | `workouttime` sin ninguna fecha | 18.283 | No se sabe cuándo cambió un lapso |
| 5 | **Sin borrado lógico con fecha** | `status=0` en 0 workouts y 1 caballo; borrados físicos en API y panel | Un teléfono no se entera de lo borrado |
| 6 | `workout` sin FK a `horse` ni a `user` | 6 caballos y 8 creadores inexistentes | Integridad solo por código |
| 7 | Tres formas de «sin caballo» | `''` 581, UUID ceros 1.528, en `userhorseworkout` `''` 1.760 | Consultas con tres casos |
| 8 | `userhorseworkout` mezcla metadatos y permiso; `idHorse` copiado | 1.200 desalineados | Doble fuente de verdad |
| 9 | Sin UNIQUE en (`idUser`,`idWorkout`), (`idWorkout`,`lap`), (`idUser`,`idHorse`) | 195 + 512 sobrantes | Reintentos de la cola duplican |
| 10 | Lapsos como texto (`lap`, `time`, `total` varchar) | 2 formatos de `lap`, 6 negativos | Comparar y ordenar exige parsear |
| 11 | Velocidad calculada por trigger con 200 m fijos | 9.865 lapsos ≥ 100 mph | Dato de negocio en la base; el doc 05 pide no repetirlo |
| 12 | `accessType`, `workoutType`, `surface`, `distance` en texto libre | `Suspended` = `Blocked`; vacíos | Sin dominio cerrado |
| 13 | Media con `localFilePath`, URLs completas y doble codificación | 1.361 filas con ruta local; 81 con URL; 10 dobles | El otro teléfono no puede usarla |
| 14 | `workout.speed`, `user.preferences`, `language`, `timezone`, `usertoken.tokenType` sin uso real | 100 % NULL o default | Columnas muertas |
| 15 | 10 procedimientos y `time_to_seconds` sin uso | — | Código muerto |
| 16 | Nombres mezclados (`contact_messages` en snake_case, `dame`, `isStoped`) | — | Regla de oro: la columna manda; decidir si se corrige o se hereda |
| 17 | `usertoken` sin fecha de alta ni `deviceId` | 4 usuarios con 5 a 44 tokens | No sirve para «una cuenta, un teléfono» |
| 18 | `notification.status` nunca pasa a leída en la base | 269 de 269 | La lectura vive solo en el teléfono |

---

## 7. Lo que el API 2.0 y la sincronización necesitan del modelo

**Propuesta. Nada se ejecuta. Decide Luis.** Todo es **aditivo**: el API 1 y el panel siguen funcionando
mientras conviven. Precedente: eAuction 2.0 (convivencia de API y panel sobre la misma base) y la regla
del doc 12 de la lectura 2.3.1 (`updatedAt` frente a `lastSeenAt`).

### 7.1 Cambios de esquema aditivos

| # | Cambio | Tablas | Para qué |
|---|---|---|---|
| A1 | `updatedAt DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)` | `workout`, `workouttime`, `horse`, `userhorse`, `userhorseworkout`, `user`, `notification`, `shareworkout`, `sharehorse` | Delta de sincronización (`?since=`). Lo pone la base: cubre también al panel sin tocarlo. Rellenar las filas viejas con `registerDate` |
| A2 | `deletedAt DATETIME(3) NULL` + índice | las mismas | Lápida: el teléfono recibe lo borrado. La 2.0 nunca borra físico; el panel pasa a usar `deletedAt` (cambio en 3 líneas: `horse.php:312/316`, `workout.php:251`, `user.php:437`) |
| A3 | `version INT NOT NULL DEFAULT 1` | `workout`, `horse`, `userhorse` | Conflictos entre aparatos (dueños y testers con varios teléfonos): se escribe con `WHERE version = ?` |
| A4 | `lastSeenAt` nueva en `user` | `user` | Separar actividad de modificación; `lastAccessDate` queda para el API 1 |
| A5 | `lapNumber TINYINT`, `timeMs INT`, `totalMs INT` | `workouttime`, `workouttimestream` | Lapso normalizado a número y milisegundos; `lap`, `time`, `total` se conservan para el API 1 |
| A6 | Índices `(createdBy, updatedAt)` en `workout`; `(idUser, updatedAt)` en `userhorse` y `userhorseworkout`; `(idWorkout, updatedAt)` en `workouttime` | — | Consultas de delta por usuario |
| A7 | UNIQUE (`idWorkout`,`lapNumber`), (`idUser`,`idWorkout`), (`idUser`,`idHorse`) | después de limpiar § 7.2 | Idempotencia: el reintento de la cola no duplica |
| A8 | `usertoken`: `deviceId`, `platform`, `createdAt`, `revokedAt` | `usertoken` | Ranuras «una cuenta, un teléfono», como eAuction |
| A9 | `mediaVersion` o normalizar en sitio (§ 7.2 paso 8) | `workout`, `horse`, `user` | Un solo formato: `[{type, key, uploadedAt, uploadedBy}]` |
| A10 | Dejar de calcular `speed` en la base (retirar los triggers cuando el API 1 se apague) | `workouttime` | La velocidad se deriva de `timeMs` y la distancia real en la app y el API |

### 7.2 Plan de normalización de datos dañados

Orden: primero lo que no destruye, al final lo destructivo; cada paso con respaldo, ensayo en seco con
`SELECT COUNT(*)` y script revisado (regla 11). Cifras del 07-Dic-2026.

| Paso | Qué | Filas | Destructivo |
|---|---|---:|---|
| 0 | Respaldo de `workout`, `workouttime`, `userhorseworkout`, `horse`, `user` | 28 MB | No |
| 1 | Rellenar `updatedAt` = `registerDate` (o `lastAccessDate` donde no sea el 05-oct-2025) | ≈ 29.500 | No |
| 2 | `lapNumber` desde `lap` (`Lap nº NN` 14.514 y `NN` 3.749) | 18.263 | No |
| 3 | `lapNumber` de los 20 lapsos vacíos, por orden de `total` dentro de su workout | 20 | No |
| 4 | `timeMs`/`totalMs` desde `HH:MM:SS.cc` | 18.277 | No |
| 5 | Marcar inválidos los 6 tiempos negativos (`timeMs` NULL) | 6 | No |
| 6 | Unificar «sin caballo» a un solo valor (UUID de ceros o NULL; **decide Luis**) | 581 workouts + 1.760 `userhorseworkout` | Cambia valor |
| 7 | Alinear `userhorseworkout.idHorse` con `workout.idHorse` (o dejar de usarlo) | 1.200 (+5 inexistentes) | Cambia valor |
| 8 | Media: decodificar `profileMedia` doble; `filename` URL → clave; quitar `localFilePath`; `[]` y NULL a NULL | 10 + 81 + 1.361 filas + 677 vacíos | Cambia valor |
| 9 | Vacíos de texto: `workoutType ''` (25), `surface ''` (36), `distance ''` (16), `08 Furlongs` (1) | 78 | Cambia valor |
| 10 | Lapsos duplicados exactos → `deletedAt` | 470 | Lógico |
| 11 | Lapsos duplicados no exactos → revisión manual | 42 | Revisar |
| 12 | `userhorseworkout` duplicados → `deletedAt` | 195 | Lógico |
| 13 | Workouts duplicados exactos → `deletedAt` | 3 | Lógico |
| 14 | Workouts ejecutados sin lapsos (27) y programados vencidos (162) | 189 | Decide Luis |
| 15 | Workouts con más de 8 lapsos (59): se conservan; la regla de 8 vale solo hacia adelante | 59 | No |
| 16 | `workout.idHorse` inexistente (6), creador inexistente (8), `shareworkout` sin workout (2) | 16 | Decide Luis |
| 17 | `usertoken` repetido entre usuarios: dejar el más reciente | 18 | Físico (no es dato del usuario) |
| 18 | Velocidad: no se reescribe; se marca sospechosa la de los lapsos < 5 s, o se deja de mostrar | 9.865 | No |
| 19 | Crear los UNIQUE de A7 | — | No |
| 20 | Al apagar el API 1: retirar triggers, procedimientos y `time_to_seconds`; mover los respaldos `user_backup_*` fuera de la base viva | 4 + 10 + 1; 3 tablas | Sí, al final |

### 7.3 Lo que la descarga al cambiar de teléfono necesita

- **Un endpoint autenticado** que reemplace a `/api/migration/migrate`: `GET /v2/sync?since=` con
  workouts, lapsos, caballos, accesos y lápidas, ordenado por `updatedAt` y paginado por cursor
  (`updatedAt`,`id`). Con `since` vacío es la descarga completa: ≤ 1,1 MB de texto en el peor caso de hoy.
- **Idempotencia por UUID del teléfono** (el API 1 ya la tiene desde el 01-dic-2026) y UNIQUE de A7.
- **Regla de visibilidad única:** creador o `userhorse` no bloqueado; `userhorseworkout` solo metadatos.

### 7.4 Abierto (solo esto se pregunta)

1. ¿Qué significan los lapsos de menos de 5 s (54 %): uso libre del cronómetro, toques dobles o pruebas?
   ¿Se sigue mostrando la velocidad con 200 m fijos?
2. «Sin caballo»: ¿UUID de ceros, NULL o un caballo «Sin asignar» por usuario?
3. ¿Se conserva el rescate de usuarios de la v1 al iniciar sesión, o se hace una migración final y se apaga
   la base `eWorkout`?
4. ¿Cerrar ya `/api/migration/clean` y proteger `/migrate` en el API 1 (escritura en producción, con su sí)?
5. ¿Qué hacer con los 559 bloqueados por el gate, 46 de ellos activos, al llegar la 2.5 local primero?
6. ¿Pasa el panel a escribir por el API 2.0, o basta con que respete `updatedAt`/`deletedAt`?
