# Lectura 2.3.1 — lote 03: notificaciones push (FCM), notificaciones locales, persistencia y navegación desde notificaciones

## Archivos leídos completos

Los 21 archivos están en `v2.0/eworkout/docs/`. Los leí todos de principio a fin.

1. `FCM_IMPLEMENTATION_READY_STATE.md` (16-oct-2025). Estado del sistema de notificaciones antes de FCM: 3 capas (LOCAL, PUSH, PULL), tabla `notification_local`, endpoints que ya existían y lo que faltaba.
2. `FCM_IMPLEMENTATION_PLAN_V2.md` (16-oct-2025, "Aprobado por: User"). Plan original con 3 casos de uso (programado, ejecutado, en vivo), payloads `type: WORKOUT_*`, tabla `fcmtoken`, `FCMService` y endpoints `notify-*`. **Contiene una credencial en claro** (contraseña de MySQL root).
3. `FCM_NOTIFICATION_PERSISTENCE_FLOW.md` (16-oct-2025, v3.0). Propone guardar cada notificación en MySQL antes de mandar el push y sincronizar desde el cliente con `GET /api/user/notifications` y `PATCH`.
4. `FCM_PHASE1_IMPLEMENTATION_LOG.md` (16-17 oct-2025). Fase 1 desplegada: `fcm.service.js` crea notificaciones en MySQL al programar un workout. **Contiene una credencial en claro** (contraseña MySQL en la línea de `mysql -p`).
5. `FCM_PHASE1_COMPLETE_2025_10_17.md` (17-oct-2025). Fase 1 certificada para programado y ejecutado; envío atómico de los lapsos junto con el workout; patrón UPSERT. Trae el correo de una tercera persona (omitido).
6. `FCM_PHASE2_PLAN.md` (17-oct-2025). Plan de la Fase 2: columna `user.fcmToken`, `PUT /api/user/fcm-token`, `FCMTokenService` y `PushNotificationHandler` nuevos.
7. `FCM_PROJECT_STATUS.md` (17-oct-2025). Estado al 95%: backend listo, tabla `usertoken` con 335 tokens migrados, y `_sendTokenToServer()` todavía comentado.
8. `FCM_FLUTTER_APP_CERTIFICATION.md` (17-oct-2025). Certificación de la configuración Firebase en Android e iOS. El envío del token aparece pendiente.
9. `FCM_FLUTTER_COMPLETE_CERTIFICATION.md` (17-oct-2025). Fase 1 al 100% y Fase 2 al 80%. Dice que los handlers usan tipos viejos (`type`) y que deben pasar a `typeElement`.
10. `FCM_PHASE3_TOKEN_SEND.md` (17-oct-2025). Envío del token desde el cliente y el endpoint `updateFcmToken` del backend. **Contiene credenciales en claro** (contraseña de la cuenta de Luis y contraseña de MySQL).
11. `FCM_PHASE3_FIXES_APPLIED.md` (17-oct-2025). Cambio de la clave `ea_token` a `wa_token`, del campo `token` a `fcmToken`, y nuevo `retrySendTokenToServer()` tras login, registro y refresh. **Contiene credenciales en claro** (las mismas).
12. `FCM_PHASE4_HANDLERS.md` (17-oct-2025). Plan de handlers del lado cliente (`_handleWorkoutScheduled` con notificaciones locales, etc.) y un `fcm-push.service.js` que nunca se creó.
13. `FCM_PAYLOAD_CERTIFICATION.md` (17-oct-2025). Revisión de `mdl_notification.dart`: encontró `idWorkout` donde el backend manda `workoutId`.
14. `FCM_PAYLOAD_FIX_APPLIED_2025_10_17.md` (17-oct-2025). Corrección de esa línea en `mdl_notification.dart:160`.
15. `FCM_PHASE2_CERTIFICATION.md` (17-oct-2025). Descubre que `push-notification.service.js` y `libs/firebase-admin.js` ya existían; solo faltaba llamarlos.
16. `FCM_PHASE2_APPLIED_2025_10_17.md` (18-oct-2025 01:19). Se agregan las llamadas a `sendPushNotification()` en `fcm.service.js`, sin esperar el resultado.
17. `FCM_HANDLERS_CONSOLIDATED_2025_10_18.md` (18-oct-2025). Se borra código muerto y se crea `_navigateFromNotification()` único para push y notificaciones locales.
18. `FCM_IOS_APNS_FIX_2025_10_18.md` (18-oct-2025). Se agrega el bloque `apns` (prioridad 10, `contentAvailable`, `mutableContent`) y el bloque `android` al mensaje.
19. `FCM_CUSTOM_SOUND_2025_10_18.md` (18-oct-2025). Sonido propio `first_call` (`.caf` en iOS, `.mp3`/`.wav` en Android).
20. `FCM_LOADING_DIALOG_FIX_2025_10_19.md` (19-oct-2025). Diálogo de carga que se quedaba pegado al tocar una notificación; agrupación por `thread-id`, `collapseKey` y `tag`.
21. `FCM_NOTIFICATIONS_COMPLETE_FIX_2025_10_20.md` (20-oct-2025). Faltaba la llave APNS en Firebase Console; `imageUrl` sin `https://`; se prioriza imagen sobre video; limpieza automática de tokens; overlay pegado al grabar video. **Contiene identificadores de la llave APNS** (Key ID y Team ID, omitidos).

