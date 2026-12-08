# Lectura 2.3.1 — lote 01: cuenta y autenticación, biometría, sincronización, streaming, calendario, compartir, cámara, migración v1→v2, edge-to-edge

## Archivos leídos completos
Los 32 archivos del lote se leyeron de principio a fin. Todos están en `v2.0/eworkout/docs/`.

1. `ACCOUNT_DELETION_COMPLETE_FIX_2025_11_05.md` (5-nov-2025): arreglo de la eliminación de cuenta (bcrypt al registrarse, limpieza SQLite, borrado de workouts en el backend). Contiene un correo personal de prueba y la IP del Droplet.
2. `ANALYSIS_CONCLUSIONS.md` (20-oct-2025): conclusiones del análisis de Universal Links / App Links de la v1.8.6 para migrarlos a la v2.0.
3. `ANALYSIS_STREAMING_ISSUES.md` (26-oct-2025): 4 problemas del streaming (último lapso, startPoint, ícono del caballo, media) sacados de logs reales.
4. `ANDROID_VOLUME_BUTTONS_FIX_2025_11_23.md` (23-nov-2025): MainActivity híbrida con FlutterFragmentActivity + `onKeyDown` para que funcionen los botones de volumen.
5. `API36_EDGE_TO_EDGE_AUDIT.md` (2026-08-10, el más reciente del lote): auditoría edge-to-edge para Android 16 (API 36). Una sola corrección, en `cmp_photoview.dart`.
6. `API_HORSE_SHARE_IMPLEMENTATION_2025_10_29.md` (29-oct-2025): endpoint público `GET /api/horse/share?ref=` con respuesta doble (HTML/JSON).
7. `API_VERIFICATION_PROTOCOL.md` (sin fecha; cita una prueba del 1-oct-2025): protocolo obligatorio para verificar y desplegar cambios en el API del Droplet. **Contiene credenciales en claro (contraseña sudo y contraseña de un usuario real)**.
8. `API_WORKOUT_SHARE_IN_PROGRESS_2025_10_29.md` (29-oct-2025): share público de workouts, avance 80 %, con `surfaceUrl`.
9. `APP_VERSION_UPDATE_ANALYSIS_2025_10_29.md` (29-oct-2025): el aviso de nueva versión existe en la v1.8.6 y no en la v2.0.
10. `AUTH_BIOMETRIC_COMPLETE_FIX_2025_11_03.md` (3-nov-2025): interceptor 401/403, auto-login biométrico al volver a la app, guardado de credenciales biométricas y navegación correcta.
11. `AUTOSAVE_WORKOUTTIME_FIX_2025_10_13.md` (13-oct-2025): con AutoSave, `workoutTime` se guardaba mal; se cambia `stop()` por `stopWithLap()`.
12. `AUTO_LOGIN_REMOVAL_2025_11_04.md` (4-nov-2025): se elimina el auto-login (ciclo infinito de Face ID); el interceptor deja de borrar el token en los PULL; SyncService valida el token. Contiene un correo personal.
13. `BACKEND_ENDPOINTS_CERTIFICATION_2025_10_15.md` (15-oct-2025): certificación de signin, signup y `GET /api/horse/`.
14. `BACKEND_FCM_iOS_FIX_2025_10_18.md` (18-oct-2025): payload FCM con bloques `apns` y `android`.
15. `BACKEND_GETSTREAM_FIX_2025_10_26.md` (26-oct-2025): `getStreamStatus` consulta `workoutstream` con JOINs y devuelve una respuesta plana.
16. `BACKUP_SUMMARY_2025_10_27.md` (27-oct-2025): respaldos después de restaurar el streaming de media; versiones certificadas.
17. `BEST_TIMES_EXPLANATION.md` (6-oct-2025, autor Luis): definiciones de Best Times First/Last/Plus. Contiene un correo personal.
18. `BIOMETRIC_ANDROID_FIX_2025_11_04.md` (4-nov-2025): MainActivity pasa a `FlutterFragmentActivity` por `local_auth`.
19. `BIOMETRIC_DETECTION_FIX_iOS_2025_10_18.md` (18-oct-2025): se añade `isDeviceSupported()` a la detección.
20. `BIOMETRIC_TOGGLE_DEBUGGING_2025_10_18.md` (18-oct-2025): logs paso a paso de la detección biométrica.
21. `BIOMETRIC_iOS_WORKAROUND_2025_10_18.md` (18-oct-2025): en iOS se confía en `canCheckBiometrics` aunque la lista venga vacía.
22. `BROADCASTER_FLOWS_CERTIFICATION_2025_10_26.md` (26-oct-2025): 8 flujos del emisor (streaming × AutoSave × video) y 4 bugs.
23. `CALENDAR_ADDEVENT_FIX_2025_10_18.md` (18-oct-2025): el caballo no venía preseleccionado al agendar (paginación de 20 + `ValueKey`).
24. `CALENDAR_DATA_SYNC_FIX_2025_10_22.md` (22-oct-2025): refresco del calendario al volver a la app (PUSH + PULL) y workouts guardados con campos vacíos.
25. `CALENDAR_DISTANCE_START_POSITION_FIX_2025_11_20.md` (20-nov-2025): formato de distancia `'05 Furlongs'` y `startIn` al abrir un workout agendado.
26. `CALENDAR_NOTIFICATION_FIX_2025_10_15.md` (15-oct-2025): al agendar se guarda la notificación en `notification_local` además del recordatorio del sistema operativo.
27. `CAMERA_COMPARISON_V1_VERSIONS.md` (10-oct-2025): cámara de eWorkout v1 frente a eAuction v1 (listas separadas, badges, CSV frente a JSON).
28. `CAMERA_CRASH_FIX_2025_10_28.md` (28-oct-2025): caídas en iPhone 15/17 Pro; `camera` 0.11.2+1 y `ResolutionPreset.high`.
29. `CAMERA_IMPLEMENTATION_ANALYSIS_V1.md` (10-oct-2025): cámara, screen recording y landscape en la v1.
30. `CAMERA_IMPLEMENTATION_PLAN_V2.md` (11-oct-2025): plan de cámara de la v2 (sin compresión, landscape, modo mixto, subida en segundo plano).
31. `CAMERA_IMPLEMENTATION_STATUS.md` (10-oct-2025): estado de la implementación de cámara siguiendo el patrón de eAuction.
32. `CERTIFICACION_SCRIPT_PRODUCCION.md` (6-oct-2025): certificación de `migrate_standalone.mjs` (migración MySQL v1→v2). **Contiene la contraseña root de MySQL y un hash de contraseña de usuario en claro**.

