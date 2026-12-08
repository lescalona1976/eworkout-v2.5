# Lectura 2.3.1 — lote 04: notificaciones FCM, sincronización inicial e inmediata, caballos compartidos, lapsos, permisos, cronómetro (gestos, volumen, parpadeo) e informes oct-nov 2026

## Archivos leídos completos

37 de 37, todos de principio a fin.

1. `FCM_PUSH_NOTIFICATIONS_PROPOSAL.md` (16-oct-2025). Propuesta v1.0 de push FCM al ejecutar un workout: tabla `fcmtoken`, `POST /api/user/fcm-token`, `POST /api/workout/:workoutId/notify-fcm`. **Contiene IP del droplet y ruta de llave SSH en claro** [credencial omitida].
2. `FCM_QUICK_REFERENCE.md` (16-oct-2025). Qué ya funciona (notificaciones locales, PULL/PUSH de notificaciones) y un plan de 4 fases con payloads `WORKOUT_SCHEDULED/EXECUTED/LIVE`.
3. `FCM_SCHEDULED_WORKOUT_FIX_2025_10_18.md`. Defecto `getWorkoutImage is not defined` en `fcm.service.js`. IP en claro [credencial omitida].
4. `FCM_SESSION_COMPLETE_2025_10_17.md`. Cierre de la fase 3 (envío del token) y corrección de la llave `workoutId` del payload. Trae el correo del usuario y el ID del token [omitidos].
5. `FCM_STREAMING_FIX_2025_10_22.md`. El push de GO LIVE no salía porque la llamada usaba el parámetro equivocado.
6. `FCM_TOKEN_CLEANUP_2025_10_18.md`. Limpieza de tokens FCM viejos en `usertoken`. **Contiene la contraseña de MySQL root en claro** [credencial omitida].
7. `FINAL_PLAN.md` (26-oct-2025). Estado real de 5 problemas de streaming/FCM y la decisión que se le pidió a Luis.
8. `FINAL_SOLUTION_FCM_AND_SYNC_2025_10_18.md`. Configuración APNS en el backend y sync forzado al tocar una notificación.
9. `FIREBASE_ADMIN_SDK_SETUP.md` (17-oct-2025). Guía del Admin SDK y de `sendPushNotification()` sobre `usertoken`.
10. `FIX5_CERTIFICATION_2025_10_23.md`. Certifica el anti-duplicado de lapsos en `createWorkoutTime`.
11. `FIX_APPLIED_2025_10_15.md`. Falta de `createdBy` en `userhorse_local`; SQLite pasa de v7 a v8.
12. `FULLSCREEN_OVERLAY_STUCK_FIX_2025_10_19.md`. El overlay con el logo se quedaba pegado al guardar en pantalla completa.
13. `HARDCODED_TEXT_CLEANUP_2025_11_10.md`. Revisión de i18n: 4 textos fijos pasados a `S.of(context)`.
14. `HORSE_COLOR_FLICKERING_FIX_2025_11_20.md`. Parpadeo del color del caballo en `TimerClock`, en dos fases.
15. `HORSE_IMAGE_FLICKERING_RXDART_VS_PROVIDER_ANALYSIS.md` (20-nov-2025). Por qué Provider/`notifyListeners` causa el parpadeo y RxDart no lo causaba.
16. `HORSE_RACING_TERMINOLOGY.md` (oct-2025). Glosario EN/ES del dominio hípico.
17. `HORSE_SCHEMA_VALIDATION_2025_10_18.md`. Comparación de campos `horse`/`userhorse` en MySQL, SQLite y `sync_service`.
18. `HORSE_SHARE_DEEPLINK_FIX_2025_11_28.md`. El caballo compartido por deep link ahora se guarda en local al instante; protección de 5 min.
19. `HORSE_SHARE_PERMISSION_SYNC_DEBUG_2025_11_28.md`. Depuración de un caballo que aparecía como "Blocked". Trae correos de usuarios [omitidos].
20. `HORSE_SHARING_VALIDATION_FIX_2025_10_22.md`. `isHorseShared()` pasa a consultar el API en vez de SQLite.
21. `HORSE_SYNC_FINAL_VALIDATION_2025_10_18.md`. Certifica el mapeo de 19 campos de `horse_local`.
22. `IMMEDIATE_SYNC_IMPLEMENTATION_2025_10_18.md`. `syncNow()` al guardar un workout o un evento de calendario, más el botón "Sync Now" en Settings.
23. `IMPLEMENTATION_COMPLETE.md` (oct-2025). Profile offline-first como plantilla de Repository → Provider → UI, con `sync_queue`.
24. `INFORME-ACTIVIDADES-NOVIEMBRE-2026.md`. Operación de noviembre 2026, reintentos infinitos de sync y gate de correo.
25. `INFORME-ACTIVIDADES-OCTUBRE-2026.md`. Operación de octubre 2026 y gate de verificación de correo.
26. `INITIAL_SYNC_404_DEBUG_FIX_2025_11_04.md`. Depuración de la detección del 404 en la sync inicial. Trae el correo de un usuario de prueba [omitido].
27. `INITIAL_SYNC_404_HANDLING_FIX_2025_11_04.md`. Un 404 en caballos o workouts significa "sin datos" para un usuario nuevo, no un error.
28. `INITIAL_SYNC_GUIDE.md` (sin fecha, de la época RxDart). Guía del `InitialSyncService` y sus etapas.
29. `IOS_APNS_RESTART_REQUIREMENT_2025_10_27.md`. En RELEASE, iOS no entrega push hasta reiniciar el iPhone (daemon `apsd`).
30. `IOS_VOLUME_WORKAROUND_2025_11_21.md`. Botones de volumen en iPhone 17 Pro: ajuste a 93,75 % / 6,25 % y restauración del volumen.
31. `LANDSCAPE_TAP_GESTURE_FIX_2025_11_25.md`. Un `GestureDetector` opaco bloqueaba los taps en landscape.
32. `LAP_DUPLICATION_FIX_COMPLETE_2025_10_23.md`. Lapsos duplicados entre `workouttimestream` y `workouttime`.
33. `LAP_SYNC_FIX_2025_10_14.md`. 403 en los lapsos de un workout nuevo; se envían dentro del CREATE. **Contiene la contraseña de MySQL en claro** [credencial omitida].
34. `LEGACY_NOTIFICATION_HANDLER_FIX_2025_10_18.md`. Validación de payloads v1.0 en `main.dart`.
35. `LEGACY_PAYLOAD_VALIDATION_2025_10_18.md`. Validación de payloads viejos en `notifications_page.dart`.
36. `LOCATION_PERMISSION_FIX_2025_10_15.md`. Location agregado a `cmp_permission.dart` (para el clima).
37. `LOCATION_PERMISSION_FIX_2025_10_18.md`. En iOS, Location siempre salía `false`; se pasa a Geolocator.

