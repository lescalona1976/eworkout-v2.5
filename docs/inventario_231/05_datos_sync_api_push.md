# Inventario 2.3.1 — Área 5: datos locales, sincronización, contrato con el API y push

Fecha: 2026-12-07 (hora de Costa Rica, 16:22). Fuente: la 2.3.1 en `../../v2.0/eworkout` (solo lectura), carpeta `lib/`, más
`ios/Runner/AppDelegate.swift`, `ios/Runner/Info.plist`, `android/app/src/main/AndroidManifest.xml` y `pubspec.yaml` en lo
que toca a push. Las rutas de código son relativas a `lib/` salvo que se diga otra cosa.

- **El código manda.** Si un documento de `lectura_231/` dice otra cosa, la diferencia va en «Discrepancias».
- **NO VERIFICADO** = comportamiento del servidor o del aparato que no se puede comprobar leyendo el cliente.
- No hay credenciales en este documento. Donde el código tiene una (por ejemplo, la clave de OpenWeatherMap en
  `src/core/constants/app_constants.dart:37`) se escribe «[credencial omitida]».
- **Hecho de base que condiciona todo lo demás:** la 2.3.1 **no usa drift**. Usa `sqflite ^2.3.3` (`pubspec.yaml:95`) con SQL a
  mano, y el cliente HTTP es `dio ^5.8.0+1` (`pubspec.yaml:37`), con `http ^1.4.0` en tres lugares sueltos.

---

## Archivos de código leídos completos

| Archivo | Líneas | Lectura |
|---|---|---|
| `src/database/local_database.dart` | 1139 | completo |
| `src/database/migrations/delete_bad_laps.dart` | 65 | completo |
| `src/database/migrations/fix_sync_queue_lap_format.dart` | 84 | completo |
| `src/database/migrations/fix_workout_types.dart` | 177 | completo |
| `src/services/sync_service.dart` | 1836 | completo |
| `src/services/initial_sync_service.dart` | 625 | completo |
| `src/services/upload_media_file_service.dart` | 370 | completo |
| `src/services/api_database_service.dart` | 2151 | completo |
| `src/services/push_notification_service.dart` | 537 | completo |
| `src/services/local_notification_service.dart` | 410 | completo |
| `src/services/connectivity_controller_service.dart` | 144 | completo |
| `main.dart` | 1263 | 1-780 y 921-1263 completos; 780-920 (despacho de deep links) solo buscado |
| `src/core/constants/app_constants.dart` | 660 | 1-55 y 540-660 completos; tokens de diseño (56-539) solo listados |
| `src/features/horses/data/horse_repository.dart` | 1234 | 286-1234 completo (escritura, cola y permisos); 1-285 (lecturas) solo buscado |
| `src/features/workouts/data/workout_repository.dart` | 1092 | 1-330, 380-670 y 800-1092 completos; 330-380 y 670-800 (lecturas) solo buscados |
| `src/features/notifications/data/notification_repository.dart` | 460 | 100-460 completo; 1-100 (lecturas) solo buscado |
| `src/features/profile/data/profile_repository.dart` | 294 | 60-230 completo (escritura y cola) |
| `src/features/calendar/data/calendar_repository.dart` | 325 | buscado: no escribe ni encola |
| `src/features/trends/data/trends_repository.dart` | 832 | buscado: no escribe ni encola |
| `src/features/workouts/data/camera_repository.dart` | 105 | 15-65 leído: solo archivos en disco |
| `src/features/workouts/data/workout_stream_repository.dart` | 108 | buscado: solo lecturas al API |

Lecturas parciales de apoyo: `src/core/providers/user_provider.dart` (272-770, 857-1000, 1395-1470), `src/modulecontroller.dart`
(55-140), `src/services/workout_stream_service.dart` (180-300), `src/features/calendar/widgets/calendar_addevent.dart` (380-495),
`src/features/workouts/chronometer_page.dart` (2960-3090 y 4195-4240), `src/features/horses/horseworkouts_provider.dart` (70-140),
`src/features/horses/horseusers_provider.dart` (70-135), `src/features/profile/profile_provider.dart` (360-500),
`src/features/settings/settings_page.dart` (280-300), `ios/Runner/AppDelegate.swift` (10-70).

**Resumen: 11 de 21 archivos del área leídos completos;** los otros 10 se leyeron completos en la parte que escribe, encola o
llama al API, y solo se buscaron en las lecturas de pantalla.

---

## Esquema local v13

Base `eworkout_local.db` en `getDatabasesPath()`, `openDatabase(version: 13, onCreate, onUpgrade)`
(`src/database/local_database.dart:27-37`). No hay `onConfigure`, así que **nunca se ejecuta `PRAGMA foreign_keys = ON`**: las
`FOREIGN KEY` del esquema son decorativas y SQLite no las hace cumplir (búsqueda de `foreign_keys` y `onConfigure` sin
resultados). Todos los ids de negocio son `TEXT` (UUID generado en el cliente), las fechas son `TEXT` ISO-8601 y los JSON van como
`TEXT`.

### `user_local` (`local_database.dart:43-64`)

| Columna | Tipo | Clave / default |
|---|---|---|
| id | TEXT | PRIMARY KEY |
| firstName, lastName, email | TEXT | NOT NULL |
| profileMedia | TEXT | JSON (lista de `Media`) |
| phoneNumber | TEXT | |
| timezone | TEXT | DEFAULT 'UTC' |
| language | TEXT | DEFAULT 'en' |
| preferences | TEXT | JSON |
| emailVerified | INTEGER | DEFAULT 0 |
| emailVerificationExpires | TEXT | (v12) |
| emailGraceUntil | TEXT | (v13); NULL = sin plazo, el gate no bloquea |
| status | INTEGER | DEFAULT 1 |
| registerDate, lastAccessDate | TEXT | NOT NULL |
| syncStatus | INTEGER | DEFAULT 0 |
| lastSync | TEXT | |
| initialSyncCompleted | INTEGER | DEFAULT 0 |

No existe columna `password` ni `passwordType`, aunque dos mapeadores la escriben (ver Deuda D-03).

### `horse_local` (`local_database.dart:67-89`)

`id TEXT PK`, `name TEXT NOT NULL`, `registrationNumber TEXT`, `gender TEXT NOT NULL`, `color, breed, sire, dame TEXT`, `dob TEXT`,
`weight REAL`, `height REAL`, `media TEXT` (JSON), `status INTEGER DEFAULT 1` (0 = borrado lógico), `registerDate TEXT NOT NULL`,
`lastAccessDate TEXT NOT NULL`, `createdBy, updatedBy TEXT`, `syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`.
La columna se llama `dame` (el API la llama `dam` en algunos puntos, ver `lectura_231/lote_09.md`).

### `workout_local` (`local_database.dart:92-123`)

`id TEXT PK`, `idHorse TEXT NOT NULL` (vacío `''` = sin caballo), `date TEXT NOT NULL`, `trainer, jockey, racecourse, surface TEXT`,
`distance TEXT` (por ejemplo «05 Furlongs»), `workoutType TEXT`, `workoutTime TEXT` («00:00:41.86»), `speed REAL`,
`trackCondition TEXT`, `weatherData TEXT` (JSON), `media TEXT` (JSON), `customColor TEXT`, `isCalendar INTEGER DEFAULT 0`
(1 = programado), `comments TEXT`, `isVisibleComments INTEGER DEFAULT 0`, `sessionId TEXT` (v10, sesión multicaballo),
`actualDistanceFurlongs INTEGER` (v11), `status INTEGER DEFAULT 1`, `registerDate, lastAccessDate TEXT NOT NULL`,
`createdBy, updatedBy TEXT`, `syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`, `FOREIGN KEY (idHorse) → horse_local(id)`.

### `workouttime_local` (`local_database.dart:126-138`)

`id TEXT PK`, `idWorkout TEXT NOT NULL`, `lap TEXT NOT NULL`, `time TEXT NOT NULL` (parcial), `total TEXT NOT NULL` (acumulado),
`speed REAL`, `syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`, `FK idWorkout → workout_local(id)`.
- Formato real de `id` y `lap` cuando el lapso nace en el teléfono: `id = '<idWorkout>_<lap>'` y `lap = 'Lap nº 01'`
  (`src/features/workouts/data/workout_repository.dart:1031, 1043`). Cuando viene del servidor: `id` del servidor y `lap = '01'`
  (`src/services/sync_service.dart:1572-1574`). **Conviven dos formatos en la misma columna.**

### `userhorse_local` (`local_database.dart:141-158`)

`id TEXT PK` (convenio `'<idUser>_<idHorse>'`), `idUser TEXT NOT NULL`, `idHorse TEXT NOT NULL`, `customColor TEXT DEFAULT ''`,
`accessType TEXT DEFAULT 'Guest'` (Owner, Trainer, Guest, Blocked, Suspended), `isNew INTEGER DEFAULT 1`,
`isFavorite INTEGER DEFAULT 0`, `status INTEGER DEFAULT 1`, `registerDate TEXT NOT NULL`, `createdBy TEXT`,
`syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`, FK a `user_local` y `horse_local`.
No hay índice UNIQUE sobre `(idUser, idHorse)`: la unicidad depende solo del convenio del `id`.

### `userhorseworkout_local` (`local_database.dart:161-178`)

`id TEXT PK`, `idUser TEXT NOT NULL`, `idHorse TEXT`, `idWorkout TEXT NOT NULL`, `isFavorite INTEGER DEFAULT 0`,
`isNew INTEGER DEFAULT 1`, `rating INTEGER`, `status INTEGER DEFAULT 1`, `registerDate TEXT NOT NULL`, `syncStatus INTEGER DEFAULT 0`,
`lastSync TEXT`, tres FK. Formatos de `id` en uso: UUID del servidor (`src/services/initial_sync_service.dart:337`),
`'<idUser>_<idWorkout>_<ms>'` al marcar favorito (`workout_repository.dart:505`) y UUID v4 local al abrir un workout compartido
(`workout_repository.dart:871`).

### `workoutstream_local` (`local_database.dart:181-194`)

`id TEXT PK`, `idWorkout TEXT NOT NULL`, `idUser TEXT NOT NULL`, `type TEXT NOT NULL`, `data TEXT NOT NULL`, `created_at TEXT NOT NULL`
(única columna en snake_case), `syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`. Solo la escribe `WorkoutStreamService`
(`src/services/workout_stream_service.dart:200-214`), un servicio SSE que **nadie instancia** fuera de su archivo (código muerto).

### `art_gallery_votes` (`local_database.dart:197-208`)

`id INTEGER PK AUTOINCREMENT`, `userId TEXT NOT NULL` (rompe la regla `idUser`), `photo TEXT NOT NULL`, `votes INTEGER DEFAULT 1`,
`votedAt TEXT NOT NULL`, `syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`, `UNIQUE(userId, photo)`. Declarada obsoleta en
`src/features/artgallery/artgallery_provider.dart:282`; la galería habla directo con el API. Solo se borra al eliminar la cuenta.

### `sync_queue` (`local_database.dart:211-224`)