## Funciones y comportamiento de la app y del API

### Autenticación y sesión
- **`POST /api/user/signin`** (`user.controller.js` 235-352):
  - Valida con Joi: email válido y password de mínimo 6 caracteres.
  - Busca `user WHERE email=? AND status=1` y verifica con `verifyPassword(pass, hash, password_type||'md5')`.
  - Si `password_type='md5'` (usuario legado de la v1) responde `needsInitialSync: true`.
  - Emite un JWT HS256 `expiresIn: '60d'` con el usuario sanitizado; la respuesta excluye `password` y `password_type`.
  - Errores: 400 validación, 401 `Invalid email or password`, 403 `Account is disabled`, 500 (`BACKEND_ENDPOINTS_CERTIFICATION`).
- **`POST /api/user/signup`** (359-456):
  - El **cliente genera el `id` UUID** (offline-first).
  - Campos: `profileMedia` (objeto JSON con type jpeg/png y visibility `private`), `language` `en|es`, `timezone` por defecto `UTC`.
  - 409 si el email ya existe; envía un correo de bienvenida sin bloquear la respuesta; responde 201 con token.
  - La respuesta **no trae `needsInitialSync`**: el cliente lo fija en `true`.
- **Flujo de login en la app** (`API_VERIFICATION_PROTOCOL`):
  1. `SignInProvider` → `AuthRepository.signIn` → `ApiDataBase.signIn`.
  2. Se guarda el token (`setToken`) y el usuario en SQLite (`insertUser`).
  3. Se revisa si ya hay caballos locales y se navega a `/initialsync` o a `/chronometer`.
- **Claves de FlutterSecureStorage**: `wa_idUser`, `wa_token`, `wa_refreshToken`, `wa_biometric_email`, `wa_biometric_password`, `wa_biometric_enabled`, `wa_isonboarding`.
- **Interceptor de autenticación** (`api_database_service.dart` 162-204, versión final del 4-nov):
  - Ante un 401/403 borra `wa_idUser`, `wa_token` y `wa_refreshToken`.
  - **No los borra** si el endpoint es un PULL de sincronización: `/fetchallnotifications`, `/api/workout/?`, `/api/migration/migrate`.
  - No navega: ModuleController detecta `isLoggedIn=false` y muestra SignInPage.
- **SyncService `_performSync()`** (`sync_service.dart` 265-308):
  - Corre cada 5 minutos y sale de inmediato si no hay `wa_token`/`wa_idUser`.
  - Orden: `_cleanupInvalidWorkoutIds` → PUSH de `getPendingSyncItems` → PULL de notificaciones → PULL de caballos (vía `/api/migration/migrate`) → PULL de workouts.
- **`_handleAppResume()`** en `modulecontroller.dart` 91-98: hoy solo escribe en el log. El auto-login se eliminó.
- **Biometría**:
  - `LocalAuthService.areBiometricsAvailable()` revisa `isDeviceSupported` → `canCheckBiometrics` → `getAvailableBiometrics`. En iOS hay un atajo: si `canCheck` es verdadero y la lista viene vacía, devuelve `true` (`local_auth_service.dart` 115-126).
  - Credenciales: al hacer login, si `_rememberMe && _hasBiometrics` se guardan email, **password** y `enabled=true`; si `!_rememberMe` se borran. Persisten después del logout (`user_provider.dart` 386-399).
  - `_handleBiometricSignIn` (`signin_page.dart` 96-125) ahora revisa `needsInitialSync` igual que el login manual.
  - El toggle biométrico está en ProfilePage (`ProfileProvider.initialize` → `UserProvider.checkBiometricsAvailability`).
- **Eliminación de cuenta**:
  - Cliente: `DELETE .../me` y luego `_clearAllLocalData()` (`user_provider.dart` 358-458), que borra **registros** por usuario en 10 tablas, de hijos a padres: `sync_queue` (completa), `notification_local`, `art_gallery_votes` (`userId`), `workoutstream_local`, `workouttime_local` (`idWorkout IN`), `userhorseworkout_local`, `workout_local` (`createdBy`), `userhorse_local`, `horse_local` (`createdBy`) y `user_local`. Después hace logout.
  - Backend: borra `horse` y `workout` creados por el usuario `AND NOT EXISTS` otro usuario en `userhorse` / `userhorseworkout` (`user.controller.js` 945-954).