## Funciones y comportamiento de la app y del API

### Notificaciones: dos canales y un tercero local

**Canal PULL (MySQL)**
- El backend guarda las notificaciones en la tabla `notification` con `fcm.service.js` → `saveNotificationToDatabase({userIds,title,body,payload})`. Las disparan `notifyWorkoutScheduled()` (workout con `isCalendar=1`) y `notifyWorkoutExecuted()` (`isCalendar=0`), integradas en `workout.controller.js` (l. 640-670) dentro de un try-catch para no bloquear la creación (`FCM_SESSION_COMPLETE`).
- La app las descarga con `_pullNotificationsFromServer()` (`sync_service.dart:1003-1106`) vía `POST /api/user/fetchallnotifications` cada 5 min, y las guarda en `notification_local`.
- Los cambios locales (leído, borrado) suben con `_syncNotificationUpdate()` (`sync_service.dart:757-779`) vía `PUT /api/user/setstatusnotification` (`FCM_QUICK_REFERENCE`).

**Canal PUSH (FCM)**
- `push-notification.service.js` → `sendPushNotification({userIds,title,body,payload})`. Lee los tokens de `usertoken WHERE tokenType='fcm'` y envía con `messaging.sendEachForMulticast` (`FIREBASE_ADMIN_SDK_SETUP`).
- El 18-oct se agregó la configuración `apns`: `alert{title,body}`, `sound:'default'`, `badge:1`, `mutable-content`, `category:'WORKOUT_NOTIFICATION'`, `content-available`, `apns-priority:10`, `apns-push-type:alert`. Sin ella, iOS mostraba solo el logo, sin texto ni sonido (`FINAL_SOLUTION_FCM_AND_SYNC`).
- El 19-oct se agregó `thread-ID` en iOS para que las notificaciones no se agrupen (citado en `FULLSCREEN_OVERLAY_STUCK_FIX`).

**Token del dispositivo**
- La app usa `getDeviceToken({maxRetries=4})`, `_sendTokenToServer()` (acepta 200 o 201 y manda el campo `fcmToken`), y `retrySendTokenToServer()` después de signIn, signUp y refreshToken (`api_database_service.dart:352/490/578`).
- El endpoint real es **`PUT /api/user/fcm-token`**. Además existe `POST /api/user/device-token`.
- La llave del JWT en almacenamiento pasó de `ea_token` a **`wa_token`** en 3 archivos.

**Notificaciones locales**
- `local_notification_service.dart` programa 2 avisos por cada workout agendado: 5 min antes y a la hora exacta. Requiere `SCHEDULE_EXACT_ALARM` en Android 12+.

**Recepción y navegación**
- `main.dart` maneja `onMessage`, `onBackgroundMessage`, `onMessageOpenedApp` y `getInitialMessage`.
- `showSimpleNotification()` muestra el push y lo persiste con `_savePushNotificationToDatabase()` (`push_notification_service.dart:397-435`; `status:0` = no leída).
- `_parsePayload()` acepta String o Map, con anidamiento de hasta 5 niveles.
- Enum `NotificationType`: `newWorkout`(`new_workout`), `streamWorkout`(`stream_workout`), `scheduleWorkout`(`schedule_workout`), `upgradeApp`(`upgrade_app`), `general`.
- Al tocar: `new_workout` / `stream_workout` → `/workoutcarousel`; `schedule_workout` / `calendar_workout` → cronómetro.
- Antes de navegar se hace un **sync forzado** (`syncService.syncNow()`), en `main.dart:337-345 y 380-388` y en `notifications_page.dart:248-256 y 286-294`.