| Columna | Tipo | Notas |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | |
| entityType | TEXT NOT NULL | ver tabla de tipos en «Escritura y cola» |
| entityId | TEXT NOT NULL | |
| action | TEXT NOT NULL | `CREATE`, `UPDATE`, `DELETE` (`app_constants.dart:561-563`) |
| data | TEXT NOT NULL | JSON del payload |
| syncStatus | INTEGER DEFAULT 0 | 0 pendiente, 1 sincronizado, 2 error (`app_constants.dart:556-558`) |
| retryCount | INTEGER DEFAULT 0 | se incrementa, nunca se consulta |
| createdAt | TEXT NOT NULL | orden de envío |
| syncedAt | TEXT | |
| errorMessage | TEXT | |

### `notification_local` (`local_database.dart:227-243`)

`id INTEGER PRIMARY KEY` (el cliente mete `DateTime.now().millisecondsSinceEpoch`), `idUser TEXT NOT NULL`,
`idNotification TEXT NOT NULL UNIQUE`, `title TEXT NOT NULL`, `body TEXT NOT NULL`, `payload TEXT` (JSON),
`token TEXT NOT NULL`, `registerDate TEXT NOT NULL`, `lastAccessDate TEXT`, `status INTEGER DEFAULT 0` (0 no leída, 1 leída),
`syncStatus INTEGER DEFAULT 0`, `lastSync TEXT`, FK a `user_local`.

### Índices (`local_database.dart:246-256`)

`idx_workout_horse(workout_local.idHorse)`, `idx_workout_date(date)`, `idx_workout_session(sessionId)`,
`idx_workouttime_workout(workouttime_local.idWorkout)`, `idx_art_gallery_user(userId)`, `idx_art_gallery_sync(syncStatus)`,
`idx_sync_queue_status(sync_queue.syncStatus)`, `idx_sync_queue_entity(entityType, entityId)`,
`idx_notification_user(idUser)`, `idx_notification_status(status)`, `idx_notification_date(registerDate)`.
No hay índices sobre `userhorse_local(idUser, idHorse)` ni sobre `userhorseworkout_local(idUser, idWorkout)`, que son los filtros
más usados en las consultas de listas.

### Constantes del esquema

`DatabaseConstants` (`app_constants.dart:543-564`) declara `databaseVersion = 1`, pero la base real va en la 13
(`local_database.dart:33`). Solo se usan los nombres de tabla y los códigos de estado. `AppConfig.syncInterval = 15 min`,
`maxSyncRetries = 3` y `syncRetryDelay = 30 s` (`app_constants.dart:575-577`) **no los usa nadie** (búsqueda sin resultados): el
intervalo real es 5 minutos y no hay tope de reintentos.

---

## Migraciones

### `onUpgrade` v1 → v13 (`local_database.dart:261-672`)

| Paso | Condición | Qué hace | Fuente |
|---|---|---|---|
| v2 | `oldVersion < 2` | Crea `art_gallery_votes` y sus 2 índices | 265-283 |
| v3 | `< 3` | Crea `notification_local` y sus 3 índices | 286-310 |
| v4 | `< 4 && >= 3` | Agrega `isRead` y `readAt` a `notification_local` (marcado obsoleto) | 314-318 |
| v5 | `< 5` | Lee `userhorse_local`, la borra, la recrea con columnas sueltas en vez de un JSON `permissions`, y migra cada fila | 321-375 |
| v6 | `< 6` | Igual con `userhorseworkout_local`: parte `idUserHorse` por `_` en `idUser` e `idHorse` | 378-438 |
| v7 | `< 7` | Normaliza `horse_local`: saca `customColor, accessType, isNew, isFavorite` a `userhorse_local` con id `'<createdBy>_<id>'` | 441-521 |
| v8 | `< 8` | Recrea `userhorse_local` con `createdBy` (= `idUser` por defecto) | 524-570 |
| v9 | `< 9` | Recrea `notification_local` sin `isRead/readAt`; `isRead` pasa a `status` | 573-631 |
| v10 | `< 10` | `ALTER TABLE workout_local ADD sessionId` + índice | 634-643 |
| v11 | `< 11` | `ALTER ... ADD actualDistanceFurlongs INTEGER` | 646-650 |
| v12 | `< 12` | `ALTER TABLE user_local ADD emailVerificationExpires TEXT` (build 150) | 655-659 |
| v13 | `< 13` | `ALTER TABLE user_local ADD emailGraceUntil TEXT` | 667-671 |

- Las migraciones no van en transacción explícita (sqflite sí envuelve `onUpgrade` en una transacción propia: NO VERIFICADO en
  aparato).
- **Las ramas v5 y v7 están rotas para quien venga de una base anterior a la v5:** v5 recrea `userhorse_local` **sin** `createdBy`
  y en la misma pasada inserta `'createdBy'` (`local_database.dart:368`); v7 inserta en esa tabla registros con `createdBy`
  (`:460`). sqflite falla con «no such column». Solo afecta a bases de desarrollo de octubre de 2025; las instalaciones de tienda
  partieron de una versión posterior (NO VERIFICADO: no hay registro de qué versión de esquema se publicó primero).
- v6 hace `row['idUserHorse'] as String` (`:417`): si alguna fila tuviera `NULL`, la migración revienta.

### Correcciones de datos fuera de `onUpgrade` (`src/database/migrations/`)

| Clase | Cuándo corre | Qué hace | Fuente |
|---|---|---|---|
| `FixSyncQueueLapFormat.migrate()` | Una vez, marcada con la clave `sync_queue_lap_format_migrated` en secure storage, desde `ModuleController._runSyncQueueMigration` (`src/modulecontroller.dart:100-137`) | En `sync_queue` tipo `workouttime` pendiente o con error, convierte `lap` numérico a `"01"`, `"02"`… y pone `retryCount=0`. Actualiza **por `entityId` sin filtrar por tipo** (`fix_sync_queue_lap_format.dart:56-64`) | `fix_sync_queue_lap_format.dart:16-83` |
| `DeleteBadLaps.cleanup()` | Una vez, clave `bad_laps_cleaned_up_v3` (`modulecontroller.dart:111-130`) | **Borra un workout concreto, con su id escrito en el código** (`cffe9793-…`), de `sync_queue`, `workouttime_local` y `workout_local` | `delete_bad_laps.dart:16-64` |
| `FixWorkoutTypes.run()` | **En cada arranque**, en `main()` antes de Firebase (`main.dart:161-167`) | Normaliza `workoutType` a Gallop/Handily/Breezing/Work y `surface` a Artificial/Dirt/Turf en `workout_local` y en el JSON de la cola, y **devuelve a pendiente** (`syncStatus=0, retryCount=0`) cada ítem de cola que toca | `fix_workout_types.dart:18-137` |

- `WorkoutFieldNormalizer` (`app_constants.dart:614-656`) convierte **todo valor desconocido** en `Breezing` (tipo) o `Dirt`
  (superficie), y el vacío también (`:618, :641`). Los llamadores protegen el vacío, pero un valor nuevo del servidor se
  reescribe en silencio.

---

## Escritura y cola

### Patrón general

Cada repositorio escribe primero en SQLite y luego inserta una fila en `sync_queue`. **Hay cinco copias del mismo
`_addToSyncQueue`** con la misma forma (`INSERT ... ConflictAlgorithm.replace`, `syncStatus=0`, `retryCount=0`,
`createdAt=now`): `horse_repository.dart:798-824`, `workout_repository.dart:901-927`, `notification_repository.dart:347-373`,
`profile_repository.dart:197-222` y `user_provider.dart:1004-1030`. Como la clave es un AUTOINCREMENT, el `replace` nunca
reemplaza nada: **no hay deduplicación**. Diez ediciones del mismo workout dejan diez filas UPDATE, y cada una manda un PUT
completo.

La única versión con deduplicación (`LocalDatabase.addToSyncQueue`, `local_database.dart:845-882`, que fusiona por
`entityType+entityId+action` pendiente) solo la usa `WorkoutStreamService`, que es código muerto.

- Errores al encolar: se tragan con `debugPrint` (por ejemplo `horse_repository.dart:821-823`). **La escritura local queda hecha
  y el cambio nunca sube**, sin aviso al usuario.
- La escritura local y el encolado **no van en la misma transacción** (salvo en `FixWorkoutTypes`). Un cierre de la app entre los
  dos pasos deja el dato local sin su fila de cola.
- **Ningún repositorio dispara el sync al encolar.** `SyncService.addToSyncQueue`
  (`sync_service.dart:1263-1276`), que sí llama `syncNow()`, no lo usa nadie. El envío inmediato depende de que cada pantalla
  llame `syncNow()` (lista en «Motor de sincronización»).

### Tipos de entidad, formato de `entityId` y quién encola

| entityType | action | entityId | data | Quién encola | Lo procesa |
|---|---|---|---|---|---|
| `horse` | CREATE | `horse.id` | `_horseToMap(horse)` (todas las columnas + `syncStatus`) | `horse_repository.dart:330-336` | `_syncHorse` |
| `horse` | UPDATE | `horse.id` | ídem | `horse_repository.dart:368-374` | `_syncHorse` |
| `horse` | DELETE | `horse.id` | `{id}` | `horse_repository.dart:457-463` (antes pone `status=0`) | `_syncHorse` |
| `userhorse` | UPDATE (accessType) | `'<idUser>_<idHorse>'` | `{id, idUser, idHorse, accessType}` | `horse_repository.dart:411-422` | `_syncUserHorse` |
| `userhorse` | UPDATE (favorito) | `'<idUser>_<idHorse>'` | `{idHorse, idUser, isFavorite:0/1}` | `horse_repository.dart:528-538` | `_syncUserHorse` |
| `userhorse` | CREATE (compartir) | `'<targetUserId>_<idHorse>'` | `{idHorse, targetUserId, accessType}` | `horse_repository.dart:586-596` | `_syncUserHorse` |
| `userhorse` | DELETE (dejar de compartir) | `'<idUser>_<idHorse>'` | `{idHorse, userId}` (rompe la regla `idUser`) | `horse_repository.dart:750-759` | `_syncUserHorse` |
| `sharehorse` | CREATE | `idHorse` | `{referenceId, accessType, timestamp}` | `horse_repository.dart:697-707` | `_syncShareHorse` |
| `workout` | CREATE | `workout.id` (UUID) | `_workoutToMap` sin `syncStatus` | `workout_repository.dart:122-128` | `_syncWorkout` |
| `workout` | UPDATE | `workout.id` | ídem | `workout_repository.dart:164-170` | `_syncWorkout` |
| `workout` | UPDATE (limpiar media) | `workout.id` | **solo `{media}`** | `workout_repository.dart:642-648` | `_syncWorkout` (ver D-08) |
| `workout` | DELETE | `workout.id` | `{id}` (antes `status=0`) | `workout_repository.dart:275-281` | `_syncWorkout` |
| `workouttime` | CREATE | `'<idWorkout>_Lap nº NN'` | `{id, idWorkout, lap:"NN", time, total, speed}` | `workout_repository.dart:1053-1071` (insert directo, sin pasar por `_addToSyncQueue`) | `_syncWorkoutTime` o dentro de `_syncWorkout` |
| `userhorseworkout` | UPDATE | `idWorkout` (sin usuario) | `{idUser, idWorkout, isFavorite:bool}` | `workout_repository.dart:533-543` | `_syncWorkoutStatus` |
| `shareworkout` | CREATE | `idWorkout` | `{referenceId, targetUserIds[], surfaceUrl, sharePhoto, shareVideo, shareAudio, shareBasicInfo, shareDetailedInfo, timestamp}` | `workout_repository.dart:440-456` | `_syncShareWorkout` |
| `notification` | UPDATE (leída) | `idNotification` | `{idNotification, isNew:0, idUser, isMarkAll:false}` | `notification_repository.dart:157-168` | `_syncNotification` |
| `notification` | UPDATE (todas) | `idUser` | `{idUser, isNew:0, isMarkAll:true}` | `notification_repository.dart:198-208` | `_syncNotification` |
| `notification` | DELETE | `idNotification` | `{idNotification, idUser}` (la fila local ya se borró) | `notification_repository.dart:239-248` | `_syncNotification` |
| `user` | UPDATE | `user.id` | columnas del perfil + `syncStatus`; `password` **en claro** solo si cambia | `profile_repository.dart:116-122`, `user_provider.dart:911-928` | `_syncUser` |
| `workoutEvent` | CREATE | `idWorkout` | `{type, data, workoutId}` | `workout_stream_service.dart:223-227` (muerto) | **ninguno** en `SyncService` |