Varios documentos también traen la IP pública del droplet, rutas de llaves SSH y el correo de la cuenta de servicio de Firebase. Los omití todos.

## Funciones y comportamiento de la app y del API

### Arquitectura final de notificaciones (lo que quedó funcionando al 20-oct-2025)

Hay tres canales (`FCM_IMPLEMENTATION_READY_STATE.md`):

1. **Notificaciones LOCALES.** Al programar un workout en el calendario, `calendar_addevent.dart` (líneas 287-398) ejecuta `_scheduleWorkoutNotification()`:
   - primero revisa los permisos (`checkNotificationPermission`, `checkScheduleExactAlarmPermission`);
   - programa dos avisos con `LocalNotificationService.showScheduledNotification()`, uno 5 minutos antes ("⏰ Workout Starting Soon") y otro a la hora exacta;
   - guarda una fila en `notification_local`.

   En Android usa `AndroidScheduleMode.inexact` ("Samsung compatible") y valida `SCHEDULE_EXACT_ALARM` en Android 12+. En iOS usa el sonido `first_call.caf`. El paquete `timezone` maneja la zona horaria. El tipo de payload local es `typeElement: calendar_workout`.

2. **PUSH (FCM).** El backend lo envía al crear un workout. El cliente lo recibe así:
   - En primer plano: `FirebaseMessaging.onMessage` llama a `PushNotifications.showSimpleNotification()`. Esta función descarga la imagen (máximo 5 MB, BigPictureStyle en Android, attachment en iOS), muestra una notificación local en el canal `equitime_chronometer_id` y llama a `_savePushNotificationToDatabase()`, que la guarda en SQLite. Los archivos temporales se borran a los 5 minutos.
   - En segundo plano: `_firebaseBackgroundMessage` (con `@pragma('vm:entry-point')`) solo inicializa Firebase y registra en el log. **No guarda nada.**
   - Al tocar la notificación: `onMessageOpenedApp` (app en segundo plano) o `getInitialMessage()` (app cerrada, con un `Future.delayed` de 2 s) llaman a `_handleNotificationTap()`.

3. **PULL.** `SyncService._pullNotificationsFromServer()` (`sync_service.dart:1003-1106`) corre cada 5 minutos. Hace `POST /api/user/fetchallnotifications` con `{idUser, page:1, limit:100, isNew:0}`. Si la notificación no existe localmente la inserta; si cambió el estado la actualiza; si es igual la salta. El badge usa `POST /api/user/fetchtotalnotification`.

**UI.** `NotificationsPage` (Provider) tiene paginación, búsqueda, filtros y badge. Al tocar una notificación, `_handleNotificationTap()` (`notifications_page.dart:185-205`) la marca como leída de forma optimista y navega según el tipo (`notifications_page.dart:207-272`). Si el workout ya no existe, muestra el error `S.of(context).workoutNotFoundDeleted`.

### Repositorio local (`notification_repository.dart`)

Métodos: `getLocalNotifications`, `getNotifications` (paginación y búsqueda), `getUnreadCount`, `markAsRead`, `markAllAsRead`, `deleteNotification` y `upsertNotification`.

`markAsRead` (líneas 129-170, corregido el 15-oct):
- escribe `status=1`, `syncStatus=pending` y `lastAccessDate`;
- encola en `sync_queue` `{idNotification, isNew:0}`.

Después, `_syncNotificationUpdate()` (`sync_service.dart:757-779`) manda esa cola a `PUT /api/user/setstatusnotification`.

### Endpoints de notificación en el API (los que existen de verdad)

