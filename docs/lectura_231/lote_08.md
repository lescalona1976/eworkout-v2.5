# Lectura 2.3.1 — lote 08: notificaciones (LOCAL/PUSH/PULL), sync inicial y de permisos, registro (signup) y gate de verificación de correo, permisos de caballos/workouts, streaming, velocidad, botones de volumen, iOS y páginas web de compartir

## Archivos leídos completos

Los 33 archivos del lote, leídos de principio a fin (fuente: `v2.0/eworkout/docs/`).

1. `SESSION_LOG_2025_10_14_NOTIFICATIONS_COMPLETE.md` (14-oct-2025, noche): sistema de notificaciones LOCAL + PUSH + PULL; permiso de alarma exacta; tocar la notificación lleva al cronómetro.
2. `SESSION_LOG_2025_10_14_PAGINATION_FIX.md` (14-oct-2025): el sync inicial solo traía 20 workouts; se corrigió el parseo de `/api/user/me` y se añadió paginación.
3. `SESSION_LOG_2025_10_14_PART2.md` (14-oct-2025): pulido de la UI, ícono de calendario clicable, filtro `isCalendar`, `workoutType` por defecto `Breezing`.
4. `SESSION_LOG_2025_10_14_V1_ANALYSIS.md` (14-oct-2025): comparación de la BD v1.0 (`eWorkout`) con la v2.0 (`echronometer`); el sync deja de leer la v1.0. **Contiene credenciales en claro.**
5. `SESSION_LOG_2025_10_15.md` (15-oct-2025): captura del clima, el carrusel roto por el parseo de `weatherData` y la notificación que se reintentaba sin fin con 400.
6. `SESSION_LOG_2025_10_15_NOTIFICATIONS_FIX.md` (15-oct-2025): 404 en `fetchallnotifications`; protocolo para desplegar en el Droplet. **Contiene credenciales en claro.**
7. `SESSION_LOG_2025_10_18_HORSE_PERMISSIONS_FIX.md` (18-oct-2025): caso "Estrella" (un trainer no veía los workouts históricos), `dob` nulo, indicador del modo de guardado manual.
8. `SESSION_LOG_2025_10_18_iOS_FIXES.md` (18-oct-2025): biometría en iOS, permiso de ubicación en iOS, notificaciones legacy, ruta inexistente, timing de la navegación.
9. `SESSION_LOG_2025_12_23_DROPDOWN_FILTERS_ACCESS_TYPES.md` (23-dic-2025): opciones vacías en los dropdowns; Blocked = Suspended (`isBlockedAccess`).
10. `SESSION_LOG_2025_12_29_IOS_BUILD_MACINCLOUD.md` (29-dic-2025): build de iOS en MacinCloud y distribución por IPA, Transporter y TestFlight.
11. `SESSION_LOG_2026_01_30_HORSE_SHARE_WEB_RESPONSIVE.md` (30-ene-2026): diseño responsivo de `horse_share.ejs`.
12. `SESSION_LOG_2026_01_30_SHARED_WORKOUT_FIX.md` (30-ene-2026): posición del caballo en un workout compartido; crash de AVAssetWriter durante la grabación.
13. `SESSION_LOG_2026_01_30_WORKOUT_SHARE_WEB_RESPONSIVE.md` (30-ene-2026): CSP y tabla de lapsos de `workout_share.ejs`.
14. `SESSION_LOG_2026_08_10_EMAIL_VERIFICATION_GATE.md` (10-ago-2026, build 150, v2.3.0): las tres causas por las que fallaba el gate de verificación de correo. **Es el documento más reciente del lote.**
15. `SESSION_SUMMARY.md` (oct-2025, sin día): migración de Notifications a offline-first y homologación de carpetas.
16. `SESSION_SUMMARY_2025_10_08.md` (8-oct-2025): pulido de la UI del cronómetro (espaciado, botones, gestos).
17. `SESSION_SUMMARY_2025_10_27.md` (27-oct-2025): merge de la media del streaming en el emisor (broadcaster).
18. `SESSION_SUMMARY_2025_11_06_PART2.md` (6-nov-2025): selector condicional de caballo en el carrusel.
19. `SESSION_SUMMARY_2025_11_10.md` (10-nov-2025): limpieza de texto hardcodeado (i18n EN/ES).
20. `SESSION_SUMMARY_2025_11_12.md` (12-nov-2025): race condition al marcar notificaciones como leídas (PULL contra PUSH).
21. `SESSION_SUMMARY_2025_11_24.md` (24-nov-2025): keepalive del listener de los botones de volumen.
22. `SHARED_HORSE_READONLY_SELECTOR_2025_10_20.md` (20-oct-2025): endpoint `/api/horse/:id/basic` y selector de solo lectura "(Shared)".
23. `SIGNUP_201_STATUS_CODE_FIX_2025_11_04.md` (4-nov-2025): el cliente rechazaba el 201 del signup.
24. `SIGNUP_ERROR_ANALYSIS_2025_11_04.md` (4-nov-2025): el signup fallaba siempre con 400 por `id: ''`.
25. `SIGNUP_FLOW_COMPLETE_2025_10_15.md` (15-oct-2025): flujo completo de signup en ese momento.
26. `SIGNUP_FLOW_VALIDATION_2025_11_04.md` (4-nov-2025): validación de punta a punta del signup tras el fix del UUID. **Contiene contraseña y teléfono de prueba en claro.**
27. `SIGNUP_NAVIGATION_FIX_2025_11_04.md` (4-nov-2025): excepción de widget desmontado al salir de InitialSync; patrón `Builder`.
28. `SILENT_PERMISSIONS_SYNC_2025_10_15.md` (15-oct-2025): sync silencioso de `userhorse_local` al hacer login.
29. `SPEED_CALCULATION_IMPLEMENTATION_2025_11_20.md` (20-nov-2025): velocidad calculada en el cliente, `WorkoutConstants` y color de fuente de la velocidad.
30. `STRATEGY_FCM_AND_PULL_SYNC_2025_10_18.md` (18-oct-2025): propuesta de payload FCM para iOS y de pull al abrir pantallas.
31. `STREAMING_BUGS_ANALYSIS_2025_10_25.md` (25-oct-2025): tres bugs del streaming.
32. `STREAMING_CAROUSEL_FIX_2025_10_22.md` (22-oct-2025): triggers con milisegundos, sync doble y copia de lapsos en `stopStream`.
33. `STREAMING_CERTIFICATION_2025_10_23.md` (23-oct-2025): certificación de que el streaming y el guardado son independientes; lapsos de streaming sin `total`.

