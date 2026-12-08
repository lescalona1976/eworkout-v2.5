# Lectura 2.3.1 — lote 02: certificaciones, guardado del cronómetro, coherencia BD↔sync, bitácoras CONTINUE_NEXT_SESSION (oct–nov 2025), enlaces profundos, notificaciones FCM

## Archivos leídos completos

39 de 39, todos leídos de principio a fin. Fuente: `v2.0/eworkout/docs/`.

| Archivo | Fecha | Qué es |
|---|---|---|
| `CERTIFICATION_RELEASE_2025_11_25.md` | 25-nov-2025 | Certificación del release 2.0.1 en iOS modo release (insignia del ícono, botones de volumen, guardado, carrusel, media, sync, permisos) |
| `CERTIFICATION_STREAMING_FIXES_2025_10_22.md` | 22-oct-2025 | Certificación de 3 arreglos de transmisión en vivo (validar caballo compartido, FCM `userIds`, spinner GO LIVE) |
| `CHRONOMETER_SAVE_FIXES_2025_10_19.md` | 19-oct-2025 | Spinner al guardar, workouts duplicados por deslizar dos veces, duplicados en el PULL |
| `COHERENCE_MATRIX_2025_10_15.md` | 15-oct-2025 | Matriz MySQL v2 ↔ SQLite ↔ sync inicial ↔ SyncService ↔ UI para 7 entidades |
| `COHERENCE_VALIDATION_2025_10_15.md` | 15-oct-2025 | Validación detallada con DDL (user, horse, userhorse); workout y lo demás quedaron «pendiente» |
| `CONDITIONAL_HORSE_SELECTOR_2025_11_06.md` | 06-nov-2025 | Selector de caballo en el carrusel: solo lectura si el workout tiene caballo, editable si no |
| `CONTINUE_NEXT_SESSION.md` | 04-oct-2025 | Plan de migración del módulo horses a local primero; **trae credencial en claro** |
| `CONTINUE_NEXT_SESSION_2025_10_06.md` | 06-oct-2025 | Calendario migrado a local primero; plan de migración de workouts |
| `CONTINUE_NEXT_SESSION_2025_10_07.md` | 07-oct-2025 | Mejores tiempos en Trends (Last/Plus 200/400 m) |
| `CONTINUE_NEXT_SESSION_2025_10_08.md` | 08-oct-2025 | Tres opciones de botones de acción en el carrusel; comentarios condicionales; TitleCase |
| `CONTINUE_NEXT_SESSION_2025_10_09.md` | 09-oct-2025 | Pulido del cronómetro, lista de lapsos, cámara y audio pendientes, especificación del campo `media` |
| `CONTINUE_NEXT_SESSION_2025_10_11.md` | 10/11-oct-2025 | Máximo de 8 lapsos, persistencia de comentarios, insignias de media |
| `CONTINUE_NEXT_SESSION_2025_10_12.md` | 11/12-oct-2025 | Video en pantalla completa: toque en la pista, deslizar arriba y abajo, URLs de S3 |
| `CONTINUE_NEXT_SESSION_2025_10_12_PART2.md` | 12-oct-2025 | Workouts programados: modo CREATE frente a UPDATE en el cronómetro |
| `CONTINUE_NEXT_SESSION_2025_10_14.md` | 13/14-oct-2025 | Arreglos de `workoutTime`, UPDATE con lapsos, lapsos duplicados en la cola |
| `CONTINUE_NEXT_SESSION_2025_10_15.md` | 14/15-oct-2025 | Notificaciones LOCAL, PUSH y PULL; permiso de alarma exacta |
| `CONTINUE_NEXT_SESSION_2025_10_15_PART2.md` | 15-oct-2025 | 404 de notificaciones, SCHEDULE_EXACT_ALARM, protocolo de despliegue; **trae credenciales en claro** |
| `CONTINUE_NEXT_SESSION_2025_10_16.md` | 15/16-oct-2025 | Error de tipo `weatherData` en el carrusel, clima, insignia de notificaciones local primero, permiso de ubicación |
| `CONTINUE_NEXT_SESSION_2025_10_17.md` | 16/17-oct-2025 | Fase 1 de FCM en el backend (`fcm.service.js`); **trae credenciales en claro** |
| `CONTINUE_NEXT_SESSION_2025_10_19.md` | 18/19-oct-2025 | 7 arreglos de iOS (biometría, ubicación, ruta errónea, tiempos de navegación) |
| `CONTINUE_NEXT_SESSION_2025_10_22.md` | 22-oct-2025 | Resumen de los arreglos de transmisión y el 404 de `/stream/:id/update` |
| `CONTINUE_NEXT_SESSION_2025_10_29.md` | 29-oct-2025 | Condición de carrera al subir video (13 s) y fotos duplicadas |
| `CONTINUE_NEXT_SESSION_2025_10_30.md` | 29/30-oct-2025 | Captura de la pista para compartir (CustomPaint fuera de pantalla), opciones A/B/C |
| `CONTINUE_NEXT_SESSION_2025_11_03.md` | 03-nov-2025 | Autenticación y biometría: interceptor 401/403, inicio automático al reanudar, «Recordarme» |
| `CONTINUE_NEXT_SESSION_2025_11_12.md` | 12-nov-2025 | Condición de carrera en notificaciones (el PULL sobrescribe «leída») |
| `CONTINUE_NEXT_SESSION_CAMERA.md` | 11-oct-2025 | Integración de cámara al estilo eAuction, error de sintaxis pendiente |
| `CONTINUE_NEXT_SESSION_UNIVERSAL_LINKS.md` | 17-oct-2025 | Plan de Universal Links y App Links (dominio `echronometer.app`), servicio de enlaces profundos, share_plus |
| `CRITICAL_FIXES_2025_10_18_FINAL.md` | 18-oct-2025 | Primer plano en iOS (`willPresent`), carga útil antigua, dos pendientes (programados sin FCM, compartidos fuera del sync inicial) |
| `CRITICAL_FIX_WRONG_ROUTE_2025_10_18.md` | 18-oct-2025 | La ruta `/workout-detail` no existía; se cambió a `/workoutcarousel` |
| `DEEP_LINKS_DUPLICATE_VALIDATION_2025_10_20.md` | 20-oct-2025 | Evitar duplicados al tocar el mismo enlace compartido varias veces (cliente y backend) |
| `DEEP_LINKS_SHARE_IMPLEMENTATION_2025_10_20.md` | 20-oct-2025 | `GET /api/horse/share?ref=` y `GET /api/workout/share?ref=`, tablas `sharehorse` y `shareworkout` |
| `DEEP_LINK_AUTH_VALIDATION_2026_01_16.md` | 16-ene-2026 | Enlace profundo pendiente guardado en almacenamiento seguro y procesado después del login |
| `DEEP_LINK_HANDLERS_CODE_REFERENCE.md` | sin fecha (v1) | Código de referencia de la v1 (`universalLinksCore`, uni_links, BLoC) |
| `DROPLET_CONFIG.md` | sin fecha | SSH, PM2 y URL base del API; **trae host y ruta de llave** |
| `ENDPOINT_UPDATE_FIX_2025_10_24.md` | 24-oct-2025 | El 404 de `/stream/:id/update` se debía a que PM2 no se había reiniciado; **trae un fragmento de token JWT** |
| `FCM_BACKEND_CERTIFICATION.md` | 17-oct-2025 | `fcm.service.js` del backend (programado, ejecutado), plan de la fase 2 |
| `FCM_BACKGROUND_NOTIFICATION_FIX_2025_10_19.md` | 19-oct-2025 | El manejador de segundo plano solo escribía el log; se agregó `showSimpleNotification` |
| `FCM_CONTENT_AVAILABLE_FIX_2025_10_20.md` | 20-oct-2025 | Se quitó `content-available` porque chocaba con `alert` en APNS |
| `FCM_CURRENT_STATE_ANALYSIS.md` | 16-oct-2025 | Diagnóstico previo a FCM: el cliente no descargaba notificaciones ni enviaba el token |