`/api/user/fetchallnotifications` (POST), `/fetchnotification` (POST), `/fetchtotalnotification` (POST), `/setstatusnotification` (PUT), `/deletenotification` (DELETE) y `PUT /api/user/fcm-token` (con `checkauth` y el Joi `fcmTokenSchema {fcmToken: required, platform: ios|android}`).

`updateFcmToken` hace INSERT en `usertoken (id uuid, idUser, token, tokenType='fcm')` solo si no existe ya el par (idUser, token). Si existe, solo deja un log "already exists" (`FCM_PHASE3_TOKEN_SEND.md`).

### Servicios del backend (Node/Express, PM2 `api_echronometer`, puerto 4200)

- **`src/libs/firebase-admin.js`.** Inicializa `firebase-admin@13.5.0` desde `FIREBASE_SERVICE_ACCOUNT_BASE64` o desde `FIREBASE_SERVICE_ACCOUNT_PATH` (en producción se usa el archivo `config/firebase-service-account.json`). Exporta `messaging` e `isInitialized()`. Se importa en `app.js:22`. El proyecto Firebase es `eworkout-push-notifications`.
- **`src/services/push-notification.service.js`.** Expone `sendPushNotification({userIds,title,body,payload})` y `sendPushToUser`. Hace lo siguiente:
  - si Firebase no está inicializado, sale sin error;
  - consulta `SELECT DISTINCT idUser, token FROM usertoken WHERE idUser IN (?) AND tokenType='fcm'`;
  - convierte el payload a strings;
  - envía con `messaging.sendEachForMulticast`;
  - devuelve `{sent, failed, totalUsers, totalTokens}`.

  Desde el 18 y 20 de octubre además:
  - agrega los bloques `apns` y `android`;
  - calcula un `threadId` y lo pone en `thread-id`, `apns-collapse-id`, `collapseKey` y `tag`;
  - usa el sonido `first_call`;
  - borra solo los tokens inválidos: `DELETE FROM usertoken WHERE token IN (?) AND tokenType='fcm'` cuando el error contiene `Requested entity was not found`, `registration-token-not-registered` o `invalid-registration-token` (líneas 162-198).
- **`src/services/fcm.service.js`.**
  - Constantes `NOTIFICATION_TYPES = {WORKOUT_SCHEDULED:"schedule_workout", WORKOUT_EXECUTED:"new_workout", WORKOUT_LIVE:"stream_workout"}`.
  - Funciones de apoyo: `getUserInfo`, `getHorseName` (devuelve "Unassigned" si no hay caballo), `getWorkoutSharedUserIds` (si hay caballo, todos los de `userhorse`; si no, solo `workout.createdBy`) y `getWorkoutImage()`.
  - `saveNotificationToDatabase()` (líneas 96-136) genera `idNotification = notif_<uuid>` con `status 0`.
  - `notifyWorkoutScheduled()` (líneas 143-192) y `notifyWorkoutExecuted()` (líneas 194-250) excluyen a quien disparó el evento, guardan en MySQL y luego llaman a `sendPushNotification()` sin esperar (`.catch` sin bloquear).
  - Títulos y cuerpos: "🗓️ Workout Scheduled" / "<Nombre> scheduled a workout for <Caballo> on <Fecha>". Para el ejecutado, el título se documenta primero como "🏇 Workout Completed" y al final como "Workout Completed", con el cuerpo "<Usuario> completed a workout for <Caballo> on <Fecha>".
- **`workout.controller.js` `createWorkout()`** (líneas 639-667). Después del `COMMIT`:
  - si `isCalendar===1`, llama a `notifyWorkoutScheduled`;
  - si `isCalendar===0`, llama a `notifyWorkoutExecuted`.

  Ambas van en un try/catch que no bloquea la respuesta 201.

### Payloads reales (`fcm.service.js` líneas 171-179 y 231-239)

- Programado: `{typeElement:"schedule_workout", workoutId, idHorse, horseName, scheduledDate, scheduledBy, scheduledByName}`.
- Ejecutado: `{typeElement:"new_workout", workoutId, idHorse, horseName, executedDate, executedBy, executedByName, imageUrl}`. `imageUrl` aparece en el log del 20-oct.
- En vivo (futuro): `streamUrl`, `streamBy`, `streamByName`.
- El push añade `timestamp`.

### Modelo cliente (`mdl_notification.dart`)