## Funciones y comportamiento de la app y del API

### Notificaciones (tres orígenes que terminan en una sola tabla)

- **LOCAL (programadas)**: se crean al agendar un workout en el calendario (`calendar_addevent.dart`, `_scheduleWorkoutNotification`). Antes de programar se verifica `checkNotificationPermission()` (POST_NOTIFICATIONS, Android 13+) y `checkScheduleExactAlarmPermission()` (`app_utilities.dart:351-393`). Este último devuelve `true` en iOS y en Android <12, y en Android ≥12 (API 31) pide `SCHEDULE_EXACT_ALARM`. En iOS se usa el sonido propio `first_call.caf` (`local_notification_service.dart:193-201`); quedó pendiente agregarlo al bundle en Xcode. El payload es un JSON con `typeElement: calendar_workout`, `workoutId`, `horseId` (`NOTIFICATIONS_COMPLETE`).
- **PUSH (FCM)**: `_savePushNotificationToDatabase()` (`push_notification_service.dart:397-435`) se llama desde `showSimpleNotification()`. Toma `idUser` de `message.data` y, si no viene, no la guarda. Crea un `UserNotification` con `status 0` (no leída) y lo persiste con `upsertNotification` en `notification_local`.
- **PULL**: `_pullNotificationsFromServer()` (`sync_service.dart:1003-1106`) envía `POST /api/user/fetchallnotifications` con `{idUser, page:1, limit:100, isNew:0}` cada 5 minutos dentro de `_performSync()`, después del PUSH de la `sync_queue`. Inserta las nuevas y actualiza las que cambiaron de estado.
- **Endpoint `fetchAllNotifications`** (corregido el 15-oct, `user.controller.js:117-125, 1534-1596`): acepta `pageNumber`/`searchKey` (v1) y `page`/`limit` (máx. 200)/`isNew` (v2). `isNew=1` filtra por `status=0`. **Siempre responde 200**, con `data: []` cuando no hay nada. Otros endpoints: `PUT /api/user/setstatusnotification` (marcar como leída) y `DELETE /api/user/deletenotification`.
- **Al tocar una notificación**: `_handleLocalNotificationTap` (`main.dart:188-252`) parsea el payload, comprueba `isLoggedIn` en el storage (si no hay sesión, va a `/signin`), carga el workout desde SQLite (`getWorkoutById`) y navega a `/chronometer` con `{workout}`; si el workout no existe, va a `/calendar`. Para las notificaciones FCM (`new_workout`, `stream_workout`…), el 18-oct se descubrió que el handler navegaba a `/workout-detail`, **una ruta que no existe**. Se cambió a `/workoutcarousel` con `{initialWorkout}`, se añadió una espera de 500 ms y se valida que `navigatorKey.currentState` no sea nulo (`main.dart:284-357`).
- **Notificaciones legacy v1.0**: se ignoran si `typeElement` está vacío o no está en la lista blanca; los streams tienen `onError` (`iOS_FIXES`).
- **Badge**: `cmp_appbarmain.dart:184-190` recarga el conteo en `didChangeDependencies` (12-nov).

### Sync inicial y sync de permisos