Ramas del motor **sin nadie que las encole** (código muerto en el cliente): `user` CREATE y DELETE
(`sync_service.dart:466-468, 494-496`), `user_profile_image` (`:505-520`), `media` (`:994-1013`), `art_gallery_vote`
(`:1016-1033`), `workouttime` UPDATE y DELETE (`:934-984`).

### Escrituras locales que NO encolan

| Escritura | Efecto | Fuente |
|---|---|---|
| Alta del lapso en `workouttime_local` | `syncStatus=0`, **nunca pasa a 1** | `workout_repository.dart:1038-1050` |
| `updateWorkoutWithTimes` | Borra los lapsos viejos de `workouttime_local` **y de la cola** antes de reescribirlos | `workout_repository.dart:995-1014` |
| `assignSessionIdToScheduledWorkouts` | Pone `sessionId` a los workouts programados de hoy **sin encolar**: el servidor no se entera | `workout_repository.dart:181-248` |
| `createUserHorseWorkoutPermission` | Fila con `syncStatus=1` al abrir un workout compartido | `workout_repository.dart:850-895` |
| `saveSharedHorse` | Upsert del caballo y de `userhorse_local` con `syncStatus=1` (el servidor ya lo registró al abrir el enlace) | `horse_repository.dart:610-660` |
| `cleanupInvalidHorses` | Borra caballos con id vacío | `horse_repository.dart:473-500` |
| `upsertNotification` | Inserta con `syncStatus=0` aunque no haya nada que subir | `notification_repository.dart:258-273, 457` |
| Verificación de correo | `_syncVerificationFromServer` y `_persistVerificationState` escriben `user_local` sin cola | `user_provider.dart:1409-1470` |
| `MediaUploadService` | Reescribe `workout_local.media` y el JSON de la cola | `upload_media_file_service.dart:221-264` |
| `FixWorkoutTypes` | Ver «Migraciones» | `fix_workout_types.dart:71-118` |

### Escrituras que saltan la cola y van directo al API (no son local primero)

| Acción | Llamada | Efecto sin red | Fuente |
|---|---|---|---|
| Borrar un workout desde la lista de workouts del caballo | `ApiDataBase.deleteWorkout` | Falla; y si funciona, **no toca SQLite**: el workout sigue con `status=1` en el teléfono | `src/features/horses/horseworkouts_provider.dart:120-140` |
| Cambiar el acceso de un usuario a un caballo | `unshareHorse` + espera de 500 ms + `shareHorse` | Si falla el segundo paso, el usuario **pierde el acceso** | `horseusers_provider.dart:122-128, 173, 217` |
| Lista de usuarios de un caballo | `getSharedUsers` | Vacía | `horseusers_provider.dart:79` |
| Galería de arte (votar, listar) | `setArtGallery`, `fetchArtGalleryRating` | Falla | `artgallery_provider.dart:163, 227` |
| Subir foto o audio desde la galería del workout | `sendFileAPIServer` / `flutterCompute(uploadMedialFile)` | Falla | `workout_galleryview.dart:262, 379, 526` |
| Foto de perfil y foto de caballo | `Dio().post('/api/utilities/uploadfile')` | Falla | `profile_provider.dart:467-490`, `horsedetails_provider.dart:549` |
| Borrar cuenta | `DELETE /api/user/me` y luego limpieza local | Falla | `user_provider.dart:1101-1135` |

---

## Motor de sincronización

`SyncService` es un singleton (`sync_service.dart:13-16`, instancia global `syncService` en `:1837`). Se inicializa en `main()`
antes de Firebase (`main.dart:144`).

### Disparadores

| Disparador | Condición | Fuente |
|---|---|---|
| Temporizador | Cada 5 min, solo si `connectivityController.isConnected` es verdadero | `sync_service.dart:95-102` |
| Vuelta de la red | Cualquier resultado distinto de `none` en `Connectivity().onConnectivityChanged` (no pasa por el `ConnectivityController`, así que se dispara aunque no haya internet real) | `sync_service.dart:49-56` |
| Al guardar en el cronómetro y al iniciar GO LIVE | `syncNow()` | `chronometer_page.dart:2994` |
| Al terminar la subida de media | `syncNow()` | `upload_media_file_service.dart:297-304` |
| Al abrir lista de caballos, carrusel y calendario | `syncNow()` | `horselist_page.dart:105`, `workout_carousel_page.dart:186`, `calendar_page.dart:115, 137` |
| Al crear un evento de calendario | `syncNow()` | `calendar_addevent.dart:615` |
| Al guardar el perfil | `syncNow()` sin esperar | `profile_provider.dart:375` |
| Botón «Sync Now» de Ajustes | `syncNow()`; muestra éxito **aunque haya fallado**, porque `syncNow` se traga los errores | `settings_page.dart:283-300` |
| Indicador de sincronización | `syncNow()` | `cmp_syncstatusindicator.dart:137, 303` |
| Tocar una notificación | `syncNow()` antes de buscar el workout | `main.dart:519, 598, 669`, `notifications_page.dart:310, 351` |
| Envíos dirigidos | `syncWorkout`, `syncHorse`, `syncShareWorkout`, `syncShareHorse` | `sync_service.dart:118-258` |

- **No hay sync en segundo plano.** WorkManager está comentado (`sync_service.dart:5, 45-92, 1813-1834`; `pubspec.yaml:101`).
  Con la app cerrada no sube nada.
- **Candado que pierde disparos:** `syncNow()` sale sin hacer nada si ya hay un sync en curso (`sync_service.dart:105-114`). No
  deja un «pendiente para después»: el cambio hecho durante un sync espera al siguiente disparador.
- **Los envíos dirigidos no respetan el candado** y llaman `_syncItem` en paralelo con un `_performSync` en curso: el mismo ítem
  puede enviarse dos veces (POST duplicado).
- **Los envíos dirigidos devuelven `true` aunque el envío falle:** `_syncItem` no devuelve resultado y `syncWorkout` responde
  `true` en cuanto encuentra la fila (`sync_service.dart:137, 154`). Igual `syncHorse` (`:184-187`), `syncShareWorkout`
  (`:217-220`) y `syncShareHorse` (`:250-253`). Consecuencia: compartir un workout sin red «funciona» y el enlace no abre hasta
  que la cola suba (`workout_repository.dart:425-473`).
- **Compartir un workout ya subido falla:** `shareWorkout` decide por `workout_local.syncStatus` (`workout_repository.dart:418-430`),
  pero el repositorio inserta workouts sin `syncStatus` (default 0) y **nada lo pasa a 1 al subir**. Si el ítem de cola ya está en
  1, `syncWorkout` devuelve `false` («not found in sync_queue») y `shareWorkout` corta con «cannot share». Solo se salva si el PULL
  de 30 días ya reescribió la fila con `syncStatus=1`.

### `_performSync()` — orden de un ciclo (`sync_service.dart:261-311`)

1. Lee `wa_token` y `wa_idUser` de secure storage; si falta alguno, sale (`:266-280`).
2. `_cleanupInvalidWorkoutIds()`: **borra de la cola** todo `workout` pendiente cuyo `entityId` tenga `_` o no mida 36
   caracteres (`:314-348`).
3. **PUSH**: `getPendingSyncItems()` (`syncStatus=0 ORDER BY createdAt ASC`, `local_database.dart:884-892`) y `_syncItem` uno por
   uno. Un ítem que falla **no detiene** a los siguientes.
4. **PULL** de notificaciones (`:1306-1428`).
5. **PULL** de caballos y permisos (`:1647-1802`).
6. **PULL** de workouts de los últimos 30 días (`:1432-1643`).
7. Cualquier excepción se registra y se traga (`:308-310`).

### `_syncItem` — marcas y reintentos (`sync_service.dart:351-460`)

- Éxito: `sync_queue.syncStatus=1`, `syncedAt=now`. **No marca la entidad** (`horse_local`, `workout_local`, `userhorse_local`,
  `notification_local`, `user_local` siguen con `syncStatus=0`); la búsqueda de escrituras de `syncStatus` lo confirma.
- Fallo o excepción: `retryCount+1` y `errorMessage`; **`syncStatus` sigue en 0**, así que se reintenta en cada ciclo,
  **para siempre**. El estado 2 (error) solo lo pone `LocalDatabase.markSyncItemError`, que usa el servicio muerto, y además
  con un defecto: escribe el texto literal `'retryCount + 1'` en la columna (`local_database.dart:913`).
- `entityType` desconocido (por ejemplo `workoutEvent`): `success=false` y se reintenta para siempre (`:398-401`).
- **Las filas sincronizadas nunca se purgan.** `sync_queue` crece sin fin; solo se vacía al eliminar la cuenta
  (`user_provider.dart:511`). `clearSyncQueue()` (`sync_service.dart:1294-1298`) no tiene llamadores.

### Manejo de respuestas HTTP

**Hecho central:** el `Dio` se crea con `validateStatus: status < 500` (`api_database_service.dart:100`). Por eso **ningún 4xx
es un error de Dio**: llega como respuesta normal y `_handleResponse` lanza
`ApiException('Request failed with status: <código>')` (`:306-310`). Los 5xx sí son `DioException.badResponse` y el mensaje es el
cuerpo de la respuesta con `(Status: 500)` al final (`:327-328, 2073-2075`). El motor decide **buscando el número dentro del
texto del error** (`toString().contains('404')`).

| Respuesta | `horse` | `workout` | `workouttime` | `notification` | Resto (`userhorse`, `share*`, `user`, `userhorseworkout`) |
|---|---|---|---|---|---|
| 2xx | marca 1 | marca 1 y marca los lapsos | marca 1 | marca 1 | marca 1 |
| PUT 403/404 | **POST de creación** (`:565-575`) | **POST de creación** con `times[]` (`:831-866`) | si el workout padre sigue pendiente, reintenta; si no, **borra el lapso de la cola** y lo da por bueno (`:905-928, 940-964`) | — | reintenta |
| DELETE 403/404 | da por borrado (`:533-536`) | da por borrado (`:687-690`) | da por borrado (`:976-979`) | — | reintenta |
| 400 | reintenta | reintenta | reintenta | **da por bueno y lo descarta** (`:1059-1065`) | reintenta |
| 401 | reintenta para siempre | ídem | ídem | ídem | ídem |
| 409 | reintenta para siempre | ídem | ídem | ídem | ídem |
| 5xx | reintenta | reintenta | reintenta | reintenta | reintenta |
| Sin red / timeout | 3 reintentos internos de Dio (solo timeouts, `:142-166`) y luego reintenta en el siguiente ciclo | ídem | ídem | ídem | ídem |