**Credenciales en claro (omitidas aquí):** `CONTINUE_NEXT_SESSION.md` (host SSH y contraseña root de MySQL [credencial omitida]), `CONTINUE_NEXT_SESSION_2025_10_15_PART2.md` (contraseña sudo del droplet y contraseña de login de un usuario real junto con su correo [credencial omitida]), `CONTINUE_NEXT_SESSION_2025_10_17.md` (contraseña sudo y contraseña root de MySQL [credencial omitida]), `DROPLET_CONFIG.md` (host, usuario y ruta de llave SSH), `ENDPOINT_UPDATE_FIX_2025_10_24.md` (fragmento de JWT). Además, varios documentos traen la IP del droplet y correos personales [omitidos]. **Para la 2.5 hay que rotar todas esas claves.**

## Funciones y comportamiento de la app y del API

**Arquitectura local primero de la 2.0/2.3.1**
- SQLite `eworkout_local.db` es la «única fuente de verdad». La UI lee siempre de lo local, escribe primero en lo local y luego en `sync_queue`. `SyncService` empuja en segundo plano cada 5 minutos. `initial_sync_service.dart` hace la descarga inicial completa (`COHERENCE_MATRIX`).
- Endpoints de la descarga inicial: `GET /api/user/me`; `GET /api/horse/?pageNumber=X&pageSize=100` (trae embebidos `customColor`, `accessType`, `isNew` e `isFavorite` de userhorse); `GET /api/workout/?pageNumber&pageSize=100` (trae embebidos `workoutTimes` y `userHorseWorkouts`). Las notificaciones no entran en la descarga inicial: se bajan bajo demanda (`initial_sync_service.dart:345-413`).
- Manejadores de `sync_service.dart`, según `entityType`:
  - `user` → `PUT /api/user/me`.
  - `horse` → `POST/PUT/DELETE /api/horse/`, con patrón UPSERT: si el UPDATE devuelve 404, hace CREATE (`:330-378`).
  - `workout` → `POST/PUT/DELETE /api/workout/` (`:381-551`).
  - `workouttime` → `POST /api/workout/:id/times`; casi nunca se usa.
  - `notification` → `PUT /api/user/setstatusnotification`.
  - `userhorse` → share `POST /api/horse/:id/share`, favorite `POST /api/horse/:id/favorite`, unshare `DELETE /api/horse/:id/share/:userId` (`:827-881`; agregado el 15-oct; convierte `isFavorite` de int a boolean).
  - `userhorseworkout` → `PUT /api/workout/:id/favorite` (`:884-909`, solo UPDATE).