- `initial_sync_service.dart` dejó de usar `/api/migration/migrate`, que leía la BD v1.0 sucia (553 workouts frente a 520 limpios). Ahora usa `GET /api/user/me` (la respuesta es `{success, user}`, y hay que leer `['user']`), `GET /api/horse/` y `GET /api/workout/` paginado con `pageNumber` y `pageSize=100` en un bucle do-while hasta `pagination.totalPages`. El valor por defecto del endpoint es 20 por página. Para el usuario de prueba: 520 workouts, 14 caballos y 3173 lapsos. Se advirtió que `/api/horse/` también está paginado y que con más de 20 caballos haría falta el mismo bucle (`PAGINATION_FIX`).
- **Sync silencioso de permisos al hacer login** (`api_database_service.dart:346-403, 626-698`): si existe `userhorse_local`, se lee `MAX(lastSync)`. Si es nulo o tiene ≥15 minutos, `_syncPermissionsInBackground()` corre en un `Future.microtask`: hace `GET /api/horse/` y, en una sola transacción, **borra todos los `userhorse_local` del usuario** y los vuelve a insertar con `syncStatus=1` y `lastSync=now`. Si no hay datos locales, `needsSync=true` y se bloquea la navegación hacia `/initialsync`. Cubre los casos de acceso revocado, rol degradado y caballo compartido nuevo.
- **Pull al abrir pantallas** (propuesta del 18-oct, `STRATEGY_FCM_AND_PULL_SYNC`): llamar `SyncService().syncNow()` en el `initState` del carrusel, HorseList y Calendar, sin bloquear. También se propuso un pull condicional por `workoutId` al tocar una notificación. El documento es una propuesta, no constancia de que se implementara.
- **Sync doble al guardar un workout** (22-oct, `chronometer_page.dart:2471-2484, 2534-2547`): se hace `syncNow()` inmediatamente después de guardar en SQLite (con rutas locales de la media) para que el FCM salga en menos de 2–5 s, y otro sync después de subir a S3 con las URLs definitivas (`PUT /api/workout/`). Antes el FCM tardaba entre 30 y 60 s.

### Workouts, lapsos, velocidad y clima

- **Workouts agendados**: `isCalendar=1`; los ejecutados tienen `isCalendar=0`. `horse_repository._getWorkoutsForHorse()` filtraba `AND isCalendar = 0`, así que el ícono del calendario nunca aparecía; se cambió a `idHorse=? AND status=1` (línea 743). En `horselist_page.dart:891-911, 233-260`, tocar el ícono abre `/chronometer` con `{"workout": scheduledWorkout}` si `canTrain`; en caso contrario muestra `noPermissionToTrain`. Al ejecutarlo, el workout pasa a UPDATE MODE y `isCalendar` cambia de 1 a 0 (`STREAMING_CAROUSEL_FIX`, test 2).
- **`workoutType` por defecto `'Breezing'`** en tres lugares: los modos UPDATE y CREATE del cronómetro (`chronometer_page.dart:2155, 2204`) y `calendar_addevent.dart:298`. El API acepta `['gallop','breeze','handily','breezing','work']`, pasa el valor a minúsculas y también admite `""`.
- **Carrusel**: la consulta exige `INNER JOIN workouttime_local` con al menos un lapso y `isCalendar=0`. Para un workout compartido sin `workoutTime`, `_TrackVisualization` usa el `total` del último lapso para colocar el caballo en la meta (`workout_carousel_page.dart:2858-2875`, 30-ene-2026).
- **Velocidad** (20-nov): `WorkoutConstants` en `app_constants.dart:110-135` define `lapDistanceMeters=200.0`, `metersPerMile=1609.34`, `maxLapsPerWorkout=8` y `calculateSpeedMph(s) = (200/1609.34)/(s/3600)`. Por ejemplo, 10.24 s da 43.697 mph. `_calculateSpeed()` en `chronometer_provider.dart:524-569` parsea `HH:MM:SS.CC`, `MM:SS.CC` o `SS.CC` y se aplica en `addLap` y en `_addLapInternal`. En MySQL hay una fórmula idéntica: el trigger `tr_workouttime_calculate_speed` y la función `calculate_lap_speed_mph`. La columna de velocidad pasó a ser la 2.ª (Lap → Speed → Partial → Total; en modo video no se muestra Lap). Hay una preferencia `speedFontColor` (por defecto `'4278190080'`) en `cmp_preferences.dart`, guardada en FlutterSecureStorage y aplicada en el cronómetro, el carrusel y el streaming.
- **Clima** (15-oct): OpenWeatherMap (plan gratis, 1000 llamadas al día) y Geolocator. Se captura sin bloquear dentro de `provider.start()` si `_weatherData == null` (`chronometer_provider.dart:260-263`). El permiso de ubicación se pide al arrancar la app (`WeatherService.initializePermissions()`, `main.dart:94-96`). El widget ocupa una sola línea, no tiene botón de refrescar y aparece también en pantalla completa sobre la pista (`bottom: 395`). `weatherData` se guarda como TEXT JSON en SQLite. Se aplica un patrón doble String/Map en `mdl_workout.dart:91-108`, el mismo de `media`; `jsonEncode` al guardar (`workout_repository.dart:80-82`) y `jsonDecode` antes de enviar (`sync_service.dart:419-422`).
- **Indicadores de gesto** (18-oct, `chronometer_page.dart:1120-1150`): con `isSaveOnStop=false`, swipe up detiene el cronómetro y el indicador debe pedir "swipe down to save" antes de mostrar "Completed". Se invirtió el orden de las condiciones.
- **Botones de volumen** (24-nov, `volume_listener ^0.1.0`): protección en tres capas. Un keepalive cada 60 s con `FlutterVolumeController.getVolume()`; una reinicialización preventiva tras 5 minutos sin eventos; una reinicialización al volver a primer plano (RESUME) con 300 ms de limpieza. Todo con logs `HH:MM:SS.mmm`. En la certificación: 18/18 chequeos, 12/12 eventos y 0 muertes del listener. Volumen UP registra un lapso y volumen DOWN detiene y guarda. El 30-ene-2026 se añadió que **no se reinicializa si se está grabando video**, porque eso tumbaba AVAssetWriter en iOS (`chronometer_page.dart:328-333, 380-385`), y el `_screenRecorder` se reintenta si es nulo (`camera_provider.dart:243-267`).

