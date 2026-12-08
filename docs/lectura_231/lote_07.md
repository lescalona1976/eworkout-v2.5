# Lectura 2.3.1 — lote 07: bitácoras oct-2025 (migración offline-first, sync, cronómetro, video, trends) y cierres nov/dic-2025 (token, badge, sesión multi-caballo, streaming)

## Archivos leídos completos

27 de 27, leídos de principio a fin. Todos están en `v2.0/eworkout/docs/`.

| Archivo | Fecha | Qué es |
|---|---|---|
| `SESSION_LOG_2025_10_03.md` | 2025-10-03 | Patrón de provider local (help, features), login roto por un hash de clave, endpoint de borrado de notificación, sync inicial. **Trae credenciales en claro.** |
| `SESSION_LOG_2025_10_04.md` | 2025-10-04 | Migración de HorseTrends a offline-first: laps desde `workouttime_local`, parser de tiempo, KPIs. |
| `SESSION_LOG_2025_10_05.md` | 2025-10-05 | Calendar a offline-first (`CalendarRepository`), endpoints sin `/api/`, favoritos no implementados, contexto BCrypt. |
| `SESSION_LOG_2025_10_06.md` | 2025-10-06 | Refresco de UI tras subir media, audios huérfanos (403), sanitizador de nombres de archivo, `mounted`, fin de RxDart. |
| `SESSION_LOG_2025_10_06_PART2.md` | 2025-10-06 | Best Times Last/Plus/ByDistance en `trends_repository.dart`, formato `HH:MM:SS.CC`, lógica del lap de llegada por distancia. |
| `SESSION_LOG_2025_10_07.md` | 2025-10-07 | Campo de comentarios condicionado por permiso, `TitleCaseTextFormatter`, propuesta de botones de acción en el carrusel. |
| `SESSION_LOG_2025_10_08.md` | 2025-10-08 | Pulido de UI del cronómetro: espaciado, botones `AppColors.primary`, íconos de gesto, footer persistente, barra de indicadores. |
| `SESSION_LOG_2025_10_09.md` | 2025-10-09 | `SyncService` nunca se inicializaba; transformación de datos para `POST /api/workout/`; filtro "solo con ≥1 lap"; calendario sin caballo. |
| `SESSION_LOG_2025_10_10.md` | 2025-10-10 | Cámara a pantalla completa (patrón eAuction), immersiveSticky, problemas del temporizador de video. |
| `SESSION_LOG_2025_10_10_PART2.md` | 2025-10-10 | Error 403 en el UPDATE de un workout que no existe en el servidor → respaldo UPDATE→CREATE. |
| `SESSION_LOG_2025_10_10_PART3.md` | 2025-10-10 | Grabación de audio en el footer del cronómetro (`CmpAudioRecorder` compacto) y badges de media. |
| `SESSION_LOG_2025_10_10_PART4.md` | 2025-10-10 | Tope de 8 laps en la UI y persistencia de los comentarios con `ValueNotifier`. |
| `SESSION_LOG_2025_10_11.md` | 2025-10-11 | Normalización de URLs S3, bucle infinito al guardar, `HitTestBehavior` dinámico, lógica del TAP. |
| `SESSION_LOG_2025_10_11_SYNC_FIX.md` | 2025-10-11 | Error 400 al sincronizar workout: `sync_queue.data` desactualizado, campos internos, `description: null`. |
| `SESSION_LOG_2025_10_12.md` | 2025-10-12 | Carrusel que abría en el workout equivocado, UUID placeholder → `''`, cast bool/int de `isFavorite`. |
| `SESSION_LOG_2025_10_12_PART2.md` | 2025-10-12 | Overflow de la galería en TabBarView, "Add Workout" en el drawer, nombre de usuario con `FittedBox`. |
| `SESSION_LOG_2025_10_13.md` | 2025-10-13 | Los laps nunca entraban a `sync_queue`, clave de preferencia `isSaveOnStop`, borrado en el servidor de 74 workouts sin laps. **Trae credencial en claro.** |
| `SESSION_LOG_2025_10_13_PART2.md` | 2025-10-13 | `stopWithLap()` en autosave, orden de laps al sincronizar, indicadores según autosave. |
| `SESSION_LOG_2025_10_13_PART3.md` | 2025-10-13 | `workoutTime` tomado de `.first`; UPDATE con laps; laps duplicados en `sync_queue`; retraso al detener con video. |
| `SESSION_LOG_2025_10_14.md` | 2025-10-14 | Tamaño de los indicadores, sistema de 4 estados, `FittedBox`, AppBar solo con usuario logueado, layout de pantalla completa. |
| `SESSION_LOG_2025_10_14_DUPLICATE_FIX.md` | 2025-10-14 | Limpieza de workouts duplicados en MySQL y patrón UPSERT en `_syncWorkout` y `_syncHorse`. |
| `SESSION_COMPLETE_2025_11_06.md` | 2025-11-06 | Validación de token (respuesta `{success, user}`) y diálogo de carga al tocar una notificación. |
| `SESSION_COMPLETE_2025_11_24.md` | 2025-11-24 | Reset del badge del ícono (`app_badge_plus`) y orientación tras el autoguardado de 8 laps. |
| `SESSION_COMPLETE_2025_11_26.md` | 2025-11-26 | Sesiones multi-caballo (`sessionId`, esquema v10) y velocidad en la página de streaming. |
| `SESSION_COMPLETE_2025_11_26_PART2.md` | 2025-11-26 | `sessionId` perdido en `CalendarRepository`, máximo 6 caballos, `sessionId` en UPDATE y en el GET del backend. |
| `SESSION_COMPLETE_2025_11_26_PART3.md` | 2025-11-26 | `sessionId` ausente en la sync inicial; el PULL filtraba `isCalendar: 0`. |
| `SESSION_COMPLETE_2025_12_23.md` | 2025-12-23 (v2.2.7) | Carrera en las notificaciones (ventana de 5 min), 500/403 de `userhorse`, caballo del receptor del stream, contador de espectadores. **Trae IP del servidor y comandos SSH.** |