- Transformaciones al empujar un workout: `media` pasa de string a array, `weatherData` de string a objeto, `idHorse` nulo pasa a `""`, y se limpian `isDuringWorkout`, `syncStatus` y `localFilePath`.
- **Lapsos atómicos:** el CREATE del workout incluye el campo `times` con los lapsos pendientes de `sync_queue` (1 petición en vez de N+1; corrigió 403 por condición de carrera, 14-oct). Desde el 13-oct el UPDATE también incluye los lapsos ordenados (`sync_service.dart:503-560`).
- `workout_repository.getWorkouts()` hace `INNER JOIN workouttime_local`, así que solo muestra workouts con al menos 1 lapso. El filtro del carrusel es `w.status = 1 AND w.isCalendar = 0` (`CERTIFICATION_RELEASE`: 632 workouts).
- Repositorio horse: `SELECT h.*, uh.customColor, uh.accessType, uh.isNew, uh.isFavorite FROM horse_local h INNER JOIN userhorse_local uh ... WHERE h.status=1 AND uh.idUser=?`.
- Conteos en MySQL v2 al 15-oct-2025: user 580, horse 462, userhorse 518, workout 2914, workouttime 15116, userhorseworkout 4332.

**Cronómetro (`chronometer_page.dart`)**
- Gestos: un toque en la pista arranca el cronómetro (y el video si está en pantalla completa); los toques siguientes agregan lapsos. Deslizar arriba detiene (con autoSave ON también guarda, «Stop + Save»). Deslizar abajo guarda manualmente con autoSave OFF. Pie fijo con Help, Settings, Camera y Audio (`CONTINUE_10_09`, `_10_12`).
- Máximo de **8 lapsos**, validado en tres niveles: UI, provider y parada automática (`CONTINUE_10_11`).
- Comentarios guardados en el provider durante la sesión (`_comments`, `_isCommentsVisible`, `updateComments()`); el diálogo usa `ValueNotifier` en vez de `StatefulBuilder` porque este borraba el texto.
- `workoutTime` = total del último lapso. La lista está en orden inverso, por eso se usa `.first.total` (`chronometer_page.dart:2037`).
- Guardado protegido: `if (_isSavingWorkout) return;` → `setState(_isSavingWorkout=true)` → `_saveWorkout()` → `finally` restablece `_isSavingWorkout` y `_isCustomLoader` con `if (mounted)` (`:454-497`, `:2341-2349`).
- **Workouts programados:** parámetro `scheduledWorkout`, cargado por `_loadScheduledWorkout()` (`:210-257`). En modo UPDATE conserva el `id` y la `date` programada, combina la media existente con la nueva, cambia `isCalendar` de 1 a 0, conserva `registerDate` y `createdBy`, borra y reinserta los `workouttime_local` y encola `action=UPDATE`. En modo CREATE genera un UUID nuevo y usa `date=now`. El título de la AppBar dice «Ejecutar Entrenamiento» o «Cronómetro» (`CONTINUE_10_12_PART2`).
- **Clima:** se captura solo al iniciar el cronómetro (OpenWeatherMap, límite de 1000/día). Se muestra en una línea en modo normal y sobre la pista en video. El permiso de ubicación se pide al arrancar la app. `mdl_workout.dart:91-108` acepta `weatherData` como String o como Map.
- **Media:** `media` es un array JSON de `{type, filename(URL de Spaces), uploadedAt, uploadedBy, visibility, description, syncStatus}`. `visibility` toma uno de `public | private | team | additional`: `team` es el audio grabado durante el workout y `additional` el audio posterior. El campo `isDuringWorkout` quedó eliminado (`CONTINUE_10_09`). Las URLs de S3 se normalizan al leer (`mdl_media.dart:184-201`). Insignias: verde para audio, azul para fotos y morado para videos.
- **Cámara:** patrón de eAuction con `CameraProvider`, `cmp_camera_preview`, zoom de 1x a 5x y modo horizontal (`CONTINUE_NEXT_SESSION_CAMERA`). `stopVideoRecording()` **bloquea unos 13 s** (2+8+3 s de esperas en `_processVideoStopInBackground`) para que el video quede en el workout. Los videos se leen solo de `_cameraProvider.recordedVideoPaths` y las fotos solo de `_recordedPhotoPaths`, para no duplicarlas (`CONTINUE_10_29`).
- Si la cámara está en pantalla completa, primero se detiene el cronómetro y después el video (que tarda 8 s o más) (`:925-943`).
- Botones de volumen como disparador (`volume_listener`, compatible con iOS 17.2+). El volumen se fija al 50 %, hay una «ventana de restauración» para ignorar el evento propio y un keepalive que revisa cada 60 s (`CERTIFICATION_RELEASE`).