- Enum `NotificationType {newWorkout, streamWorkout, scheduleWorkout, upgradeApp, general}`.
- El getter `type` (líneas 125-141) lee `payload['typeElement']` en minúsculas.
- `typeDisplayName` (líneas 143-156).
- Getters de apoyo (158-164): `horseId←idHorse`, `workoutId←workoutId` (corregido), `horseName`, `workoutDate←date` (incompleto), `iosUrl`, `androidUrl`.
- `_parsePayload()` (209-264) decodifica hasta 5 niveles de JSON metido dentro de strings y quita comillas escapadas.

### Navegación consolidada (`main.dart`, 18-oct; líneas 157-279)

`_handleNotificationTap(RemoteMessage)` y `_handleLocalNotificationTap(String payload)` llaman ambos a `_navigateFromNotification(data)`:

- `new_workout` / `stream_workout` van a `/workout-detail {workoutId, horseId}`. El 19-oct esto cambió a `/workoutcarousel {initialWorkout}`.
- `schedule_workout` / `calendar_workout` cargan el workout de SQLite con `WorkoutRepository.getWorkoutById` y van a `/chronometer {workout}`. Si no existe, van a `/calendar`.
- Cualquier otro tipo va a `/notifications`.

El 19-oct (`FCM_LOADING_DIALOG_FIX_2025_10_19.md`) el flujo de tap pasó a mostrar un diálogo de carga y forzar `syncService.syncNow()` antes de buscar el workout en SQLite (líneas 286, 386-455). Antes de esto, la versión del 16-oct revisaba `isLoggedIn` en storage y mandaba a signin si no había sesión.

### Token del dispositivo (cliente)

`initializeNotifications()` (líneas 27-39) llama, en orden, a `init` (permisos), `localNotificationsInit`, `createNotificationChannel` y `getDeviceToken()` (líneas 65-114).

`getDeviceToken()`:
- en iOS exige primero `getAPNSToken()`;
- hace 4 reintentos cada 10 s;
- no reintenta en el simulador;
- llama a `_sendTokenToServer()` (líneas 117-156), que lee `wa_token` de `FlutterSecureStorage`, sale en silencio si no hay JWT, y hace `PUT https://api.echronometer.gelfensteinfarm.com/api/user/fcm-token {fcmToken, platform}`, aceptando 200 o 201.

`retrySendTokenToServer()` (líneas 158-175) se llama sin esperar resultado después de `signIn()` (`api_database_service.dart:352`), `signUp()` (:490) y `refreshToken()` (:578).

### Configuración de plataformas

- Paquetes: `firebase_core ^3.15.1`, `firebase_messaging ^15.2.9`, `flutter_local_notifications ^19.4.2`.
- Android: compile/target SDK 35, min SDK 23, permiso `POST_NOTIFICATIONS`, metadatos del canal e ícono FCM por defecto, `com.google.gms.google-services`.
- iOS: `UIBackgroundModes` con fetch y remote-notification; `FirebaseAppDelegateProxyEnabled=false`; `AppDelegate.swift` asigna `Messaging.messaging().apnsToken = deviceToken` y pide alert/badge/sound.
- Bundle y package: `com.stelliscorp.eworkout`.

### Sonido personalizado (18-oct)

- iOS: `ios/Runner/first_call.caf` (1,44 MB, unos 10 s, registrado en el pbxproj). El backend manda `aps.sound: 'first_call.caf'`.
- Android: `res/raw/first_call.mp3` (131 KB) y `.wav`, con `keep.xml` `tools:keep="@raw/*"`. El backend manda `sound:'first_call'` y `defaultSound:false`.

### Sincronización de workouts relacionada (`sync_service.dart` `_syncWorkout()`, líneas 437-551)

- **UPSERT:** primero intenta PUT `/api/workout/:id` y, si responde 403/404, hace POST `/api/workout/`.
- Los lapsos pendientes de `sync_queue` (`entityType='workouttime'`) se filtran por `idWorkout`, se ordenan por `lap` y viajan en `apiData['times']` en el mismo request. Después se marcan con `syncStatus=1` y `syncedAt`.
- Un workout con media en `syncStatus=0` se salta (espera a que suba la media).
- `weatherData` se parsea tanto si llega como String como si llega como Map.

## Reglas de negocio y del dominio