### Streaming (emisor y espectador)

- Endpoints: `POST /api/workout/stream/start`, `POST /api/workout/stream/:id/lap` (escribe en `workouttimestream`), `PUT /api/workout/stream/:id/update` (hace **REPLACE** de `media`), `GET /api/workout/stream/:id/status` (consultado cada 2 s; `status 3` = terminado, `isStoped`) y `POST /api/workout/stream/stop`.
- `stopStream` copia los lapsos de `workouttimestream` a `workouttime` con `INSERT IGNORE` y marca `status=0, isStoped=1, endedAt=NOW()` (22-oct). Los triggers de `workouttimestream` se reescribieron para aceptar milisegundos (`TIME_TO_SECONDS` fallaba con `'00:00:10.49'` y devolvía 500).
- Anti-duplicación en `POST /api/workout/:id/times`: responde 201 si crea el lapso y 200 si ya existe ("skipping insert").
- Merge de la media en el emisor (27-oct, `chronometer_provider.dart:580-708`): `_streamMedia` acumula archivos y descarta duplicados por `filename`; se limpia al iniciar o detener el stream, y en cada update se envía la lista completa. El intento de hacer el merge en el backend falló (media vacía) y se revirtió.
- Espectador (25-oct): detección por `status==3` con return temprano, más un fallback: si `isStopped` y no llegan lapsos nuevos durante 5 consultas (10 s), se da por terminado; si `streamData` es nulo, también termina. Se recomendó reintentar con backoff (200 ms × n, máximo 3) el primer `update`, que daba 404 por una carrera con el INSERT de `start`.

### Registro, login y verificación de correo

- Formulario de signup (`signup_page.dart`): nombre y apellido obligatorios (con TitleCase), email validado con regex, contraseña de ≥6 caracteres, teléfono opcional, aceptación de términos **obligatoria** (`isSignUpFormValid`), biometría opcional y WebView con los términos en `/termsandconditions`. `needsInitialSync` es siempre `true` para un usuario nuevo.
- Schema Joi de `POST /api/user/signup` (`user.controller.js:60-77`): `id` uuid requerido, `email` requerido, `password` min 6, `language` en/es, `timezone` por defecto UTC, `profileMedia` objeto o null. Opciones `allowUnknown` y `stripUnknown`. Revisa duplicados y responde **409** "Email address is already in use"; hashea con bcrypt (`password_type='bcrypt'`); inserta con `emailVerified=0, status=1`; manda el correo de bienvenida de forma asíncrona (SMTP Gmail, con copia oculta a dos correos personales [omitidos]); firma un JWT de **60 días**; responde **201**.
- Datos en FlutterSecureStorage: `wa_idUser`, `wa_token`; con biometría, además `wa_biometric_email`, `wa_biometric_password` (**la contraseña en texto plano**) y `wa_biometrics`.
- **Gate de verificación de correo** (10-ago-2026): `needsEmailVerification` depende de `emailVerified` y `emailVerificationExpires`, con 7 días de gracia. Hay ruta `/emailverification`. Tanto `signin_page.dart` (login manual y biométrico) como el guard de `ModuleController` (arranque en frío) navegan al gate. `email_verification_page.dart` tiene `_leaveGate()` (va a initialsync o al cronómetro), "Ya verifiqué" (`refreshVerificationStatus`), "Reenviar", "Cambiar correo" y "Cerrar sesión". `_friendlyApiError()` traduce los errores: 409 → "That email address is not available" (no revela si el correo existe, para que no se puedan enumerar cuentas), 401 → "Incorrect password", 429 → espera de N segundos.

### Caballos compartidos y permisos en el cliente

- `GET /api/horse/:horseId/basic` (20-oct) exige autenticación y no revisa permisos. Devuelve `id, name, gender, color`. El carrusel lo consulta cuando el workout tiene un `idHorse` que no está en la BD local, lo añade **solo en memoria** como "Nombre (Shared)" y desactiva el dropdown (`enabled:false`). Hay un caché `_fetchedSharedHorses` y un `ValueKey` que incluye la longitud de la lista.
- Selector condicional (6-nov, `workout_carousel_page.dart:1230-1356`): si el workout tiene caballo, se muestra un `CmpTextFormField` de solo lectura con check; si no, `CmpDropDownSearch`, que guarda solo, permite crear un caballo con "+" y depende de `canEditHorse`.
- `AppDropdownOptions.isBlockedAccess()` (23-dic): Blocked y Suspended son lo mismo. El dropdown ofrece 4 opciones (`Owner, Trainer, Guest, Blocked`) y la BD admite 5 valores (`allAccessTypeValues`). Las consultas SQL usan `NOT IN ('Blocked','Suspended')` (trends, calendar, workout, carrusel).
- Un caballo al que se le quitó el permiso **ya no se borra**: el `accessType` local se cambia a `'Blocked'` (`horse_repository.dart:838-858`, 18-oct).