**Transmisión en vivo (GO LIVE)**
- Requisitos antes de transmitir: conexión a internet, un caballo seleccionado y el caballo compartido con 2 o más usuarios activos. Esta última validación se hace por API (`GET /api/horse/:horseId/shared-users`, `horse_repository.dart:910-949`).
- Endpoints de transmisión:
  - `POST /api/workout/stream/start`: envía FCM a los seguidores, con el parámetro `userIds` en array.
  - `GET /stream/:id/status`: el espectador lo consulta cada 3 s.
  - `POST /stream/:id/lap`.
  - `PUT /stream/:id/update`: clima y comentarios; envío sin esperar respuesta desde `chronometer_provider.dart:117-152, 252-282`.
  - `POST /stream/stop`.
- Mientras se valida, `_isTogglingStream` muestra un spinner (con color dinámico en pantalla completa).
- En iOS, el espectador pasó de `Timer.periodic` a `async* Stream` porque tardaba más de 30 minutos en detectar el fin de la transmisión (`CONTINUE_10_29`, sin certificar).

**Carrusel de workouts**
- Si `workout.idHorse.isNotEmpty`, muestra `CmpTextFormField` de solo lectura con `CmpHorseIcon` y una marca de verificación. Si no, muestra un `CmpDropDownSearch` editable (`enabled: canEditHorse`) que guarda solo, ofrece «+» para crear un caballo y espera 300 ms antes de refrescar (`workout_carousel_page.dart:1230-1356`).
- `canUserEditHorse()` decide por `accessType` (Owner o Trainer).
- La pestaña Media muestra una insignia con el total.
- Para la captura de la pista al compartir (`workout_track_screenshot.dart`), `captureFromWidget()` no dibuja el CustomPaint de forma determinista: a veces sale de 86 KB con trazo y a veces de 21 KB sin él. Opciones: A) generar la imagen en el backend con `canvas` (recomendada); B) una página transparente temporal; C) reintentos (`CONTINUE_10_30`).

**Notificaciones**
- `notification_local`: `idNotification UNIQUE`, `status` (0 = no leída, 1 = leída) y `syncStatus`.
- El PULL corre cada 5 min con `POST /api/user/fetchallnotifications` (acepta `page`/`limit`/`isNew` y desde el 15-oct devuelve 200 con lista vacía en vez de 404).
- El PUSH de FCM se guarda en SQLite (`_savePushNotificationToDatabase`).
- La insignia lee primero de SQLite (menos de 100 ms) y luego concilia con el servidor (`cmp_appbarmain.dart:189-249`).
- Notificación local de workout programado: Android 12+ necesita `SCHEDULE_EXACT_ALARM`; iOS usa el sonido `first_call.caf`. Al tocarla se abre el cronómetro con el workout cargado.
- Backend `fcm.service.js`:
  - `notifyWorkoutScheduled` (`typeElement: schedule_workout`, «🗓️ Workout Scheduled») y `notifyWorkoutExecuted` (`new_workout`, «🏇 Workout Completed») se llaman tras el COMMIT de `POST /api/workout/` según `isCalendar` (`workout.controller.js:640-670`). No bloquean y excluyen al creador.
  - `getWorkoutSharedUserIds` toma los usuarios de `userhorse` del caballo, o solo al creador si no hay caballo.
  - `saveNotificationToDatabase` usa ids `notif_<uuid>` con `status=0`.
  - `NOTIFICATION_TYPES` incluye además `stream_workout`.
- APNS: `alert` + `sound first_call.caf` + `badge` + `mutable-content` + `thread-id`, con `apns-priority 10` y `apns-collapse-id`. **No** debe llevar `content-available`.
- Al tocar una notificación `new_workout`, se carga el workout desde SQLite y se navega a `/workoutcarousel` con `{'initialWorkout': workout}`; si no existe, a `/calendar`. Hay un retraso de 500 ms para esperar al árbol de widgets (`main.dart:286, 328-357`).
- Las cargas útiles antiguas (sin `typeElement`) muestran un aviso y no hacen nada más (`notifications_page.dart:213-238`).
- Insignia del ícono en iOS: `resetAppBadge()` con `app_badge_plus` en tres momentos (al cargar la AppBar, al arrancar y en el servicio).

**Compartir y enlaces profundos**
- Para crear un enlace: `POST /api/horse/:id/shared-link` (`referenceId`, `accessType`) y `POST /api/workout/:id/shared-link` (`surfaceUrl`, `sharePhoto`, `shareVideo`, `shareAudio`, `shareBasicl`, `shareNovel`).
- Para consumirlo, ambos piden autenticación (`checkauth`): `GET /api/horse/share?ref=` y `GET /api/workout/share?ref=`.
- Al consumir un enlace de caballo, el backend inserta en `userhorse` (`customColor=''`, el `accessType` de `sharehorse`, `isNew=1`, `createdBy` = quien compartió) solo si la relación no existía. Luego agrega al usuario al CSV `userShared` de `sharehorse`.
- El enlace de workout solo registra al usuario en el CSV de `shareworkout`. **No** crea relación usuario-workout.
- Cliente (`main.dart`):
  - `_handleHorseShare` navega a `/horselist` y pide «Pull to refresh».
  - `_handleWorkoutShare` guarda con `createWorkoutWithTimes` solo si el workout no existe localmente y navega a `/workoutcarousel` (`main.dart:580-717`).
