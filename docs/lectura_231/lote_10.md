# Lectura 2.3.1 — lote 10: tokens de push, registro, historial de versiones, video, botones de volumen, clima, coherencia de workouts, compartir (deep link, captura y tabla), campos que faltaban al sincronizar

## Archivos leídos completos

Leí completos los 28 archivos del lote y las 2 imágenes:

1. `USERTOKEN_MIGRATION_STRATEGY.md` (17-oct-2025). Diseño aprobado para migrar la tabla `usertoken` a UUID PK + `tokenType` (`device`/`fcm`).
2. `USER_REGISTRATION_CERTIFICATION_2025_11_04.md` (04-nov-2025, v2.0.1). Certifica el flujo de `POST /api/user/signup` y el correo de bienvenida.
3. `USER_REGISTRATION_DATABASE_REPORT_2025_11_04.md` (04-nov-2025). Consultas a la BD de producción sobre los últimos registros y la prueba del SMTP. **Trae una credencial en claro (la contraseña de aplicación SMTP), la IP del droplet y correos e IDs de usuarios reales.** Aquí todo eso queda como [credencial omitida].
4. `VERSION_HISTORY.md` (03-nov-2025). Historial: 1.x con RxDart, 2.0.0 (oct-2025, local primero con SQLite) y 2.0.1 (arreglos de autenticación y biometría).
5. `VIDEO_UPLOAD_FIX_2025_10_29.md` (madrugada del 29-oct). Fix bloqueante: se esperan 13 s a que termine el video. También arregla las fotos duplicadas.
6. `VIDEO_UPLOAD_ISOLATE_SOLUTION_2025_10_29.md` (29-oct). Intento con Isolate, descartado porque desde un Isolate no se pueden llamar los plugins. Se queda la solución "hybrid", que lanza el procesamiento sin esperarlo.
7. `VIDEO_UPLOAD_SOLUTION_FINAL_2025_10_29.md` (29-oct). La solución propuesta: el path del video entra en la lista al empezar a grabar, y al detener no se bloquea. Queda "por implementar mañana".
8. `VOLUME_BUTTONS_COMPLETE_IMPLEMENTATION_2025_11_20.md` (20-nov). Los gestos funcionan ya en toda la pantalla completa, y Volume DOWN usa `stopWithLap()`.
9. `VOLUME_BUTTONS_FIX_CERTIFICATION_2025_11_23.md` (23-nov). Certifica el contador estático `_activeWidgetCount` (iPhone 17 Pro, iOS 26).
10. `VOLUME_BUTTONS_IPHONE17_PRO_RESEARCH_2025_11_21.md` (21-nov). Investigación sobre iOS 26. Recomendaba `volume_button_override` y botones de respaldo en pantalla.
11. `VOLUME_BUTTONS_KEEPALIVE_IMPLEMENTATION_2025_11_24.md` (24-nov). Keepalive cada 60 s, reinicio preventivo a los 5 min sin eventos, reinicio al volver de segundo plano y logs con timestamp. Aprobado por Luis.
12. `VOLUME_BUTTONS_PACKAGE_COMPARISON_2025_11_21.md` (21-nov). Rechaza `volume_button_override` y recomienda `volume_listener`.
13. `VOLUME_BUTTON_OVERRIDE_IMPLEMENTATION_2025_11_21.md` (21-nov). Migración a `volume_button_override` con la API deducida de los mensajes de error. Quedó superada ese mismo día.
14. `VOLUME_DEBOUNCE_FIX_2025_11_22.md` (22-nov, 11:41). La ventana de ignorar se abre ahora antes del handler, para no contar dos veces press y release.
15. `VOLUME_IGNORE_WINDOW_FIX_2025_11_22.md` (22-nov, 09:40). Ventana de 500 ms que ignora eventos mientras se restaura el volumen.
16. `VOLUME_IGNORE_WINDOW_SUCCESS_2025_11_22.md` (22-nov, 12:31). Certifica esa ventana con un workout real de 7 laps.
17. `VOLUME_LISTENER_DISPOSE_FIX_2025_11_22.md` (22-nov, 15:45). Revisa `mounted` antes de usar `context` en `_cleanupStreamingOnDispose()`.
18. `VOLUME_LISTENER_IMPLEMENTATION_2025_11_21.md` (21-nov). Migración a `volume_listener ^0.1.0` + `flutter_volume_controller ^1.3.4`, control de alcance por ruta y ciclo de vida, y ajuste del volumen en los extremos.
19. `VOLUME_LISTENER_REMOVE_READD_FIX_2025_11_21.md` (21-nov, 23:30). Quitar el listener, restaurar el volumen y volver a ponerlo. Falló.
20. `VOLUME_PARALLEL_INIT_FIX_2025_11_22.md` (22-nov). Flag `_isInitializingVolumeButtons` para que no corran 5-6 inicializaciones en paralelo.
21. `equitime-volume-buttons-plan.md` (19-nov, autor "Luis - ALISOTEC"). Plan original del dueño para controlar el workout con los botones de volumen.
22. `WEATHER_IMPLEMENTATION_COMPLETE.md` (15-oct). Clima automático al iniciar el workout (geolocator + OpenWeatherMap). **Trae la API key de OpenWeatherMap en claro** ([credencial omitida]).
23. `WORKOUT_COHERENCE_ANALYSIS.md` (13-oct). La lógica de laps se centraliza en `WorkoutRepository`.
24. `WORKOUT_SHARE_DEEPLINK_FIX_2025_11_28.md` (28-nov). Fix en el backend de `GET /api/workout/share`, que devolvía HTML a la app en lugar de JSON.
25. `WORKOUT_SHARE_SCREENSHOT_FIX_2025_11_25.md` (25-nov). Captura de la pista con el trazo del recorrido desde Carousel, Calendar y HorseWorkouts, más el fix de un GlobalKey duplicado.
26. `WORKOUT_SHARE_SCREENSHOT_SESSION_2025_10_29.md` (29-oct). Investigación: `captureFromWidget()` no da resultados fiables con `CustomPaint`.
27. `WORKOUT_SHARE_TABLE_ENHANCEMENTS_2025_11_19.md` (19-nov). Vista EJS del enlace compartido: Speed con "mph" y nueva columna Total Time.
28. `WORKOUT_SYNC_MISSING_FIELDS_2025_10_19.md` (19-oct). Al bajar workouts faltaban 6 campos en el mapeo y los laps no se actualizaban. También se arregla `getWorkoutImage()` en `fcm.service.js`.
29. Imagen `WhatsApp Image 2025-11-25 at 2.57.21 PM.jpeg` (25-nov, 14:57). Ver la descripción abajo.
30. Imagen `WhatsApp Image 2025-11-25 at 5.24.00 PM.jpeg` (25-nov, 17:24). Ver la descripción abajo.