- **403 se trata como «no existe»** y dispara un POST. Un 403 real de permisos (por ejemplo, un Guest editando el workout de
  otro) termina en un intento de **crear** el registro en nombre de quien no es dueño (efecto en el servidor: NO VERIFICADO).
- `_syncWorkout` **retiene** un workout cuya media tenga un archivo local pendiente (`syncStatus 0` y ruta que empieza por `/` o
  contiene `/data/`): devuelve `false` sin error y espera al siguiente ciclo (`:618-669`). La media en error (`syncStatus 2`) se
  **quita** del payload (`:645-649`).
- Lapsos: el workout manda **sus lapsos dentro del mismo request** en `times[]`, tomados de `workouttime_local` (fuente de
  verdad) o, si no hay, de la cola (`:711-797`). `"Lap nº 01"` se convierte a `"01"` (`:727-733`). Tras el éxito marca en 1 los
  `workouttime` de la cola con `entityId LIKE '<idWorkout>%'` (`:816-826, 851-861`). `_syncWorkoutTime` salta el lapso que ya
  quedó en 1 (`:885-896`).
- Antes de enviar: `media` y `weatherData` de texto a objeto, `idHorse null → ''`, `workoutType` y `surface` normalizados
  (`:594-616`); `syncStatus` y `localFilePath` se quitan del caballo (`:553-555`).

### PULL por entidad y si pisa cambios pendientes

| PULL | Endpoint | Alcance | ¿Respeta cambios locales pendientes? | Fuente |
|---|---|---|---|---|
| Notificaciones | `POST /api/user/fetchallnotifications {idUser, page:1, limit:100, isNew:0}` | Las últimas 100 | **Sí:** no actualiza si `syncStatus=0` o si `lastAccessDate` local tiene menos de 5 min. **Pero** una notificación borrada en local y aún no borrada en el servidor **vuelve a insertarse** (busca por `idNotification`, no la encuentra, la inserta) | `sync_service.dart:1306-1428` |
| Caballos | `POST /api/migration/migrate {userId, entities:['horses']}` | Todos los caballos del usuario con sus campos de `userhorse` aplanados | **No.** Solo salta el caballo con `status=0` local. Pisa `horse_local` aunque tenga una edición pendiente, y pisa `userhorse_local` (favorito, color, acceso) **siempre**, con `createdBy=userId` (falso para caballos compartidos) | `sync_service.dart:1647-1802` |
| Workouts | `GET /api/workout/ {idUser, pageNumber:1, pageSize:100, dateFrom:-30 días}` | **Solo la primera página de 100** de los últimos 30 días, ejecutados y programados | **No.** Solo salta el workout con `status=0` local. Pisa un workout editado y no subido, y **borra y reinserta sus lapsos** (`:1609-1630`), cambiando los ids locales por los del servidor | `sync_service.dart:1432-1643` |

- Los tres PULL toman el usuario de `SELECT * FROM user_local LIMIT 1` (`:1312, 1438, 1653`), **no de `wa_idUser`**. Con dos
  cuentas usadas en el mismo teléfono, el PULL puede pedir los datos de la cuenta anterior con el token de la actual.
- Los workouts que el servidor ya no devuelve (borrados en otro aparato o revocados) **no se borran ni se marcan** en local.
- Mapeos que difieren de la descarga inicial: el PULL lee `isVisibleComments ← commentsPublic` (`:1527`) y la descarga inicial
  lee `isVisibleComments` (`initial_sync_service.dart:264`); la descarga inicial convierte el UUID de ceros en `idHorse=''`
  (`:233-236`) y el PULL no.

### Sincronización de permisos (dos caminos más)

| Camino | Cuándo | Qué hace | Fuente |
|---|---|---|---|
| `_syncPermissionsInBackground` | Tras el login, si hay `userhorse_local` y su `MAX(lastSync)` tiene ≥ 15 min | `GET /api/horse/` **sin paginar (20 por defecto)**, y en una transacción **borra todos los `userhorse_local` del usuario** y reinserta solo los que vinieron. Con más de 20 caballos, el resto queda sin permiso local hasta el próximo PULL; los favoritos y colores pendientes se pierden | `api_database_service.dart:469-479, 736-806` |
| `syncHorsePermissions` | Al cargar la lista de caballos (`horselist_provider.dart:118`) | `POST /api/horse/search {idUser, pageSize:100}`. Si un caballo local no viene en la respuesta y su `registerDate` tiene más de 5 min, lo marca **`Blocked`**; si cambió el `accessType` y no hay cambio pendiente, lo actualiza. Si la respuesta viene vacía sin error, **bloquea todos** | `horse_repository.dart:998-1163` |

---

## Descarga inicial

`InitialSyncService` (`src/services/initial_sync_service.dart`). La llama `InitialSyncPage` / `InitialSyncProvider`
(`features/sync/initialsync_page.dart:58`, `initialsync_provider.dart:44`).

- **Cuándo se pide:** el login decide `needsInitialSync = !hasLocalData`, donde `hasLocalData` = hay filas en `userhorse_local`
  para ese usuario (`api_database_service.dart:441-482`). Un usuario sin caballos pasa por la descarga **en cada login**. El
  registro siempre la pide (`:579`). Al arrancar en frío se lee `user_local.initialSyncCompleted` (`user_provider.dart:371-373`).
- **`performMigration`**: si ya existe la fila en `user_local`, **responde «Already synced» sin descargar nada** aunque
  `initialSyncCompleted` sea 0 (`initial_sync_service.dart:81-105`). `checkMigrationStatus` (`POST /api/migration/check`, `:65-76`) no
  tiene llamadores.
- **`_performInitialSyncFromV2`** (`:372-562`):
  1. `GET /api/user/me` → `response['user']`.
  2. `GET /api/horse/?pageNumber&pageSize=100`, en bucle hasta `ceil(total/pageSize)`. Un 404 se toma como «0 caballos».
  3. `GET /api/workout/?pageNumber&pageSize=100` en bucle; acumula también `userHorseWorkouts`. Un 404 = «0 workouts».
  4. Extrae los lapsos de `workout.times`.
  5. Las notificaciones se **omiten** a propósito (`:541-543`); llegan después con el PULL.
- **Guardado** (`_insertAllDataToSQLite`, `:108-368`): una sola transacción con `ConflictAlgorithm.replace`. Escribe
  `user_local` con `initialSyncCompleted=1`, `horse_local` + `userhorse_local` (`'<userId>_<horseId>'`, acceso por defecto
  `Owner`), `workout_local` (normaliza tipo y superficie; `trackCondition` por defecto `fast`), `workouttime_local` y
  `userhorseworkout_local`, todo con `syncStatus=1`. El parámetro `userHorses` se pasa vacío (`:550`).
- Todo se descarga a memoria antes de escribir: si falla una página, no se guarda nada y la página muestra error
  (`SyncStage.error`). El caso real citado en la documentación es de 26 caballos, 795 workouts y 4637 lapsos
  (`lectura_231/lote_04.md`).
- Progreso emitido por `progressStream` con etapas `started, syncingUser, syncingHorses, syncingWorkouts, syncingWorkoutTimes,
  syncingMedia, finalizing, completed, error` (`:612-622`). Los porcentajes no son monótonos (horses 50 %, workouts 70 %,
  tiempos 90 % y luego permisos 85-87 %).
- La media es perezosa: solo se guardan las URL.

---

## Media

- **Grabación:** foto y video se copian sin compresión a `getApplicationDocumentsDirectory()` con nombre
  `<uuid>_<ms>.jpg|.mp4` (`camera_repository.dart:19-63`).
- **En el workout:** cada elemento de `media` lleva `type, filename, uploadedAt, uploadedBy, visibility, description` y, mientras
  es local, `syncStatus` (0 pendiente, 1 subido, 2 error) y la ruta local en `filename` (`sync_service.dart:629-661`).
- **Subida en segundo plano** (`MediaUploadService.uploadWorkoutMediaInBackground`, `upload_media_file_service.dart:120-314`),
  lanzada sin esperar al guardar cada workout del cronómetro (`chronometer_page.dart:4222-4233`):
  1. Lee `workout_local.media`; salta los subidos, los que ya son URL y los que están en error.
  2. Sube **todos en paralelo** con `POST /api/utilities/uploadfile` multipart, campo `upload`, token Bearer leído a mano
     (`:28-115`). Es un `Dio()` propio: **sin interceptores, sin timeouts y sin reintentos**.
  3. Éxito: `filename = URL` normalizada y `syncStatus=1`. **Cualquier fallo** (sin token, sin red, timeout, 5xx): `syncStatus=2`
     **permanente** (`:202-212`). Nada lo vuelve a intentar.
  4. Reescribe `workout_local.media` y el `data` de **todas** las filas de cola de ese workout (`:224-261`).
  5. Si hay streaming activo, manda la media al stream (`:270-288`); luego `syncNow()`.
- **Consecuencia:** un video grabado sin red queda marcado en error, `_syncWorkout` lo **quita del payload** y el workout sube
  sin él. El archivo sigue en el teléfono, pero la nube nunca lo recibe. Choca de frente con «nunca se pierde lo que el usuario
  hizo».
- **URL sin esquema:** `_normalizeS3Url` convierte `sfo3.digitaloceanspaces.com/<bucket>/x` en `<bucket>.sfo3...` **sin
  `https://`** (`:320-336`). En el servidor, `getSharedHorse` antepone el prefijo de Spaces cuando el nombre no empieza por
  `http` (`lectura_231/lote_01.md`): convivencia de formatos NO VERIFICADA en datos reales.
- Otras subidas directas (sin cola ni reintento): durante el GO LIVE (`chronometer_page.dart:3077-3160`), captura de la pista
  (`workout_track_screenshot.dart:203`), carrusel (`workout_carousel_page.dart:266, 841`), galería (`workout_galleryview.dart:262,
  379, 526`), perfil y caballo (`profile_provider.dart:467`, `horsedetails_provider.dart:549`).
- `uploadMedialFile` (`upload_media_file_service.dart:339-370`) es una variante para isolate: hace `mime(...)!`, que revienta si
  la extensión no se reconoce.
- `WorkoutRepository.removeMediaFromWorkout` limpia referencias huérfanas y encola un UPDATE **solo con `{media}`**
  (`workout_repository.dart:582-656`); el motor completa `idHorse=''` y lo manda por PUT (ver D-08).

---

## Contrato con el API

Base `https://api.echronometer.gelfensteinfarm.com` (`app_constants.dart:14`). JSON salvo las subidas (multipart). Autorización
`Bearer <wa_token>` en todo lo que pasa por `ApiDataBase` (`api_database_service.dart:287-299`). Se listan solo las llamadas
**vivas** (con llamador); al final, las muertas.

### Autenticación y cuenta