- Desde el 16-ene-2026: si no hay `wa_idUser`/`wa_token` en `FlutterSecureStorage`, el enlace se guarda en `pending_deep_link` y se procesa después del login (manual o biométrico), con una espera de 1500 ms, mediante `ContextUtility.deepLinkHandler`. Solo se guarda el último enlace.
- Enlaces de la v1 (`DEEP_LINK_HANDLERS_CODE_REFERENCE`): `/share/workout/{id}`, `/v1/email/{idWorkout}` (programaba una notificación local para la fecha del workout) y `/share/horse/{id}`. Usaban `uni_links` y abrían en el navegador cuando no reconocían el enlace.

**Autenticación (3-nov-2025)**
- Interceptor de 401/403 que cierra sesión borrando tokens (`api_database_service.dart:160-189`).
- El login biométrico revisa `needsInitialSync` y lleva a `/initialsync` (`signin_page.dart:96-125`).
- Observador del ciclo de vida que pide biometría al reanudar (`modulecontroller.dart:36-160`).
- Las credenciales biométricas se guardan solo con «Remember Me» (`user_provider.dart:386-399`).
- La versión sube a 2.0.1.

**Trends (mejores tiempos):** `trends_repository.dart`, con `getBestTimeLast`, `getBestTimePlus` y `getBestTimesByDistance`. Los tiempos `HH:MM:SS.CC` se pasan a segundos y se agrupa 1 resultado por distancia (máximo 20).

## Reglas de negocio y del dominio

- **Accesos:** `userhorse.accessType` puede ser Owner, Trainer o Guest. Owner y Trainer pueden editar. El dropdown del carrusel se deshabilita sin permiso. Los comentarios se muestran según permiso (Owner frente a Guest, `CONTINUE_10_08`).
- **Normalización:** `horse_local` **no** lleva campos de relación. `customColor`, `accessType`, `isFavorite` e `isNew` viven en `userhorse_local`, con id compuesto `${userId}_${horseId}` (migración v6→v7). El color del caballo es una preferencia por usuario.
- `horse.gender` es un ENUM `stallion|mare|gelding|colt|filly`. `breed` vale por defecto `Thoroughbred`. Hay `sire`, `dame`, `dob`, `weight DECIMAL(6,2)`, `height DECIMAL(4,2)` y `media JSON`.
- `user` en MySQL: `password_type ENUM('md5','bcrypt')` (bcrypt llegó el 5-nov). SQLite **no** guarda contraseña.
- **Workout:** `isCalendar=1` es programado y `isCalendar=0` es ejecutado. `status` 1 es activo y 0 es borrado lógico. El workout sin caballo es válido (`idHorse=""`; hay restos de `00000000-…` mostrados como «UNASSIGNED»). Campos: `trainer`, `jockey`, `racecourse`, `surface`, `distance`, `workoutType`, `trackCondition`, `customColor`, `comments`, `isVisibleComments`.
- **Lapsos:** se guardan como `lap` tipo «Lap nº 01», con `time` (parcial) y `total` (acumulado). Máximo 8. Cada lapso equivale a 200 m (un furlong aproximado).
- Distancias: `'NN Furlongs'`, `'NNNmts'` (lapso de meta = metros/200) y `Gate A/B` (6 lapsos).
- «Last 200/400» es lo recorrido antes de la meta; «Plus 200/400» son los lapsos posteriores a la meta.
- **Programado → ejecutado:** conserva el id y la fecha programada; puede asignarse caballo si no lo tenía. Si ya lo tenía, el selector queda deshabilitado.
- **Notificar a compartidos:** solo cuando el caballo tiene más de un usuario en `userhorse`. Nunca se notifica al autor ni por workouts sin caballo.
- Para **transmitir**, el caballo debe estar compartido con al menos 2 usuarios activos.
- **Compartir caballo** por enlace da el `accessType` que haya elegido quien comparte. Los enlaces no vencen y siguen funcionando aunque se le revoque el acceso a la persona (limitación conocida).

## Decisiones de Luis (con fecha y fuente)

- **05-oct-2025** (`CONTINUE_10_06`): corrigió que el calendario debía ser local primero («cono tienes que poner calendar event con la filosofia offile first…»). Regla resultante: nunca esperar al API para actualizar la UI.
- **07 a 09-oct** (`CONTINUE_10_07`, `_10_09`): Luis ejecuta la app y Claude no hace `flutter run`, hot reload ni la cierra; además, «PREGUNTA ANTES DE CAMBIAR». Se repite el 15-oct («EL USUARIO MANEJA EL CICLO DE VIDA DE LA APP»).
- **08/09-oct** (`CONTINUE_10_09`): la lista de lapsos debe mostrar los 8 sin que el lapso 1 quede tapado por el pie, «sin cambiar tamaño de fuente».
- **Octubre** (`CONTINUE_10_08`/`_10_09`): queda pendiente su elección entre PopupMenu, íconos o FAB para los botones de acción del carrusel. En este lote no aparece la decisión.
- **15-oct** (`CONTINUE_10_15_PART2`): protocolo obligatorio de 8 pasos para desplegar en el droplet: descargar, `diff`, respaldo con marca de tiempo, modificar, subir, reiniciar PM2, revisar logs y probar con curl. Surgió tras sobrescribir un controlador sin comparar.
- **18-oct** (`CRITICAL_FIX_WRONG_ROUTE`): Luis detectó que `/workout-detail` no existía.
- **29/30-oct** (`CONTINUE_10_30`): no se debe tocar `/lib/src/features/workouts/stopwatch/` (`timerclock`, `clockpainter`, `dependencies`, `currenttime`) porque afecta a la transmisión. Sobre la captura de la pista dijo «NO ES EL TIEMPO». La opción A, B o C quedó pendiente.
- **29-oct** (`CONTINUE_10_29`): se mantiene la espera de unos 13 s al detener el video «para garantizar integridad de datos». El documento no aclara si lo decidió Luis o Claude.
- **06-nov** (`CONDITIONAL_HORSE_SELECTOR`): no habrá botón «Change Horse»; para desasignar se va a HorseList (decisión de diseño documentada).
- **25-nov-2025** (`CERTIFICATION_RELEASE`): aprobó la 2.0.1 en iOS release («todo funcionó, no tuve problemas»). Android y el modo horizontal con 8 lapsos quedaron sin probar.