**Payloads del backend**
- `schedule_workout`: `{typeElement, workoutId, idHorse, horseName, scheduledDate, scheduledBy, scheduledByName, imageUrl}`.
- `new_workout`: igual, pero con `executedDate/executedBy/executedByName`.
- `stream_start`: `{streamId, workoutId, horseId, horseName}`.
- `imageUrl` sale de `getWorkoutImage()`: el primer media `image/*` o `video/*` de `workout.media` (DigitalOcean Spaces).
- Títulos usados: «🗓️ Workout Scheduled», «🏇 Workout Completed», «🔴 Live Workout Started».

### Sincronización

**`sync_queue` (SQLite)**
- Campos: `id, entityType, entityId, action(CREATE/UPDATE/DELETE), data, syncStatus(0 pendiente / 1 sincronizado / 2 error), retryCount, createdAt, syncedAt, errorMessage` (`IMPLEMENTATION_COMPLETE`).
- Timer de 5 min.
- `syncNow()` (`sync_service.dart:107`) procesa toda la cola y, según el doc, es idempotente.

**Sync inmediato**
- Se llama `syncNow()` al crear un evento de calendario (`calendar_addevent.dart:526-537`) y al hacer UPDATE/CREATE en el cronómetro (`chronometer_page.dart:2201-2212, 2266-2277`). Si falla, no bloquea al usuario.
- Settings tiene un botón «Sync Now» (`_handleForceSync`, con las claves i18n `syncYourDataMessage` y `syncYourDataSuccessfully`) (`IMMEDIATE_SYNC_IMPLEMENTATION`).

**Workout y lapsos atómicos**
- En CREATE, `_syncWorkout` busca en `sync_queue` los `workouttime` pendientes del workout y los manda en `times[]` dentro del mismo `POST /api/workout/`, en una sola transacción. Luego marca esos lapsos con `syncStatus=1`.
- Lo mismo aplica cuando un UPDATE recibe 403/404 y se convierte en CREATE (`LAP_SYNC_FIX`, `sync_service.dart:437-547`).
- Los lapsos que se agregan después van por `POST /api/workout/:id/times`.

**Sync inicial (`InitialSyncService`)**
- Arranca si `needsInitialSync(userId)` da verdadero después del login; `ModuleController` lleva a `InitialSyncPage`.
- Etapas: perfil 10 %, caballos 30 %, workouts 50 %, tiempos 70 %, referencias de media 85 %, finalizar 95 %.
- La media es lazy: solo se guardan URLs (`INITIAL_SYNC_GUIDE`).
- Paginación real: `GET /api/horse/?pageNumber&pageSize=100` y `GET /api/workout/?pageNumber&pageSize=100` (este trae también `userHorseWorkouts`) (`INITIAL_SYNC_404_HANDLING`).
- La guía antigua cita endpoints que no son los reales (`/horses?userId`, etc.).
- Caso real: 26 caballos, 795 workouts y 4.637 tiempos.

**`POST /api/migration/migrate`**
- Devuelve los caballos con los campos de `userhorse` aplanados dentro de cada caballo: `SELECT h.*, uh.customColor, uh.accessType, uh.isFavorite, uh.isNew`. No hay un arreglo `permissions` (`HORSE_SCHEMA_VALIDATION`).

### Caballos y compartir
- **`isHorseShared(horseId)`**: consulta `GET /api/horse/:horseId/shared-users` (de `getSharedUsers`, solo usuarios con `u.status=1`) y filtra los Blocked/Suspended. Hacen falta ≥2 usuarios activos para permitir GO LIVE (`HORSE_SHARING_VALIDATION_FIX`).
- **Deep link `horse_share`**: `_handleHorseShare()` registra el permiso en el API, toma `accessType` de la respuesta y llama `HorseRepository.saveSharedHorse()`. Ese método hace upsert de `horse_local` y crea `userhorse_local` con `id='${userId}_${horseId}'`, `isNew=1`, `syncStatus=synced` y `createdBy=sharedBy`. Si el caballo ya existe, no lo duplica (`HORSE_SHARE_DEEPLINK_FIX`).
- **`syncHorsePermissions()`**: compara los caballos locales contra `getHorses` del API.
  - Si un caballo ya no viene del API, se marca `accessType='Blocked'`, salvo que su `registerDate` tenga menos de 5 min.
  - Si `accessType` cambió en el API, se actualiza en local.
- Se planeó compartir por URL `https://echronometer.app/horse/{id}`, `/workout/{id}` y `/workout/{id}/scheduled` con `app_links`, `apple-app-site-association` y `assetlinks.json` (`FCM_SESSION_COMPLETE`, como "próxima sesión").