### Qué muestran las imágenes

- **14:57 (horizontal, interfaz en español).** El cronómetro en pantalla completa con la cámara y un video grabándose (punto rojo, `00:00:04`). Arriba a la izquierda está el logo de Equitime. Abajo a la izquierda, la barra de zoom (1x a 6x). Abajo al centro, los controles: micrófono, streaming apagado, stop rojo y X. A la derecha, el chip "Clima no capturado", la pista ovalada con `00 : 00` y `0/0` y los marcadores (1/2~4F, 5/8~5F, Gate A, +400mts, +200mts, Finish, 1/8~1F, Gate B…), el recuadro "presione sobre la pista para seleccionar punto de partida", el botón (i) y "Presione o toque la pantalla para iniciar el e…". **Alguien marcó con un círculo verde la zona vacía entre los controles y el botón (i).** Lo más probable es que sea el reporte de que ahí no se podía tocar ni deslizar, o de que ahí falta un control; coincide con el problema de "gestos solo sobre el preview" del 20-nov. Es una inferencia: la imagen no lo dice.
- **17:24 (vertical, iPhone, interfaz en inglés).** La misma pantalla completa en vertical. Los controles van en una columna a la izquierda: cámara, micrófono silenciado, streaming apagado, grabar y cerrar. **La barra de zoom (1.5x … 6x) se monta sobre la barra de estado de iOS**: tapa la hora (5:23), la señal y la batería. Es un defecto visual que se ve a simple vista. La pista muestra "Weather not captured", "Press on track to select starting point" y "Press or tap the screen to start workout". Hay que notar que la disposición de los controles cambia entre horizontal (abajo al centro) y vertical (columna a la izquierda).

## Funciones y comportamiento de la app y del API

### Registro y autenticación (`USER_REGISTRATION_CERTIFICATION_2025_11_04.md`)
- Flujo en la app: `signup_page.dart` `_handleSignUp()` (l.78) → `UserProvider.signUp()` (`user_provider.dart` l.466-514) → `ApiDatabaseService.signUp()` (`api_database_service.dart` l.505-558) → `POST /api/user/signup`. El `id` viaja vacío y lo genera el servidor.
- En el backend, `singUp()` (así, con la errata; `user.controller.js` l.370-467) hace esto en orden: valida con Joi `userSchema` (email válido, password de 6 o más caracteres, `language` en `en|es` con default `en`, `timezone` con default `UTC`), comprueba que el email no exista (si existe, **409**), hashea con bcrypt, genera un UUID v4, hace `INSERT INTO user (... password_type='bcrypt', emailVerified=0, status=1)`, manda el correo de bienvenida sin esperarlo (un fallo no bloquea el alta) y firma un JWT con `expiresIn: '60d'`. Responde **201** `{success, message, token, user}`, con el usuario saneado (sin password).
- Detalle de la validación: el esquema Joi pide `id: Joi.string().uuid().required()`, pero la app manda `id: ''`. En los logs de PM2 casi todos los signups aparecen como **400** (`POST /api/user/signup 400`). El documento no ata esos 400 a la validación del `id`, pero es sospechoso.
- Correo de bienvenida: asunto "Welcome to Equitime Chronometer", HTML hecho por `contentMessage()` en `nodemailer.js`, remitente desde `EMAIL_USER` (con un valor de respaldo escrito en el código) y **BCC fijo con dos correos personales del equipo** [omitidos]. El transporter es Gmail SMTP por el puerto 465 con `rejectUnauthorized:false`, y el código fuente tiene la contraseña escrita como valor de respaldo de `EMAIL_PASS` [credencial omitida].
- Después del 201, la app guarda el token en SecureStorage, reintenta mandar el token FCM ("FCM Phase 3"), entra a `InitialSyncPage` (baja todo del servidor) y luego va a `/chronometer`.
- En la BD, todos los usuarios tienen `emailVerified = 0`, así que el correo nunca se verifica. Existe un usuario "Deleted User" con `status 0` (el patrón de borrado lógico). El usuario más antiguo es el administrador del sistema (2023-02-20).