## Funciones y comportamiento de la app y del API

**Arquitectura offline-first, ya establecida en octubre de 2025:**
- La UI lee solo de SQLite (`workout_local`, `workouttime_local`, `horse_local`, `sync_queue`, etc.). Cada cambio se escribe primero en local y luego se encola en `sync_queue`, con `entityType`, `entityId`, `action` (CREATE/UPDATE/DELETE), `data` (JSON), `syncStatus` (0 pendiente, 1 sincronizado) y `retryCount`. Así lo exigió Luis en `SESSION_LOG_2025_10_05.md`.
- `SyncService` (`lib/src/services/sync_service.dart`) corre con un timer cada **5 minutos**, un listener de conectividad (sincroniza al volver la red) y una sync inmediata al encolar si hay conexión. Hasta el 9 de octubre **nunca se inicializaba**; se corrigió con `await syncService.initialize()` en `main.dart:66-68` (`SESSION_LOG_2025_10_09.md`).
- `initial_sync_service.dart` hace la descarga completa en el primer login, dentro de una transacción con `ConflictAlgorithm.replace`. La decisión de si hace falta se toma así: `needsSync = !hasLocalData && backendNeedsSync`, donde `hasLocalData` significa que hay caballos locales para ese `idUser`. La consulta va en try/catch por si la base todavía no existe (`api_database_service.dart:350-377`, 10-03).
- El PULL periódico pide `GET /api/workout/` con `idUser`, `pageNumber=1`, `pageSize=100` y `dateFrom`. Hasta el 26-11 filtraba `isCalendar: 0`, así que los workouts agendados nunca se refrescaban (`sync_service.dart:1423-1434`, `SESSION_COMPLETE_2025_11_26_PART3.md`).

**Endpoints que aparecen en los docs:**
- `POST /api/workout/` (create), `PUT /api/workout/:id` (update, con un array `times` opcional) y `DELETE /api/workout/:id`.
- `POST /api/workout/:id/times`. Fallaba con 403 cuando el workout aún no existía en el servidor.
- `/api/horse/create|update|delete`, `/api/workout/time/*` y `/api/media/*` (10-05). Más tarde, horse y workout pasan a UPSERT con PUT/POST.
- `DELETE /api/user/deletenotification` con `{idNotification}`. Antes se llamaba con POST y `{id}`, y daba 404.
- `GET /api/user/me`, que responde `{success, user:{id,...}}`.
- `POST /api/horse/:id/access-type` (UserHorse).
- `GET /api/workout/stream/:id/status`, que responde `{success, data:{usersOnline,...}}`; `joinStream` incrementa `guestsOnline`.
- La URL base del API es `https://api.echronometer.gelfensteinfarm.com`. El bucket de media es `eworkoutspace.sfo3.digitaloceanspaces.com`.

**Transformación antes de enviar** (`_syncWorkout`, 10-09 y 10-11):
- `media` y `weatherData` se guardan en SQLite como string JSON y el API los quiere como array u objeto.
- `idHorse` nulo se manda como `""`.
- La media se "limpia" y solo lleva `type`, `filename`, `uploadedAt`, `uploadedBy`, `visibility` (por defecto `team`) y `description` (`null`→`""`, porque Joi exige string: `Joi.string().allow("")`).
- Se quitan los campos internos `syncStatus`, `localFilePath` e `isDuringWorkout`.
- Los laps pendientes del workout (tomados de `sync_queue` con `entityType='workouttime'`) van **embebidos** en `times`, ordenados por número de lap, tanto en CREATE como en UPDATE (10-13 P2 y P3). Después se marcan con `syncStatus=1`.