### Web de compartir (servidor EJS)

`horse_share.ejs` y `workout_share.ejs` en `/api/horse/share?ref=` y `/api/workout/share?ref=`. Diseño responsivo para iPhone 16e (logo de 80 px, imagen al 90 %, rejilla `col-6`, botones apilados). Tabla de lapsos: Lap (descendente, `Lap 05`) | Speed (`mph`) | Time | Total, quitando el `00:` inicial. La CSP de Helmet se amplió para aceptar `cdn.datatables.net` y `cdn.jsdelivr.net`. `GET /api/workout/share` **no devuelve `workoutTime`**.

## Reglas de negocio y del dominio

- **Lapso = furlong.** En el backend se registra "Furlong 1, 2…". La distancia del cálculo es **200 m**, aunque el furlong real mide 201.168 m. Máximo 8 lapsos por workout. La velocidad se expresa en mph.
- **Workout agendado = `isCalendar=1`, sin lapsos y "siempre en limpio"**: no tiene media previa. La media se agrega durante la ejecución (cronómetro) o después (carrusel) (Luis, 14-oct). Al ejecutarlo pasa a `isCalendar=0`. El carrusel solo muestra workouts con al menos un lapso.
- **Workout sin caballo**: está permitido y se puede asignar después en el carrusel; una vez asignado, el caballo queda de solo lectura.
- **Tipos de workout**: `gallop, breeze, handily, breezing, work`; por defecto `breezing`.
- **Superficies**: `surfaceList` (Dirt aparece en los datos). El workout precarga la superficie y el trainer.
- **Accesos**: Owner, Trainer y Guest (más Blocked/Suspended). Fuente de verdad: `userhorse` actual, no el snapshot `userhorseworkout`. `registerDate` en `userhorse` tiene `ON UPDATE CURRENT_TIMESTAMP` y, cuando hay bloqueo, hace de fecha del bloqueo. Regla de visibilidad en `searchWorkouts` (18-oct, `workout.controller.js:469-520`): un usuario ve un workout si se cumple alguna de estas condiciones:
  - tiene fila en `userhorseworkout`;
  - tiene acceso no bloqueado al caballo en `userhorse`;
  - está bloqueado, pero el workout tiene `w.date < uh.registerDate` (históricos anteriores al bloqueo);
  - existe `shareworkout` para él (`idUserShared` igual o `LIKE`);
  - el workout no tiene caballo y lo creó él.
- **Permiso para entrenar**: `canTrain` controla el acceso al cronómetro desde un workout agendado. Un Guest no puede editar ni borrar.
- **FCM de negocio**: `notifyWorkoutScheduled` y `notifyWorkoutExecuted` se envían a todos los usuarios con `userhorse` sobre el caballo, excepto al creador, siempre que tengan `fcmToken`.
- **Streaming**: los lapsos de `workouttimestream` sirven solo para ver en vivo. La persistencia real está en `workouttime`. Los dos procesos son independientes.
- **Política de verificación de correo**: 7 días de gracia desde el alta. La simulación del 10-ago sobre 789 usuarios dio: 1 ya verificado, 268 verificados automáticamente (tienen `userhorse` o workouts), 13 cuentas basura que se desactivan y **506 que quedarían bajo el gate**. Ninguno de esos 506 tiene datos; unas 17 altas abandonadas por mes.

## Decisiones de Luis (con fecha y fuente)

- **14-oct-2025**: la BD v1.0 `eWorkout` es **intocable** y no se limpia (`V1_ANALYSIS`).
- **14-oct-2025**: "NO ajustes el route.dart… adapta el botón que invoca la ruta": `/chronometer` se mantiene con `args['workout']` (`PART2`).
- **14-oct-2025**: borrar el TODO de precargar media en los agendados, porque siempre son en limpio (`PART2`).
- **14-oct-2025**: "breezing es el adecuado" como tipo por defecto (`PART2`).
- **14-oct-2025, regla operativa**: **el usuario maneja el ciclo de vida de la app**. Claude no reinicia, no mata procesos, no desinstala ni ejecuta `flutter clean` (`NOTIFICATIONS_COMPLETE`).
- **15-oct-2025**: "Excelente… quedó muy bien lo del weather" (aprobó la captura automática) (`SESSION_LOG_2025_10_15`).
- **18-oct-2025**: reportó que en modo manual el indicador debía pedir el swipe down (`HORSE_PERMISSIONS_FIX`).
- **20-nov-2025**: la distancia del lapso debe ser **una sola constante global**; la velocidad se calcula en el cronómetro y va en la 2.ª columna; también pidió el color de fuente de la velocidad (`SPEED_CALCULATION`).
- **23-dic-2025**: Blocked y Suspended significan lo mismo; el dropdown muestra uno solo (`DROPDOWN_FILTERS`).
- **30-ene-2026**: no modificar `timerclock.dart` ni `clockpainter.dart` (`SHARED_WORKOUT_FIX`).
- **24-nov-2025**: "Hasta ahora está funcionando" (aprobó el keepalive del volumen).
- **10-ago-2026, pendientes de aprobación**: el `ALTER TABLE user ADD COLUMN emailGraceUntil DATETIME NULL` y ejecutar la migración del §8 junto con la publicación del build 150 (versión 2.3.0) (`EMAIL_VERIFICATION_GATE`).
- **Oct-2025, acuerdos de arquitectura** (`SESSION_SUMMARY.md`):
  - SQLite es la única fuente de verdad, con UI optimista y sync en segundo plano.
  - Un único repository en `data/`, siguiendo el patrón de `profile`.
  - `ModuleController` es la única autoridad de navegación, con el orden Splash → Onboarding → Login → Sync → Chronometer.
  - Nada de RxDart en código nuevo.