| Método | Ruta | Llamado desde | Payload | Respuesta esperada | Manejo de error |
|---|---|---|---|---|---|
| POST | `/api/user/signin` | `user_provider.dart:618` → `api_database_service.dart:421` | `{email, password}` | 200 `{token, user}` | `!=200` → `message` del cuerpo o «Invalid email or password» (`:493-502`); sin red → «Connection error…» |
| POST | `/api/user/signup` | `user_provider.dart:735` → `:559` | `User.toJson()` con `id` UUID del cliente y `password` | 200/201 `{token, user}` | ídem (`:581-609`) |
| POST | `/api/user/forgotpassword` | `user_provider.dart:790, 803` → `:530` | `{email}` | 200 `{success:true}` o `{status:'success'}` | `false` |
| GET | `/api/user/me` | Arranque: `user_provider.dart:405`; `fetchCurrentUser` `:1363` → `:678`; descarga inicial `initial_sync_service.dart:383` | — | `{success, user}` | En el arranque, **cualquier** fallo (también sin red) borra el token (ver «Sesión») |
| DELETE | `/api/user/me` | `user_provider.dart:1112` → `:724` | `{password}` | `{success}` | `ApiException` |
| PUT | `/api/user/me` | Cola `user` UPDATE: `sync_service.dart:491` | `{firstName, lastName, email, password o '__KEEP_CURRENT_PASSWORD__', phoneNumber, timezone, language, profileMedia?}` | 2xx | reintenta para siempre |
| POST | `/api/user/resend-verification` | `user_provider.dart:1271` | — | 200; 429 con `retryAfterSeconds` | en el proveedor |
| POST | `/api/user/change-email` | `user_provider.dart:1308` | `{newEmail, password}` | 200; 401 si la clave no coincide | en el proveedor |
| PUT | `/api/user/fcm-token` | `push_notification_service.dart:151` (con `http`, URL escrita a mano) | `{fcmToken, platform:'ios'|'android'}` | 200 o 201 | solo log |
| GET | `/api/user/health` | `connectivity_controller_service.dart:109` (con `http`, sin token) | — | 200 | sin red |

### Caballos

| Método | Ruta | Llamado desde | Payload | Respuesta esperada | Manejo de error |
|---|---|---|---|---|---|
| PUT | `/api/horse/:id` | Cola `horse` CREATE/UPDATE: `sync_service.dart:560` | columnas de `horse_local` con `media` como arreglo | 2xx | 403/404 → POST; resto reintenta |
| POST | `/api/horse/` | `sync_service.dart:569` (fallback) | ídem | 201 | reintenta |
| DELETE | `/api/horse/:id` | Cola `horse` DELETE: `:529` | — | 2xx | 403/404 = borrado |
| POST | `/api/horse/:id/share` | Cola `userhorse` CREATE: `:1154`; directo `horseusers_provider.dart:128, 217` → `api_database_service.dart:1244` | `{targetUserId, accessType}` | `{success}` | cola: reintenta; directo: `ApiException` |
| DELETE | `/api/horse/:id/share/:userId` | Cola `userhorse` DELETE: `:1196`; directo `horseusers_provider.dart:122, 173` → `:1255` | — | `{success}` | ídem |
| POST | `/api/horse/:id/access-type` | Cola `userhorse` UPDATE con `accessType`: `:1170` | `{accessType}` | 2xx | reintenta |
| POST | `/api/horse/:id/favorite` | Cola `userhorse` UPDATE sin `accessType`: `:1183` | `{isFavorite: bool}` | 2xx | reintenta |
| POST | `/api/horse/:id/shared-link` | Cola `sharehorse` CREATE: `:1123` (lo dispara `horse_dialogshare.dart:325` vía repositorio) | `{referenceId, accessType}` | 2xx | reintenta |
| GET | `/api/horse/:id/shared-users` | `horseusers_provider.dart:79` → `:1266`; `horse_repository.dart:1183` (`isHorseShared`, GO LIVE) | — | `{success, data[]}` | `[]` / `false` |
| POST | `/api/horse/search` | `horse_repository.dart:1018` (`syncHorsePermissions`) → `api_database_service.dart:1123` | `{idUser, pageNumber:1, pageSize:100}` | `{success, total, data[]}` | log; no toca local. **Ruta NO VERIFICADA**: los documentos solo citan `GET /api/horse/` |
| GET | `/api/horse/` | Descarga inicial `initial_sync_service.dart:396` (`pageNumber`, `pageSize:100`); permisos tras login `api_database_service.dart:744` (sin parámetros) | — | `{data[], total, pageSize}`; 404 si no hay caballos | descarga: 404 = vacío; permisos: log |
| GET | `/api/horse/:id/basic` | `workout_carousel_page.dart:363` | — | datos básicos del caballo | en la pantalla |
| GET | `/api/horse/share?ref=` | Deep link: `main.dart:935` | — | `{success, data:{horse, accessType, sharedBy}}` | `SnackBar` con el texto de la excepción |
| POST | `/api/migration/migrate` | PULL de caballos `sync_service.dart:1661` | `{userId, entities:['horses']}` | `{data:{horses[]}}` con campos de `userhorse` aplanados | log |

### Workouts y lapsos

| Método | Ruta | Llamado desde | Payload | Respuesta esperada | Manejo de error |
|---|---|---|---|---|---|
| PUT | `/api/workout/:id` | Cola `workout` CREATE/UPDATE: `sync_service.dart:801` | columnas de `workout_local` + `times[]` `{lap:"NN", time, total, speed}` | 2xx | 403/404 → POST; resto reintenta |
| POST | `/api/workout/` | `sync_service.dart:836` (fallback) | ídem | 201; el servidor dispara el push y la fila en `notification` (`lectura_231/lote_03.md`) | reintenta |
| DELETE | `/api/workout/:id` | Cola `workout` DELETE: `:683`; directo `horseworkouts_provider.dart:132` → `api_database_service.dart:1573` | — | `{success}` | cola: 403/404 = borrado; directo: `ApiException` |
| POST | `/api/workout/:id/times` | Cola `workouttime` CREATE: `:902` | `{id, idWorkout, lap:"NN", time, total, speed}` | 201 crea / 200 ya existía (`lectura_231/lote_08.md`) | 403/404 → espera al padre o borra el lapso de la cola |
| POST | `/api/workout/:id/status` | Cola `userhorseworkout` UPDATE: `:1249` | `{isFavorite: bool}` | 2xx | reintenta |
| POST | `/api/workout/:id/shared-link` | Cola `shareworkout` CREATE: `:1087` | `{targetUserIds, referenceId, surfaceUrl, sharePhoto, shareVideo, shareAudio, shareBasicInfo, shareDetailedInfo}` | 2xx | reintenta |
| GET | `/api/workout/` | Descarga inicial `initial_sync_service.dart:458`; PULL `sync_service.dart:1453` | `pageNumber, pageSize:100` (+ `idUser, dateFrom` en el PULL) | `{data[] con times[], userHorseWorkouts[], total, pageSize}` | descarga: 404 = vacío; PULL: log |
| GET | `/api/workout/share?ref=` | Deep link: `main.dart:1067` | — | `{success, data:{workout con times, sharedBy}}` | `SnackBar` |

### Streaming (GO LIVE)

| Método | Ruta | Llamado desde | Payload | Respuesta | Error |
|---|---|---|---|---|---|
| POST | `/api/workout/stream/start` | `chronometer_provider.dart:722` | ver área del cronómetro | `{streamId…}` | en la pantalla |
| POST | `/api/workout/stream/:id/lap` | `chronometer_provider.dart:796` | lapso | 2xx | ídem |
| PUT | `/api/workout/stream/:id/update` | `chronometer_provider.dart:848`; `upload_media_file_service.dart:283` vía `updateStreamData` | `{media[]}` | 2xx | ídem |
| POST | `/api/workout/stream/stop` | `chronometer_provider.dart:757` | | 2xx | ídem |
| GET | `/api/workout/stream/:id/status` | `chronometer_provider.dart:890`; `workout_stream_repository.dart:25, 64`; tap de push `main.dart:570` | — | `{data:{status, isStoped, laps, media…}}` | en el tap, va al visor |
| POST | `/api/workout/stream/:id/guest/join` y `/leave` | `workout_stream_repository.dart:82, 93` | — | 2xx | `rethrow` |

### Notificaciones, galería, ayuda y archivos

| Método | Ruta | Llamado desde | Payload | Respuesta esperada | Manejo de error |
|---|---|---|---|---|---|
| POST | `/api/user/fetchallnotifications` | PULL `sync_service.dart:1322`; `user_provider.dart:1149` → `api_database_service.dart:860` | PULL `{idUser, page:1, limit:100, isNew:0}`; proveedor `{idUser, searchKey, pageNumber}` | `{success, total, data[]}` (siempre 200) | log / `ApiException` |
| POST | `/api/user/fetchtotalnotification` | `user_provider.dart:1138` (desde `cmp_appbarmain.dart:248`) → `:879` | `{idUser, isNew}` | `{success, total}` | 0 |
| PUT | `/api/user/setstatusnotification` | Cola `notification` UPDATE `sync_service.dart:1042`; `user_provider.dart:1160, 1176` → `:900` | cola `{idNotification, isNew:0, idUser, isMarkAll:bool}`; directo con `isMarkAll` e `isNew` **como texto** | `{success}` | cola: 400/404 = bueno |
| DELETE | `/api/user/deletenotification` | Cola `notification` DELETE `:1048`; `user_provider.dart:1191` → `:916` | `{idNotification, idUser}` | `{success}` | ídem |
| POST | `/api/user/fetchartgalleryrating` | `artgallery_provider.dart:163` → `:958` | `{idUser, photo, votes}` | `{success, total, data[]}` | `ApiException` |
| PUT | `/api/user/setartgallery` | `artgallery_provider.dart:227` → `:979` | `{idUser, photo, votes}` | `{success}` | `ApiException` |
| POST | `/api/user/sendemailsuggestions` | `user_provider.dart:1218`, `cmp_supportandsuggestions.dart:97` → `:829` | params del formulario | 2xx | `ApiException` |
| GET | `/api/help/fetchallhelp` | `help_provider.dart:75` → `:2037` | — | `{success, total, data[]}` | `ApiException` |
| POST | `/api/utilities/uploadfile` | `upload_media_file_service.dart:69, 364`; `workout_galleryview.dart:262, 379` → `:1975`; `profile_provider.dart:467`; `horsedetails_provider.dart:549` | multipart `upload` | `{success, data:{location, key}}` | media del workout: error permanente; resto: en la pantalla |

### Métodos de `ApiDataBase` sin llamadores (código muerto del cliente)

`verifyToken` (`GET /api/user/verify-token`), `refreshToken` (`POST /api/user/refresh-token`), `updateCurrentUserProfile`,
`setUserDeviceToken` (`POST /api/user/device-token`), `setUserAccessLog` (`POST /api/user/setuseraccesslog`),
`fetchNotification`, `getHorseById` (`GET /api/horse/:id`), `createHorse`, `updateHorse`, `deleteHorse`, `toggleHorseFavorite`,
`shareHorseLink`, `getUserHorseStats`, `getHorseStats`, `getHorsesWithPagination`, `getWorkouts` (`POST /api/workout/search`),
`getWorkoutById`, `createWorkout`, `updateWorkout`, `toggleWorkoutStatus`, `getWorkoutTimes`, `createWorkoutTime`,
`updateWorkoutTime`, `deleteWorkoutTime`, `assignHorseToWorkout`, `shareWorkout` (`/share`), `shareWorkoutLink`,
`getSharedWorkoutUsers`, `sendWorkoutNotification`, las 8 de tendencias (`/api/trend/*`), `healthCheck`, `getFileInfoByKey`,
`deleteFileByKey`, `validateFileType`, `getSupportedFileTypes`, `checkInternetConnection`, `retryOperation`, `cancelAllRequests`,
`removeToken`, `setWorkout`. (Las llamadas homónimas de los proveedores van a los repositorios locales, verificado en
`horselist_provider.dart:118-524` y `workout_carousel_provider.dart:104-417`.) Del motor de sync: `POST /api/user`,
`POST /api/user/delete`, `/api/media/*`, `PUT /api/workout/:id/times/:tid`, `DELETE /api/workout/:id/times/:tid`. Del servicio
SSE muerto: `POST /api/workout/:id/events`.