**UPSERT** (`SESSION_LOG_2025_10_14_DUPLICATE_FIX.md`):
- `_syncWorkout` y `_syncHorse` primero intentan `PUT /:id`. Si falla con 404, hacen `POST`. Un DELETE que devuelve 404 se da por bueno.
- `local_database.addToSyncQueue` (580-617) ya hacía upsert dentro de la cola.
- Antes existía un respaldo UPDATE→CREATE que se disparaba con 403 **o** 404 (10-10 P2), porque `checkWorkoutPermission` en `workout.controller.js:223-264` devuelve 403 cuando el workout no existe.

**Media:**
- La subida a S3 corre en segundo plano y actualiza **a la vez** `workout_local.media` y `sync_queue.data` (`upload_media_file_service.dart:195-219`).
- `_normalizeS3Url` convierte `sfo3.digitaloceanspaces.com/eworkoutspace/x` en `eworkoutspace.sfo3.digitaloceanspaces.com/x`, tanto al subir como al leer (`mdl_media.dart`).
- `_sanitizeFilename` quita del inicio y del final los caracteres `, | ; " ' [ ] { } < >` (había archivos guardados con una coma al inicio).
- El enum `MediaVisibility { team (durante el workout), additional (después), private, public }` reemplaza al antiguo `isDuringWorkout`.
- `WorkoutRepository.removeMediaFromWorkout()` limpia referencias huérfanas (offline-first + cola).
- Nombres de archivo: `${uuid}_${timestamp}.m4a/.jpg/.mp4`.

**Cronómetro (`chronometer.dart`, renombrado luego `chronometer_page.dart`; `ChronometerProvider`):**
- El TAP en la pista arranca el cronómetro. Si está corriendo, agrega un lap. En modo video, el TAP además inicia la grabación.
- Swipe UP detiene. Swipe DOWN guarda.
- `canAddLap()` se cumple mientras `(_startIn + savedTimeList.length) < 8`.
- `stop()` no agrega el lap final; `stopWithLap()` sí lo agrega.
- La lista `workoutTimeList` se muestra en orden **inverso** (se inserta con `insert(0, …)`), así que el total del workout es `.first.total` (10-13 P3).
- Al guardar se insertan los laps en `workouttime_local` con id `${workoutId}_${lap}` y además en `sync_queue`. Antes del 13-10 **no** se encolaban (`chronometer_page.dart:2171-2212`).
- El flag `_isSavingWorkout` evita guardados en bucle.
- En pantalla completa con autosave, el cronómetro se detiene **antes** que el video, porque detener el video puede tardar más de 8 s.
- Barra de indicadores con 4 estados (10-14):
  1. inicial: "Tap to start";
  2. corriendo: "Tap → Add Lap" junto a "Stop" o "Stop + Save";
  3. completado: check verde;
  4. detenido sin autosave: "Swipe DOWN → Save".
- Layout de video en ambas orientaciones: laps `bottom:50` (170×200), indicador `bottom:236`, pista `bottom:297` (160×200). Quedó pendiente porque Luis lo vio "muy separado".
- La preferencia de autoguardado es `isSaveOnStop`. Otras claves de preferencias: `isPaddock`, `isFirstCall`, `isHorseRunning`, `workoutSurface`, `workoutColor`, `lapFontColor`, `totalFontColor`, `partialFontColor` (10-13).
- Comentarios del cronómetro: `updateComments(text, isVisible)` en el provider; el toggle usa `ValueNotifier` para no borrar el texto.

**Calendario y carrusel:**
- `CalendarRepository` (`features/calendar/data/`) hace `SELECT w.*` con `LEFT JOIN horse_local` filtrando `w.status=1`.
- Tocar un workout ejecutado (`isCalendar=0`) abre `/workoutcarousel {initialWorkout}`. Tocar uno agendado (`isCalendar=1`) abre `/chronometer {workout}`. En ambos casos funciona aunque no tenga caballo (`calendar_page.dart:114-130`).
- El carrusel y HorseWorkouts muestran solo workouts con ≥1 lap (`INNER JOIN workouttime_local`; `workout_repository.dart:236-242, 545-551`).
- El carrusel salta a la página inicial con un listener del provider y `addPostFrameCallback` (10-12).