## Defectos encontrados, causa y cómo se resolvieron

| Fecha | Defecto | Causa | Resolución |
|---|---|---|---|
| 14-oct | Las notificaciones programadas no sonaban (Android 12+) | No se pedía `SCHEDULE_EXACT_ALARM` | `checkScheduleExactAlarmPermission()` antes de programar |
| 14-oct | 0 y luego 20 workouts en el sync inicial | Se parseaba la respuesta completa en lugar de `['user']`; además, la paginación por defecto es de 20 | Bucle paginado con `pageSize` 100 |
| 14-oct | Duplicados (846 en local) | El sync leía `/api/migration/migrate`, que apunta a la v1.0 | Solo endpoints de la v2.0 |
| 14-oct | El ícono del calendario no aparecía | Filtro `isCalendar=0` en el repository | Se quitó el filtro |
| 15-oct | La notificación se reintentaba sin fin con 400 | La notificación local nunca existió en el servidor | Un 400/404 se marca como sincronizado (`sync_service.dart:782-788`) |
| 15-oct | Carrusel vacío (`String is not a subtype of Map`) | `weatherData` es TEXT en SQLite | Parseo doble String/Map |
| 15-oct | 404 en `fetchallnotifications` | Parámetros que no coincidían y uso de 404 para "sin datos" | Schema dual y siempre 200 |
| 15-oct | (proceso) Se pisó un archivo del Droplet sin comparar | No había control de versiones en el servidor | Protocolo: bajar, diff, backup con timestamp, subir, revisar PM2 |
| 18-oct | "Estrella": un trainer no veía un workout de 2023 | `INNER JOIN userhorseworkout`, que es un snapshot | `LEFT JOIN` con `userhorse` y `shareworkout`, más el filtro de bloqueo |
| 18-oct | Tocar una notificación FCM fallaba el 100 % de las veces | Ruta `/workout-detail` inexistente | `/workoutcarousel`, espera de 500 ms y validación del navigator |
| 18-oct | Faltaba el toggle de biometría y el de ubicación en iOS | Faltaba `isDeviceSupported()`; `getAvailableBiometrics()` vuelve vacío antes del primer uso; se usaba `Permission.location` | Validación en 3 pasos, workaround para iOS, `locationWhenInUse` |
| 18-oct | Las notificaciones v1.0 crasheaban la app | Payload sin `typeElement` | Lista blanca y `onError` |
| 18-oct | iOS no mostraba título ni sonido en los FCM | El backend enviaba solo `data` | Propuesta: bloques `notification`, `apns` y `android` (estado de la implementación desconocido en este lote) |
| 20-oct | El caballo compartido aparecía como "No asignado" | No estaba en la BD local | `/basic` en memoria y "(Shared)" de solo lectura |
| 22-oct | Los workouts con streaming no aparecían en el carrusel | Triggers sin soporte de ms (500) y `stopStream` no copiaba los lapsos | Triggers nuevos y copia con `INSERT IGNORE` |
| 23-oct | Los lapsos copiados del stream no tenían `total` | `workouttimestream` no guarda `total` | Fix #6 (borrar los incompletos) **revertido**; quedan 3 opciones abiertas |
| 25-oct | El espectador no detectaba el fin del stream | Parseo de `status` dudoso | Logs y fallback de 10 s |
| 25-oct | El primer update del stream daba 404 | Carrera con el INSERT de `start` | Se recomendó reintentar con backoff |
| 26–27-oct | Se perdía el audio grabado antes del GO LIVE (5 días de debug) | El backend hace REPLACE de `media` | El emisor acumula `_streamMedia` y manda la lista completa |
| 4-nov | **El 100 % de los registros fallaba** (400) | El cliente mandaba `id:''` y Joi exige uuid | `const Uuid().v4()` en `user_provider.dart:475` |
| 4-nov | El registro se creaba pero la app no avanzaba | Se validaba solo `statusCode == 200` y el servidor devuelve 201 | Aceptar 200 o 201 en `api_database_service.dart:517` |
| 4-nov | Se quedaba atrapado en InitialSync | Los callbacks usaban el `context` de SignUpPage ya desmontado | Patrón `Builder` con `builderContext` |
| 12-nov | Una notificación leída volvía a aparecer como nueva | El PULL pisaba el estado local que todavía tenía `syncStatus=0` | No actualizar si `syncStatus==0` |
| 24-nov | Los botones de volumen dejaban de responder tras 5–10 minutos | El listener moría sin avisar | Keepalive en 3 capas |
| 30-ene-26 | Crash de AVAssetWriter al volver con el video grabando | Se reinicializaba el listener de volumen | Omitir la reinicialización si se está grabando |
| 10-ago-26 | El gate de verificación aparecía y desaparecía | `fetchCurrentUser()` tenía las ramas cruzadas y un usuario en blanco pisaba SQLite (bug latente desde `aa3aaf4`, 29-dic-2025) | Leer `response['user'] ?? response['data']`; descartar respuestas sin `id`/`email` |
| 10-ago-26 | El gate no se veía después de un logout | `pushNamedAndRemoveUntil('/singin', (r)=>false)` elimina la raíz `home:`; hay 13 llamadas de este tipo | Ruta `/emailverification` con navegación imperativa |
| 10-ago-26 | "Reenviar" alargaba la gracia 7 días | `emailVerificationExpires` cumple dos funciones | Propuesta de columna `emailGraceUntil` (pendiente) |