---

## Sesión y tokens en el cliente

### Claves de FlutterSecureStorage

Opciones comunes: Android `encryptedSharedPreferences: true`, iOS `first_unlock` (`api_database_service.dart:55-62`).

| Clave | Escribe | Lee | Borra |
|---|---|---|---|
| `wa_token` | `setToken` tras signin/signup (`api_database_service.dart:252-275`) | `ApiDataBase.getToken`, `SyncService`, `MediaUploadService`, `PushNotifications`, `ProfileProvider`, deep links | `logout` (`user_provider.dart:480`), `checkAuthStatus` si falla la validación (`:358`), interceptor (`api_database_service.dart:195`, inalcanzable para 4xx) |
| `wa_idUser` | `user_provider.dart:461, 633, 694, 749` | `checkAuthStatus`, `SyncService`, deep links | `logout`, interceptor |
| `wa_refreshToken` | nadie | nadie | `logout`, `checkAuthStatus`, interceptor |
| `wa_biometric_email`, `wa_biometric_password`, `wa_biometric_enabled` | login con «Recordarme» y biometría (`user_provider.dart:636-648`) — **la contraseña se guarda en claro en el llavero** | `signInWithBiometrics` (`api_database_service.dart:613-634`) | login sin «Recordarme»; sobreviven al logout |
| `wa_isonboarding` | `logout` lo pone en `'true'` (`user_provider.dart:484`) | onboarding | — |
| `sync_queue_lap_format_migrated`, `bad_laps_cleaned_up_v3` | `modulecontroller.dart:111-129` | ídem | — |
| `hasCleanedNotifications_v2` | `main.dart:1249` (**opciones por defecto**, otro almacén en Android) | `main.dart:1236` | — |
| `wa_userId` | **nadie** | `main.dart:44, 753` (guardar stream_start) | — |
| `userId` | **nadie** | `main.dart:80` (`_resetBadgeIfNeeded`) | — |

### Ciclo de sesión

- **JWT de 60 días, sin refresh** (`lectura_231/lote_09.md`; `refreshToken()` sin llamadores).
- **Arranque en frío** (`ModuleController._initialize`, `modulecontroller.dart:62-89` → `checkAuthStatus`,
  `user_provider.dart:272-393`): exige `wa_idUser`, `wa_token` y la fila en `user_local`, y luego **valida el token contra el
  servidor** con `GET /api/user/me` (`:396-453`). **Si esa llamada falla por cualquier motivo, incluida la falta de red, borra
  `wa_token` y `wa_refreshToken` y muestra el login** (`:350-362, 445-452`). Abrir la app sin señal cierra la sesión; los datos
  siguen en SQLite, pero el usuario no puede entrar hasta tener red. Es la violación más directa de «local primero».
- **Interceptor 401/403** (`api_database_service.dart:169-211`): borra las tres claves salvo en tres PULL. **Por
  `validateStatus < 500`, Dio nunca entrega un 401 o 403 a `onError`**, así que este interceptor **no se ejecuta nunca para
  4xx**. Un token vencido a media sesión no cierra la sesión: la cola sigue reintentando con 401 para siempre hasta el próximo
  arranque en frío.
- **Volver de segundo plano**: solo escribe en el log (`modulecontroller.dart:91-98`).
- **Logout** (`user_provider.dart:470-493`): borra las tres claves y **conserva SQLite completo, incluida la cola pendiente**.
- **Cambio de cuenta en el mismo teléfono:** el login no comprueba de quién es la cola. Los ítems pendientes de la cuenta A se
  envían con el token de la cuenta B en el siguiente ciclo (`sync_service.dart:288-293`, que no filtra por usuario). Los PULL
  leen `user_local LIMIT 1`. `user_local` puede tener varias filas.
- **Eliminar la cuenta** (`_clearAllLocalData`, `user_provider.dart:497-593`): borra `sync_queue` **entera**, y por usuario
  `notification_local`, `art_gallery_votes`, `workoutstream_local`, los lapsos de los workouts creados por él,
  `userhorseworkout_local`, `workout_local` (`createdBy`), `userhorse_local`, `horse_local` (`createdBy`) y `user_local`.
  Los caballos y workouts **compartidos con él** (creados por otros) quedan en el teléfono.
- **Login con datos locales** (`api_database_service.dart:438-479`): si hay `userhorse_local` del usuario, entra directo y lanza
  el refresco de permisos si pasaron ≥ 15 min.

### Cliente Dio

`connectTimeout 15 s`, `receiveTimeout 60 s`, `followRedirects:false`, `validateStatus < 500`
(`api_database_service.dart:65-67, 99-101`). Interceptores en orden: log (solo en debug, **imprime cabeceras con el token**,
`:117-118`), reintento (3 veces, solo timeouts, `:142-166`) y auth (`:169-211`). Un `CancelToken` global compartido
(`:74, 213-225`) que nadie cancela. Excepción propia `ApiException {message, statusCode, data}` (`:2065-2076`); los métodos la
envuelven de nuevo con `ApiException(message: e.toString())` y **pierden el `statusCode`** (por ejemplo `:1149, 1185`).

---

## Push y notificaciones locales

### Configuración

- Paquetes: `firebase_core ^3.15.1`, `firebase_messaging ^15.2.9`, `flutter_local_notifications ^19.4.2`, `timezone ^0.10.1`,
  `app_badge_plus ^1.2.3` (`pubspec.yaml:33-36, 92`).
- **Tres canales Android distintos:** el del push mostrado por la app `equitime_chronometer_id`
  (`push_notification_service.dart:20`), el de los recordatorios `eworkout_chronometer_id` con sonido `first_call`
  (`local_notification_service.dart:40-55`), y el del Manifest para los push que pinta el sistema, `eworkout_id`
  (`AndroidManifest.xml:119`), **que la app no crea**.
- iOS: `AppDelegate` asigna el token APNs a Firebase, pide permisos y en `willPresent` muestra banner, badge y sonido en primer
  plano (`ios/Runner/AppDelegate.swift:16-48`). `UIBackgroundModes`: fetch, remote-notification y processing
  (`Info.plist:90-95`). La clave `FirebaseAppDelegateProxyEnabled` no aparece en `Info.plist`.

### Arranque (`main.dart:103-303`)

Orden: conectividad → `syncService.initialize` → **`FlutterLocalNotificationsPlugin().cancelAll()`** (`:147-156`) →
`FixWorkoutTypes` → Firebase → `PushNotifications.initializeNotifications` (permisos, canal, token FCM) →
`LocalNotificationService.init` (tap handlers, zona horaria) → `_resetBadgeIfNeeded` → permisos de ubicación → deep links →
`_cleanupOldSystemNotifications` (una vez) → listeners de FCM → `getInitialMessage` con 2 s de retraso.

- **`cancelAll()` en cada arranque borra también los recordatorios programados** (en `flutter_local_notifications`, `cancelAll`
  cancela las mostradas y las pendientes). El comentario dice que solo limpia el badge. Resultado: los avisos de 5 minutos antes
  y a la hora de un workout programado **se pierden cada vez que se abre la app**, y no hay código que los reprograme (la única
  mención de «reschedule» es un comentario en `calendar_addevent.dart:436`).

### Token FCM

`getDeviceToken` (`push_notification_service.dart:77-126`): en iOS exige primero el token APNs; en el simulador en debug no
reintenta; 4 reintentos cada 10 s. `_sendTokenToServer` (`:129-175`) lee `wa_token` y, si no hay sesión, sale en silencio.
`retrySendTokenToServer` se llama tras signin y signup (`api_database_service.dart:436, 574`). **No hay listener de
`onTokenRefresh`** ni se borra el token del servidor al cerrar sesión (búsqueda sin resultados): un teléfono deslogueado sigue
recibiendo los push de la cuenta.

### Recepción

| Estado de la app | Handler | Qué hace | Fuente |
|---|---|---|---|
| Primer plano | `FirebaseMessaging.onMessage` | Si es `stream_start`, intenta guardarlo (falla, ver abajo); si trae `notification`, `showSimpleNotification` | `main.dart:251-272` |
| Segundo plano / cerrada | `_firebaseBackgroundMessage` | Inicializa Firebase; si es `stream_start` intenta guardarlo; **y llama `showSimpleNotification`** | `main.dart:34-68` |
| Toque con la app en segundo plano | `onMessageOpenedApp` | `_handleNotificationTap` | `main.dart:228-248` |
| Toque con la app cerrada | `getInitialMessage` + 2 s | `_handleNotificationTap` | `main.dart:276-291` |
| Toque en una notificación local (incluye las que pinta `showSimpleNotification`) | `LocalNotificationService.onLocalNotifications` (BehaviorSubject) | `_handleLocalNotificationTap(payload JSON)` | `main.dart:205-222`, `local_notification_service.dart:194-198` |

- `showSimpleNotification` (`push_notification_service.dart:304-406`): baja la imagen (máx. 5 MB, solo URL con extensión de
  imagen), BigPicture en Android, adjunto en iOS (se borra a los 5 min), muestra la notificación con `id = message.hashCode` y
  `payload = jsonEncode(message.data)`, y luego `_savePushNotificationToDatabase`.
- **Guardado del push en `notification_local`:** exige `message.data['idUser']` o `['userId']` y, si no viene, no guarda
  (`:418-423`). Los payloads documentados del servidor no traen `idUser` (`lectura_231/lote_03.md`), así que en la práctica **no
  se guarda**; la notificación llega a la lista por el PULL de 5 min. Si se guardara, usaría `idNotification='push_<ms>'`
  distinto del `notif_<uuid>` del servidor y quedaría **duplicada** tras el PULL.
- **Guardado de `stream_start`:** lee la clave `wa_userId`, que nadie escribe, y además con las opciones por defecto del
  almacén (`main.dart:44, 753`). Nunca encuentra usuario: **no se guarda nunca**.
- **Duplicados probables** (NO VERIFICADO en aparato): con la app en segundo plano, un mensaje con bloque `notification` ya lo
  pinta el sistema y el handler pinta otro; en iOS en primer plano, `willPresent` muestra el banner del push y `onMessage` agrega
  la notificación local.

### Navegación al tocar (`_navigateFromNotification`, `main.dart:416-729`)

1. Espera 500 ms; si el correo no está verificado y vence la gracia, manda al gate `/emailverification` (`:402-429`).
   **No comprueba si hay sesión** (la versión del 16-oct sí lo hacía, `lectura_231/lote_08.md`).
2. Muestra un diálogo «Loading...» (texto fijo en inglés, `CircularProgressIndicator`, `:436-467`).
3. Tipos aceptados: `new_workout`, `stream_start`, `schedule_workout`, `calendar_workout` (`:489-494`). Cualquier otro
   (`stream_workout`, `upgrade_app`, `general`) se ignora.