- **Quién recibe.** Solo los usuarios con acceso al caballo (`userhorse.idHorse`), sin incluir a quien programó o ejecutó. Nadie se notifica a sí mismo. Un workout sin caballo (`idHorse=""`) no notifica a nadie porque el único destinatario sería el creador, que se excluye. Un caballo de un solo usuario tampoco genera notificación.
- **Programado contra ejecutado.** Lo decide `workout.isCalendar`: 1 es programado (`schedule_workout`), 0 es ejecutado (`new_workout`). Al ejecutar un workout programado, el cliente actualiza `isCalendar=0` junto con `workoutTime`, `media` y `weatherData`.
- **Recordatorios.** Un workout programado genera 2 notificaciones locales en el aparato de quien lo programa: 5 minutos antes y a la hora exacta. El plan decía que los demás usuarios compartidos también agendarían esos 2 avisos locales al recibir el push, pero eso **no quedó implementado**: el tap solo navega al cronómetro.
- **Lapsos** (`workouttime`): `lap` "01, 02…", `time` es el parcial (`00:00:11.00`), `total` el acumulado, `speed` en km/h con 3 decimales. Ejemplo real: 5 lapsos con velocidades entre 31,776 y 59,892 km/h.
- **Validación del API.** `workoutType` se compara sin distinguir mayúsculas. `surface` se pasa a minúsculas ("dirt" o "turf"). `idHorse` acepta null o vacío. Tipos de workout citados: Breezing, Gallop, Handily, Work.
- **Estado de lectura.** En MySQL y SQLite, `status` vale 0 (no leída) o 1 (leída). El parámetro `isNew` del API va **al revés**: 1 es no leída y 0 es leída.
- **Agrupación en el sistema operativo** (`thread-id`): `workout-<idHorse>` (o `workout-unassigned`) para programados y ejecutados, `stream-workouts`, `app-updates` (`upgrade_app`) y `general-notifications`.
- **Imagen de la notificación.** Se elige primero una imagen y, si no hay, un video. Tamaños típicos de la media de un workout en iOS: video mp4 de unos 12 MB, jpg de unos 2,65 MB y m4a de unos 124 KB, guardados en DigitalOcean Spaces (`eworkoutspace.sfo3…`). Límites de FCM según los docs: Android 1 MB recomendado, iOS 10 MB con extensión y unos 100 KB sin ella.
- **Usuarios de prueba.** Luis prueba en Android (dispositivo `RFCW60LTWBZ`) y Dellys en iOS. Caballos de prueba: Tornado, Cristal y Chamizal.

## Decisiones de Luis (con fecha y fuente)

- **16-oct-2025.** Aprobó el "Plan de Implementación FCM v2.0" con los 3 casos de uso (`FCM_IMPLEMENTATION_PLAN_V2.md`, "Aprobado por: User"). Del plan se conservaron la idea de notificar a todos los usuarios compartidos sin incluir a quien dispara, los tipos programado, ejecutado y en vivo, y que el envío no bloquee. Se descartaron la tabla `fcmtoken` y los endpoints `notify-*`.
- **16-17-oct-2025.** Estrategia incremental en 4 fases: el backend crea en MySQL, luego envía FCM, el cliente envía el token y el cliente maneja los payloads. Cada fase es independiente (`FCM_IMPLEMENTATION_READY_STATE.md`). Luis figura como co-desarrollador (`FCM_PHASE1_COMPLETE_2025_10_17.md`).
- **17-18-oct-2025.** Ante la pregunta "¿Aplicar fix ahora (25 min) o después?" se aplicó de inmediato (`FCM_PHASE2_APPLIED`, 18-oct 01:19). También se completaron los handlers antes de tener el backend listo (`FCM_FLUTTER_COMPLETE_CERTIFICATION.md` planteaba esa disyuntiva).
- **18-oct-2025.** Sonido propio `first_call` para todos los push (`FCM_CUSTOM_SOUND_2025_10_18.md`).
- **20-oct-2025.** Se reutilizó la llave APNS (.p8, producción) de la cuenta Apple de eAuction y se borró de Firebase la app iOS duplicada `com.stelliscorp.eworkout.eworkout` (`FCM_NOTIFICATIONS_COMPLETE_FIX_2025_10_20.md`).
- **20-oct-2025.** Próxima sesión anunciada: Universal Links / App Links para compartir caballos y workouts.

Ningún documento de este lote registra textualmente una decisión de Luis sobre política de sesión, varios aparatos ni modo desconectado.

## Defectos encontrados, causa y cómo se resolvieron