### Caballos
- **`GET /api/horse/`** (`horse.controller.js` 214-395):
  - Joi: `idUser`, `idHorse`, `searchKey`, `breed`, `minAge`/`maxAge`, `pageNumber` (1), `pageSize` (20, máximo 100) y `favoritesOnly`.
  - Devuelve `data[]` + `pagination`.
  - Campos calculados:
    - `age` (`TIMESTAMPDIFF`) y `totalUsers`.
    - `totalUsersBlocked`: cuántos usuarios tienen accessType `Blocked`/`Suspended`.
    - `isCalendar`: cuenta de workouts agendados para **hoy**.
    - `totalWorkouts`: según los permisos del usuario.
    - `idUserHorse`, `customColor`, `accessType`, `isNew`, `isFavorite`, `accessDate`.
  - Orden: `isFavorite DESC, isNew DESC, uh.registerDate DESC`. Si no hay caballos responde 404 y el cliente muestra un estado vacío.
  - El protocolo menciona también `GET /api/horse/gethorses` y `POST /api/horse/sethorse` (nombres anteriores).
- **Compartir caballo** (`horse.routes.js:41`, sin `checkauth`; `getSharedHorse` en `horse.controller.js` 1113-1330):
  - `isFromApp = !!req.user`.
  - Desde un navegador renderiza `horse_share.ejs` (en español: logo EquiTime, imagen S3, raza/género/color/nacimiento/sire/dam, CTA dorado `#DAA520`→`#FFC300`, botones de las tiendas) o `error.ejs`.
  - Desde la app inserta en `userhorse` (accessType, `isNew=1`, createdBy), actualiza `sharehorse.userShared` (lista CSV) y responde JSON con `sendResponseWithTokenCheck`.
  - Si `media.filename` no empieza por `http` se le antepone el prefijo de Spaces `https://eworkoutspace.sfo3.digitaloceanspaces.com/`.
- **Compartir workout** (`workout.routes.js:69`, sin auth):
  - Vista `workout_share.ejs` en **inglés**: imagen de la pista con el trazo (`shareworkout.surfaceUrl`, el elemento más importante), datos del workout, datos del caballo, tabla de laps (Furlong/Time/Speed) y "Shared by".
  - Flags de `shareworkout`: `sharePhoto`, `shareVideo`, `shareAudio`, `shareBasicI`, `shareMoreI`.
  - La lógica de respuesta doble en `getSharedWorkout` quedó al 30 % y el servidor se caía.
- **Universal Links (v1.8.6)**:
  - Handler `universalLinksCore()` (`utils.dart` 664-741), inicializado en `modulecontroller.dart` 75-98.
  - Patrones: `/share/workout/<id>`, `/email/<workoutId>` (workout agendado por correo, que crea una notificación programada) y `/share/horse/<id>`.
  - Llamadas: `workoutBloc.fecthWorkoutShare()` y `horseBloc.fecthHorseShare()`.
  - Configuración nativa: `Runner.entitlements` 7-10 y `AndroidManifest.xml` 102-110 (`autoVerify="true"`).

### Cronómetro, laps y AutoSave
- **Proveedor del cronómetro**: `stop()` solo detiene el reloj y el audio; `stopWithLap()` además agrega el lap final con `_addLapInternal()` (`chronometer_provider.dart` 228-252).
- **Guardado**: `_saveWorkout()` (`chronometer_page.dart` ~1926; en la versión del 26-oct, 2495-2850):
  1. Confirma si hay stream activo.
  2. Valida los datos.
  3. Llama a `stopWithLap()`.
  4. Toma `workoutTime = workoutTimeList.last.total`.
  5. Ejecuta `createWorkoutWithTimes()` / `updateWorkoutWithTimes()` en SQLite.
  6. Sube la media a S3 en segundo plano.
  7. Encola en `sync_queue`.
  8. Navega al carrusel.
  - El sync envía el workout y sus laps en un solo POST (`sync_service.dart` 444-493).
- **Gestos**:
  - AutoSave ON: swipe UP = detener con lap final + guardar; swipe DOWN bloqueado.
  - AutoSave OFF: swipe UP = detener con lap final; swipe DOWN = guardar (con el cronómetro detenido).
  - En pantalla completa de video: swipe UP también detiene la grabación (`chronometer_camera_preview.dart`).
  - El flag `_isSavingWorkout` se activa antes de `setState` para evitar guardados dobles.
- **Botones de volumen**:
  - UP: inicia el workout o agrega un lap.
  - DOWN con AutoSave ON: detiene, agrega el último lap y guarda.
  - DOWN con AutoSave OFF: la 1.ª presión detiene + lap; la 2.ª guarda.
  - Plugin `volume_listener` 0.1.0, callback `_volumeButtonCallback()`.
  - En Android requiere `onKeyDown` en MainActivity (`KEYCODE_VOLUME_UP` 24 / `DOWN` 25 → `eventSink?.success("up"/"down")`).
- **v1**: se detenía sola cuando `startIn + laps >= 8` y guardaba 5 s después si `isSaveOnStop` (`CAMERA_IMPLEMENTATION_ANALYSIS_V1`).
- **Carga de un workout agendado**: `_loadScheduledWorkout()` (`chronometer_page.dart` 390-406) precarga comentarios, caballo, colores y, desde el 20-nov, la distancia → `getStartIn()` → `provider.setStartIn()`.