## Defectos encontrados, causa y cómo se resolvieron

| Defecto | Causa | Solución | Fuente |
|---|---|---|---|
| Workout duplicado al guardar («Tornado se guardó dos veces») | Condición de carrera entre dos gestos en modo normal | Revisar `_isSavingWorkout` antes de `setState` | `CHRONOMETER_SAVE_FIXES` |
| El duplicado reaparecía al reiniciar («1 new, 99 updated») | INSERT del PULL sin `conflictAlgorithm` explícito | `ConflictAlgorithm.abort` + try/catch que convierte el fallo en UPDATE + logs (`sync_service.dart:1187-1244`) | idem |
| No había indicador al guardar en modo normal | Faltaba `setState` antes de `_saveWorkout` | Capa de carga `_isSavingWorkout && !_showVideoDisplay` | idem |
| `workoutTime` guardaba el lapso 1 | La lista está en orden inverso y se usaba `.last` | Usar `.first.total` | `CONTINUE_10_14` |
| 403 al sincronizar lapsos | Los lapsos llegaban antes que el workout / el UPDATE iba sin lapsos | `times` embebido en CREATE y UPDATE; borrar los lapsos viejos también de `sync_queue` (`workout_repository.dart:743-751`) | `CONTINUE_10_14`, `COHERENCE_MATRIX` |
| userhorse no se sincronizaba | Faltaba `case 'userhorse'` | `_syncUserHorse` | `COHERENCE_MATRIX` |
| Caballo «no compartido» con 2 usuarios | La consulta local a `userhorse_local` solo ve la fila del usuario actual | Consultar el API `shared-users` | `CERTIFICATION_STREAMING` |
| FCM de transmisión no llegaba | Se enviaba `token` suelto en vez de `userIds` | Backend restart #19; 2 de 5 éxitos (los 3 fallidos eran tokens inválidos) | idem |
| `PUT /stream/:id/update` daba 404 | El código se agregó después del restart y PM2 no lo había cargado | PM2 restart #20 | `ENDPOINT_UPDATE_FIX` |
| Error de tipo en el carrusel (`String` no es `Map`) | `weatherData` llegaba como String o como Map | Lectura que acepta ambos en `mdl_workout.dart` | `CONTINUE_10_16` |
| 404 en `fetchallnotifications` sin datos | El API devolvía 404 con lista vacía; los parámetros eran `page` frente a `pageNumber` | Devolver 200 con `[]` y aceptar los dos | `_10_15_PART2` |
| Todos los toques en notificaciones fallaban | La ruta `/workout-detail` no existía | `/workoutcarousel` + cargar el workout + caer en `/calendar` | `CRITICAL_FIX_WRONG_ROUTE` |
| iOS sin título en primer plano | Faltaba `userNotificationCenter(_:willPresent:)` | `AppDelegate.swift:38-55` (banner, badge, sound) | `CRITICAL_FIXES_10_18` |
| iOS en segundo plano: sonaba sin título | El manejador de segundo plano solo escribía el log | `await PushNotifications.showSimpleNotification(message)` (`main.dart:22-33`) | `FCM_BACKGROUND…` |
| iOS no mostraba el PUSH | `content-available:1` junto con `alert` | Quitar `content-available` (`push-notification.service.js:122`) | `FCM_CONTENT_AVAILABLE` |
| Las notificaciones volvían a «no leída» | El PULL sobrescribía el estado local pendiente | El PULL salta filas con `syncStatus` pendiente (`sync_service.dart:1369-1389`); la insignia se recarga en `didChangeDependencies` | `CONTINUE_11_12` |
| Videos que no quedaban en el workout | `stopVideoRecording` lanzaba el proceso sin esperarlo | Esperar el procesamiento (unos 13 s) | `CONTINUE_10_29` |
| Fotos duplicadas en el backend | Se mezclaban dos listas de rutas | Usar una sola fuente | idem |
| Sesión perdida al azar; biometría rota | Sin manejo de 401; no se guardaban credenciales | Interceptor + guardar con «Remember Me» + ciclo de vida | `CONTINUE_11_03` |
| Notificaciones antiguas cerraban la app | Carga útil vacía o sin `typeElement` | Validar y mostrar aviso | `CRITICAL_FIXES_10_18` |
| Toques repetidos en un enlace compartido | Se sobrescribía el workout local y el mensaje era engañoso | Comprobar existencia antes de insertar; el backend no duplica `userhorse` | `DEEP_LINKS_DUPLICATE_VALIDATION` |
| Enlace sin sesión iniciada → 401 | No se validaba la sesión | Enlace pendiente en almacenamiento seguro y procesado después del login | `DEEP_LINK_AUTH_VALIDATION_2026_01_16` |