1. **El token FCM nunca llegaba al servidor** (17-oct). `_sendTokenToServer()` corre al arrancar la app, antes del login, cuando todavía no hay JWT, y no había reintento. Se resolvió con `retrySendTokenToServer()` después de signIn, signUp y refreshToken (`FCM_PHASE3_FIXES_APPLIED.md`). Antes de eso el método estaba directamente comentado (`FCM_PROJECT_STATUS.md`).
2. **Clave de storage inconsistente.** Se usaban `ea_token`, `jwt_token` y `token`. Se unificó en `wa_token` en `api_database_service.dart:60`, `push_notification_service.dart:121` y `upload_media_file_service.dart:25,281`.
3. **El cuerpo del request no coincidía con el Joi.** El cliente mandaba `token` y el schema pedía `fcmToken`. Se corrigió en el cliente (`push_notification_service.dart:139`).
4. **`workoutId` siempre era null.** El getter leía `idWorkout`. Se corrigió en `mdl_notification.dart:160` (17-oct) y con eso volvió a funcionar la navegación desde NotificationsPage.
5. **Los handlers usaban `type` con valores viejos** (`workout`, `horse`, `auction`, `timer`, que venían de eAuction). Se borraron `onNotificationTap()` y `_handleEquitimeNotification()` y se creó `_navigateFromNotification()` sobre `typeElement` (18-oct).
6. **Fase 2 al 95% sin conectar.** `push-notification.service.js` existía pero `fcm.service.js` no lo llamaba. Se agregaron 11 líneas (18-oct). El esfuerzo estimado eran 4-5 h; el real fueron 15 min.
7. **iOS no recibía push en segundo plano ni con la app cerrada.** Primero se diagnosticó que faltaba el bloque `apns` y se agregó con prioridad 10, `contentAvailable` y `mutableContent` (18-oct). La causa real (20-oct) era que **no había llave APNS cargada en Firebase Console**, sumado a bundle IDs duplicados.
8. **Notificaciones sin título, cuerpo ni imagen.** Se guardaba `imageUrl` sin `https://` y Firebase rechazaba el payload entero ("android.notification.imageUrl must be a valid URL string"). Se resolvió anteponiendo `https://` en `getWorkoutImage()`.
9. **La imagen no aparecía.** Se mandaba el video de 12 MB como imagen. Ahora se prioriza `image/*`.
10. **Tokens inválidos acumulados.** De los 335 tokens migrados de la v1, muchos estaban muertos ("1 success, 5 failed"). Ahora se borran automáticamente de `usertoken`.
11. **Diálogo de carga pegado** (19-oct). El código navegaba a `/calendar` antes del `pop()` y el `finally` cerraba con un context ya inválido. El caso real fue el workout `e62c9cf1…` de Chamizal, borrado por duplicado. Ahora se cierra el diálogo con `navigatorKey.currentContext` y `rootNavigator:true` antes de navegar, y se pone `isLoadingShown=false`.
12. **iOS agrupaba todas las notificaciones en un solo grupo que no se podía expandir.** Se agregó `thread-id` por caballo (19-oct).
13. **Overlay pegado al grabar video** (20-oct). En `chronometer_page.dart:1998-2003`, si el widget se desmontaba durante `stopVideoRecording()`, el `return` se ejecutaba sin apagar `_isSavingWorkout` ni `_isCustomLoader`. Además `_saveWorkout()` nunca se llamaba. Ahora se apagan las dos banderas antes del return.
14. **Error 403 por carrera al subir lapsos sueltos** después del workout ("Cannot create lap - workout does not exist on server"). Ahora los lapsos viajan dentro del POST del workout: un solo request en vez de N+1.
15. **`sed` sobre producción rompió `workout.controller.js`** (`BABEL_PARSE_ERROR NoCatchOrFinally`). Se restauró el respaldo. Lección: bajar el archivo, editarlo en local, verificar y subirlo.
16. **Esquema de `notification_local`** (15-oct, citado). Se quitaron los campos duplicados `isRead` y `readAt`, y `markAsRead` ahora escribe `status` y encola `isNew:0`.

## Pendientes y deuda que quedaron abiertos