### Streaming (GO LIVE)
- El workout ordinario y el stream son **procesos separados que corren juntos**.
- Endpoints:
  - `POST /api/workout/stream/start`
  - `PUT /api/workout/stream/:id/update` (media con merge APPEND en `workout_stream.controller.js` 654-677)
  - `GET /api/workout/stream/:id/status`
  - `POST /api/workout/stream/stop`
- Tablas temporales `workoutstream` y `workouttimestream`. Al guardar se copian a `workout`/`workouttime` y se borra el stream.
- Emisor (`_handleGoLive`):
  - Exige caballo; manda `startPoint = elapsedMillis` y luego `_sendInitialDataToStream`.
  - `addLap` llama a `streamProvider.addLapToStream(lapId, furlong=_startIn+_lapCounter, time, total)`.
- `getStreamStatus` (arreglado el 26-oct, restart PM2 #23):
  - Consulta `workoutstream` con LEFT JOIN `horse` (horseName/Sire/Dame/Color/Breed/Media) y `user` (`createdByName`).
  - Ordena los laps con `ORDER BY CAST(lap AS UNSIGNED)`.
  - Respuesta **plana**: `data.media`, `data.laps`, `usersOnline = guestsOnline`.
- Espectador:
  - Consulta (polling) cada 2 s.
  - Merge de media en el cliente deduplicando por `filename` y conservando la media existente si el nuevo dato viene vacío (`chronometer_stream_provider.dart` 315-337).
  - Polling final cuando `status=3, isStoped=1`.

### Calendario y notificaciones
- **`CalendarAddEvent`**:
  - Carga los caballos con `getHorses(userId, pageSize: 1000)`.
  - Usa `ValueKey(_selectedHorseItem?.id)` para forzar la reconstrucción del dropdown.
  - Distancias: `'01 Furlongs'`…`'08 Furlongs'`, `'Gate A'`, `'Gate B'`; por defecto `'05 Furlongs'`.
- **Al agendar**:
  - (a) Recordatorio del sistema operativo con `LocalNotificationService.showScheduledNotification`.
  - (b) Registro en `notification_local` con `typeElement: 'schedule_workout'`, `idWorkout`, `idHorse`, `date`, `status 0`. **No pasa por `sync_queue`**; los textos están fijos en inglés.
- **CalendarPage**:
  - `WidgetsBindingObserver`; al volver a la app: `SyncService().syncNow()` (PUSH) → `_pullLatestData()` (PULL) → `provider.refreshWorkouts()`.
  - El log mostró 873 workouts locales; el PULL descarga solo los 100 más recientes.
- **FCM** (`push-notification.service.js` 80-127):
  - `notification` + `data` (`clickAction: FLUTTER_NOTIFICATION_CLICK`).
  - `android`: priority high, `channelId: 'workout_notifications'`.
  - `apns`: alert, `sound: default`, `badge: 1`, `mutable-content`, `category: WORKOUT_NOTIFICATION`, `content-available`, `apns-priority: 10`, `apns-push-type: alert`.
  - Tokens en `usertoken` con `tokenType='fcm'`.
  - Mensajes: "🗓️ Workout Scheduled" y "🏇 Workout Completed", enviados a los demás usuarios del caballo.
- **Notificaciones en la v2.0**: `NotificationType` {`newWorkout`, `streamWorkout`, `scheduleWorkout`, `upgradeApp`, `general`}. `upgrade_app` existe pero solo como marcador, sin acción.

### Cámara y media
- **`CameraProvider`**:
  - `initializeCamera()` con try/catch de `CameraException`, cámara trasera, `ResolutionPreset.high` desde el 28-oct, `enableAudio:false`, JPEG, zoom limitado a 5x.
  - `checkAllPermissions()` se llama **antes** de inicializar.
- **`CameraRepository`**: `savePhoto` / `saveVideo` en ApplicationDocuments con el nombre `{uuid}_{epochms}`, y `scheduleBackgroundUpload` → `sync_queue` (`entityType 'workout_media'`).
- **UI**:
  - `cmp_camera_preview` a pantalla completa (no modal), `cmp_zoom_control` (AnimatedToggleSwitch) y `cmp_recording_controls` (STOP + temporizador MM:SS).
  - Botón de cámara con badges.
  - En landscape con video se ocultan AppBar, Drawer y footer, y el sistema queda inmersivo.
- **Grabación de video**: screen recording con `ed_screen_recorder` 0.0.13 (paquete **local** en `packages/`), que captura la UI con los laps encima del video.
- **Media en la v2**: campo JSON `media[]` con `type`, `filename`, `uploadedAt`, `uploadedBy`, `visibility` (`public` foto/video, `team` audio, `additional`, `private` perfil), `description`, `syncStatus` (0 pendiente / 1 subido), `localFilePath` e `isDuringWorkout`.
- **Visor de fotos**: `cmp_photoview.dart` tiene una barra Reset/Download/Share/Info.

### Aviso de nueva versión
- v1.8.6: `app_version_update ^4.0.1`, `_verifyAppVersion()` en el `initState` del cronómetro (appleId `6444242846`, playStoreId `com.stelliscorp.eworkout`), con textos i18n `versionUpdateTitle` / `versionUpdateMessage`.
- v2.0: no existe.

### Migración v1→v2 (`migrate_standalone.mjs`, ~670 líneas)
- Volumen: 579 users, 460 horses, 519 userhorse, 2 970 workouts, 15 189 workouttime, 3 984 userhorseworkout y 1 361 notification. Total 24 862 registros, más 2 placeholders.
- Transformaciones:
  - `photoUrl` → `profileMedia` / `media` JSON.
  - `workout.photo + video + workoutcomment.commentsUrl` → `media` (audio con `visibility team`, `isDuringWorkout true`).
  - `gender` → ENUM (`stallion`, `mare`, `gelding`, `colt`, `filly`; un valor inválido queda en `gelding`).
  - `userhorse.permissions` JSON → columnas.
  - `'Lapso nº'` → `'Lap nº'`.
- Usa placeholders user/horse `00000000-…`.
- Desactiva y recrea los triggers `tr_workouttime_calculate_speed` / `_update_speed`.
- Es idempotente: limpia la BD v2 al empezar e inserta con `ON DUPLICATE KEY`.
- Conserva el password con `password_type` (md5/bcrypt).

## Reglas de negocio y del dominio
- **Accesos** (`userhorse.accessType`):
  - Valores: `Owner`, `Trainer`, `Jockey`, `Guest`, `Blocked`, `Suspended`.
  - **Owner/Trainer ven TODOS los workouts del caballo.**
  - Guest/Jockey ven solo los workouts donde aparecen en `userhorseworkout` (`idUser`, `idWorkout`, `idHorse`).
  - Un usuario solo ve los caballos que tiene en `userhorse` con `h.status=1`.
  - Distribución migrada: 453 Owner, 41 Trainer, 18 Guest.
- **Por usuario y caballo**: `customColor`, `isFavorite`, `isNew` (1 al recibir un caballo compartido).
- **Compartir**: un enlace con UUID `ref`.
  - Caballo: quien abre el enlace desde la app queda registrado en `userhorse` con el `accessType` del share.
  - Workout: `shareworkout` con permisos por tipo de media y por nivel de información.
- **Lapso** = 200 m = 1 furlong. El nombre del lap tiene el formato `"Lap nº 01"`; su número se extrae con `CAST(substr(lap,-2))`. El tiempo es `HH:MM:SS.CC` (centésimas).
- **`startIn` / distancia** (`app_utilities.dart` 911-925): `getStartIn()` devuelve `[startIn, totalLaps]`.

  | Distancia | startIn | totalLaps |
  |---|---|---|
  | 01 Furlongs | 4 | 1 |
  | 02 Furlongs | 3 | 2 |
  | 03 Furlongs | 2 | 3 |
  | 04 Furlongs | 1 | 4 |
  | 05 Furlongs (por defecto) | 0 | 5 |
  | 02 Furlongs Plus | 5 | 2 |
  | 06 Furlongs | -1 | 6 |
  | Gate A | -2 | 2 |
  | Gate B | -3 | 2 |

  El rango de `startIn` va de -3 a 5, y en la v1 el límite era `startIn + laps >= 8`.
- **Best Times** (Luis, 6-oct-2025):
  - **First** 200/400: Lap 1 / Lap 2.
  - **Last** 200/400: el último lap / los 2 últimos laps antes del finish oficial.
  - **Plus** 200/400: el 1.º / los 2 primeros laps después del finish.
  - El finish oficial sale de `w.distance`: `'nF'` → n, `'nmts'` → n/200, `Gate A/B` → 6 (6F = 1200 m).
  - La tabla "by distance" excluye `Gate%`; First, Last y Plus sí incluyen Gate.
- **Superficie**: el campo `surface` existe en el workout; `surfaceUrl` es la imagen de la pista con el trazo del recorrido.
- **Workout agendado**: `isCalendar=1` y fecha futura; al ejecutarse se actualiza con `updateWorkoutWithTimes`. El calendario muestra ejecutados (`isCalendar=0`) y agendados.
- **Datos locales frente a servidor**:
  - Al eliminar la cuenta, el SQLite local borra **todos** los registros del usuario, porque el equipo es de un solo usuario.
  - El backend conserva lo compartido.
- **Media**: siempre se guarda primero en local y se sube en segundo plano (`sync_queue`); el video va sin compresión por decisión de Luis.

## Decisiones de Luis
- **6-oct-2025** (`BEST_TIMES_EXPLANATION`, autor Luis): definiciones de First, Last y Plus, y que Gate queda excluido de la tabla por distancia.
- **10-oct-2025** (`CAMERA_IMPLEMENTATION_STATUS`): **rechazó la cámara en modal**. Cita: «debe ser como está en la versión de eauction, toco la cámara y se debe colocar full display». Pidió pantalla completa y UI condicional con if/else.
- **11-oct-2025** (`CAMERA_IMPLEMENTATION_PLAN_V2`):
  - Video «sin compresión, siempre mejor calidad»; soporte completo de landscape y portrait.
  - Modo mixto: video + nota de voz como 2 archivos separados.
  - Regla de trabajo: **nunca ejecutar `flutter run`, reiniciar, desinstalar ni cerrar la app; eso lo hace solo él**.
  - Todos los mensajes al usuario van por `CmpScaffoldMessenger`.
- **26-oct-2025** (`BROADCASTER_FLOWS_CERTIFICATION`): «el workout ordinario y el workout stream son procesos separados, independientes, que se ejecutan juntos».
- **28-oct-2025** (`CAMERA_CRASH_FIX`): no tocar `ed_screen_recorder`.
- **29-oct-2025** (`API_HORSE_SHARE`): compartir caballos con personas sin la app mediante una página HTML con invitación a descargarla.
- **5-nov-2025** (`ACCOUNT_DELETION`): al eliminar la cuenta se borran **registros**, no tablas. Cita: «Como es local, debería ser la opción A, ya que a nivel de Droplet se encargará la API de hacerlo para los caballos y trabajos compartidos».
- **23-nov-2025**: aprobó la MainActivity híbrida para los botones de volumen.
- **2026-08-10** (`API36_EDGE_TO_EDGE_AUDIT`): confirmó en un iPhone físico el arreglo de `cmp_photoview` («se ve prácticamente igual a la de Android»).
- **Pedidos de Luis que originaron los arreglos**:
  - Caballo preseleccionado al agendar desde HorseList (18-oct).
  - Tarjetas del calendario desactualizadas (22-oct).
  - Volumen sin respuesta en Android (23-nov).

## Defectos encontrados, causa y cómo se resolvieron
| Fecha | Defecto | Causa | Solución |
|---|---|---|---|
| 13-oct | `workoutTime` = primer lap con AutoSave | `stop()` no agrega el lap final | `await provider.stopWithLap()` |
| 15-oct | El workout agendado no aparece en Notificaciones | Solo se programaba la notificación del sistema operativo | `_saveNotificationToDatabase()` → `notification_local` |
| 18-oct | Push en iOS sin título, sonido ni badge | Faltaba el bloque `apns` | Payload `apns` + `android` |
| 18-oct | Toggle biométrico ausente en iOS | No se llamaba a `isDeviceSupported`; `getAvailableBiometrics` viene vacío hasta la 1.ª autenticación | Revisión en 3 pasos + atajo para iOS |
| 18-oct | Caballo no preseleccionado | `getHorses` sin `pageSize` traía solo 20; el caballo estaba en la página 2 | `pageSize:1000` + `ValueKey` |
| 19-oct | Overlay pegado en pantalla completa | Un `return` antes del `try` dejaba `_isSavingWorkout` activo | Se limpian ambos flags |
| 22-oct | Calendario desactualizado | Sin refresco al volver a la app ni PUSH previo | Observer + `syncNow` + pull + refresh |
| 26-oct | La media no llega al espectador; respuesta anidada | Se consultaba `workout` en vez de `workoutstream` | Query con JOINs y respuesta plana |
| 26-oct | Laps en orden "1,10,2" | Orden alfabético | `CAST(lap AS UNSIGNED)` |
| 26-oct | `streamId` vacío al detener → 400 (crítico) | `_activeStream` se pierde o reinicia | **Sin cerrar en el doc** (solo se agregaron logs) |
| 26-oct | El emisor hace polling de `status` (404) | No se distingue emisor de espectador | Propuesto `_isBroadcaster` |
| 26-oct | El diálogo de stream aparece sin GO LIVE | No había `wasEverActivated` | Propuesto |
| 26-oct | Último lap perdido en el espectador | El polling paraba al recibir `isStopped` | Propuesto: seguir 10 s más; luego "final polling" con `status=3` |
| 26-oct | `startPoint` no se envía; el ícono del caballo no cambia; la media no se ve en vivo | El emisor no llamaba a `updateStreamData`; TimerClock no recibía `isRunning` | Propuestos; la media se resolvió el 27-oct con merge APPEND y dedupe |
| 28-oct | Caída de la cámara en iPhone 15/17 Pro | `camera` 0.10.x + `ResolutionPreset.max` (sensor de 48 MP); `availableCameras` sin try; permisos revisados después de inicializar | `camera` 0.11.2+1, `.high`, try/catch, permisos antes; se quitó el override de `camera_android_camerax` |
| 29-oct | El share de caballo da 401 en el navegador | `checkauth` en la ruta | Endpoint público con respuesta doble |
| 3-nov | Logout aleatorio y biometría sin funcionar | Sin interceptor 401; credenciales biométricas nunca escritas; `needsInitialSync` ignorado | Interceptor, guardado de credenciales, navegación correcta; además **auto-login al volver** |
| 4-nov | Ciclo de Face ID cada 30-40 s | El auto-login al volver dejaba un estado inconsistente («User not found in local database») | Auto-login eliminado |
| 4-nov | Token borrado por el sync sin sesión | El interceptor borraba ante cualquier 401 y el sync corría sin token | Excepción para los PULL + guarda de token en el sync |
| 4-nov | Biometría falla en Android | `FlutterActivity` sin FragmentManager | `FlutterFragmentActivity` |
| 5-nov | Login 401 después de signup | `hashPassword()` sin userId devolvía MD5 pero el INSERT marcaba `bcrypt` | `bcrypt.hash(pass, 12)` directo (PM2 #10) |
| 5-nov | `no such table: calendarworkout_local` (riesgo de privacidad) | Tabla inexistente; se borraban tablas sin WHERE | Reescritura con WHERE |
| 5-nov | Workouts huérfanos al eliminar la cuenta | Faltaba `NOT EXISTS` para `workout` | Agregado (PM2 #11) |
| 20-nov | El agendado no posiciona el caballo (Gate A quedaba en 5F) | El calendario guardaba `'5F'`; el cronómetro no leía la distancia | Formato `'05 Furlongs'` + `setStartIn` |
| 23-nov | Volumen sin respuesta en Android | `volume_listener` exige `FlutterActivity`, incompatible con `local_auth` | `onKeyDown` en la MainActivity con `FlutterFragmentActivity` |
| 2026-08-10 | Controles de photoview bajo la barra de gestos o el home indicator | `Positioned(bottom: 20)` fijo | `20 + MediaQuery.padding.bottom` (la barra de gestos medida es de 44,8 dp) |

## Pendientes y deuda que quedaron abiertos
- **Streaming**: el bug del `streamId` vacío, el polling del emisor y `wasEverActivated` quedaron solo propuestos. `BACKUP_SUMMARY` advierte que no se toque el merge de media («tomó 5 días depurarlo»).
- **Share de workout**: respuesta doble sin terminar (el servidor se caía con template literals).
- **Share de caballo**: la prueba desde la app quedó pendiente; faltan las etiquetas Open Graph.
- **Universal Links**: `assetlinks.json` no verificado en el servidor (los App Links de Android podrían no funcionar); faltaba migrar de BLoC a Provider.
- **Aviso de nueva versión**: sin implementar en la v2.0; el handler de `upgradeApp` es un marcador.
- **Validación al guardar en el cronómetro**: se guardaron workouts con `workoutType`/`surface` vacíos y `workoutTime 00:00:00.00`. Se recomendó exigir `workoutType`, `surface` y `distance`.
- **Workouts agendados viejos** con `'5F'`: caen en el valor por defecto `[0,5]`. No hubo migración de datos; la recomendación fue volver a agendarlos.
- **Textos sin i18n**: la notificación «Workout Scheduled» tiene el texto fijo.
- **Eliminación de cuenta**, sugerencias: confirmar el password, borrado suave con 30 días de gracia, métricas.
- **`ed_screen_recorder` 0.0.13** sin actualizar desde oct-2023 (riesgo medio). `permission_handler` tiene un bug en iOS 17 (reporta `denied` con permisos concedidos).
- **Pruebas pendientes en dispositivo**: volumen y biometría en Android tras recompilar; cámara en iPhone 15/17; biometría en iOS.
- **API 36**: el modo video a pantalla completa del cronómetro y la grabación de pantalla quedaron para la prueba empírica de la Fase 3 (P3.9). El flag `windowOptOutEdgeToEdgeEnforcement=true` (agregado el 29-dic-2025) deja de tener efecto en API 36.
- **Seguridad del backend**: rate limiting, verificación de email, pruebas automatizadas y logs de errores 500 (recomendaciones del 15-oct).
- **Caso borde de biometría**: si se registra la biometría a mitad de sesión, no se detecta hasta reiniciar la app.

## Para la 2.5: conservar / mejorar / no repetir
**Conservar**
- El ID UUID lo genera el cliente (offline-first ya probado en signup) y cada registro se guarda local primero.
- Media JSON con `syncStatus` y `localFilePath` por archivo.
- `sync_queue` con reintentos.
- Borrado local completo por usuario (un usuario por equipo) frente a la lógica de "compartidos" en el servidor, aplicada con el mismo patrón `NOT EXISTS` a **todas** las entidades.
- `stopWithLap` como única forma de detener antes de guardar; flags anti-doble guardado.
- Semántica de gestos y volumen con AutoSave ON/OFF; `getStartIn` en un solo formato canónico de distancia.
- Respuesta doble HTML/JSON para los enlaces compartidos y la imagen `surfaceUrl`.
- FCM con bloques `apns` y `android`.
- `isDeviceSupported` + el atajo de iOS en la biometría.
- MainActivity `FlutterFragmentActivity` + `onKeyDown`.
- `ResolutionPreset.high` y permisos antes de inicializar la cámara.
- Inset inferior en los `Positioned`; no poner `SafeArea` en las pantallas centradas.

**Mejorar**
- **Sesión y aparatos**:
  - JWT de 60 días con renovación a los 46 días; el 401 solo debe cerrar la sesión después de intentar renovar.
  - En una app local-primero, perder el token **no debe borrar ni ocultar los datos locales**: la app sigue funcionando sin conexión y el sync espera.
  - Sustituir la lista fija de endpoints exceptuados del interceptor por un flag por petición (`isBackgroundSync`).
- **Biometría**: no guardar el **password** en el almacenamiento seguro (`wa_biometric_password`). Usar la biometría para desbloquear un token o refresh token local. Nada de auto-login al volver a la app.
- **Sincronización**:
  - El sync al volver a la app necesita un debounce real.
  - El PULL de workouts trae solo 100 de 873: diseñar un PULL incremental por `updatedAt` y una recuperación completa al cambiar de teléfono (el objetivo de la nube en la 2.5).
- **Permisos**: Owner/Trainer ven todo y Guest/Jockey solo lo que está en `userhorseworkout`. La regla de borrado de workouts mira solo `userhorseworkout`, no a los Owner/Trainer del caballo; hay que revisar que no se borren workouts que siguen visibles para otros.
- **Notificaciones**: unificar la notificación local de agendado con la push del servidor (hoy la local no se sincroniza y se pierde al cambiar de teléfono); i18n; implementar `upgradeApp` y el aviso de versión.
- **Streaming**: un solo dueño del estado `_activeStream`; el emisor no hace polling; enviar `startPoint`, `isRunning` y media en vivo; nombre de campo consistente (`isStoped` frente a `isStopped`).
- **Validaciones al guardar**: exigir `workoutType`, `surface` y `distance` (excepto en workouts agendados a futuro, que en la 2.5 son los únicos que pueden no tener lapsos).

**No repetir**
- Funciones con comportamiento ambiguo (`hashPassword` sin userId → MD5).
- Borrar tablas en vez de registros.
- Formatos de distancia distintos entre pantallas.
- Paginar los dropdowns sin `pageSize`.
- Credenciales en los docs.
- Editar el Droplet sin diff ni backup.
- Interceptores que borran la sesión por fallas en segundo plano.
- Auto-login con biometría en bucle.

## Contradicciones entre documentos
- **Duración del token**: `AUTH_BIOMETRIC_COMPLETE_FIX` (3-nov) asume que expira en «1 hora». `BACKEND_ENDPOINTS_CERTIFICATION` (15-oct) y `AUTO_LOGIN_REMOVAL` (4-nov) dicen **60 días** (con auto-refresh a los 46). Vale lo del 4-nov.
- **Auto-login biométrico al volver a la app**: lo añade el 3-nov y lo elimina el 4-nov. `BIOMETRIC_ANDROID_FIX` (también del 4-nov) todavía lista una «Test 3: auto-login on resume»: es un dato viejo.
- **Clase base de MainActivity**: el 4-nov pasa a `FlutterFragmentActivity` y el 23-nov agrega `onKeyDown`. Vale el 23-nov.
- **Hash en signup**: la certificación del 15-oct da por hecho que es bcrypt (`hashPassword`); el 5-nov demuestra que producía MD5.
- **Cámara**:
  - STATUS (10-oct) y PLAN (11-oct) usan `camera ^0.10.5+5` con `ResolutionPreset.max`. CRASH_FIX (28-oct) cambia a 0.11.2+1 con `.high`. Vale el 28-oct.
  - El PLAN (11-oct) propone un modal `_showCameraOptions` (bottom sheet), pero STATUS (10-oct) registra que Luis **rechazó** el modal y pidió pantalla completa.
  - Colores de los badges: verde/azul/rojo (eAuction y PLAN) frente a azul/morado/verde (implementación de la v2 según COMPARISON).
  - Compresión: el análisis v1 la llama «CRÍTICA»; el PLAN la elimina por decisión de Luis (más reciente).
- **Gate A/B**: en `BEST_TIMES` (6-oct) Gate A/B = 6F = 1 200 m con el finish en el lap 6. En `getStartIn` (20-nov) Gate A = `[-2, 2]` y Gate B = `[-3, 2]`, con totalLaps 2. Las semánticas no cuadran y hay que aclararlas con Luis.
- **Formato de distancia**: `BEST_TIMES` usa `'3F'` / `'600mts'`; el calendario usó `'5F'` y desde el 20-nov `'05 Furlongs'`.
- **Precisión del tiempo de lap**: la migración trunca a `'00:00:01'` (sin centésimas, «por compatibilidad con triggers»). `BEST_TIMES` y los logs de la app usan `HH:MM:SS.CC`.
- **Tiendas y dominios**:
  - Las páginas de share usan iOS `id6478838302` (URL «equitime-auction») y Android `com.stelliscorp.echronometer`. `APP_VERSION_UPDATE` usa iOS `6444242846` y Android `com.stelliscorp.eworkout`.
  - Universal Links: iOS `api.eworkout.stelliscorp.com` frente a Android `api.eworkout.stalliscorp.com` (probable error tipográfico), mientras que el API real está en `api.echronometer.gelfensteinfarm.com`.
  - Idioma de las vistas compartidas: la de caballo en español, la de workout en inglés.
- **Endpoints de caballos**: el protocolo cita `/api/horse/gethorses` y `/sethorse`; la certificación del 15-oct cita `GET /api/horse/`. El sync de caballos usa `/api/migration/migrate`.
- **Sincronización de notificaciones**: `CALENDAR_NOTIFICATION_FIX` dice que la notificación de agendado «persiste aunque se desinstale y se sincroniza con MySQL» y, a la vez, que **no** entra a `sync_queue` y es solo local. Es una contradicción interna; lo segundo es lo que describe el código.
- **Debounce del sync**: `CALENDAR_DATA_SYNC_FIX` dice que «SyncService ya tiene debouncing (5 min)», pero `_refreshOnReturn` llama a `syncNow()` directamente en cada regreso a la app.
- **Ubicación del backup del API**: `BACKUP_SUMMARY` da como estable la versión `backup_LAPS_20251026_213430` (PM2 #13), mientras que `BACKEND_GETSTREAM_FIX` registra PM2 #23 el mismo 26-oct. Hay contadores de PM2 inconsistentes (se reiniciaron o hubo rollback del 27-oct).

Nota de seguridad: `API_VERIFICATION_PROTOCOL.md` (contraseña sudo del Droplet y contraseña de un usuario real) y `CERTIFICACION_SCRIPT_PRODUCCION.md` (contraseña root de MySQL y hash MD5 de la contraseña de un usuario) contienen credenciales en claro: [credencial omitida]. Varios documentos traen además correos personales y la IP del Droplet: [omitidos].