### Streaming (GO LIVE)
- **Validaciones antes de iniciar**: hay internet, hay caballo asignado y el caballo está compartido (`chronometer_page.dart:1748-1823`).
- **Flujo**: `POST /api/workout/stream/start` crea `workoutstream` y avisa por push a los followers. Cada lapso va a `POST /api/workout/stream/:id/lap` (en `workouttimestream`). `POST /api/workout/stream/stop` copia los lapsos a `workouttime`.
- **Viewer**: hace polling cada 2 s. Al terminar (`status==3` o `status==0 && isStopped`) sigue 5 polls más (10 s) para no perder el último lapso (`chronometer_stream_provider.dart:290-310`, `FINAL_PLAN`).
- El doc cita un máximo de 6-8 lapsos en streaming (`FIX5_CERTIFICATION`).

### Cronómetro
- **Controles**: swipe UP detiene (o detiene el stream); swipe DOWN guarda; tap inicia o agrega lapso.
- **Pantalla completa con cámara**: overlay con `_isCustomLoader` y el logo mientras guarda y sube el video.
- **Botones de volumen** (`volume_listener ^0.1.0` + `flutter_volume_controller ^1.3.4`): UP inicia o agrega lapso; DOWN detiene.
- **Clima**: se captura al iniciar con Geolocator + OpenWeatherMap (`WeatherService.initializePermissions()` en `main.dart:94-96`; `chronometer_provider.dart:260-263`).
- **Color del caballo**: `getHorseColor()`, con caché `_cachedHorseColor`.
  - `TimerClock` se redibuja 60 veces por segundo.
  - Dibuja GIFs `horse_running_{color}_{left|right}.gif` y muestra `CmpWaitingShimmer` hasta que cargan.
- **Calendar add event**: orden fecha/hora → caballo → distancia (`HORSE_SHARE_DEEPLINK_FIX`).
- **`cmp_dropdownsearch`**: altura mínima de 6 ítems (6×50 = 300 px).

### Permisos (`cmp_permission.dart`)
- Orden en pantalla: Notifications, Exact Alarms (Android 12+), Camera, Microphone, Location, Storage (Android <13), Photo, Video.
- Location se consulta y se pide con **Geolocator** (`whileInUse`/`always` cuentan como concedido; `deniedForever` → `openAppSettings`), para coincidir con `WeatherService`.

## Reglas de negocio y del dominio

- **Destinatarios de un aviso de workout**: los usuarios del caballo según `userhorse`, no según `userhorseworkout` (que liga usuarios a workouts), excluyendo a quien lo creó, con `u.status=1`.
  - Workout sin caballo: no se notifica (propuesta). Pero el fix del 18-oct trae como caso de prueba «sin caballo → notificación con "Unassigned"».
  - Al ejecutar el streaming, quien transmite no recibe el aviso; los followers sí.
- **Accesos** (`userhorse.accessType`): `Owner`, `Trainer`, `Guest`, más `Blocked` y `Suspended`.
  - Default local: `Guest`. Default en la sync inicial: `Owner`. Al crear un caballo: `Owner`.
  - Agregar tiempos (`/api/workout/:id/times`) exige `Owner` o `Trainer` vía `checkWorkoutPermission`; quien no está en `userhorse` cuenta como `Guest` por `COALESCE`.
  - Un permiso revocado no se borra en local: el caballo pasa a `Blocked`.
- **Caballo compartido** = ≥2 usuarios activos. Es requisito para GO LIVE; si no se cumple, se muestra un modal para compartir.
- **Identidad de los lapsos**: un lapso se identifica por `(idWorkout, lap)`, no por `id`. El número de lapso es un texto con cero a la izquierda ("01"). El tiempo va como `HH:MM:SS.ms` (p. ej. `00:00:10.55`), con `total` y `speed`.
- **Campos de `horse`**: MySQL tiene 17 (`id, name, registrationNumber, gender(enum), color, breed(default 'Thoroughbred'), sire, dame, dob, weight, height, media(json), status(1), registerDate, lastAccessDate, createdBy, updatedBy`); SQLite agrega `syncStatus` y `lastSync`.
  - La llave es **`dame`**, no `dam`.
  - `owner` y `trainer` no existen en la tabla `horse`.
  - `media` puede venir anidada (`media.media`).
- **`userhorse`** (MySQL): `id, idUser, idHorse, customColor, accessType, isNew, isFavorite, registerDate, createdBy NOT NULL`. SQLite agrega `status`, `syncStatus` y `lastSync`. El id local es compuesto: `${idUser}_${idHorse}`.
- **Workout agendado**: `isCalendar=1`. Uno ejecutado: `isCalendar=0` con `times`.
  - Según el informe de noviembre, **un workout sin lapsos no se muestra en la app**.