- Prueba con imagen JPG en iOS y Android (Test 5, 20-oct). Pruebas de agrupación `thread-id`/`tag` y del diálogo de carga después del hot restart (19-oct). Varias certificaciones dicen "100%" con las casillas de prueba vacías.
- Badge fijo en `badge: 1`. Se propuso contar las no leídas, pero no se hizo.
- `stream_workout` (en vivo): no hay endpoint `notify-live`, ni `notifyWorkoutLive()` conectado, ni pantalla `/workout-live-viewer`.
- Los demás usuarios compartidos **no** agendan recordatorios locales al recibir `schedule_workout`. Tampoco se guarda el workout programado en el SQLite del receptor, salvo por el `syncNow()` forzado al tocar.
- `workoutDate` lee `date`, pero el backend manda `scheduledDate`/`executedDate`. No hay getters `*ByName`.
- `upgrade_app` y `general` son marcadores sin navegación.
- El handler en segundo plano no guarda la notificación en SQLite; depende del PULL.
- `_savePushNotificationToDatabase` usa `message.data['idUser']`, que el backend no manda en el payload documentado, así que la notificación se descarta con "No userId in PUSH". El `idNotification` del push (`push_<timestamp>`) tampoco coincide con el `notif_<uuid>` del servidor, lo que puede duplicar notificaciones.
- `usertoken` no tiene restricción UNIQUE (se sugirió `unique_user_token(idUser, token)`), ni `platform`, ni `deviceId`, ni fecha. El token no se borra al cerrar sesión. Un aparato que cambia de usuario sigue recibiendo los push del anterior.
- No hay listener `onTokenRefresh` confirmado en el código final: el plan lo pedía, pero los documentos posteriores solo lo dan por hecho.
- Deep links, analytics de aperturas, categorías y acciones en iOS, miniaturas para la imagen del push.
- Riesgos citados: cuota de Firebase, certificados APNS, permisos denegados (habría que explicar antes de pedirlos).

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**

- Notificación persistida en el servidor y push solo como aviso rápido. La notificación vive en MySQL y el push puede fallar. Encaja con local primero: el cliente siempre lee de su SQLite.
- Un solo navegador de notificaciones (`_navigateFromNotification`) para push, notificaciones locales y la lista. Cuando el workout no existe hay que caer en un lugar seguro.
- Los efectos secundarios no bloquean: un push o una notificación que fallan nunca deben impedir guardar el workout.
- Workout y lapsos en una sola operación atómica. UPSERT idempotente.
- `thread-id`/`tag` por caballo, sonido `first_call`, bloques `apns` y `android` explícitos, limpieza de tokens muertos, preferir imagen a video.
- Notificaciones locales 5 minutos antes y a la hora exacta, con revisión de permisos (`POST_NOTIFICATIONS`, `SCHEDULE_EXACT_ALARM`) antes de programar.

**Mejorar**

- **Token por aparato.** Si la regla es un usuario por equipo, la tabla de tokens debe ser `(deviceId, idUser, token, platform, updatedAt)` con UNIQUE por aparato. Al hacer login se reemplaza el dueño del aparato; al cerrar sesión se borra el token. Se envía al arrancar si hay sesión y en `onTokenRefresh`, sin depender de reintentos sueltos después del login.
- **Un solo identificador de notificación.** El push debe llevar el `idNotification` del servidor y el cliente debe hacer upsert por esa clave, sin inventar `push_<timestamp>`. Guardar también en segundo plano o al abrir la app.
- **Un solo vocabulario de payload:** `typeElement` con `workoutId`, `idHorse`, `horseName`, fechas `scheduledDate`/`executedDate` y `idNotification`. Documentado una vez y probado con un contrato. Escoger una sola semántica para el estado (no usar `status` e `isNew` invertidos).
- **El tap no debe depender de la red.** Abrir lo que haya en el SQLite local, sincronizar en segundo plano y mostrar un estado vacío. No bloquear con un diálogo modal que espera a `syncNow()`.
- **Recordatorios para todos los usuarios compartidos.** Derivarlos del workout programado ya sincronizado en el aparato de cada uno (local primero), no del tap sobre el push.
- **Badge real** con el conteo de no leídas.
- **Imagen del push:** miniatura de 1 MB o menos generada al subir la media, en vez del JPG de 2,65 MB.
- **Diálogos y overlays:** apagar siempre las banderas en `finally` y antes de cualquier `return` por `!mounted`. Cerrar el diálogo antes de navegar.

**No repetir**

- Documentos de "certificación al 100%" sin pruebas hechas, y planes que proponen tablas o endpoints sin revisar lo que ya existía (`fcmtoken` y `user.fcmToken` cuando `usertoken` ya estaba).
- Credenciales en los docs (contraseñas de MySQL y de la cuenta, identificadores de la llave APNS, IP, rutas de llaves SSH) y URL del API escrita a mano en el cliente.
- Editar producción con `sed` o `nano` sobre el droplet.
- Migrar 335 tokens viejos de la v1 sin validarlos.
- Asumir que "FCM maneja APNS solo". Hace falta la llave .p8 cargada en Firebase.