### Tokens de dispositivo y FCM (`USERTOKEN_MIGRATION_STRATEGY.md`)
- La tabla `usertoken` actual no tiene PK, guarda `token varchar(255)`, no tiene `tokenType` ni UNIQUE. La FK a `user` tiene `ON DELETE CASCADE`.
- El diseño aprobado: `id varchar(36)` PK UUID, `token TEXT`, `tokenType ENUM('device','fcm') DEFAULT 'device'`, `UNIQUE (idUser, token(255), tokenType)`. Hay script con backup `usertoken_backup_20251017`, limpieza de duplicados (se queda el más reciente) y rollback.
- En el backend: `setUserToken()` busca por (idUser, token, 'device') y hace INSERT con UUID o UPDATE de `lastAccessDate`. El endpoint nuevo es `PUT /api/user/fcm-token` (`authenticateToken`, body `{fcmToken}`) → `updateFcmToken()`. `sendPushNotification()` filtra `tokenType='fcm'`.
- Se justifica el UUID porque 11 de las 14 tablas principales ya usan `varchar(36)`. Las excepciones con INT son `notification`, `galleryrating` y `help`.
- Lista de tablas del servidor que menciona: `user, horse, workout, workouttime, sharehorse, shareworkout, userhorse, userhorseworkout, workoutstream, workouttimestream, accesslog, notification, galleryrating, help, usertoken`.

### Arquitectura local de la 2.0 (`VERSION_HISTORY.md`)
- La 2.0.0 es local primero: SQLite es la única fuente de verdad, la interfaz se actualiza de forma optimista, la sincronización va en segundo plano con `sync_queue` y reintentos, y se pasó de RxDart a Provider. Esquema SQLite en su versión 3, con las tablas `user_local, horse_local, workout_local, workouttime_local, notification_local, sync_queue`. Funciones nuevas: clima, media, calendario, permisos de caballo, carousel con compartir, FCM en 3 fases y Universal Links.
- 2.0.1 (03-nov):
  - (1) Se cerraba la sesión sola porque no había interceptor de 401/403. Se agregó en `api_database_service.dart`.
  - (2) La biometría no funcionaba porque las credenciales nunca se escribían. Ahora se guardan con "Remember Me".
  - (3) Tras entrar con biometría la app se quedaba en el login porque faltaba revisar `needsInitialSync`.
  - (4) No había auto-login al volver a la app. Se agregó `WidgetsBindingObserver` en `modulecontroller.dart`.
  - (5) El onboarding estaba bien; el problema venía de la autenticación.
  - Los 7 tests críticos quedaron "⏳".

### Media: grabar y subir video (29-oct)
- Los nombres de archivo se conocen desde el principio: `'${Uuid().v4()}_${millisecondsSinceEpoch}'` en video (`camera_provider.dart` l.251-256), foto `.jpg` (`camera_repository.dart` l.22-23) y audio `.m4a` (`cmp_audiorecorder.dart` l.136-137). La subida conserva el nombre: `upload_media_file_service.dart` l.40/56 lo deja en `eworkoutspace.sfo3.digitaloceanspaces.com/<uuid_ts>.<ext>`.
- La grabación de video es una **grabación de pantalla** con `ed_screen_recorder`. Detenerla lleva 13 s de esperas fijas (2 s + 8 s de timeout de `stopRecord()` + 3 s), que según el documento son necesarias en Android. En Android el archivo se busca con `.mp4`, sin extensión, o el `.mp4` más reciente del directorio. En iOS el plugin devuelve `file`. Al final se guarda en la galería (`ImageGallerySaver`) y en el directorio de la app.
- Cada `Media` del workout lleva `type` (`video/mp4`, `image/jpeg`), `filename` (path local hasta que sube), `uploadedAt`, `uploadedBy`, `visibility: MediaVisibility.public`, `description` y `syncStatus: 0`. Con `syncStatus=0` el servicio de subida reintenta y, al subir, cambia el path por la URL de S3 en SQLite.

### Botones de volumen en el cronómetro (19-24 nov)
- Comportamiento final especificado por Luis (`VOLUME_BUTTONS_COMPLETE_IMPLEMENTATION_2025_11_20.md`):
  - **UP**: si no corre, inicia; si corre, agrega un lap (**máximo 8 laps**); si está detenido esperando a guardar, se ignora.
  - **DOWN con autoSave ON**: `stopWithLap()` (agrega el lap final y detiene) y guarda; un segundo toque se ignora gracias a `_isSavingWorkout`.
  - **DOWN con autoSave OFF**: el primer toque hace `stopWithLap()` y el segundo guarda (`_downPressCount`).
  - `stopWithLap()` (`chronometer_provider.dart` l.345-369) detiene el stopwatch **antes** de agregar el lap para que no suene el audio del caballo.