**HorseTrends y Trends:**
- KPIs calculados desde SQLite: Total, Completed (`!isCalendarWorkout`), Scheduled, Activity Level, promedio y mejor tiempo (este último solo con duración >0).
- Best Times (`trends_repository.dart`):
  - Last: suma de los últimos laps.
  - Plus: 1 o 2 laps **después** del lap de llegada, con `HAVING lapCount = N`.
  - ByDistance: un mejor tiempo por distancia (CTE), excluyendo `Gate%` y tiempos `00:00:00%`.
- Replica `fetchBestTimeLastXmts/PlusXmts` de la API v1 (`workoutevent.controller.js`).

**Notificaciones (11-06 y 12-23):**
- El tap muestra un diálogo de carga mientras corren `syncNow()` (2-10 s) y la consulta. El diálogo se cierra mediante un callback `closeLoadingDialog` **antes** de cada `pushNamed` (7 puntos), porque cerrarlo después congela la app.
- Si el payload viene vacío (notificación v1.0 vieja) se muestra un aviso.
- Badge del ícono de la app: `PushNotifications.resetAppBadge()` usa `AppBadgePlus.updateBadge(0)` en tres lugares: al cargar el AppBar con count=0, en `main()` antes de `runApp` (lee userId de SecureStorage y `NotificationRepository.getUnreadCount()`) y tras "marcar todo leído".
- El AppBar solo muestra los botones de notificaciones y perfil si hay `currentUser` (10-14).

**Streaming:**
- El emisor manda `updateStreamData(isRunning:false)` en `stop()` y `stopWithLap()`. El receptor detecta la transición true→false, sincroniza con el último lap, detiene el cronómetro y corta el audio del caballo (`chronometer_stream_provider.dart:393-414`).
- El contador de espectadores consulta cada 5 s y se muestra en el badge LIVE junto a un ícono de ojo (`chronometer_camera_preview.dart`).
- La velocidad en el visor se calcula con `WorkoutConstants.calculateSpeedMph(seconds)` = `(200/1609.34)/(s/3600)` (11-26).

**Sesión multi-caballo** (11-26, esquema SQLite v10):
- `ALTER TABLE workout_local ADD COLUMN sessionId TEXT` más el índice `idx_workout_session`, y el método `getWorkoutsBySessionId()` / `getScheduledWorkoutsByDate()`.
- El modelo tiene `hasSession` e `isPartOfMultiHorseSession`.
- En el carrusel aparece el badge morado "Shared Session" y un bottom sheet con los workouts de la sesión.
- Al ejecutar desde el calendario un workout con sesión, el cronómetro carga todos los caballos de la sesión en el dropdown.
- Máximo `_maxHorsesPerSession` = 6. Se valida al crear un caballo desde el cronómetro y desde `calendar_addevent.dart`; el caballo creado queda seleccionado automáticamente.

## Reglas de negocio y del dominio

**Laps:**
- Máximo **8 laps** por workout. Al llegar al 8 el guardado es **obligatorio** y no depende de `isSaveOnStop`. Antes de guardar se detiene el video y se muestra el loader con el logo Equitime (`chronometer_page.dart:459-482`, 11-24).
- `isSaveOnStop` aplica solo al swipe UP antes del lap 8. Encendido: UP = detener y guardar, y DOWN queda bloqueado. Apagado: UP solo detiene y DOWN guarda.
- Un lap equivale a **200 m** (`WorkoutConstants.lapDistanceMeters`); se habla de furlongs aunque un furlong real mide ≈201 m.
- Formato de tiempo en BD: string `HH:MM:SS.CC` (por ejemplo `00:00:10.65` = 10,65 s). `time` es el parcial y `total` el acumulado.
- La columna se llama `lap`, no `lapNumber`; trae valores como "Lap nº 01". `workouttime_local` **no** tiene columna `status`.

**Lap de llegada por distancia** (Trends, 10-06 P2):
- `NN Furlongs` → lap NN.
- `Gate A/B` → lap 6.
- `Nmts` → N/200 (600mts → lap 3).
- Plus 200 = 1 lap después de la llegada; Plus 400 = 2 laps después.

**Workouts:**
- Ejecutado: `isCalendar=0`. Agendado: `isCalendar=1`. Activo: `status=1`.
- Al ejecutar uno agendado se hace un UPDATE del mismo id, que pasa a `isCalendar=0`. Hay que **conservar `sessionId`** (`chronometer_page.dart:3904`).
- Un workout "ejecutado" sin laps no es válido: no se muestra (INNER JOIN) y el 13-10 se borraron 74 de ese tipo en el servidor. Esto coincide con la regla de la 2.5 (sin lapsos solo si está programado a futuro).
- Workout sin caballo: `idHorse = ''`. El UUID `00000000-0000-0000-0000-000000000000` es legado; se normaliza a `''` en la sync inicial y en `getHorseById`, y en local se convirtieron 119 filas. La UI muestra "Unassigned".
- Superficie y color del workout vienen de las preferencias (`workoutSurface`, `workoutColor`).