- **Terminología** (`HORSE_RACING_TERMINOLOGY`):
  - No se traducen: Black Type, Hip, Under Tack, GSV.
  - Se traducen: Breeze→Briseo, Lap→**Parcial**, Track→Hipódromo, Dirt→Tierra, Turf→Césped, Workout→Entrenamiento, Dam→Madre, Sire→Padre, Jockey→Jinete, Trainer→Entrenador, Stride→Zancada, Foaling→Nacimiento.
  - Furlong = 1/8 de milla = 201,168 m; en la UI aparece como fracción (1/4 = 2f). En metros se escribe "mts" en ambos idiomas.
- **Colores del caballo**: black, chestnut, brown, grey, white. Default `'Brown / Dark Brown'`. Bay se menciona como color asignable.
- **Idioma**: todo texto visible va por `S.of(context)` con `intl_en.arb` / `intl_es.arb` (p. ej. `resetPassword`, `retry`, `by`, `oft`).

## Decisiones de Luis (con fecha y fuente)

- **17-oct-2025**: «NO modificar» lo que ya funciona (PULL de notificaciones, `_savePushNotificationToDatabase`, `_syncNotificationUpdate`, `notification_local`). La estrategia es agregar, no reemplazar (`FCM_QUICK_REFERENCE`, 16-oct).
- **18-oct-2025**: pidió reportar fallos de FCM incluso del backend: «acabo de agendar un workout y no funcionaron las notificaciones…» (`FCM_SCHEDULED_WORKOUT_FIX`).
- **18-oct-2025**: «debemos ser capaces de manejar los errores cuando los payloads son incorrectos». De ahí salió la validación de payloads v1.0. Limpiar las notificaciones v1.0 se decidió **no** implementarlo (`LEGACY_*`).
- **19-oct-2025**: queja de regresiones («arreglas una vaina y jodes otra») sobre el overlay pegado (`FULLSCREEN_OVERLAY_STUCK_FIX`).
- **26-oct-2025**: se le pidió elegir entre A, B y C para los 5 problemas de streaming (`FINAL_PLAN`). La respuesta no está documentada en este lote.
- **20-nov-2025**: exigió «documéntate bien… antes de modificar algo». Eligió **Selector** (la opción recomendada) para el parpadeo. Opinó que con RxDart (v1) el componente funcionaba bien y que Provider/`notifyListeners` «ha sido un dolor de cabeza» (`HORSE_IMAGE_FLICKERING_*`, `HORSE_COLOR_FLICKERING_FIX`).
- **25-nov-2025**: certificó el fix de los taps en landscape: «ya quedó».
- **28-nov-2025**: certificó el arreglo de compartir caballos: «Listo, ya quedó, excelente».
- **Dic-2026, pendientes de decisión de producto** (informes de oct y nov):
  1. Qué hacer con los 558 usuarios bloqueados por el gate de correo (20 tienen workouts).
  2. Qué hacer con los 13 lapsos que solo existen en 3 teléfonos.
  - El servidor no se tocó para esto porque «es una decisión de producto, no técnica».

## Defectos encontrados, causa y cómo se resolvieron