- La preferencia es `useVolumeButtons` (default `true`). `isSaveOnStop` es el autoSave. Los botones se ignoran con `_showVideoDisplay` (video en pantalla completa).
- Pila final certificada: `volume_listener ^0.1.0` (callback `VolumeKey.up/down/capture`, listener **estático y global**) + `flutter_volume_controller ^1.3.4` para leer y fijar el volumen. Al entrar al cronómetro el volumen se fija en **50 %** (`_controlledVolume`). Tras cada pulsación se vuelve a 50 % y una **ventana de 500 ms** (`_isRestoringVolume`) ignora tanto el evento programático como el release.
- Protecciones acumuladas en `chronometer_page.dart`:
  - `_isVolumeListenerActive`: el listener solo procesa con la ruta visible (`ModalRoute.of(context)?.isCurrent`).
  - `_isInitializingVolumeButtons`: semáforo con `finally`.
  - `static int _activeWidgetCount`: solo el último widget llama `removeListener()`.
  - `mounted` antes de usar `context` en el dispose.
  - Keepalive: `Timer.periodic(60s)` llama a `FlutterVolumeController.getVolume()`; si da excepción, o si van 5 min sin eventos (`_lastVolumeEventTime`), llama a `_reinitializeVolumeListener()` (remove, 300 ms, `_initVolumeButtons()`).
  - `didChangeAppLifecycleState(resumed)` también reinicializa.
  - `_timestamp()` añade HH:MM:SS.mmm a los logs.
- Gestos en pantalla completa (`chronometer_camera_preview.dart` l.101-324): un solo `GestureDetector(behavior: HitTestBehavior.opaque)` envuelve todo el `Stack`. Con velocidad < -500 es swipe UP (detiene el cronómetro y la grabación sigue). Con > 500 es swipe DOWN (guarda, lo que también detiene la grabación). En modo normal (`chronometer_page.dart` l.823-1113): `HitTestBehavior.translucent`, umbrales 300 (arriba) y 200 (abajo), y TAP para iniciar, agregar lap o reiniciar.

### Clima (`WEATHER_IMPLEMENTATION_COMPLETE.md`, 15-oct)
- `WeatherService` (`weather_service.dart`, 315 líneas): permiso de ubicación, `geolocator ^13.0.1` con precisión media, OpenWeatherMap `/data/2.5/weather?lat&lon&appid&units=metric` (key en `app_constants.dart` l.31-44, [credencial omitida]). El plan gratuito permite 1.000 llamadas al día.
- Se captura **al iniciar** (`provider.start()` y luego `provider.captureWeather()`), una vez por workout y sin caché. Se guarda en `weatherData` como JSON TEXT en `workout_local`, va en el payload de sync y se guarda en el servidor.
- Modelo `WeatherData` (`mdl_weatherdata.dart`): `temperature` °C, `humidity` %, `windSpeed` km/h, `windDirection` (8 rumbos), `condition` (16 valores: clear, partlyCloudy, cloudy, overcast, fog, mist, drizzle, rain, heavyRain, thunderstorm, snow, sleet, hail, windy, tornado, unknown), `visibility` km y `pressure` hPa (ambos opcionales) y `recordedAt`. Helpers de formato en °F, mph, mi e inHg, además de `workoutSuitability` (Excellent…Dangerous), `isHot` (>30 °C) e `isCold` (<5 °C).
- Dónde se muestra: el widget `ChronometerWeatherInfo` (estados loading/empty/captured, con botón para refrescar), una línea en el carousel (icono + temperatura), la pestaña Workout Info (métricas e indicador de aptitud) y `horseworkouts_page.dart` (tarjeta con HugeIcons y diálogo de detalle).
- Permisos: `ACCESS_FINE/COARSE_LOCATION` en Android; en iOS, `NSLocationWhenInUseUsageDescription` y también `NSLocationAlwaysAndWhenInUseUsageDescription`.

### Laps y repositorio (`WORKOUT_COHERENCE_ANALYSIS.md`, 13-oct)
- `WorkoutRepository.createWorkoutWithTimes()` (l.691-720), `updateWorkoutWithTimes()` (l.722-754, borra los laps viejos y vuelve a insertar) y `_createWorkoutTime()` (l.756-803). El id local del lap es `'${workoutId}_${time.lap}'`. En `workouttime_local`, `lap` se guarda tal cual ("Lap nº 01"), pero en la `sync_queue` va formateado como "01". Cada lap añade una entrada `entityType:'workouttime'`, `action: create` a `sync_queue`.
- `calendar_addevent.dart` crea workouts programados (`isCalendar=1`) sin laps.

### Compartir workout
- `GET /api/workout/share?ref=<uuid shareworkout>` (`workout.controller.js` `getSharedWorkout`, l.1619). Da dos respuestas: JSON para la app (`isFromApp = !!req.user || Accept incluye application/json`, corregido el 28-nov en l.1623) y HTML (`workout_share.ejs`) para el navegador. El JSON trae `{success, workout, laps, horse, shareSettings, sharedBy}`.
- Si hay `req.user`, el id de quien abre el enlace se añade a la cadena separada por comas `shareworkout.idUserShared` (l.1778-1798). Si no hay usuario, solo queda en el log.
- Tabla HTML: columnas Furlong (lap con `padStart(2,'0')`), Time, Speed (con " mph" desde el 19-nov) y Total Time (nueva). Consulta: `SELECT DISTINCT lap, time, total, speed FROM workouttime WHERE idWorkout=? ORDER BY lap`.
- Captura de la pista (25-nov):
  - Desde el **Carousel** se captura el `TimerClock` visible con `screenshot ^3.0.0`, se sube a S3 y se abre `WorkoutDialogShare(surfaceUrl)`.
  - Desde **Calendar y HorseWorkouts** se navega a `'/workoutcarousel'` con `{'initialWorkout', 'captureMode': true}`. El carousel se salta el PULL sync, carga los caballos, espera 500 ms, captura, sube y hace `Navigator.pop(s3Url)`.
  - El `ScreenshotController` solo se pasa a la página activa del `PageView`, para no duplicar el GlobalKey.