**Accesos:**
- La tabla `userhorse` tiene `id, idUser, idHorse, customColor, accessType, isNew, isFavorite, registerDate, createdBy`. **No** tiene `status` ni `updatedAt` (12-23).
- `accessType` puede ser Owner, Trainer o Guest.
- `checkWorkoutPermission` exige `['Owner','Trainer']` para el PUT de un workout.
- Desde el 23-12 **Owner o Trainer** pueden cambiar `accessType`; antes solo Owner.
- Los comentarios del workout los ve el Owner, o cualquiera si `isVisibleComments == 1` (10-07). En el cronómetro el toggle se describe como "visible to shared users" o "private".
- `HorseUsers` usa un patrón solo-API y `HorseWorkouts` un patrón híbrido (10-05 parte 1, no detallado aquí).

**Favoritos y estado por usuario:**
- La entidad de sync `userhorseworkout` lleva `{idUser, idWorkout, isFavorite}`; `isFavorite` puede llegar como bool o como int.
- El favorito sobre `workout_local` no existía al 10-05 (stub con TODO: migración v7, campo en el modelo, `POST /api/workout/toggle-favorite`).

**Notificaciones:**
- Tipos citados: `schedule_workout`, `new_workout`, `stream_workout`.
- Marcar como leída deja `status=1`, `syncStatus=0` y `lastAccessDate=NOW`.

**Texto:** capitalización TitleCase mientras se escribe en racecourse, trainer, jockey, comentarios, nombre y apellido, nombre del caballo, registro, padre y madre. No se aplica a email ni a password.

## Decisiones de Luis (con fecha y fuente)

- **2025-10-05**: el calendario, y todo lo demás, sigue la "filosofía offline first": la UI lee **solo** de SQLite y nunca espera al API. Pidió revisar los endpoints con `/api/` en todo el proyecto (`SESSION_LOG_2025_10_05.md`).
- **2025-10-05**: el patrón de referencia es `profile`. Un solo repository en `data/`, sin subcarpetas `repositories/` ni capas domain separadas.
- **2025-10-07 y 2025-10-12/13**: Claude **no** ejecuta, reinicia, mata ni desinstala la app, ni hace hot reload; solo modifica código, corre `flutter analyze`, lee `logs.log` y hace inspección con `adb` no destructiva. Luis controla la ejecución (`SESSION_LOG_2025_10_07.md`, `_10_12.md`, `_10_13.md`).
- **2025-10-03**: la BD v1 `eWorkout` es legado, solo consulta; la v2 `echronometer` es la que se modifica.
- **2025-10-06 P2**: los datos de infraestructura salen de `docs/DROPLET_CONFIG.md`; no se inventan (Claude había inventado un host SSH).
- **2025-10-10**: la cámara a pantalla completa sigue **exactamente** el patrón de eAuction v1.0, sin bloqueos de orientación globales.
- **2025-10-12**: sin caballo asignado → `idHorse` NULL o `''`, **nunca** el UUID placeholder (`SESSION_LOG_2025_10_12.md`).
- **2025-10-13**: borrar del servidor los workouts ejecutados sin laps (se borraron 74).
- **2025-10-14**: el layout de video desde el borde inferior debe ser igual en portrait y landscape. Luego dijo que revisaría el spacing él mismo.
- **2025-10-14**: limpieza de duplicados en MySQL e idempotencia con UPSERT.
- **2025-11-24**: el guardado al llegar a 8 laps es obligatorio; release 2.0.1 "a primera hora" del día siguiente.
- **2025-11-26**: máximo 6 caballos por sesión multi-caballo.
- **2025-12-23**: el Trainer también puede modificar `accessType`.
- **2025-10-07**: pendiente de decisión cómo mostrar los botones de acción del carrusel (PopupMenu en el footer, recomendado; íconos inline; o FAB speed dial como en v1). En este lote no consta la decisión.

## Defectos encontrados, causa y cómo se resolvieron