| typeElement | Acción | Fuente |
|---|---|---|
| `new_workout` | `syncNow()`, busca el workout en SQLite → `/workoutcarousel {initialWorkout}`; si no existe → `/calendar` | `main.dart:507-554` |
| `stream_start` | `GET /api/workout/stream/:id/status`; si `status==3` o `isStoped==1` → sync y carrusel; si sigue activo o la consulta falla → `/chronometer-stream {workoutId, horseId}` | `main.dart:559-652` |
| `schedule_workout`, `calendar_workout` | `syncNow()`, busca el workout; ejecutado (`isCalendar==0`) → carrusel; pendiente → `/chronometer {workout}`; no existe → `/calendar` | `main.dart:657-715` |

### Badge

`_resetBadgeIfNeeded` lee la clave `userId`, que no existe: **siempre se salta** (`main.dart:72-101`). El badge se reinicia desde
la barra superior (`cmp_appbarmain.dart:226, 237`).

### Notificaciones locales (recordatorios del calendario)

- `LocalNotificationService.showScheduledNotification` usa `zonedSchedule` con **`AndroidScheduleMode.inexact`**
  (`local_notification_service.dart:302-358`): puede llegar minutos tarde; si la fecha ya pasó, no programa.
- Zona horaria: se **adivina por el desfase UTC** del aparato con una tabla de 6 zonas americanas; cualquier otra cae en UTC
  (`:130-187`). Como `TZDateTime.from` conserva el instante, la hora no se corre, pero el cálculo con horario de verano es frágil.
- Calendario (`calendar_addevent.dart:385-430`): `notificationId = Random().nextInt(1000)` (choques posibles y **no se guarda**,
  así que no se puede cancelar al borrar o editar el workout); aviso 5 min antes con id `+10000` y aviso a la hora. Payload
  `{notificationId, typeElement:'calendar_workout', workoutId, horseId}`.
- Además guarda en `notification_local` una fila local `idNotification='schedule_<workoutId>_<ms>'` con payload que usa
  **`idWorkout`** (no `workoutId`) (`calendar_addevent.dart:452-489`). Marcarla como leída encola un PUT que el servidor
  rechaza con 400/404 y el motor da por bueno.
- `_onBackgroundNotificationTap` no hace nada (`local_notification_service.dart:201-206`); el toque con la app cerrada se recupera
  con `getNotificationAppLaunchDetails` (`:91-97`).

---

## Reglas de negocio en el código

| Regla | Fuente |
|---|---|
| Un lapso viaja como `"NN"` aunque en local se guarde como `"Lap nº NN"` | `workout_repository.dart:1033-1035`; `sync_service.dart:727-733` |
| El workout sube con todos sus lapsos en el mismo request | `sync_service.dart:711-797` |
| Un workout no sube mientras tenga media local sin subir | `sync_service.dart:637-669` |
| La media que falló se descarta del payload | `sync_service.dart:645-649` |
| `idHorse` vacío = workout sin caballo; el UUID de ceros del servidor se convierte en vacío en la descarga inicial | `sync_service.dart:606-608`; `initial_sync_service.dart:233-236` |
| `workoutType` ∈ Gallop, Handily, Breezing, Work; `surface` ∈ Artificial, Dirt, Turf; lo desconocido → Breezing / Dirt | `app_constants.dart:614-656` |
| `status=0` es borrado lógico y el PULL no lo resucita | `sync_service.dart:1497-1502, 1736-1741` |
| Notificación: `status` 0 no leída / 1 leída; el API usa `isNew` invertido | `notification_repository.dart:155-167` |
| Un caballo que deja de venir del servidor pasa a `Blocked` (con 5 min de gracia por `registerDate`); no se borra | `horse_repository.dart:1050-1103` |
| GO LIVE exige ≥ 2 usuarios activos (no Blocked ni Suspended) en el caballo | `horse_repository.dart:1178-1217` |
| Compartir un caballo sube primero el caballo; compartir un workout sube primero el workout | `horse_repository.dart:686-693`; `workout_repository.dart:421-435` |
| Recordatorios: 5 min antes (si da tiempo) y a la hora | `calendar_addevent.dart:404-430` |
| Refresco de permisos al login si pasaron ≥ 15 min | `api_database_service.dart:469-479` |
| Al abrir un workout compartido por enlace se crea `userhorseworkout_local` para verlo en el carrusel | `main.dart:1176-1186`; `workout_repository.dart:850-895` |

## Comportamiento sin red / con la cola de sincronización

- **Escribir sin red funciona** para caballos, workouts, lapsos, favoritos, compartir/dejar de compartir, notificaciones y perfil:
  todo va a SQLite y a la cola. Las excepciones que fallan sin red están en «Escrituras que saltan la cola».
- **Abrir la app sin red cierra la sesión** (`user_provider.dart:350-362`). Es el defecto más grave del área.
- **Al volver la señal:** `onConnectivityChanged` dispara un `syncNow()`. Si ya había uno en curso, el disparo se pierde.
- **La media grabada sin red se pierde para la nube** (error permanente, `upload_media_file_service.dart:202-212`).
- **La cola no tiene tope ni cuarentena:** un ítem venenoso (400, 401, 409, `entityType` desconocido) se reintenta en cada ciclo
  para siempre; el indicador de pendientes (`cmp_syncstatusindicator.dart:238`) lo cuenta siempre.
- **El PULL pisa cambios pendientes** de caballos, permisos y workouts. Un workout editado sin red y no subido puede revertirse al
  valor del servidor en el siguiente ciclo, y la cola luego vuelve a subir la versión editada: el resultado final depende del
  orden, no de una regla.
- **Con la app cerrada no se sincroniza nada** (sin WorkManager ni BGTask).
- Sin red, compartir dice «listo» (envíos dirigidos que devuelven `true`), pero el enlace no abre hasta que la cola suba.

---

## Deuda y defectos visibles en el código

| # | Defecto | Fuente |
|---|---|---|
| D-01 | Abrir la app sin red borra `wa_token` y obliga a iniciar sesión | `user_provider.dart:350-362, 445-452` |
| D-02 | Interceptor de 401/403 inalcanzable por `validateStatus < 500` | `api_database_service.dart:100, 169-211` |
| D-03 | `_userToMap` y `upsertUser` escriben columnas `password` y `passwordType` que no existen en `user_local` (ambos sin llamadores hoy; `upsertUser` fallaría) | `local_database.dart:952, 964`; `profile_repository.dart:164` |
| D-04 | No se marca la entidad como sincronizada tras un PUSH correcto; `workout_local.syncStatus` queda en 0 y rompe `shareWorkout` | `sync_service.dart:403-414`; `workout_repository.dart:418-430` |
| D-05 | Reintentos infinitos, sin estado de error ni purga; `retryCount` no se usa | `sync_service.dart:415-459` |
| D-06 | `markSyncItemError` escribe el texto `'retryCount + 1'` | `local_database.dart:913` |
| D-07 | Cinco copias de `_addToSyncQueue`, sin deduplicación ni transacción con la escritura local | ver «Escritura y cola» |
| D-08 | UPDATE con solo `{media}` se completa con `idHorse=''` y va por PUT: puede desasignar el caballo en el servidor (NO VERIFICADO) | `workout_repository.dart:642-648`; `sync_service.dart:605-608` |
| D-09 | PULL de caballos, permisos y workouts pisa cambios pendientes; PULL de workouts borra y reinserta lapsos | `sync_service.dart:1597-1631, 1743-1791` |
| D-10 | PULL toma el usuario de `user_local LIMIT 1` | `sync_service.dart:1312, 1438, 1653` |
| D-11 | PULL de workouts: solo una página de 100 y 30 días | `sync_service.dart:1448-1461` |
| D-12 | `_syncPermissionsInBackground` sin paginar (20) borra y reinserta todos los permisos | `api_database_service.dart:744-795` |
| D-13 | `syncHorsePermissions` bloquea todos los caballos si la respuesta llega vacía | `horse_repository.dart:1046-1103` |
| D-14 | Notificación borrada en local resucita con el PULL mientras el DELETE no sube | `sync_service.dart:1355-1381` |
| D-15 | Media en error permanente sin reintento; URL normalizada sin `https://` | `upload_media_file_service.dart:202-212, 320-336` |
| D-16 | `cancelAll()` en cada arranque borra los recordatorios programados | `main.dart:147-156` |
| D-17 | Claves de almacén inexistentes: `wa_userId` y `userId` | `main.dart:44, 80, 753` |
| D-18 | Push guardado solo si trae `idUser`; si se guardara, se duplicaría con el PULL | `push_notification_service.dart:418-437` |
| D-19 | Sin `onTokenRefresh` ni baja del token FCM al cerrar sesión | búsqueda en `lib/` |
| D-20 | Canal Android del Manifest (`eworkout_id`) que la app no crea; dos canales más en código | `AndroidManifest.xml:119`; `push_notification_service.dart:20`; `local_notification_service.dart:40` |
| D-21 | Id de recordatorio aleatorio (0-999) sin guardar: choques y sin cancelación | `calendar_addevent.dart:386` |
| D-22 | Envíos dirigidos devuelven `true` aunque fallen y no respetan el candado | `sync_service.dart:118-258` |
| D-23 | `syncNow()` pierde los disparos que llegan durante un sync | `sync_service.dart:105-114` |
| D-24 | La cola de la cuenta A se envía con el token de la cuenta B | `sync_service.dart:288-293`; `user_provider.dart:470-493` |
| D-25 | Contraseña en claro en `sync_queue.data` (cambio de clave) y en el llavero (biometría) | `user_provider.dart:913-916, 638-640` |
| D-26 | El log de Dio en debug imprime cabeceras con el token | `api_database_service.dart:117-118` |
| D-27 | Abrir un workout compartido lo inserta con `createWorkoutWithTimes`, que **encola un CREATE** del workout ajeno y sus lapsos: el receptor intenta subirlo como propio | `main.dart:1149-1156`; `workout_repository.dart:935-978` |
| D-28 | `DeleteBadLaps` con un id de workout escrito en el código | `delete_bad_laps.dart:23` |
| D-29 | `FixWorkoutTypes` corre en cada arranque y vuelve a pendiente los ítems que toca | `main.dart:161-167`; `fix_workout_types.dart:109-118` |
| D-30 | FKs declaradas pero no activas; sin índices en `userhorse_local(idUser, idHorse)` | `local_database.dart:27-37, 141-158` |
| D-31 | Migraciones v5/v7 rotas para bases anteriores a la v5 | `local_database.dart:321-375, 441-521` |
| D-32 | Borrar un workout desde la lista del caballo va directo al API y no toca SQLite | `horseworkouts_provider.dart:120-140` |
| D-33 | Cambiar el acceso de un usuario = quitar + volver a dar, sin atomicidad | `horseusers_provider.dart:122-128` |
| D-34 | `WorkoutStreamService` (SSE) y su `entityType workoutEvent` son código muerto que, si se usara, envenenaría la cola | `workout_stream_service.dart:200-290`; `sync_service.dart:398-401` |
| D-35 | Mapeos distintos entre PULL y descarga inicial (`commentsPublic`, `idHorse` de ceros) | `sync_service.dart:1511, 1527`; `initial_sync_service.dart:233-264` |
| D-36 | `ApiException` re-envuelta pierde `statusCode`; el motor decide por texto | `api_database_service.dart:1147-1150`; `sync_service.dart:533, 565, 831` |
| D-37 | Ajustes «Sync Now» siempre dice éxito | `settings_page.dart:283-300` |
| D-38 | Diálogo «Loading...» con texto fijo en inglés y spinner suelto | `main.dart:436-467` |
| D-39 | `DatabaseConstants.databaseVersion = 1` y `AppConfig` de sync sin uso | `app_constants.dart:545, 575-577` |
| D-40 | URL del API escrita a mano en `PushNotifications` en vez de la constante | `push_notification_service.dart:152` |