### Sync PULL de workouts (`WORKOUT_SYNC_MISSING_FIELDS_2025_10_19.md`)
- `sync_service.dart` `_pullWorkoutsFromServer()` (l.1188-1214) mapea todos los campos del esquema `workout_local` (`local_database.dart` l.91-119): id, idHorse, date, trainer, jockey, racecourse, surface, distance (TEXT, por ejemplo "03 Furlongs"), workoutType, workoutTime (por ejemplo "00:00:41.86"), speed, trackCondition, weatherData, media, customColor, isCalendar, comments, isVisibleComments (← `commentsPublic` del API), status, registerDate, lastAccessDate, createdBy, updatedBy, syncStatus y lastSync.
- Los laps del servidor llegan en `workout['times']` con `{id, lap, time, total, speed}`.
- Hay un sync periódico **cada 5 minutos**. Las notificaciones funcionan por PULL desde la tabla MySQL `notification` aunque el push falle. El backend llama `notifyWorkoutExecuted()` (`workout.controller.js` l.676-690) al crear un workout, y avisa a quienes siguen al caballo.

## Reglas de negocio y del dominio

- **Laps o furlongs**: como máximo **8 laps** por workout. Cada lap tiene `lap` ("01".."08"), `time` (el parcial), `total` (el acumulado) y `speed` (**mph**; los valores típicos van de 36 a 51 mph). En la vista compartida, la columna de lap se llama "Furlong". La distancia se guarda como texto ("05 Furlongs").
- La pista (TimerClock/ClockPainter) tiene puntos de partida que se eligen tocando la pista ("Press on track to select starting point"): Gate A, Gate B, 1/2~4F, 3/8~3F, 1/4~2F, 1/8~1F, 5/8~5F, +400mts, +200mts y Finish. El recorrido rojo y la posición del caballo solo se dibujan si el tiempo es mayor que 0.
- Un workout lleva superficie (Dirt…), tipo (Breezing…), trainer, jockey, racecourse, trackCondition, customColor, clima, media, comentarios con visibilidad, `isCalendar` (programado) y `status` (1 activo, 0 borrado lógico).
- **autoSave (`isSaveOnStop`)**: si está ON, detener equivale a guardar. Si está OFF, se detiene y luego hay que confirmar o volver a pulsar.
- **Workout programado**: se crea desde el calendario con `isCalendar=1` y sin laps; después se "actualiza con laps" con `updateWorkoutWithTimes()`. Esto encaja con la regla de la 2.5 de que solo un workout programado a futuro puede existir sin lapsos.
- **Compartir**: cada `shareworkout` lleva un `ref` UUID y registra quién lo abre en `idUserShared` (CSV). El enlace funciona sin sesión, como invitado o desde el navegador.
- **Notificaciones**: al crearse un workout se avisa a quienes siguen al caballo, con FCM y además una fila en `notification`. La imagen del push es el primer `image/*` o `video/*` de `media`.
- **Cuentas**: registro con email único, idioma `en`/`es`, zona horaria con default UTC y JWT de 60 días.

## Decisiones de Luis (con fecha y fuente)

- **19-nov-2025** (`equitime-volume-buttons-plan.md`, firmado "Luis - ALISOTEC"): quiere controlar el workout con los botones de volumen **sin quitar** los gestos. Propuso UP = iniciar y DOWN = detener y guardar. Dejó abiertas varias preguntas: si sirve solo en Android, el comportamiento en segundo plano, si se puede configurar, invertir los botones o usar pulsación larga, y si el lanzamiento va primero en Android y después en iOS.
- **20-nov** (`VOLUME_BUTTONS_COMPLETE_…`): especificación exacta. "VOLUMEN UP tal como está". DOWN = `stopWithLap` (+ guardar si autoSave está ON). Con autoSave OFF, el segundo DOWN guarda. "Si por error toca 2da vez… lo ignora". Además, "replicar la funcionalidad de los gestures", y que los gestos de pantalla completa funcionen en toda la pantalla (lo reportaban los usuarios).
- **29-oct** (`WORKOUT_SHARE_SCREENSHOT_SESSION…`): **la carpeta `lib/src/features/workouts/stopwatch/` (timerclock, clockpainter, dependencies, currenttime) no se toca**, porque romperla afecta el streaming. Rechazó también el truco de "Dependencies con el stopwatch iniciado" ("…lo que ha dao mil problemas para el streaming") y dijo que el retraso de la captura "NO ES EL TIEMPO".
- **25-nov**: certificó la captura desde todas partes ("Listo Claude, ya quedó, excelente").
- **24-nov**: aprobó el keepalive ("Hasta ahora está funcionando").
- **22-23-nov**: validó en un iPhone 17 Pro los 7 laps y luego 4 workouts seguidos.
- **19-oct**: reportó que al sincronizar no se guardaba el tiempo total y que la pista "sale en cero". Lo probó con otra usuaria (Dellys) en otro teléfono.
- Antes del 04-nov: el BCC del correo de bienvenida va a dos correos del equipo (decisión que se ve en el código).