## Contradicciones entre documentos

- **Tabla de tokens.** `fcmtoken` con deviceId e isActive (PLAN_V2, 16-oct), columnas `user.fcmToken` y `fcmTokenUpdatedAt` (PHASE2_PLAN, 17-oct) o `usertoken (id, idUser, token, tokenType)` (PROJECT_STATUS, PHASE3, 17-20 oct). **La real es `usertoken`.**
- **Método del endpoint del token.** `POST /api/user/fcm-token` (PLAN_V2) contra `PUT` (PHASE2_PLAN y siguientes). **El real es PUT.**
- **Tipo y claves del payload.** `type: "WORKOUT_SCHEDULED"` con `horseId` (PLAN_V2, PHASE4_HANDLERS). `typeElement: "WORKOUT_SCHEDULED"` (PHASE1_IMPLEMENTATION_LOG, 16-17 oct). `typeElement: "schedule_workout"` con `idHorse` (PHASE1_COMPLETE 17-oct, PAYLOAD_CERTIFICATION y siguientes). **El último es el real.**
- **Clave del JWT en storage.** `jwt_token` (PROJECT_STATUS, APP_CERTIFICATION), `token` (PLAN_V2, PERSISTENCE_FLOW), `ea_token` (PHASE3_TOKEN_SEND) y `wa_token` (PHASE3_FIXES, COMPLETE_CERTIFICATION). **La final es `wa_token`.**
- **Endpoints de notificaciones.** `GET /api/user/notifications` y `PATCH /notifications/:id` (PERSISTENCE_FLOW 16-oct, propuesta) contra `POST fetchallnotifications` y `PUT setstatusnotification` (READY_STATE y PHASE1, los que existen).
- **Esquema de la tabla `notification` en MySQL.** Con `isNew` y `status` (READY_STATE), solo `status` tinyint (PERSISTENCE_FLOW), o lo que muestra el DESCRIBE real (PHASE1_LOG): solo `status`, con `payload varchar(999)`, `body varchar(999)` e `idNotification varchar(45)`. PHASE1_COMPLETE dice en cambio `payload JSON` e `idNotification varchar(50)`. El DESCRIBE es el dato más confiable. El formato del id es `notif_<uuid>` según PHASE1, no un uuid simple como dice PERSISTENCE_FLOW.
- **Origen de `notifyWorkoutExecuted`.** "desde `updateWorkout`, pendiente Fase 4" (PHASE1_LOG) contra "desde `createWorkout` cuando `isCalendar=0`" (PHASE1_COMPLETE, 17-oct, el más reciente). El título también cambia: "✅", "🏇" y al final "Workout Completed" (20-oct).
- **Canal Android.** `eworkout_id` con ícono `@drawable/ic_stat_horseleft` (APP_CERTIFICATION) contra `equitime_chronometer_id` con `@mipmap/ic_launcher` y color (COMPLETE_CERTIFICATION, mismo día). El backend manda `channelId: 'default'` (18 y 19 oct), que no coincide con ninguno de los dos. El classpath de google-services aparece como 4.4.0 y como 4.4.2.
- **Proyecto Firebase.** `equitime-chronometer` (PLAN_V2) contra `eworkout-push-notifications` (todos los demás; es el real).
- **Ruta del workout ejecutado.** `/workout-carousel` (planes), `/horseworkouts` con `highlightWorkoutId` (COMPLETE_CERTIFICATION), `/workout-detail` (18-oct) y `/workoutcarousel {initialWorkout}` (19-oct, el más reciente).
- **Sonido.** `'default'` en APNS_FIX (18-oct) contra `first_call` en CUSTOM_SOUND (18-oct, posterior) y LOADING_DIALOG (19-oct).
- **APNS.** "FCM maneja APNS automáticamente, NO necesitas certificado" (APNS_FIX 18-oct) contra "la causa era que faltaba la llave APNS en Firebase" (20-oct, el más reciente y correcto).
- **Modo de alarma Android.** El plan PHASE4 usa `exactAllowWhileIdle`; READY_STATE documenta `inexact` (compatible con Samsung) como lo implementado.
- **Estado global.** "FCM 100% COMPLETO" (PHASE2_APPLIED, 18-oct), mientras PROJECT_STATUS (17-oct) daba 95% con el envío de token comentado, y COMPLETE_CERTIFICATION decía que el token ya se enviaba. Los defectos de iOS que aparecieron el 18, 19 y 20 de octubre muestran que el "100%" del 18 no era cierto.