## Pendientes y deuda que quedaron abiertos

- **Los workouts programados no disparan el FCM a tiempo**: el workout espera en `sync_queue` hasta el siguiente ciclo de 5 min. Se propuso `syncNow()` justo después de crear; no consta que se implementara (`CRITICAL_FIXES_10_18`).
- **El sync inicial no trae los workouts de caballos compartidos** (consulta por `createdBy`). Se propuso un JOIN por permiso del caballo; no consta que se resolviera.
- La captura de la pista para compartir sigue sin solución determinista (A/B/C).
- La validación de `/stream/:id/update` con una transmisión real, el sondeo `async*` en iOS, el video de 13 s y las fotos sin duplicar quedaron «sin certificar» en los documentos de octubre.
- Android no se probó en el release 2.0.1, ni el modo horizontal con 8 lapsos.
- Enlaces compartidos: no vencen, no se revisa si se revocó el permiso, la lista de caballos exige refresco manual y no hay UI para generar enlaces (solo por API). Esto último lo contradice parcialmente el plan de share_plus.
- Universal Links con `echronometer.app`, AASA y `assetlinks.json` quedaron en plan; en la práctica se usó el dominio del API.
- `notifyWorkoutLive` aparece como TODO en `fcm.service.js` (la transmisión envía FCM desde su propio controlador).
- Faltan las traducciones `executeWorkout` y `workoutUpdatedSuccessfully`; hay textos fijos en el código («Entrenamiento actualizado exitosamente»).
- Faltaba el campo `isFavorite` de workout (6-oct). Después apareció mediante `userhorseworkout`.
- `trainer`, `jockey`, `racecourse` y `workoutType` se guardan vacíos con un `TODO: From preferences` (`CONTINUE_10_12_PART2`).
- Trends: datos de prueba imposibles (1 s para 200 m) y caballos «UNASSIGNED» mezclados en los KPI.
- Hay que rotar las credenciales que quedaron en los documentos.
- El reto de FCM: solo un 40 % de éxito (2 de 5) por tokens vencidos. No hay limpieza confirmada del lado del cliente, que «debe abrir la app».

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**
- Escribir primero en lo local con cola de salida, y que la UI nunca espere al API. Encaja con «local primero» de la 2.5.
- Workout y lapsos en una sola petición atómica (CREATE y UPDATE).
- UPSERT de caballo cuando el UPDATE devuelve 404.
- El PULL nunca pisa filas con cambios locales pendientes (`syncStatus`). Esta regla debe aplicarse a **todas** las entidades, no solo a las notificaciones.
- Normalizar la relación usuario-caballo (`userhorse`) fuera del caballo.
- Anti-doble guardado en el cronómetro (bandera + `finally` + `mounted`). Mejor aún: un id idempotente generado en el teléfono y un UNIQUE en el servidor.
- Programado → ejecutado conservando id y fecha; con esto, un trabajo sin lapsos solo es válido si `isCalendar=1` y su fecha es futura (regla de la 2.5).
- Enlace pendiente guardado en almacenamiento seguro y procesado después del login.
- Carga útil APNS sin `content-available`, manejador de segundo plano que pinta la notificación y `willPresent` en iOS.
- Insignia leída de lo local primero.

**Mejorar**
- Sesión y aparatos (un usuario por equipo):
  - El interceptor 401 **no** debe borrar datos locales ni bloquear el uso sin conexión. Las credenciales biométricas solo con «Recordarme».
  - Definir un registro de dispositivos en el servidor que reemplace a `usertoken`/`fcmtoken`, incluido el `onTokenRefresh`.
- Modo sin conexión:
  - Validaciones que hoy exigen red, como «caballo compartido» por API para GO LIVE: dejar en caché local los usuarios compartidos de cada caballo para que solo la transmisión requiera conexión.
  - El sync inicial debe traer **también** los workouts y caballos compartidos; para recuperar la data al cambiar de teléfono hace falta una descarga completa paginada por permiso, no por `createdBy`.
- Permisos:
  - Un solo modelo Owner/Trainer/Guest, evaluado localmente y en el servidor.
  - Enlaces compartidos con vencimiento y revocación.
  - Resolver el CSV `userShared` con una tabla.
- Notificaciones:
  - Disparar la sincronización inmediata de programados y ejecutados cuando haya red (en vez de esperar 5 min).
  - Unificar los tipos (`schedule_workout`, `new_workout`, `stream_workout`).
  - Usar constantes de ruta tipadas (el defecto de `/workout-detail` lo justifica).
- Media:
  - Detener el video sin bloquear 13 s la UI: guardar el workout ya y adjuntar el video al terminar de procesarse (cola de subida con estado por archivo).
  - Una sola fuente de rutas de media.
  - Mantener `visibility` (`public`/`private`/`team`/`additional`) y normalizar la URL de Spaces en un solo lugar.