## Discrepancias doc vs código

| Documento | Dice | El código dice |
|---|---|---|
| `lectura_231/lote_01.md` (interceptor 4-nov) | Ante 401/403 borra `wa_idUser`, `wa_token`, `wa_refreshToken` | El interceptor existe, pero no se ejecuta para 4xx por `validateStatus < 500` (`api_database_service.dart:100`) |
| `lectura_231/lote_09.md` | Solo el logout y el interceptor borran las claves | También `checkAuthStatus` borra `wa_token` y `wa_refreshToken` (`user_provider.dart:358-359`), incluso sin red |
| `lectura_231/lote_09.md` | PULL de workouts con `isCalendar=0` | Sin filtro de `isCalendar` (`sync_service.dart:1452-1461`) |
| `lectura_231/lote_09.md` | La carga inicial usa `/api/migration/migrate` | Usa `GET /api/user/me`, `/api/horse/`, `/api/workout/` (`initial_sync_service.dart:383-461`); `lote_08` ya lo corrige |
| `lectura_231/lote_03.md` | El handler de segundo plano solo inicializa Firebase y registra en el log | También intenta guardar `stream_start` y llama `showSimpleNotification` (`main.dart:34-68`) |
| `lectura_231/lote_03.md` y `lote_04.md` | Los lapsos pendientes salen de `sync_queue` | Primero de `workouttime_local`, la cola solo como respaldo (`sync_service.dart:711-792`) |
| `lectura_231/lote_04.md` | `syncNow()` es idempotente | Pierde los disparos concurrentes (`sync_service.dart:105-114`) |
| `lectura_231/lote_06.md` | Recordatorios con `Future.delayed(...)` por Samsung, canal `equitime_scheduled_notifications`, `flutter_native_timezone` | `zonedSchedule` con modo `inexact` (`local_notification_service.dart:330-341`), canal `eworkout_chronometer_id`, zona deducida del desfase UTC (`:130-187`); el comentario viejo sigue en `calendar_addevent.dart:434-436` |
| `lectura_231/lote_06.md` | El perfil sube a `/api/user/profile` | Sube con `PUT /api/user/me` (`sync_service.dart:491`); `profileEndpoint` sin uso (`app_constants.dart:27`) |
| `lectura_231/lote_06.md` | `sync_queue.syncStatus` 2 = error | El motor nunca escribe 2 (`sync_service.dart:415-459`) |
| `lectura_231/lote_06.md` | Al borrar la cuenta se limpian 9 tablas | Se ejecutan 10 borrados, incluido `workouttime_local` (`user_provider.dart:510-586`) |
| `lectura_231/lote_08.md` | El toque de una notificación local revisa `isLoggedIn` y manda a `/signin` | Ya no revisa la sesión; solo el gate de verificación (`main.dart:402-429`) |
| `lectura_231/lote_03.md`, `lote_04.md` | `stream_workout` navega al carrusel | `stream_workout` no está en la lista blanca y se ignora; el tipo vivo es `stream_start` (`main.dart:489-494`) |
| `lectura_231/lote_10.md` (2.0.1) | Se agregó auto-login al volver a la app | `_handleAppResume` solo registra en el log (`modulecontroller.dart:91-98`) |
| `lectura_231/lote_01.md` | Esquema `user_local` sin mención de columnas de clave | Dos mapeadores escriben `password`/`passwordType`, columnas que no existen (D-03) |
| `CLAUDE.md` de la 2.5 | La 2.5 usa drift | La 2.3.1 usa `sqflite` (`pubspec.yaml:95`); no hay modelo drift que heredar |

---

## Propuesta para la 2.5 por elemento

Es propuesta; decide Luis. Precedente: eAuction 2.0 y la regla «local primero» del `CLAUDE.md` de la 2.5.

| Elemento 2.3.1 | Propuesta | Cómo / por qué |
|---|---|---|
| Esquema de 10 tablas | **Mejorar** | Drift con las mismas columnas de negocio y los mismos nombres que la base (`idUser`, nunca `userId`); FKs activas; índices en `(idUser, idHorse)` y `(idUser, idWorkout)`; UNIQUE donde hoy hay convenio de id |
| Lapsos con dos formatos (`Lap nº 01` y `01`; id compuesto y UUID) | **Mejorar** | Un solo formato: `lap` entero o `"NN"` en toda la pila, `id` UUID |
| `art_gallery_votes`, `workoutstream_local` | **Proponer retirar** | Sin uso real; la galería es en línea y el SSE está muerto |
| Migraciones v1-v13 y correcciones sueltas | **Proponer retirar** | La 2.5 crea su esquema drift desde cero y **importa** la base sqflite de la 2.3.1 una sola vez (pregunta 1) |
| `sync_queue` | **Mejorar** | Una sola puerta de encolado, en la misma transacción que la escritura; fusionar por entidad; estados pendiente/enviado/cuarentena con tope de reintentos y espera creciente; purga de enviados; filtro por `idUser` |
| Marcas de sincronizado | **Mejorar** | Al confirmar el servidor, marcar la entidad, no solo la cola |
| Upsert PUT → POST por texto de error | **Mejorar** | Endpoints idempotentes por id del cliente (un `PUT` que crea si no existe) o un `POST` que devuelva 200 si ya existe; decidir por `statusCode` y por `code` en inglés, no buscando «404» en un texto |
| 403 tratado como «no existe» | **Proponer retirar** | 403 = sin permiso: cuarentena y aviso, nunca crear |
| PULL que pisa pendientes | **Mejorar** | No aplicar el PULL a una entidad con cambios pendientes; PULL incremental por `lastAccessDate` y paginado completo, en lugar de 30 días y 100 filas |
| Borrados que no bajan | **Mejorar** | El PULL debe traer bajas (lápidas) para borrar o bloquear en local |
| Tres caminos de permisos | **Mejorar** | Uno solo, paginado, que respete pendientes |
| Sesión validada en línea al arrancar | **Mejorar** | Arranque local con el token guardado; 401 en una llamada → pedir login **sin borrar la cola ni los datos**; la cola espera al nuevo token del **mismo** usuario |
| Interceptor de 401 | **Mejorar** | Que funcione de verdad (como eAuction 2.0) y que no destruya nada local |
| Logout y cambio de cuenta | **Mejorar** | Una cuenta por teléfono: antes de entrar con otra cuenta, subir o exportar lo pendiente de la anterior y avisar; nunca enviar la cola de A con el token de B |
| Media | **Mejorar** | Cola de media propia con reintentos y espera creciente; el workout sube con la media pendiente marcada y se completa luego; nunca descartar; URL completa con esquema |
| Subida en segundo plano | **Mejorar** | WorkManager en Android y BGTaskScheduler en iOS para la cola y la media |
| Escrituras directas al API (borrar workout del caballo, cambiar acceso, galería, fotos de perfil y caballo) | **Mejorar** | Pasarlas por la cola, salvo las que por naturaleza son en línea (compartir enlaces, ver usuarios del caballo, galería), que deben avisar «necesita conexión» |
| Compartir sin red que dice «listo» | **Mejorar** | Compartir exige que el registro exista en la nube: si no hay red, avisarlo claramente |
| Descarga inicial | **Conservar y mejorar** | Paginada como hoy; decidir por `initialSyncCompleted` y no por «hay filas en `userhorse_local`»; reanudable por página |
| Notificaciones del servidor (PULL) | **Conservar y mejorar** | Mismo origen (tabla `notification`); quitar la resurrección de borradas; `idNotification` del servidor como única clave |
| Guardado del push en local | **Mejorar** | El servidor manda `idNotification` e `idUser` en el payload; la app guarda con ese id (sin duplicados) |
| Recordatorios locales | **Conservar y mejorar** | Id determinista por workout guardado en la base, cancelar al borrar o editar, **reprogramar al arrancar** y quitar el `cancelAll()` del arranque; zona horaria nativa |
| Canales Android | **Mejorar** | Un canal para push y uno para recordatorios, ambos creados por la app y el del Manifest igual al de push |
| Token FCM | **Mejorar** | `onTokenRefresh`, envío al login y **baja al cerrar sesión** |
| Toque en notificación | **Conservar** | Mismos destinos por tipo; agregar comprobación de sesión; spinner `AppSpinner` y texto de l10n |
| `WorkoutFieldNormalizer` | **Conservar** | Con valores canónicos en inglés; pero lo desconocido debe registrarse, no convertirse en Breezing/Dirt |
| Credenciales en el teléfono | **Mejorar** | No guardar la contraseña en claro: biometría sobre el token (como eAuction 2.0, pregunta 6) |

## Preguntas abiertas para Luis

1. **Importación de la base de la 2.3.1.** Al actualizar a la 2.5 (mismo id de app), ¿se importa `eworkout_local.db` y su
   `sync_queue` pendiente al nuevo esquema drift, o se exige subir todo antes y se descarga de nuevo? La regla «nunca se pierde»
   apunta a importar.
2. **Cola de la 2.3.1 con ítems envenenados** (`workoutEvent`, 400/409 eternos): ¿se descartan en la importación con un registro
   o se intentan una última vez?
3. **Arranque sin red:** ¿se confirma que la 2.5 entra con el token guardado y sin validar en línea, y que un 401 solo pide login
   sin borrar nada?
4. **Media que la 2.3.1 marcó en error** (`syncStatus 2`, archivo aún en el teléfono): ¿la 2.5 la reintenta al importar?
5. **Workouts borrados en otro aparato:** ¿el API 2.0 entregará lápidas (bajas) para que el PULL los quite en local?
6. **Biometría:** ¿se mantiene guardar email y contraseña en el llavero (2.3.1) o se pasa al modelo de eAuction 2.0?
7. **Recordatorios del calendario:** hoy se pierden en cada arranque (D-16). ¿Se reprograman siempre al abrir la app y al
   arrancar el teléfono (`RECEIVE_BOOT_COMPLETED` ya está en el Manifest)?
8. **¿Debe el servidor enviar `idUser` e `idNotification` en el payload del push** para que la app lo guarde sin duplicar?
9. **D-27 (abrir un workout compartido encola su CREATE):** ¿hay en producción workouts duplicados o rechazos 403 en el log del
   API por esta causa? Leerlo en el droplet daría la cifra.
10. **D-08 (UPDATE solo con media manda `idHorse=''`):** ¿el API pone el caballo en vacío en ese caso? Hay que certificarlo en
    `api_echronometer` antes de decidir la equivalencia del endpoint en el API 2.0.
11. **`POST /api/horse/search`:** ¿existe en el droplet? Los documentos solo citan `GET /api/horse/`; si no existe,
    `syncHorsePermissions` nunca funcionó.