1. **Logout prematuro (11-06)**: `_validateTokenWithBackend` buscaba `response['id']` y el API devuelve `response['user']['id']`. Fallaba siempre y deslogueaba a todos. Se corrigió en `user_provider.dart:417-432`. El JWT dura 60 días y se auto-refresca a los 46.
2. **Login 401 tras reinstalar (10-03)**: el hash de la clave en la BD v2 no coincidía con el de la v1. Se arregló con un UPDATE directo en la BD. El doc trae [credencial omitida]: clave de usuario, hash MD5 y clave de la BD.
3. **El SyncService nunca arrancaba (10-09)**: faltaba `initialize()`. La `sync_queue` se acumulaba sin procesarse.
4. **400 al crear un workout**: `idHorse` nulo, `media` como string (10-09); campos internos y `description:null` en la media, y `sync_queue.data` viejo después de la subida a S3 (10-11).
5. **403 en el UPDATE de un workout inexistente en el servidor (10-10 P2)**: la cola no garantiza el orden y una edición previa a la creación llegaba primero. Se añadió el respaldo a POST.
6. **Los laps nunca se sincronizaban (10-13)**: se insertaban en `workouttime_local` sin entrar en `sync_queue`. Consecuencia: en el servidor había workouts sin laps, que luego se borraron.
7. **`workoutTime` mal guardado** en dos rondas: autosave con `stop()` en vez de `stopWithLap()` (10-13 P2) y `.last` en vez de `.first` sobre la lista invertida (10-13 P3).
8. **Laps enviados en orden inverso**: se ordenaron antes de enviarlos, porque los triggers de MySQL calculan la velocidad.
9. **Laps duplicados en la cola** al re-ejecutar un workout agendado: `updateWorkoutWithTimes` borraba los laps de `workouttime_local` pero no de `sync_queue` (`entityId LIKE '${id}%'`).
10. **Workouts duplicados en MySQL**: CREATE no idempotente con reintentos. Se resolvió con UPSERT y limpieza en tres rondas (misma fecha+caballo, lapsos idénticos, menos de 2 min de diferencia).
11. **Clave de preferencia equivocada**: se leía `'autoSave'` en lugar de `isSaveOnStop` (`chronometer_page.dart:443, 918, 951`).
12. **Bucle infinito en `_saveWorkout`** (10-11): un `setState` disparaba rebuilds que volvían a guardar. Se resolvió con el flag `_isSavingWorkout`.
13. **Con 8 laps la app quedaba en landscape (11-24)**: el camino de autoguardado no detenía el video y además dependía de `autoSaveEnabled`.
14. **Cast de `isFavorite`**: llegaba bool y se esperaba `int?`, lo que rompía el sync de `userhorseworkout` (`sync_service.dart:657-673`).
15. **`sessionId` perdido en cinco lugares** (11-26): el mapeo manual de `CalendarRepository` (3 métodos), el UPDATE al ejecutar, el SELECT del backend (`workout.controller.js:498`, faltaba `w.sessionId`), el INSERT de la sync inicial (`initial_sync_service.dart:256`) y el filtro `isCalendar:0` del PULL. Síntoma: en Android no aparecía el badge y en iOS sí.
16. **Notificaciones leídas que volvían a "no leídas" (12-23)**: un PULL antes de que el servidor procesara el PUSH sobrescribía el estado. Se añadió que si `syncStatus=0` se salta, y también si `lastAccessDate` tiene menos de 5 minutos.
17. **500 y 403 en `POST /api/horse/:id/access-type` (12-23)**: la consulta usaba columnas inexistentes (`status`, `updatedAt`) y solo permitía al Owner. Se corrigió en el backend (PM2 restarts #25-#27).
18. **Stream**: el caballo del receptor seguía corriendo porque nunca se enviaba `isRunning:false`. El contador de espectadores siempre era 0 porque se leía `response['stream']` en vez de `response['data']`.
19. **Velocidad "N/A" en el visor del stream**: `WorkoutTimeLap` no tiene `speed`. Ahora se calcula en el cliente.
20. **Audios con 403**: los archivos no existían en el bucket (3.471 archivos, 22 `.m4a`). Se hizo una limpieza manual con una herramienta temporal (`lib/src/maintenance/cleanup_orphaned_media.dart`, botón en Settings ya comentado).
21. **HorseTrends**: el parser esperaba `MM:SS` y los datos venían en `HH:MM:SS`; el mejor tiempo daba 0; había filtros `isCompleted` y `status` inexistentes. Best Last/Plus daban 60 s por posiciones de `substr` mal asignadas.
22. **UI**:
    - el carrusel abría en la página 0;
    - overflow de 62 px de la galería en TabBarView (se resolvió con `showHandleBar` y `shrinkWrap`);
    - el toggle de comentarios borraba el texto (`StatefulBuilder` → `ValueNotifier`);
    - widget unmounted al capturar foto;
    - el provider no era accesible dentro de los modales (hay que capturarlo antes);
    - `context.read` dentro de callbacks de `initState` (se usa `Provider.of(listen:false)`);
    - las notificaciones navegaban a rutas inexistentes `/workout-detail` y `/workouts` (10-03; más tarde se usó `/workoutcarousel`);
    - el diálogo de carga de notificaciones congelaba la app.

## Pendientes y deuda que quedaron abiertos

- El respaldo UPDATE→CREATE y el UPSERT se aplicaron a workout y horse. Quedaron pendientes `_syncWorkoutTime` y `_syncUser`, además de ordenar la cola (CREATE primero), deduplicarla y hacer un batch sync (10-10 P2). El API debería devolver 404 y no 403 cuando la entidad no existe.
- Hay 5 caballos referenciados que no existen en `horse_local` (compartidos con permiso revocado o borrados). Sin investigar (10-12 y 10-13).
- Warning "deactivated widget's ancestor" al navegar del calendario al carrusel.
- Favoritos de workout sin implementar en BD, modelo y backend (10-05).
- Spacing del layout de video en revisión por Luis (10-14).
- Temporizador de video duplicado y que no avanzaba (10-10); no consta el cierre en este lote. Overflow en landscape en modo normal: se propuso aceptarlo.
- Best Times: validar con datos reales. Los datos de prueba eran físicamente imposibles (1 s por 200 m); hay que pensar empates y casos sin laps "Plus".
- Tests de integración del contrato del API, analítica de errores (Sentry/Crashlytics) y un sync de 10 s que había que medir (11-06).
- Pruebas pendientes de release 2.0.1 (badge, 8 laps), de multi-caballo y de streaming (11-24, 11-26, 12-23).
- Logs de diagnóstico que quedaron temporalmente en el código (TAP, swipe, `sessionId`).
- Prioridad de la sesión 10-14: las fotos y videos del cronómetro (badges preparados con TODO, 10-10 P3).

## Para la 2.5: conservar / mejorar / no repetir

**Modo desconectado y sincronización:**
- *Conservar*:
  - SQLite como única fuente de la UI y escritura local primero;
  - la cola persistente;
  - sync por timer, por recuperación de red y al encolar;
  - el upsert idempotente, con ids generados en el cliente (UUID);
  - los laps embebidos y **ordenados** dentro del workout;
  - DELETE con 404 = OK.
- *Mejorar*:
  - Un solo **contrato de sync** (push/pull por entidad, con `updatedAt` y versión), en vez de 1 POST, 1 PUT y un respaldo atado a 403/404.
  - Que la cola **no guarde una copia del payload** que pueda quedar vieja: hoy `sync_queue.data` se desactualizaba con la media. Lo correcto es leer el estado actual de la fila al momento de enviar.
  - Coalescer las operaciones por `entityId`.
  - Que la sync inicial y el PULL usen **el mismo mapeador**. El fallo de `sessionId` existió por tener tres mapeos manuales distintos: `initial_sync`, el PULL y `CalendarRepository`.
  - Un PULL que respete los cambios locales pendientes. Generalizar la regla de las notificaciones (`syncStatus=0` → no sobrescribir) a todas las entidades, con resolución por marca de tiempo y no por una ventana fija de 5 min.
  - El PULL debe traer también los agendados.
- *No repetir*:
  - un servicio de sync que no se inicializa;
  - entidades que se guardan en local sin encolarse (los laps);
  - borrar en local sin limpiar la cola;
  - enviar campos internos al API;
  - `null` en lugar de `""` contra Joi.

**Recuperar la data al cambiar de teléfono:**
- La sync inicial decide por "¿hay caballos locales?", lo que es frágil para un usuario sin caballos.
- Hay que garantizar que la descarga completa incluya los workouts agendados, los laps, `sessionId`, `userhorse` y la media.

**Sesión y aparatos:**
- Conservar un JWT largo con auto-refresh.
- Validar la respuesta real `{success,user}` con un test de contrato.
- Sin conexión, la sesión **no** debe depender de validar contra el backend: hoy un fallo de parseo deslogueaba. En local-first, sin red se confía en el token guardado.
- Botones de notificaciones y perfil solo con usuario.

**Permisos:**
- La regla Owner/Trainer/Guest está hoy repartida entre el backend (`checkWorkoutPermission`, `updateAccessType`) y la UI (comentarios). Hay que llevarla a una matriz única en la 2.5, con el cambio del 23-12 (el Trainer puede cambiar `accessType`) decidido de forma explícita.
- Esquema `userhorse` verificado: ver la sección de reglas.

**Notificaciones:**
- Conservar el loader durante la navegación con el patrón cerrar-antes-de-navegar, y el reset del badge en tres puntos con `app_badge_plus` (`flutter_app_badger` es incompatible con AGP 8+ y `flutter_local_notifications` no resetea el badge).
- El tap de una notificación no debería esperar un `syncNow()` de 2-10 s: con local-first se navega a lo local y se sincroniza en segundo plano.

**Media:**
- Conservar la subida en segundo plano, `MediaVisibility`, la normalización de URL y el sanitizador.
- Guardar en BD solo el *key* del objeto, no URLs con host, para que no haga falta normalizar.
- Verificar que el objeto existe en el bucket antes de referenciarlo; así se evitan huérfanos.

**Cronómetro:**
- Conservar:
  - el tope de 8 laps con guardado obligatorio;
  - detener el cronómetro antes que el video;
  - el flag de guardado único;
  - los indicadores de 4 estados;
  - `isSaveOnStop`.
- Usar una sola ruta de guardado para el swipe, el autosave y el lap 8. Hoy existen tres code paths que divergieron.
- Mantener la lista de laps en orden cronológico en el modelo e invertirla solo en la vista.

**Multi-caballo:** conservar `sessionId`, el índice, el badge, el máximo de 6 caballos y que el caballo recién creado quede seleccionado.

## Contradicciones entre documentos

- **Hash de clave**: el 10-03 corrige el login usando un hash **MD5** compatible con la v1, mientras que el 10-05 dice que ya está implementado **BCrypt** hasheado en el frontend (10 rounds) y comparado en el backend. El más reciente es el 10-05. No queda claro cuál rige en la 2.3.1; hay que verificarlo en el código o en el API.
- **Workouts sin caballo en el carrusel**: el 10-09 dice que desde el calendario se navega al carrusel "aunque no tenga caballo". El 10-11 dice que "el carrusel filtra por `idHorse`, los workouts sin caballo no aparecen" y que es comportamiento esperado. El 10-12 muestra que la UI del carrusel ya renderiza "Unassigned". Los docs más recientes (10-12) indican que sí se muestran.
- **Placeholder de caballo**: `PLACEHOLDER_STRATEGY.md` (citado el 10-12) promovía el UUID `0000…`. Luis lo revoca el 10-12 a favor de `''`/NULL. Además, el 10-12 dice que la columna es NOT NULL.
- **Cifras de la limpieza de duplicados (10-14)**: dentro del mismo doc conviven "899 → 520, 379 eliminados (42 %)" y "32 workouts + ~115 laps eliminados" (8+11+13). No cuadra. Tratar 520 como el total final reportado y el resto como dato dudoso. Hay otros dos borrados distintos que no deben confundirse: 74 workouts sin laps (10-13) y el workout de prueba `58607f51` (10-09).
- **Disparador del respaldo UPDATE→CREATE**: el 10-10 P2 lo activa con 403 **o** 404, porque el API devuelve 403 cuando el workout no existe. El UPSERT del 10-14 en su pseudocódigo solo contempla **404**. Si el código real quedó así, el caso 403 dejaría de crear. Es más reciente el 10-14; hay que revisarlo en `sync_service.dart`.
- **Endpoints de sync**: el 10-05 usa `POST /api/workout/create|update|delete`. El 10-09 y 10-10 usan `POST /api/workout/` y `PUT /api/workout/:id`. Los más recientes son los REST.
- **Laps de workouts ejecutados**: el 10-13 P1 encola cada lap por separado. El 10-13 P2/P3 y el 10-14 los mandan embebidos en `times` del workout y marcan los de la cola como sincronizados. El POST individual `/times` falla si el workout no existe. Lo vigente es el envío embebido.
- **`autoSaveEnabled` frente al lap 8**: antes del 11-24 el autoguardado del lap 8 dependía de la preferencia; desde el 11-24 es obligatorio. El 10-10 P4 ya decía "auto-stop al máximo" sin guardar. Vigente: el 11-24.
- **Nombre del archivo del cronómetro**: `chronometer.dart` (08 a 11-10) y `chronometer_page.dart` (13-10 en adelante); `cmp_camera_preview.dart` y `chronometer_camera_preview.dart`. Son renombres, no contradicciones de negocio.
- **Visibilidad del audio agregado en la galería**: un doc anterior lo marcaba `team` + `isDuringWorkout:true`; el 10-11 lo cambia a `additional` (agregado después del workout). Vigente: `additional`.
- **Credenciales y servidor**: los docs del 10-03, 10-13 y 12-23 traen en claro la clave de la BD, la clave de un usuario, hashes, la IP del droplet, el usuario SSH y la ruta de la llave. Aquí están omitidas. Además, el 10-06 P2 registra un host SSH **inventado** por Claude que Luis corrigió.