## Defectos encontrados, causa y cómo se resolvieron

| Defecto | Causa | Solución |
|---|---|---|
| El video no quedaba en el workout | Carrera: el procesamiento tardaba 13 s y el guardado menos de 1 s, así que la lista estaba vacía al guardar | 1.º se bloqueó la UI 13 s (mala experiencia). Propuesta final: meter el path en la lista al **empezar** a grabar y procesar sin esperar. El Isolate no sirve con plugins |
| Fotos duplicadas (2x) | Se leían dos listas (`_recordedPhotoPaths` y la del provider) | Se lee solo `_recordedPhotoPaths` |
| Swipe en pantalla completa solo funcionaba sobre el preview | El `GestureDetector` envolvía solo `CameraPreview` | Envolver todo el `Stack` con `HitTestBehavior.opaque` |
| DOWN no agregaba el lap final | Usaba `stop()` | `stopWithLap()` + `_isSavingWorkout` |
| Botones de volumen sin efecto en iPhone 17 Pro / iOS 26 | `volume_controller` vigila `outputVolume`; en los extremos (0 / 1) no hay cambio que detectar | Se pasó a `volume_listener` y se fija el volumen en 50 % (antes hubo un intento con 93,75 % / 6,25 %) |
| `volume_button_override` | Repo con 404 y API sin documentar (≈1 h perdida) | Descartado |
| El listener seguía activo en el carousel | El listener es estático y global | `_isVolumeListenerActive` + `isCurrent` + ciclo de vida |
| Restaurar el volumen disparaba un DOWN falso | `volume_listener` **sí** detecta los cambios programáticos | Quitar y volver a poner el listener falló (el evento ya estaba en cola). Se resolvió con una ventana de 500 ms |
| Doble evento (press + release) | iOS manda dos eventos por pulsación | Abrir la ventana **antes** de ejecutar el handler |
| El 2.º workout no respondía a los botones (3 diagnósticos distintos) | a) 5-6 `_initVolumeButtons()` en paralelo desde `didChangeDependencies`; b) `context.read` en el dispose; c) **`removeListener()` del widget viejo reinicia el plugin para todos** durante `pushReplacementNamed` | Semáforo, `mounted` y por último `_activeWidgetCount` (certificado el 23-nov) |
| Los botones morían tras 5-10 min con la pantalla encendida (`WakelockPlus`) | El SO o el plugin los suspende (causa no confirmada) | Keepalive de 60 s, reinicio preventivo a los 5 min y al volver de segundo plano |
| Captura sin el trazo del recorrido | `captureFromWidget()` dibuja fuera de pantalla y no ejecuta bien `CustomPaint` (21 KB sin trazo frente a 86 KB con él) | Capturar el widget visible. Navegar con `captureMode` |
| `captureMode` nunca llegaba al carousel | `routes.dart` no leía ese argumento | Leerlo en l.91/98 (era el fix crítico) |
| La captura devolvía null en el carousel | El controller solo se pasaba con `captureMode` | Pasarlo siempre; luego, solo a la página activa (GlobalKey duplicado) |
| El deep link del workout devolvía HTML a la app | `isFromApp = !!req.user` en un endpoint sin auth | Mirar también el header `Accept`; el tracking depende de `req.user` (backend, PM2 #22, sin recompilar la app) |
| Al sincronizar faltaban workoutTime, racecourse, speed, customColor, status y updatedBy; la pista salía en 0 | Mapeo incompleto en `_pullWorkoutsFromServer`; en UPDATE no se bajaban los laps | Mapear todo el esquema; en UPDATE, borrar y volver a insertar los laps |
| `getWorkoutImage()` fallaba con "Unexpected end of JSON input" | `media` vacío, `"[]"` o malformado | Parseo defensivo (PM2 #6) |
| No llegaba el push a otro usuario | Tokens FCM `registration-token-not-registered` | Se solucionó con un "hot restart" en el teléfono de ella; no hubo limpieza en el servidor |
| Lógica de laps duplicada en create y update | Se insertaba directo en la BD desde la página | Se centralizó en el repositorio |
| Sesión que se cerraba sola o biometría rota (2.0.1) | Faltaban el interceptor 401/403, la escritura de credenciales, `needsInitialSync` y el observer de ciclo de vida | Se añadieron los cuatro |

## Pendientes y deuda que quedaron abiertos

- **Video**: en este lote no se confirma que se implementara la solución sin bloqueo. El último estado documentado es "revertir lo de la madrugada e implementar mañana". Tampoco está resuelto qué pasa si el procesamiento falla: el workout se queda con un path local inválido y la imagen de reemplazo es "futura". También quedó pendiente "Retomar fix de iOS polling (async* Stream)".
- **Migración de `usertoken`**: todo el checklist de ejecución y validación está sin marcar en el documento.
- El correo nunca se verifica (`emailVerified = 0` en todos) y no hay tabla `email_log` (se sugirió). El SMTP tiene `rejectUnauthorized:false` y la credencial con respaldo escrito en el código.
- Los 7 tests de autenticación de la 2.0.1 quedaron "⏳".
- Botones de volumen:
  - Faltan pruebas de regresión en iPhone 16 y en Android (opcionales según el documento).
  - El plugin `volume_listener 0.1.0` tiene "bugs conocidos".
  - El comportamiento cambia con el cable USB conectado (modo debug).
  - La ventana de 500 ms se traga pulsaciones muy rápidas.
  - Con el teléfono en silencio no se detecta nada.
  - Los botones de respaldo en pantalla se propusieron pero no se hicieron, porque se consideró que los gestos ya cumplen ese papel.
  - El botón `VolumeKey.capture` (Camera Control) no tiene uso.
- Clima: no hay caché por zona y media hora; no hay pronóstico para workouts programados.
- Compartir:
  - No hay caché de capturas ni vista previa antes de compartir.
  - No hay imagen de reemplazo si la captura falla.
  - No se hizo la opción de generar la imagen en el backend.
  - El tamaño fijo de 350×220 contra el ancho dinámico sigue igual.
  - En la tabla web faltan gráfica, mejor lap y exportar a PDF.
- Tokens FCM inválidos: no hay limpieza automática en el servidor.
- `api_database_service.dart` tiene métodos heredados de la API marcados "revisar si se usa".
- La barra de zoom se monta sobre la barra de estado de iOS en vertical (imagen de las 17:24). No hay documento que lo trate.

## Para la 2.5: conservar / mejorar / no repetir

**Modo desconectado y sincronización**
- *Conservar*: guardar primero en SQLite con `sync_queue` y reintentos; workout y laps en una sola petición (el API devolvió 201 para workout + laps juntos); el patrón de repositorio único para workout + laps; el sync periódico más las notificaciones por PULL como respaldo del push.
- *Mejorar*:
  - Un **mapeo único y probado entre el servidor y el local** (el bug del 19-oct salió de un mapeo a mano distinto en `initial_sync_service` y en `sync_service`).
  - Un solo formato de `lap` ("01") en el local y en el API.
  - Ids de lap UUID, en lugar del `'${workoutId}_${lap}'` local cuando el servidor usa `varchar(36)`.
  - Resolver por versión o fecha en vez de "borrar todos los laps y volver a insertar" sin control de conflictos.
  - Unificar los nombres de campos (`commentsPublic` en el API y `isVisibleComments` en el local).
  - `distance` como número de furlongs, no como texto.
- *No repetir*: que un campo exista en el esquema y nadie lo llene al bajar; que la pista muestre 0 porque falta `workoutTime`.

**Sesión y aparatos**
- Un usuario por equipo: la tabla `usertoken` con UUID PK, `tokenType` y UNIQUE es una buena base. Agregar un identificador de aparato y **borrar en el servidor los tokens que FCM devuelve como `not-registered`**.
- El JWT de 60 días obliga a manejar la expiración: conservar el interceptor 401/403 y el re-login biométrico al volver a la app, pero **sin dejar al usuario fuera de su data local**, que es local primero. Un 401 no debe bloquear el uso sin conexión.
- Revisar el `id` vacío frente a `Joi.uuid().required()` en el signup. Lo mejor es que la app genere el UUID, que en local primero tiene sentido.

**Permisos**
- Ubicación solo "cuando se usa" (sobra `NSLocationAlways…`), con un estado vacío claro si se niega ("Weather not captured"). El micrófono ya está declarado. Los botones de volumen no necesitan permisos.

**Notificaciones**
- Push con imagen: parsear `media` de forma defensiva. Mantener la fila en `notification` como fuente de verdad que se baja por PULL.

**Media**
- *Conservar*: nombres `uuid_timestamp.ext` fijados al crear el archivo; el path entra en la lista **antes** de que el archivo exista; subida en segundo plano con `syncStatus`; el mismo nombre en S3.
- *Mejorar*: nada de esperas fijas de 13 s (no usar grabación de pantalla para el video si se puede grabar con la cámara de verdad); un estado "falló el procesamiento" visible; `.mov` y `.mp4` según la plataforma.
- *No repetir*: leer media de dos listas (de ahí los duplicados); bloquear la UI para garantizar los datos.

**Cronómetro y botones de volumen**
- *Conservar*: la especificación UP/DOWN de Luis, el `stopWithLap()` que detiene antes de agregar el lap, la protección contra doble guardado y los gestos en toda la pantalla.
- *Mejorar*: un **único servicio de entrada de hardware fuera del widget**, con su propio ciclo de vida, que registre el listener global una sola vez y lo encienda o apague por ruta activa. Así sobran el contador estático, el semáforo, el keepalive y las ventanas de tiempo, que son parches del acoplamiento al `State` de `chronometer_page.dart`, un archivo de unos 160 KB. Habría que evaluar un canal nativo propio (`MPVolumeView` / `AVAudioSession` en iOS, `onKeyDown` en Android).
- *No repetir*: cambiar tres veces de paquete en un día sin prueba en un aparato real; adivinar la API de un paquete sin documentación; `context.read` en `dispose`.
- *Interfaz*: zoom sin solaparse con el área segura (imagen de las 17:24) y controles iguales en vertical y horizontal (las imágenes muestran disposiciones distintas).

**Compartir**
- Una sola ruta de captura (widget visible) desde cualquier pantalla, o mejor, que el servidor genere la imagen a partir de los laps, lo que funciona sin conexión diferida. Leer siempre todos los argumentos en el router (el `captureMode` perdido). Mantener el endpoint con respuesta dual JSON/HTML y la autenticación opcional bien validada.

**Seguridad**
- No dejar credenciales con respaldo en el código (SMTP, key de OpenWeatherMap en `app_constants.dart`) ni BCC personales fijos. La key del clima debería ir detrás del API propio, como proxy.

## Contradicciones entre documentos

1. **Qué paquete de volumen usar (21-nov)**: `VOLUME_BUTTONS_IPHONE17_PRO_RESEARCH` recomienda `volume_button_override` ("0 issues", con simulador). `VOLUME_BUTTON_OVERRIDE_IMPLEMENTATION` lo da por implementado. `VOLUME_BUTTONS_PACKAGE_COMPARISON` lo **rechaza** (repo con 404, API inexistente) y recomienda `volume_listener`. Lo más reciente y certificado (22-24 nov) es `volume_listener` + `flutter_volume_controller`.
2. **¿`volume_listener` detecta los cambios programáticos?** `VOLUME_LISTENER_IMPLEMENTATION` (21-nov) dice que "NO volume manipulation… package prevents volume changes". `VOLUME_LISTENER_REMOVE_READD` (21-nov, 23:30) dice que **sí** los detecta. `VOLUME_PARALLEL_INIT_FIX` y `VOLUME_IGNORE_WINDOW_SUCCESS` (22-nov) vuelven a escribir "Volume set to 50% … NO dispara eventos de VolumeListener", mientras la misma ventana de 500 ms existe precisamente para ignorar esos eventos. La evidencia de los logs apoya que **sí los detecta**.
3. **Orden de la ventana de ignorar**: el FIX de las 09:40 y el código "certificado" de SUCCESS (12:31) ponen el handler **antes** del flag. El DEBOUNCE de las 11:41 lo pone **después**. Los logs de SUCCESS aún muestran "Volume UP pressed" duplicado. Los logs del keepalive (24-nov), con "DOWN BLOCKED (50ms)" justo después de UP, sugieren que el orden con el flag primero es el que quedó. El fragmento de código de SUCCESS está desactualizado.
4. **Por qué fallaba el 2.º workout**: el 22-nov hay dos diagnósticos (inicialización en paralelo; `context.read` en el dispose) y el 23-nov un tercero (el reinicio global del plugin con `removeListener` durante `pushReplacementNamed`). El más reciente y certificado es el contador `_activeWidgetCount`. Además, `VOLUME_LISTENER_DISPOSE_FIX` dice que el error de `context.read` "hacía que el widget se desmontara", lo cual es dudoso: el `dispose` ya ocurre con el widget desmontado.
5. **Listener y segundo plano**: el 21-nov se **quita** el listener en `paused/inactive`. El keepalive del 24-nov lo **reinicializa** al volver y registra que "respondió incluso en paused". Vale lo del 24-nov.
6. **Ajuste del volumen en los extremos**: el 21-nov se fija en 93,75 % o 6,25 % solo si está en el extremo. El 22-nov se fija siempre en 50 %. Vale el 50 %.
7. **Qué hacen los gestos**:
   - Plan del 19-nov: TAP inicia y SWIPE UP detiene y guarda.
   - Comparativa del 21-nov (modo normal): swipe UP detiene y guarda, swipe DOWN pide confirmar.
   - 20-nov (pantalla completa): swipe UP solo detiene el cronómetro y swipe DOWN guarda.
   - Los planes de prueba del 21-nov dicen "DOWN con autoSave OFF → Shows save confirmation", mientras el 20-nov especifica "segundo DOWN guarda".
   - El significado cambia según el modo (normal o pantalla completa) y el documento. Para la 2.5 hay que fijarlo con Luis.
8. **Video**: `VIDEO_UPLOAD_FIX` (madrugada del 29-oct) declara correcto bloquear 13 s ("NO es un bug"). `VIDEO_UPLOAD_SOLUTION_FINAL` (el mismo día) dice que eso es "INCORRECTO" y propone no bloquear. `VIDEO_UPLOAD_ISOLATE` repite que hay que agregar el path al empezar y descarta el Isolate. En `SOLUTION_FINAL`, `stopVideoRecording()` devuelve siempre `.mp4` aunque en iOS sea `.mov`.
9. **Captura de la pista**: el 29-oct se recomienda generar la imagen en el backend (opción 1). El 25-nov se resolvió en la app navegando al carousel visible (parecido a la opción 2). Vale el 25-nov.
10. **Tiempo de procesamiento del clima**: se habla de "~2.8 calls/workout (average)" y a la vez de "una sola captura por workout". No cuadra.
11. **Autenticación**: `USER_REGISTRATION_CERTIFICATION` (04-nov) da el JWT de 60 días como algo de seguridad. `VERSION_HISTORY` (03-nov) documenta que esa expiración, sin interceptor, cerraba la sesión. No se contradicen, pero muestran que la expiración nunca se coordinó con el modo local primero.
12. **Pruebas del registro**: `USER_REGISTRATION_CERTIFICATION` lo da por "CERTIFIED". El reporte de BD del mismo día no encuentra ningún 201 en los logs y sí muchos 400; queda "para confirmar al 100 %". El reporte es más prudente y es el que hay que creer.