- Captura de la pista: generarla de forma determinista (en el servidor o con un pintor puro reutilizable), sin depender de `captureFromWidget`.

**No repetir**
- Credenciales en documentos y en Markdown.
- Desplegar en el droplet sin diff ni respaldo, o sin reiniciar PM2 (el 404 «fantasma»).
- Hot restart como prueba de cambios en manejadores nativos o de FCM.
- `ConflictAlgorithm.replace` sin revisar si el registro existe.
- `weatherData` y `media` serializados de forma ambigua (String o Map); hay que fijar un contrato.
- `distance` como texto libre («04 Furlongs», «400mts», «Gate A») que obliga a parsear con `REPLACE` en SQL. En la 2.5, distancia numérica más unidad, y superficie como catálogo.
- Workouts con `idHorse = '00000000-…'`.
- Declarar «coherente / listo para producción» sin certificar en el dispositivo.

## Contradicciones entre documentos

- **Estado de FCM:**
  - `FCM_CURRENT_STATE_ANALYSIS` (16-oct): no hay descarga desde el servidor, ni envío del token, ni Firebase Admin.
  - `CONTINUE_10_15` (14-oct): el PULL cada 5 min ya estaba implementado. Es anterior y contradice al del 16-oct.
  - `CONTINUE_10_17` (16/17-oct): las fases 2 y 3 están pendientes (tabla propuesta `fcmtoken`).
  - `FCM_BACKEND_CERTIFICATION` (17-oct): fase 3 «COMPLETA» con tabla `usertoken`/`fcmToken` y fase 2 pendiente.
  - `FCM_BACKGROUND` (19-oct) y `FCM_CONTENT_AVAILABLE` (20-oct): fases 1, 2 y 3 al 100 %.
  - Lo más reciente es el 20-oct. El nombre real de la tabla de tokens (`fcmtoken` o `usertoken`) queda sin aclarar.
- **`typeElement` de programado:** `CONTINUE_10_17` dice `WORKOUT_SCHEDULED`; `FCM_BACKEND_CERTIFICATION` dice `schedule_workout`, que es el valor de la constante. Vale el segundo.
- **Endpoint de descarga de notificaciones:** `POST /api/user/fetchallnotifications` (`COHERENCE_MATRIX`, `_15_PART2`) frente a «`/api/notification/`» (`COHERENCE_MATRIX`, tabla resumen, y `FCM_CONTENT_AVAILABLE`). El código citado usa `fetchallnotifications`.
- **Coherencia del 15-oct:** `COHERENCE_MATRIX` declara las 7 entidades coherentes y «No hay más cambios necesarios». `COHERENCE_VALIDATION`, del mismo día, deja workout, workouttime, userhorseworkout y notification «EN VALIDACIÓN». Los defectos de los días siguientes (weatherData, compartidos fuera del sync inicial) muestran que la matriz era optimista.
- **`accessType` por defecto:** `userhorse_local` usa `DEFAULT 'Guest'`, mientras el sync inicial pone `?? 'Owner'`.
- **Favorito de workout:** el 6-oct «no existe en ninguna capa»; el 15-oct existe mediante `userhorseworkout` con `PUT /api/workout/:id/favorite`.
- **Workout sin caballo en el carrusel:** el 12-oct «NO aparece (carousel filtra por idHorse), no es bug». El 6-nov se agrega un selector para asignar caballo en el carrusel, y el 25-nov el filtro es `status=1 AND isCalendar=0`, sin `idHorse`. Lo más reciente: sí aparece.
- **Relación usuario-workout al compartir:** la v1 (`DEEP_LINK_HANDLERS_CODE_REFERENCE`) creaba `setUserHorseWorkout`. La v2 del 20-oct dice que el workout compartido no crea relación por usuario.
- **Nombre del campo CSV:** `idUserShared` (`DEEP_LINKS_DUPLICATE_VALIDATION`) frente a `userShared` (`DEEP_LINKS_SHARE_IMPLEMENTATION`); los dos son del 20-oct.
- **Dominio de los enlaces:** el plan del 17-oct usa `https://echronometer.app/horse/{id}`; lo implementado el 20-oct usa `https://api.echronometer.gelfensteinfarm.com/api/{horse|workout}/share?ref=`; la v1 usaba `api.eworkout.stelliscorp.com/share/...`.
- **Contadores de PM2 incoherentes:** restart #8 el 20-oct (`FCM_CONTENT_AVAILABLE`), #2 el mismo 20-oct (`DEEP_LINKS_SHARE`), #19 el 22-oct y #20 el 24-oct. Los logs de PM2 aparecen en `/home/lescalona/.pm2` y también en `/root/.pm2`.
- **Inicio de sesión automático:** el 3-nov se implementa el inicio automático con biometría al reanudar; `CONTINUE_11_12` lista «Nov 4: Auto-login removal». Lo más reciente indica que se quitó.
- **`notifyWorkoutLive`:** sigue como TODO en `FCM_BACKEND_CERTIFICATION` (17-oct, «streaming no activo»), pero el 22-oct la transmisión ya envía FCM desde `workout_stream.controller.js`.
- **Recomendación sobre FCM:** el 17-oct, «Fase 1 es suficiente para MVP»; el 19 y 20-oct, la fase 2 ya está en producción.