1. **No se enviaba el token FCM**: `_sendTokenToServer` era un stub. Además, la llave JWT era `ea_token` en vez de `wa_token` y el campo era `token` en vez de `fcmToken`. Se corrigió y se agregó el reintento después de autenticar (17-oct).
2. **La navegación desde la notificación fallaba**: `mdl_notification.dart:160` leía `idWorkout` y el backend manda `workoutId`. Se corrigió la llave (17-oct).
3. **`getWorkoutImage is not defined`**: la función estaba definida dentro de `saveNotificationToDatabase`. Se movió al nivel del módulo (18-oct, PM2 restart #36).
4. **El push no llegaba a Dellys**: 7 éxitos y 7 fallos con `registration-token-not-registered`, por tokens acumulados (26 de Luis, 14 de Dellys desde 2023). Se borraron con SQL a mano dejando los 3 más recientes por usuario según `lastAccessDate`.
   - Un intento de parchar con `sed` tumbó el servidor (`BABEL_PARSE_ERROR`).
   - La limpieza automática quedó propuesta, no hecha.
5. **iOS mostraba el push sin título, cuerpo ni sonido**: faltaba el bloque `apns`. Se agregó (18-oct, restart #28).
6. **«Workout not found» al tocar la notificación**: el workout todavía no estaba en local. Se fuerza `syncNow()` antes de cargarlo.
   - Riesgo anotado en el mismo doc: `syncNow` podría hacer solo PUSH y no PULL.
7. **No salía el push de GO LIVE**: se llamaba `sendPushNotification({token, data})` y la firma es `{userIds, payload}`. Corregido (22-oct, restart #19).
8. **GO LIVE decía «no compartido»**: `isHorseShared` contaba en `userhorse_local`, que solo tiene la fila del usuario logueado. Se pasó al API (22-oct).
9. **Lapsos duplicados**: `stopStream` copiaba los lapsos a `workouttime` y luego `sync_service` los volvía a insertar con otro `id`.
   - Fix #4 (chequeo en `stopStream`) no sirvió por el orden en que ocurren las cosas.
   - Fix #5 sí: `createWorkoutTime` revisa `(idWorkout, lap)` y responde **200** «skipped duplicate» en vez de 201. Certificado el 23-oct con 4 lapsos y 0 duplicados (restart #6).
   - Ese mismo día también se certificaron: triggers MySQL con milisegundos (antes daban 500), sync inmediato con FCM y copia de lapsos en `stopStream`.
10. **403 en los lapsos de un workout recién creado** (condición de carrera con `checkWorkoutPermission`). Los lapsos se eliminaban de la cola como «huérfanos» y se perdían. Se resolvió mandando `times[]` dentro del CREATE (14-oct).
11. **La sync inicial fallaba con `userhorse_local has no column createdBy`**: SQLite v8 con migración drop/recreate que rellena `createdBy=idUser` (15-oct).
12. **`sync_service` mapeaba mal los caballos**: le faltaban 5 campos, usaba `dam` en vez de `dame`, buscaba un `permissions[]` que no existe, metía `owner`/`trainer` que no existen, tenía `userId` duplicado, no tenía los fallbacks y no manejaba `media` anidada. Se alineó con `initial_sync_service` (19/19 campos, 18-oct).
13. **Usuario nuevo veía «Sincronización Fallida… 404»**: 404 en caballos o workouts ahora se trata como lista vacía, detectado de 3 formas (`statusCode==404`, toString, o el mensaje contiene "404"). Los demás errores se relanzan (4-nov).
14. **Payloads v1.0 (`type` en vez de `typeElement`) causaban cierres o navegación rara**: lista blanca `new_workout|stream_workout|schedule_workout|calendar_workout`, sin `default`, y errores atrapados en silencio. En la lista de notificaciones se muestran avisos al usuario (18-oct).
15. **Overlay pegado en pantalla completa**: los `return` tempranos antes del `try` no apagaban `_isCustomLoader`, porque el `finally` no corre. Se apagan ambas banderas en cada salida (19-oct).
    - Ese mismo día se corrigieron, según la lista del doc: falta de spinner en modo normal, carrera de duplicados (bandera síncrona), duplicados en PULL (`ConflictAlgorithm.abort`) y diálogo de carga FCM pegado.
16. **Parpadeo del color del caballo**: `_cachedHorseColor` arrancaba en Brown en `initState` y había un doble `setState`. Se quitó la inicialización prematura. Fase 2: `Selector<ChronometerProvider,String>` alrededor de `TimerClock` (`chronometer_page.dart:991-1032`) (20-nov).
    - El doc dice que un fix anterior «supuestamente resuelto» no funcionó.
17. **Volumen UP errático en iPhone 17 Pro (iOS 26)**: con el volumen en el tope no hay callback. Se ajusta a 15/16 o 1/16, se ignora el primer evento (una bandera reemplazó un retraso de 1.500 ms que no era confiable), se restaura el volumen después de cada pulsación, se agregaron 3 chequeos de `mounted` y la guarda `_isInitializingVolumeButtons`, porque `didChangeDependencies` registraba 3 o más listeners en paralelo (21-nov).
18. **Taps muertos en landscape**: un `Positioned left:0, right:0` con `HitTestBehavior.opaque` bloqueaba toda la franja. Se cambió a un `Row(mainAxisSize.min)` centrado (25-nov).
19. **Caballo compartido invisible por más de 20 min y luego «Blocked»**: el deep link no lo guardaba en local y `syncHorsePermissions` lo bloqueaba porque el API todavía no lo devolvía. Se guarda en local y hay una ventana de 5 min (28-nov). En el caso «Etnico» todo resultó estar bien; solo se agregaron logs.
20. **Location siempre `false` en iOS**: `permission_handler` (`locationWhenInUse`) no reporta bien en iOS. Se usa Geolocator (18-oct).
21. **iOS en RELEASE no recibe push** aunque Firebase devuelve SUCCESS: `apsd` cachea los tokens. Se resuelve reiniciando el iPhone (alternativa: apagar y prender las notificaciones). Validado el 27-oct con Dellys. Se creó `POST /api/test/fcm-by-user` (restart #8).
22. **Reintentos infinitos de sync** (detectado el 1-dic-2026): 7 workouts de otros usuarios, sin caballo, guardados en la base local de 3 teléfonos (Iván, lozaracing, Luis). La app toma «no autorizado» en el UPDATE como «no existe» y entonces intenta CREATE, que choca. La cola no tiene tope: 365 rechazos.
    - Se corrigió solo en el servidor, con 3 ramas: dueño → completa lapsos; ajeno sin faltantes → confirma; ajeno con faltantes → rechaza a propósito y registra.
    - Regla: «confirmar solo cuando esté demostrado que no hay nada que perder». 4 casos resueltos y 3 protegidos (13 lapsos).
23. **Sitio `equitimecronometro.com` caído 26 h** (11-12 nov 2026): el SSL no se renovó porque GoDaddy borró el registro DNS `www` y la renovación falló en silencio desde el 12-oct. La app no se vio afectada porque usa otro dominio.

## Pendientes y deuda que quedaron abiertos

- **Problemas de streaming** (`FINAL_PLAN`, 26-oct):
  - El viewer no se entera cuando cambia el starting point.
  - El ícono del caballo no refleja `isRunning` en el viewer.
  - **La media subida durante el stream no se notifica**; se propuso un singleton `ChronometerProvider.instance`.
  - **`notifyWorkoutExecuted` solo corre en POST, no en PUT**.
  - En este lote no consta si se resolvieron.
- **Tokens FCM**: no hay limpieza automática de inválidos (la opción 1 quedó recomendada), ni cron de 90 días, ni borrado del token al cerrar sesión. La tabla `usertoken` no tiene `deviceId` en lo documentado.
- **iOS RELEASE**: documentar el reinicio, poner un FAQ o banner en la app.
- `POST /api/test/fcm-by-user` (temporal) sigue expuesto. No consta que se haya quitado.
- `INITIAL_SYNC_404_DEBUG` quedó como debug «temporal» con triple chequeo; la simplificación está pendiente.
- **Textos fijos sin traducir**:
  - `'Location'` en `cmp_permission`.
  - Avisos en inglés en `notifications_page` («This notification has no additional details to show», «This is an older notification format…»).
  - Faltan claves `firstName`, `personalInformation`, `pendingSync`, `discardChanges`.
- No hay tests unitarios ni de integración (`IMPLEMENTATION_COMPLETE` solo los planea). Casi todos los fixes quedan «pendiente de testing / hot restart».
- **Informes 2026**:
  - Gate de correo con 546 → 558 bloqueados y una tasa de verificación cercana al 5 %.
  - La migración SQLite v12→v13 del gate solo está certificada en iOS.
  - No se confirma si la build 152 llegó a producción, ni si se pausó la 151 en la pista abierta de Play.
  - Falta alerta de renovación SSL. Disco del servidor al 78 %.
  - Razón social vieja en el sitio.
  - La app debe distinguir 401/403 de 404 (requiere una versión nueva).
  - Los 13 lapsos huérfanos esperan decisión.
- Último commit de Flutter: 28-ago-2026. No hubo desarrollo en oct ni nov 2026 (capacidad dedicada a eAuction).

## Para la 2.5: conservar / mejorar / no repetir

**Modo desconectado y sincronización**
- **Conservar**:
  - Escribir primero en local y encolar (patrón Repository → Provider → `sync_queue`).
  - Workout y lapsos atómicos en un solo request.
  - Idempotencia por la llave natural `(idWorkout, lap)` con respuesta 200 en duplicados.
  - Regla del servidor: «confirmar solo cuando esté demostrado que no hay nada que perder».
- **Mejorar**:
  - Hacer idempotente la creación del workout por su `id` de cliente (upsert), en vez de UPDATE→fallback CREATE.
  - **Nunca interpretar 401/403 como 404.**
  - Tope de reintentos con backoff y un estado terminal «necesita atención», sin borrar datos.
  - Eliminar los «lapsos huérfanos que se borran de la cola», que en 2.3.1 causó pérdida real.
  - Un solo mapeo servidor↔local compartido entre la sync inicial y la incremental (en 2.3.1 eran dos y divergieron).
  - El contrato del API debe ser explícito: `dame` y `permissions` aplanados.
- **No repetir**:
  - Workouts ajenos y sin caballo en la base local de otro usuario.
  - Depender de un PULL cada 5 min para cosas que el usuario espera ver de inmediato.
  - Workouts sin lapsos que existen en el servidor pero no se ven.

**Recuperar la data al cambiar de teléfono**
- 404 = vacío.
- Paginación a 100.
- Media lazy (solo URLs).
- Progreso por etapas.
- El esquema local versionado necesita migraciones probadas **en Android e iOS**: el gate v13 solo se probó en iOS, y la v8 se hizo con drop/recreate.

**Sesión y aparatos**
- La regla 2.5 es «un usuario por equipo». En 2.3.1 se acumularon 26 tokens por usuario.
- Registrar un token por instalación/aparato con `deviceId` (la propuesta `fcmtoken` con `UNIQUE(idUser, deviceId)` era mejor que el `usertoken` real).
- Al hacer logout, borrar el token y limpiar la base local.
- Desactivar el token automáticamente con `registration-token-not-registered`.
- Llave JWT única (`wa_token`), documentada.

**Permisos**
- Location vía Geolocator en ambas plataformas.
- Una pantalla de permisos con el estado real.
- La app funciona degradada sin permiso (por ejemplo, sin clima).
- `SCHEDULE_EXACT_ALARM` para los avisos de los agendados.

**Notificaciones**
- **Conservar**:
  - Lista blanca de `typeElement`, validación defensiva del payload, persistir el push en local y bloque `apns` completo con `thread-id`.
  - Push a los usuarios de `userhorse`, sin incluir al autor.
- **Mejorar**:
  - Disparar también al actualizar (PUT) un workout ejecutado.
  - Abrir el workout desde una notificación sin depender de un sync bloqueante: deep fetch del workout por id.
- **Documentar** para soporte el reinicio necesario en iOS RELEASE.

**Compartir**
- `isHorseShared` debe usar la fuente del servidor o una lista local de usuarios compartidos que se sincronice.
- Al aceptar un share, guardar en local de inmediato. Revisar la ventana de 5 min: es frágil; mejor un estado «pendiente de confirmar».
- Revocación → `Blocked` sin borrar.

**Media**
- Cuando hay streaming, la media nueva debe notificarse al stream (pendiente en 2.3.1).
- Que `getWorkoutImage` tome el primer image/video para la miniatura del push.

**Interfaz del cronómetro**
- Evitar rebuilds de página completa: usar Selector o ValueNotifier, como pidió Luis tras comparar con RxDart.
- Toda salida temprana debe limpiar todas las banderas de carga.
- Los `GestureDetector` opacos deben ser mínimos.
- Volumen: guardas contra init en paralelo y restaurar el volumen.

**Proceso**
- No parchar producción con `sed`.
- Nada de credenciales en los docs: en este lote hay contraseña de MySQL, IP, ruta de llave SSH y correos en claro.

## Contradicciones entre documentos

- **Tabla y endpoint de tokens**: la propuesta del 16-oct (`FCM_PUSH_NOTIFICATIONS_PROPOSAL`, `FCM_QUICK_REFERENCE`) define la tabla `fcmtoken` y `POST /api/user/fcm-token`. Lo implementado (17-oct, `FCM_SESSION_COMPLETE`, `FIREBASE_ADMIN_SDK_SETUP`) es `usertoken` con `tokenType ENUM('device','fcm')` (335 tokens migrados) y **`PUT /api/user/fcm-token`**. Vale lo del 17-oct.
- **Nombres de tipos**: el Quick Reference usa `WORKOUT_SCHEDULED/EXECUTED/LIVE`; el backend real usa `schedule_workout`, `new_workout`, `stream_workout`/`stream_start`. La whitelist de `main.dart` (18-oct) no incluye `stream_start`, que es lo que envía el backend (22-oct), así que el tap sobre el push de GO LIVE podría ignorarse. Es una inconsistencia sin resolver en el lote.
- **Fase 2 de FCM**: el 17-oct se dice «⏸️ pendiente, Admin SDK no instalado»; el 18-oct ya está «Firebase Admin SDK inicializado» y desplegado. Vale lo del 18-oct.
- **Rutas del Admin SDK**: `FIREBASE_ADMIN_SDK_SETUP` usa `src/libs/firebase-admin.js` en el repo local; la propuesta usa `src/config/firebase.config.js` en el droplet. Proyecto Firebase: `eworkout-push-notifications` (setup) contra `equitime-chronometer` (propuesta, «reemplazar»).
- **Workout sin caballo**: la propuesta dice que no se notifica; el fix del 18-oct espera una notificación «Unassigned».
- **Fuente de verdad de `isHorseShared`**: el 22-oct consulta el API; `FCM_STREAMING_FIX` (mismo día, más temprano) cita la versión SQLite en `horse_repository.dart:907-936`. Vale el fix de las 20:45.
- **Campos de `horse_local`**: `HORSE_SCHEMA_VALIDATION` (18-oct) incluye `owner`/`trainer` como columnas SQLite; `HORSE_SYNC_FINAL_VALIDATION` (posterior, mismo día) dice que **no existen** y los quita. Vale la segunda. También difieren los tipos: `weight decimal(5,2)` contra `(6,2)` y `registrationNumber varchar(255)` contra `(100)`.
- **id de `userhorse_local`**: la propuesta del fix usa UUID v4; lo aplicado es el compuesto `${userId}_${horseId}`. Vale lo aplicado.
- **Fecha del restart del Fix #5**: `LAP_DUPLICATION_FIX` lo fecha el 23-oct a las 11:47, pero el nombre del backup dice `20251022_114732`. Es inconsistente.
- **Textos fijos**: `HARDCODED_TEXT_CLEANUP` (10-nov) certifica «cero textos fijos visibles al usuario», pero `LEGACY_PAYLOAD_VALIDATION` (18-oct) y `LOCATION_PERMISSION_FIX_2025_10_15` muestran strings en inglés fijos que no figuran como corregidos.
- **Estado del último lapso en streaming**: `FINAL_PLAN` dice «ya implementado»; los docs previos lo trataban como un problema. Más reciente: `FINAL_PLAN` (26-oct).
- **`INITIAL_SYNC_GUIDE`** describe la integración con RxDart (`rxd_user`, `singin.dart`) y endpoints inexistentes. Es anterior a la arquitectura Provider. Es dato histórico, no verdad.
- **«100 % funcional / production ready»**: se repite en casi todos los docs de oct-nov 2025 junto a «pendiente de testing». Los informes de 2026 (lo más reciente) muestran defectos de sync vivos durante meses (reintentos infinitos, lapsos solo en el teléfono).