## Pendientes y deuda que quedaron abiertos

- **Causa B del gate**: falta aprobar el DDL `emailGraceUntil`. Sin él, la gracia se puede posponer sin límite o el enlace llega vencido. La certificación está en `PLAN_EMAIL_VERIFICATION.md` §12-ter (el JWT pasa de 675 a 728 caracteres; `ALGORITHM=INSTANT`).
- Migración del §8 junto con el build 150, limpieza de la cuenta de prueba, commit y push, bump de 149 a 150, "API objetivo 36" en Play Console (todo al 10-ago-2026, **sin commitear**).
- **Los workouts sin caballo no se pueden actualizar**: `checkWorkoutPermission` exige una fila en `userhorseworkout`, lo que produce un bucle `PUT 403 → POST duplicado` (129 entradas en el log, 10-ago-2026).
- `api_eauction` tiene 73 conexiones MySQL colgadas en Sleep; el `log_format` de nginx no registra `$request_time`.
- Lapsos de streaming sin `total` en `workouttime`: queda por elegir entre no copiarlos, completar `total` o cambiar a UPSERT.
- Bug 3 del streaming: faltan los hooks del emisor para foto, audio, comentarios y `isStoped` en START/STOP (25-oct). El merge del 27-oct resolvió la parte de la media.
- Payload FCM para iOS (`notification` y `apns`) y pull al abrir pantallas: propuestos el 18-oct, sin confirmar en este lote.
- `first_call.caf` sin agregar al bundle de Xcode.
- Migrar los workouts antiguos para crear `userhorseworkout` de todos los usuarios con permiso (sugerido el 18-oct).
- Paginación de `/api/horse/` en el sync inicial (más de 20 caballos).
- No hay git en el Droplet: los despliegues se hacen con scp y PM2 (los reinicios llegaron a #35).
- Tests manuales que quedaron solo "pendientes de hot restart" en casi todos los documentos (notificaciones, signup, i18n, selector, velocidad).

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**
- El modelo offline-first: SQLite (o el almacén local) como única fuente de verdad, UI optimista y `sync_queue` con reintentos. Encaja con el "local primero" de la 2.5.
- **La regla de que el PULL no pisa cambios locales pendientes** (`syncStatus==0`). Debe generalizarse a todas las entidades (workouts, caballos, permisos), no solo a las notificaciones.
- La velocidad calculada en el cliente con **una constante única** (`WorkoutConstants`) y la fórmula idéntica en el servidor.
- Las bases de la anti-duplicación: el cliente genera los UUID (en el signup y en los lapsos) y el servidor es idempotente (201 si crea, 200 si ya existe). Para un modelo local primero esto es esencial: **todo id nace en el teléfono**.
- La visibilidad basada en `userhorse` actual y no en un snapshot, incluido el acceso histórico hasta la fecha del bloqueo, y `isBlockedAccess()` como helper único.
- Las notificaciones de las tres fuentes unificadas en una tabla local, y tocar la notificación lleva directo al cronómetro con el workout agendado precargado.
- La protección de los botones de volumen (keepalive, reinicio al volver a primer plano y no tocar nada mientras se graba).
- Los mensajes de error amigables que no permiten enumerar correos (409 → "not available").
- Los caballos compartidos se ven por consulta efímera, sin contaminar el almacén local.

**Mejorar**
- **Sesión y aparatos**: el JWT dura 60 días y la contraseña de la biometría se guarda en texto plano en el secure storage. La 2.5 debería usar un refresh token o un token por dispositivo (un usuario por equipo) en lugar de guardar la contraseña.
- **Permisos**: el sync silencioso borra y reinserta todo `userhorse_local` y solo corre al hacer login si pasaron ≥15 minutos. En la 2.5 los permisos deberían llegar en el sync delta normal (y por FCM "data" para refrescar) y aplicarse con merge, no con delete-all.
- **El sync inicial debe paginar todo** (caballos, workouts, lapsos, notificaciones) y poder reanudarse; es la vía para "recuperar la data al cambiar de teléfono".
- **Notificaciones**: el payload FCM debe traer `notification` y `apns`; el pull periódico cada 5 minutos debería ser incremental (desde la última fecha) y no "las últimas 100". Pedir `POST_NOTIFICATIONS` y `SCHEDULE_EXACT_ALARM` antes de agendar, y la ubicación al arrancar o en el onboarding, no a mitad de un workout.
- **Gate de verificación**: separar la vigencia del token de la fecha de gracia desde el diseño (`emailGraceUntil` o su equivalente) y no derivar la política de código compilado.
- **Media**: el servidor debería hacer merge o append de `media` en lugar de REPLACE. El cliente debe sincronizar primero con rutas locales y después con las URL, pero con un estado explícito por archivo (pendiente o subido).
- **Streaming**: un solo origen de lapsos. Que `stopStream` no copie lapsos incompletos, o que los lapsos del stream ya traigan `total`; o bien que el workout final, sincronizado desde el teléfono, sea siempre la verdad (UPSERT).
- **Workouts sin caballo**: definir permisos de UPDATE con `createdBy` para acabar con el bucle 403 → POST duplicado.
- **Navegación**: un solo modelo, imperativo o declarativo. El gate falló por mezclarlos, y `(route)=>false` elimina la raíz. Usar `Builder` o el navigator global en los callbacks después de un `pushReplacement`.

**No repetir**
- Validar el status HTTP con `== 200` (rompió el signup con 201) o leer el envoltorio en lugar de `['user']`. Un parser defensivo no debe pisar el estado local con un objeto vacío.
- Mandar `id: ''` esperando que lo genere el API.
- Filtros SQL que esconden datos sin comentario (`isCalendar=0`).
- Usar 404 para "no hay datos".
- Desplegar en el servidor sin diff ni backup, o modificar un controlador sin git.
- Navegar a rutas que no existen.
- Borrar datos "incompletos" en producción a mano (Fix #6).
- Leer de la BD v1.0 o "limpiarla".

## Contradicciones entre documentos

- **Intervalo del sync silencioso de permisos**: el texto de `SILENT_PERMISSIONS_SYNC_2025_10_15.md` y el código dicen **15 minutos**, pero el diagrama del mismo documento dice "≥ 30 min" y la sección de pruebas menciona "después de 30 min". Vale lo del código (15).
- **Código HTTP del signup**: `SIGNUP_FLOW_COMPLETE_2025_10_15.md` describe "200 OK" y "400 Email already registered". Los documentos del 4-nov, más recientes, verifican en el backend **201** y **409** "Email address is already in use". Valen los del 4-nov. Incluso `SIGNUP_FLOW_VALIDATION_2025_11_04.md` (sección 10) sigue mostrando `== 200`, porque se escribió antes del fix 201 del mismo día.
- **Navegación después del signup**: el 15-oct se usaba `pushReplacement` a `InitialSyncPage` desde SignUpPage; `SIGNUP_FLOW_VALIDATION` (4-nov, sección 12) dice que se navega a `'/'` y que decide el `ModuleController`; `SIGNUP_NAVIGATION_FIX` (4-nov) corrige justamente el `pushReplacement` con `Builder`. No queda claro cuál es el definitivo; en el gate del 10-ago-2026 se navega a `/emailverification` y desde ahí a initialsync o al cronómetro.
- **Estado de `stopStream`**: `STREAMING_CAROUSEL_FIX` (22-oct) dice que copia los lapsos. `STREAMING_CERTIFICATION` (23-oct) dice primero que el código fue "REVERTED" a la versión original y luego que "el código actual SÍ copia laps". El documento se contradice a sí mismo; los logs del 23-oct muestran que la copia ocurre.
- **`stopStream` y `status`**: el 22-oct se pone `status = 0` al detener, pero el espectador (25-oct) detecta el final con `status == 3`. No hay ningún documento que concilie el valor.
- **`isNew` frente a `status` en las notificaciones**: el PULL de la app compara el `status` local con el `isNew` del servidor como si fueran el mismo campo (14-oct), mientras que el endpoint filtra `isNew=1 → status = 0` (15-oct). La semántica está invertida o por lo menos es ambigua.
- **Número de tablas SQLite**: `SESSION_SUMMARY.md` (oct-2025) dice que la BD local v3 tiene 6 tablas. Otros documentos del lote usan `userhorse_local`, `workouttime_local`, `notification_local` y `sync_queue`, así que es un inventario viejo.
- **i18n "100 %"** (10-nov-2025) frente a los textos hardcodeados del gate del 10-ago-2026 ("That email address is not available", etc.). Lo más reciente indica que siguieron entrando cadenas sin traducir.
- **Credenciales en claro**: `SESSION_LOG_2025_10_14_V1_ANALYSIS.md` trae la IP del servidor, el usuario SSH, la contraseña de sudo y la contraseña root de MySQL [credencial omitida]; `SESSION_LOG_2025_10_15_NOTIFICATIONS_FIX.md` trae la contraseña de la cuenta de Luis en un curl y la de sudo [credencial omitida]; `SESSION_LOG_2025_10_14_NOTIFICATIONS_COMPLETE.md` y otros traen la IP del Droplet [omitida]; `SIGNUP_FLOW_VALIDATION_2025_11_04.md` trae la contraseña y el teléfono de prueba y los correos de la copia oculta [omitidos]. Para la 2.5: rotar esos secretos y no volver a documentarlos.
