# Lectura 2.3.1 — lote 06: notificaciones (locales/FCM/esquema), sincronización PULL, perfil y formularios, verificación de correo, migración API 36, workouts programados, placeholders, cronómetro/media

## Archivos leídos completos

31 de 31, todos de principio a fin (`docs/` de v2.0/eworkout).

| # | Archivo | Fecha | Qué es |
|---|---|---|---|
| 1 | `NOTIFICATION_FIX_IMPLEMENTATION_2025_10_15.md` | 2025-10-15 | Migración SQLite v8→v9 de `notification_local` (quita `isRead`/`readAt`, usa `status`) |
| 2 | `NOTIFICATION_FIX_SAMSUNG_2025_10_15.md` | 2025-10-15 | Cambio de `zonedSchedule()` a `Future.delayed()` por Samsung A34 |
| 3 | `NOTIFICATION_LISTENER_ERROR_HANDLING_2025_10_18.md` | 2025-10-18 | try/catch + `onError` en los 4 listeners de `main.dart` |
| 4 | `NOTIFICATION_NAVIGATION_TIMING_FIX_2025_10_18.md` | 2025-10-18 | Espera de 500 ms antes de navegar desde una notificación |
| 5 | `NOTIFICATION_PACKAGES_INFO.md` | 2025-10-15 | Paquetes `flutter_local_notifications`, `timezone`, `flutter_native_timezone`, canal y permisos |
| 6 | `NOTIFICATION_RACE_CONDITION_FIX_2025_11_12.md` | 2025-11-12 | El PULL ya no pisa notificaciones con cambios locales pendientes |
| 7 | `NOTIFICATION_SCHEMA_COMPARISON_2025_10_15.md` | 2025-10-15 | Comparación de `notification` MySQL con `notification_local` SQLite, y endpoints |
| 8 | `ONBOARDING_REVIEW_2025_11_03.md` | 2025-11-03 | Revisión del interruptor de onboarding (`wa_isonboarding`): sin bug |
| 9 | `PENDING_ACTIONS_2025_10_18.md` | 2025-10-18 | Lista de pruebas tras recompilar: iOS en primer plano, navegación, sync inmediato, Force Sync |
| 10 | `PENDING_TASKS.md` | 2025-10-03 | Rutas de notificación inexistentes; módulos aún sin migrar a offline-first |
| 11 | `PERMISSION_WIDGET_FIX_iOS_2025_10_18.md` | 2025-10-18 | Permiso de ubicación en iOS (`locationWhenInUse`) dentro de `cmp_permission.dart` |
| 12 | `PLACEHOLDER_STRATEGY.md` | 2025-10-05 | ID `00000000-…-000000000000` para el usuario borrado y el caballo sin asignar |
| 13 | `PLAN_EMAIL_VERIFICATION.md` | 2026-08-10 → 08-16 | Plan y bitácora de la verificación de correo (build 150) |
| 14 | `PLAN_MIGRATION_ANDROID_16_API36.md` | 2026-08-10 | Migración targetSdk 35→36 (build 149, versión 2.3.0) |
| 15 | `PROFILE_FIELDS_RESET_FIX_2025_10_28.md` | 2025-10-28 | Campos del perfil que se borraban: ValueNotifier, Selector y KeepAlive |
| 16 | `PROFILE_FORM_FLICKERING_FIX_2025_10_28.md` | 2025-10-28 | Parpadeo del perfil, `listen:false`, y error de clave `ea_token`→`wa_token` |
| 17 | `PROFILE_INTEGRATION_COMPLETE.md` | 2025-10-01 | Primera integración de ProfilePage (ruta `/profile_new`) |
| 18 | `PROFILE_OFFLINE_FIRST.md` | 2025-10 | Diseño offline-first del perfil y esquema de `sync_queue` |
| 19 | `PROPOSAL_SCHEDULED_WORKOUTS.md` | 2025-10-12 | Propuesta: el cronómetro ejecuta un workout programado como UPDATE con el mismo ID |
| 20 | `PULL_SYNC_IMPLEMENTATION_2025_10_18.md` | 2025-10-18 | `syncNow()` al abrir Carousel, HorseList y Calendar |
| 21 | `README.md` | 2025-10-10 | Índice de docs de migración v1→v2 y changelog del 1 al 10 de octubre |
| 22 | `REFACTORING_PLAN.md` | 2025-10 | Plan de convenciones de nombres |
| 23 | `REORGANIZATION_LOG_2025_10_12.md` | 2025-10-12 | Renombrado `chronometer.dart`→`chronometer_page.dart` y widgets `chronometer_*` |
| 24 | `RESET_PASSWORD_FLOW_COMPLETE_2025_10_15.md` | 2025-10-15 | Flujo de olvido de contraseña (v2 y legado v1, BCrypt/MD5) |
| 25 | `RESUMEN_SESION_2025_10_22_NOCHE.md` | 2025-10-22 | FCM en GO LIVE, validación de caballo compartido, spinner |
| 26 | `RESUMEN_SESION_2025_10_29.md` | 2025-10-29 (madrugada) | El video no se guardaba (espera de 13 s); fotos duplicadas |
| 27 | `SAMSUNG_NOTIFICATIONS_GUIDE.md` | 2025-10-15 | Guía de ajustes de batería en Samsung para el usuario final |
| 28 | `SCHEMA_INCONSISTENCIES_2025_10_15.md` | 2025-10-15 | `userhorse_local` sin `createdBy`; horse, workout y workouttime coherentes |
| 29 | `SELECTOR_FIX_IMAGE_FLICKERING_2025_11_20.md` | 2025-11-20 | Selector alrededor de `TimerClock` para que la imagen del caballo no parpadee |
| 30 | `SESSION_2025-10-02_PROVIDER_ARCHITECTURE_FIX.md` | 2025-10-02 | Regla de providers locales; investigación de `profileMedia` perdido |
| 31 | `SESSION_COMPLETE_2025_10_29_TARDE.md` | 2025-10-29 (tarde) | Video (orden del flag), comentarios perdidos, doble overlay |

**Credenciales y datos sensibles en las fuentes:**
- `PENDING_ACTIONS_2025_10_18.md` trae en claro un comando SSH con usuario, ruta de llave e IP del Droplet: [credencial omitida].
- `README.md` trae en claro la IP y el puerto del MySQL y del API de migración, y correos personales: [credencial omitida].
- `PLAN_EMAIL_VERIFICATION.md` trae en claro unos 25 correos personales de usuarios reales (las cuentas basura, las cuentas con dominio mal escrito, los usuarios activos), el remitente SMTP y rutas del Droplet: [correos omitidos]. Además relata que `ios.log`, que está dentro del repo, contiene una contraseña de prueba en claro, y recomienda cambiarla.
- `RESET_PASSWORD_FLOW…` y `SESSION_2025-10-02…` traen correos y el UUID del usuario del dueño: [omitidos].

## Funciones y comportamiento de la app y del API

### Notificaciones locales (calendario)

**Servicio y paquetes.** `LocalNotificationService` (`lib/src/services/local_notification_service.dart`) expone `init()`, `showNotification()`, `showScheduledNotification()`, `cancel(id)`, `cancelAll()` y `getPendingNotifications()`.
- Canal `equitime_scheduled_notifications`, con `Importance.max` y `Priority.high`.
- Sonido `first_call.mp3`, ícono `@drawable/ic_stat_horseleft` y `BigTextStyle`.
- Paquetes: `flutter_local_notifications ^19.4.2`, `timezone ^0.10.1` y `flutter_native_timezone 1.0.10`. La 2.0.0 de este último rompe el namespace de Gradle.
- Sin el timezone nativo, las notificaciones se programan pero nunca se disparan, porque `tz.getLocation` necesita «America/Costa_Rica» y no «CST» (`NOTIFICATION_PACKAGES_INFO.md`).

**Samsung (2025-10-15).** En el A34 con Android 14, `zonedSchedule()` con `exactAllowWhileIdle` falla en silencio. Se reemplazó por `Future.delayed(delay, () => _plugin.show(...))` (`local_notification_service.dart:302-345`).
- Limitación aceptada: si se mata la app, se reinicia el equipo o el sistema la saca de memoria, el recordatorio se pierde.
- Se añadieron el permiso `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (Manifest L30) y el helper `requestIgnoreBatteryOptimizations()` (`app_utilities.dart:397-434`).
- `SAMSUNG_NOTIFICATIONS_GUIDE.md` pide al usuario: batería «Unrestricted», sacar la app de «Sleeping apps» y «Deep sleeping apps», activar «Allow background activity» y «Alarms & reminders».

**Permisos Android declarados:** `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, `USE_FULL_SCREEN_INTENT` (duplicado, ver API 36), `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM`, `POST_NOTIFICATIONS` y el intent `FLUTTER_NOTIFICATION_CLICK`.

### Notificaciones del servidor (tabla `notification`)

**Esquema MySQL:** `notification(id INT AI, idUser varchar36 FK user ON DELETE CASCADE, idNotification varchar45, title 250, body 999, payload 999 JSON, token 999, registerDate, lastAccessDate ON UPDATE, status INT default 0)`.

**Esquema local v9:** `notification_local`, igual al de MySQL más `syncStatus` y `lastSync`. Tiene `idNotification UNIQUE` y los índices `idx_notification_user`, `idx_notification_status` e `idx_notification_date`. El estado es 0 = no leída y 1 = leída.

**Endpoints:**

| Método y ruta | Cuerpo | Respuesta |
|---|---|---|
| `POST /api/user/fetchallnotifications` | `{idUser, searchKey, pageNumber}` | `{success,total,page,pageSize:20,data[]}` |
| `PUT /api/user/setstatusnotification` | `{idNotification, isNew, idUser, isMarkAll}` | `affectedRows` |
| `DELETE /api/user/deletenotification` | `{idNotification, idUser}` | — |

- El 2025-10-03 se corrigió el borrado, que antes iba por POST.
- `setstatusnotification` reemplazó al antiguo `marknotificationasread` (`sync_service.dart:756-781`).

**Repositorio** (`notification_repository.dart`): `markAsRead(id, userId)`, `markAllAsRead`, `getUnreadCount` (`status = 0`) y `deleteNotification(id, userId)`. Cada uno escribe primero en local, deja `syncStatus=0` y encola en `sync_queue`.

**PUSH y PULL** (`sync_service.dart`, cada 5 min):
- PUSH envía la cola. Los errores 400 y 404 se tratan como éxito.
- PULL (`_pullNotificationsFromServer`, L1369-1389) inserta las notificaciones nuevas.
- Desde 2025-11-12, PULL solo actualiza una existente si `syncStatus != 0`. Si hay un cambio local pendiente, la salta.

**Badge:** `cmp_appbarmain.dart:184-190` vuelve a ejecutar `_loadNotifications()` en `didChangeDependencies`, de modo que el conteo baja al regresar de la página de notificaciones.

### Listeners y navegación desde una notificación (`main.dart`)

**Cuatro puntos de entrada:**
- `LocalNotificationService.onLocalNotifications` (L102)
- `FirebaseMessaging.onMessageOpenedApp` (L125)
- `onMessage` (L148, llama a `PushNotifications.showSimpleNotification`)
- `getInitialMessage()` con un retraso de 2 s (L176)

Cada uno tiene ahora un try/catch dentro del callback y un `onError` en el stream. La validación del payload exige `typeElement`. Los payloads de la v1.0, que traen `type` e `id`, se ignoran.

**Navegación:** `_navigateFromNotification` espera 500 ms (L284-286), porque si no `ModuleController._buildHome()` devolvía `Chronometer()` y anulaba el `pushNamed`, y el usuario terminaba en el login. Luego valida que `navigatorKey.currentState` no sea null (L294-299).

**Rutas:**
- `/workout-detail` y `/workouts` no existían (`PENDING_TASKS.md`, 2025-10-03).
- El 2025-10-18, `notifications_page.dart` pasó a navegar a `/workoutcarousel` tras cargar el workout.

**iOS:** `AppDelegate.swift` implementa `userNotificationCenter(_:willPresent:)` para mostrar el banner, el badge y el sonido en primer plano. Antes la notificación salía vacía.

### Sincronización inmediata y al abrir pantallas (2025-10-18)

- **Sync inmediato:** `calendar_addevent.dart` (al programar) y `chronometer_page.dart` (al ejecutar) fuerzan un sync para que el backend dispare `notifyWorkoutScheduled` o `notifyWorkoutExecuted` (FCM a los demás usuarios del caballo) en segundos y no en minutos.
- **Botón «Sync Now»** en Settings, antes de Notifications, con textos en EN y ES.
- **PULL al abrir pantallas:** `_pullLatestData()` llama `SyncService().syncNow()` en el `addPostFrameCallback` de `workout_carousel_page.dart` (L124-147), `horselist_page.dart` (L74-111) y `calendar_page.dart` (L68-94) antes de leer SQLite.
  - No bloquea: si no hay red, solo registra el error y muestra los datos locales.
  - Agrega unos 500-800 ms por apertura y se ejecuta en cada apertura, sin caché.

### Perfil, onboarding, contraseña y sesión

**Perfil** (`features/profile/`):
- `ProfileRepository`: `getLocalProfile`, `updateProfileLocal`, `updateProfileImage`, `getPendingSyncItems`, `markAsSynced` y `markAsError`.
- Flujo: se guarda en SQLite, se encola en `sync_queue` y luego va a `/api/user/profile`.
- `ProfileProvider(UserProvider)` no duplica al usuario: lo lee de `UserProvider`. La foto va a `ApiConstants.spacesUrl/filename` (S3/Spaces).

**Esquema de `sync_queue`:** `id AI, entityType, entityId, action CREATE|UPDATE|DELETE, data JSON, syncStatus 0 pendiente / 1 sincronizado / 2 error, retryCount, createdAt, syncedAt, errorMessage` (`PROFILE_OFFLINE_FIRST.md`).

**Onboarding:**
- La clave `wa_isonboarding` vive en FlutterSecureStorage. Si es null (primera vez) o 'true', se muestra.
- La leen `GeneralProvider:47`, `OnboardingProvider.toggleOnboarding`, `SettingsProvider.toggleFeature` (que también maneja `wa_shownewfeature`) y `ModuleController:227-232`.
- No había bug. La confusión venía de que el token expiraba en más o menos 1 hora, `checkAuthStatus()` devolvía true por error y los usuarios reinstalaban la app. Se corrigió con un interceptor 401 que cierra la sesión y un auto-login biométrico (`ONBOARDING_REVIEW…`).

**Olvido de contraseña:**
1. La app consulta `user_local` (solo para el log) y siempre llama `POST /api/user/forgotpassword {email}`.
2. El backend (`user.controller.js:463-595`) valida con Joi y busca el correo en v2 `echronometer` con `status=1`.
3. Si no lo encuentra, lo busca en v1 `eWorkout` (legacyPool). Es la única escritura que se permite sobre el legado.
4. Genera `crypto.randomBytes(8).hex` (16 caracteres) y lo hashea con `hashPassword()` (L142-158): BCrypt de 12 rondas si `password_type='bcrypt'`, MD5 en cualquier otro caso o si hay error.
5. Hace UPDATE y envía la contraseña en claro por correo. Los usuarios v1 reciben una nota de migración y la respuesta lleva `legacyUser:true`.
6. Responde 404 «Email not found…» o 500 si falla el SMTP. En ese caso la contraseña ya quedó cambiada.

**Permisos** (`cmp_permission.dart`):
- La ubicación (para el clima del workout) se pide con `Permission.locationWhenInUse` en iOS y `Permission.location` en Android.
- `Info.plist` requiere `NSLocationWhenInUseUsageDescription`. Android requiere `ACCESS_FINE` y `ACCESS_COARSE`.
- Tabla de equivalencias: Photos y Videos usan `photos` en iOS; `storage` aplica solo en Android menor a 13; `scheduleExactAlarm` solo en Android 12+.

### Verificación de correo (2.3.0 build 150, agosto 2026)

**Columnas MySQL nuevas:** `user.emailVerificationToken CHAR(36)` (con índice), `emailVerificationExpires DATETIME` y `emailGraceUntil DATETIME`. Este último se creó con `ALGORITHM=INSTANT` el 2026-08-11. `emailVerified tinyint` ya existía.

**Endpoints:**
- `GET /api/user/email?ref=UUID`: público. Responde HTML o JSON según quién lo abra y registra `[EMAIL-VERIFY]` con `clientIp`.
- `POST /api/user/resend-verification`: con JWT. Límite de 1 cada 2 min y 5 por día. Responde 429 con `retryAfterSeconds`.
- `POST /api/user/change-email`: con JWT. Exige la contraseña actual (401 si es incorrecta) y responde de forma genérica para no revelar si un correo existe.

**Flutter:**
- `UserProvider.resendVerificationEmail()`, `changeEmail()`, `refreshVerificationStatus()` y `_persistVerificationState()`.
- `email_verification_page.dart` reutiliza `auth_widgets.dart`. El diálogo de cambio de correo usa `CmpTextFormField`. Hay 18 traducciones nuevas.
- Ruta `/emailverification`. Guard en `ModuleController` para el arranque en frío. `signin_page.dart` navega al gate después del login manual o biométrico.
- SQLite v12→v13 con la columna nueva. Los tres mappers se actualizaron: `local_database`, `user_provider` y `profile_repository`.
- `needsEmailVerification` lee `emailGraceUntil`. Si el valor es null, el gate no hace nada.

**El enlace abre el navegador, no la app.** El AASA y los App Links solo registran `/api/workout/share` y `/api/horse/share`. Por eso el botón «Ya verifiqué», que vuelve a consultar `GET /api/user/me`, es la vía principal de retorno a la app.

**Borrado de cuenta:** `DELETE /api/user/me`. La app limpia 9 tablas locales: `sync_queue`, `notifications`, `art_gallery_votes`, `workoutstream_local`, `userhorseworkout_local`, `workout_local`, `userhorse_local`, `horse_local` y `user_local`. El servidor no deja huérfanos en `user`, `usertoken`, `accesslog`, `userhorse`, `notification` ni `workout`.

### Plantilla de correos

`contentMessage()` en `libs/nodemailer.js` envuelve los 6 correos de la app: bienvenida, dos de recuperación, soporte, verificación y workout. Se rediseñó el 2026-08-16:
- Fondo `#f4f5f7`, logo `equitime_landscape.png` y botón en `#3A4DB0`.
- Maquetado con `<table>` y estilos en línea. Pasó de 171 a 96 líneas.
- `transporterBulk` existe pero no se usa en ningún lado.

### Migración a API 36 (2.3.0 build 149)

**Cambios:**
- `android/app/build.gradle`: compileSdk y targetSdk 36. Play lee el módulo de la app, no `subprojects.afterEvaluate`.
- Kotlin de librerías 2.0.20. El AGP real es 8.7.0 y el KGP 2.1.0, según `settings.gradle.kts`. El classpath 8.5.1 de `android/build.gradle` es código muerto.
- HBRecorder 3.0.9 en `packages/ed_screen_recorder`.
- Hay que tocar 11 ubicaciones de versión.

**Resultado:**
- `BUILD SUCCESSFUL` en 1 m 20 s.
- Manifest mergeado: targetSdk 36 y `READ_MEDIA_*` = 0.
- Certificado en un Samsung A34 con Android 16 (grabación de 61 s, gestos, botones de volumen, laps 3/3 en MySQL) y en un iPhone con iOS 26.

## Reglas de negocio y del dominio

**Placeholders (`00000000-0000-0000-0000-000000000000`):**
- Usuario «Deleted User» (`status=0`, `password_type bcrypt`): dueño de unos 30 caballos de usuarios eliminados.
- Caballo «Unassigned Horse» (gelding, breed Unknown, `status=0`, `createdBy` igual al placeholder): recibe 1.593 de los 2.970 workouts migrados (53,6 %) que en v1 tenían `idHorse` vacío.
- Reglas: nunca borrarlos; excluirlos de las listas (`id != PLACEHOLDER AND status=1`); el `createdBy` original del workout se respeta.
- El formulario de workout exige elegir un caballo real.
- Según el plan de correo, la cuenta de sistema tiene 24 workouts y no se toca nunca.

**Tablas MySQL v2** (`SCHEMA_INCONSISTENCIES…`):
- `horse`: `gender enum(stallion,mare,gelding,colt,filly)`, `breed` por defecto 'Thoroughbred', `sire`, `dame`, `dob`, `weight`, `height`, `media json`, `createdBy` y `updatedBy`.
- `workout`: `trainer`, `jockey`, `racecourse`, `surface`, `distance varchar50`, `workoutType`, `workoutTime`, `speed decimal(8,3)`, `trackCondition enum(fast,good,yielding,soft,heavy,frozen)`, `weatherData json`, `media json`, `customColor`, `isCalendar` (0/1), `comments varchar999`, `isVisibleComments`, `status`.
- `workouttime`: `lap varchar15 '01'`, `time`, `total` y `speed`, que calcula un trigger.
- `userhorse`: `customColor`, `accessType` (Owner/Trainer/Guest), `isNew`, `isFavorite` y `createdBy NOT NULL`.

**Otras reglas del dominio:**
- La validación de `surface` y `workoutType` en el API no distingue mayúsculas y minúsculas (2025-10-10).
- La distancia viene en furlongs y Trends la pasa a metros. El tiempo tiene formato `HH:MM:SS.CC` (README, 2025-10-07).
- En permisos sobre un workout manda el creador (`createdBy == userId`, 2025-10-10).
- **Compartir caballos:** SQLite solo guarda el registro `userhorse` del usuario que inició sesión. Para saber si un caballo está compartido hay que consultar `GET /api/horse/:horseId/shared-users` (2025-10-22).
- **Streaming:** GO LIVE envía FCM a `userIds` (un array), no a un `token` suelto (`workout_stream.controller.js:182-205`).
- **Workout programado** (propuesta del 2025-10-12):
  - Al tocar el evento del calendario se abre `/chronometer` con `arguments:{workout}`.
  - El cronómetro entra en modo UPDATE: mismo ID, se conserva la fecha programada, el caballo viene preseleccionado (bloqueado salvo que sea unassigned), `executionStatus` pasa de 0 a 1, se combina la media existente con la nueva y se encola `action=UPDATE`.
  - En modo CREATE (desde el drawer): ID nuevo, `date=now()` y `executionStatus=1`.
  - Antes de este cambio se creaba un duplicado y el programado quedaba como «scheduled» para siempre.
- **Media del workout:** los videos, fotos y audios se guardan con `visibility:'team'`, `syncStatus` pendiente y `uploadedBy`. El workout no se sincroniza mientras su media siga subiendo a S3: falla con un mensaje «❌ Failed to sync workout (CREATE)» que confunde, y luego se reintenta y responde 201.
- **Verificación de correo:** gracia de 7 días desde el registro (`emailGraceUntil`, que se fija una sola vez). `resend` y `change-email` no tocan la gracia. Las cuentas con `status=0` no pueden iniciar sesión («Invalid email or password»). El login filtra por `status=1` (`user.controller.js` L356 y L414).

## Decisiones de Luis (con fecha y fuente)

- **2025-10-02:** en `app.dart` solo van los providers globales (`UserProvider`, `GeneralProvider`). Los de cada pantalla se crean localmente con el patrón StatelessWidget + `ChangeNotifierProvider` + `_Content` («no me digas que vamos a meter un montón de providers en el app.dart») (`SESSION_2025-10-02…`).
- **2025-10-18:** «captúralo allí en el manejador de tap que está en el main»: el manejo de errores va en los listeners (`NOTIFICATION_LISTENER_ERROR_HANDLING…`).
- **2025-10-28 / 10-29:** certificó el perfil («Excelente! ya quedó») y los comentarios («ya se guardan»).
- **2026-08-10, API 36:**
  - D1: versión 2.3.0/149.
  - D2: mantener `windowOptOutEdgeToEdgeEnforcement`. Se ignora en Android 16 pero sigue vigente en Android 15, que sigue en uso con minSdk 24.
  - D4: `image_gallery_saver`→`saver_gallery` se deja para otro cambio.
  - D5: `share_plus` se queda en ^11.
  - Dejar el log engañoso de sync diferido por media y solo documentarlo.
  - Él compila; Claude no compila ni sube la versión.
- **2026-08-10, verificación de correo:**
  - E1: pantalla de bloqueo (gate), no rechazar el login.
  - E2: 7 días de gracia para todos.
  - E3: cambio de correo desde el gate, con contraseña.
  - E4: dar por verificados a los activos.
  - E5: desactivar las 13 cuentas basura sin mandarles correo.
  - E6: la cuenta de sistema no se toca.
  - Confirmó la lista de las 13 cuentas.
  - Preguntó si las versiones 148 y 149 seguirían funcionando (respuesta: sí, porque el gate vive en el cliente).
- **2026-08-11:**
  - Aprobó el DDL de `emailGraceUntil` («no quiero que brinquen cabras con las 148 y la 149»).
  - Decidió no corregir que el script no verifique la antigüedad del backup.
  - Borró la cuenta de prueba desde la app.
- **2026-08-13:** se ejecutó la migración de datos cuando ambas tiendas estaban al 100 %. Resultado: 270 verificados, 507 con gracia (vence el 20 de agosto) y 14 desactivados.
- **2026-08-16:** pidió rediseñar la plantilla de correo porque se veía como la de la app vieja.
- **Regla vigente:** antes de cualquier `ALTER` hay que consultarle (`feedback-consult-before-db-schema`).

## Defectos encontrados, causa y cómo se resolvieron

1. **Notificaciones con campos duplicados.** `isRead`/`readAt` existían solo en local; `status` tenía por defecto 1 en local y 0 en MySQL; los getters del modelo estaban invertidos. Se resolvió con la migración v9 y la corrección de `mdl_notification.dart:122` (2025-10-15).
2. **La notificación leída volvía a «no leída».** El PULL pisaba el estado local antes de que saliera el PUSH. Se resolvió con la guarda de `syncStatus` (2025-11-12). No se cambió nada más: el reintento de la cola sigue siendo infinito.
3. **Samsung no disparaba alarmas exactas.** Se resolvió con `Future.delayed`, que no sobrevive si se mata la app.
4. **Crash al tocar notificaciones viejas o corruptas.** Se resolvió con try/catch, `onError` y la validación de `typeElement`.
5. **Tocar una notificación llevaba al login.** Era una carrera con `ModuleController`. Se resolvió esperando 500 ms y validando el navigator.
6. **`userhorse_local` sin `createdBy`.** El sync inicial fallaba («createdBy column not found») y la app quedaba inutilizable. Se resolvió con la migración v8, `createdBy=idUser` por defecto, y la actualización de `initial_sync_service.dart:216` y `horse_repository.dart:246`. Además, `userhorse_local` tiene un `status` que no existe en MySQL.
7. **Perfil (2025-10-28):**
   - Los campos se borraban porque un `notifyListeners()` en cada `onChanged` reconstruía todo el Consumer. Se usaron ValueNotifier por campo para los errores.
   - El teclado borraba los campos porque el scroll listener de `MorePage` hacía `setState`. Se usó `AutomaticKeepAliveClientMixin`.
   - La imagen se reconstruía unas 60 veces por un Selector global. Se cambió a `listen:false` con un Consumer aislado en la sección de contraseña.
8. **La foto del perfil y la del caballo no subían.** Se leía la clave `ea_token`, copiada de eAuction, en lugar de `wa_token`. Mismo error en `push_notification_service`, `api_database_service` y `upload_media_file_service` (2025-10-17). Quedó con 0 ocurrencias.
9. **`profileMedia` del JWT no llegaba a SQLite tras migrar** (2025-10-02). Investigación sin cerrar en estos documentos.
10. **Cronómetro y media:**
    - El video no se guardaba: primero se forzó a `stopVideoRecording` a esperar el procesamiento (13 s de bloqueo); luego se encontró la causa raíz, que `_isStoppingVideo=false` se ponía antes de `_recordedVideoPaths.add` (`camera_provider.dart` 484→508).
    - Fotos duplicadas porque se leían de dos listas.
    - Comentarios perdidos porque al abrir el diálogo se sobrescribía `_commentsController.text` (`chronometer_page.dart:1542`).
    - Doble overlay en pantalla completa: se añadió `&& !_isCustomLoader`.
    - La imagen del caballo parpadeaba con Provider: `context.watch` reconstruía 60 veces por segundo. Se resolvió con `Selector<ChronometerProvider,String>` sobre `_selectedHorseColor` (L991-1032) (2025-11-20).
11. **FCM de GO LIVE** se enviaba con `token` en vez de `userIds`. Corregido. Quedó abierto un 404 en `PUT /api/workout/stream/.../update`.
12. **Verificación de correo:**
    - **Token filtrado.** Hay dos copias de `sanitizeUser` (en `user.controller.js` y en `middleware/checkauth.js`) y el token se colaba en `/me` y dentro del JWT. Se borró en ambas.
    - **Causa A:** `fetchCurrentUser()` tenía las ramas cruzadas (`data` contra `user`) y parseaba el envoltorio. Devolvía un usuario vacío que se escribía sobre SQLite y apagaba el gate. Se corrigió leyendo `response['user'] ?? response['data']` y descartando respuestas sin id ni email.
    - **Causa B:** `emailVerificationExpires` hacía doble función (vigencia del token y fecha de gracia), así que «Reenviar» posponía el gate indefinidamente. Se creó `emailGraceUntil`.
    - **Causa C:** `pushNamedAndRemoveUntil('/singin', (r)=>false)` (`settings_page.dart:111`) borraba la ruta raíz de `home:` y el gate declarativo dejaba de dibujarse. Hay 13 llamadas así en la app. Se resolvió con la ruta `/emailverification` y navegación imperativa.
    - `changeEmail` escribía las fechas en null y eso apagaba el gate. Corregido.
    - **Incidente del 2026-08-13:** `lastAccessDate ON UPDATE CURRENT_TIMESTAMP` reescribió 788 filas. Se restauró desde el backup del día y el script ahora asigna `lastAccessDate = lastAccessDate`.
    - Dos defectos de la simulación: la cuenta placeholder entraba en el indulto, y el conteo no aplicaba los pasos previos.
13. **Web y tiendas:**
    - 20 enlaces de tienda apuntaban a la app de eauction en iOS o daban 404 en Android. Los correctos son `id6444242846` y `com.stelliscorp.eworkout`.
    - Vistas `.ejs` sin `<!DOCTYPE>`.
    - Logo aplastado: no combinar `height` fijo con `max-width`.
14. **API 36:** `cmp_photoview.dart:301` era el único hallazgo de edge-to-edge. `IntrinsicHeight` del cronómetro se corrigió.

## Pendientes y deuda que quedaron abiertos

**Notificaciones:**
- Reprogramar los recordatorios al arrancar o migrar a WorkManager. Nunca se documentó como hecho.
- Las notificaciones locales se pierden si se mata la app.
- Los envíos de más de 30 min no son fiables.

**Sincronización:**
- Reintento infinito en `sync_queue`.
- El PULL al abrir pantallas no tiene caché de 30 s, ni sync incremental `syncSince`, ni timeout.

**Perfil y formularios:**
- `profileMedia` perdido en la migración, sin resolver.
- Formularios pendientes del patrón `listen:false`: signin, signup, el diálogo de horselist, `calendar_addevent` y la pestaña de info del carousel.

**Cronómetro y streaming:**
- 404 del endpoint de UPDATE del stream.
- «iOS Polling Fix (async* Stream)» sin cargar.
- Precargar la media del workout programado (TODO).
- La propuesta de workouts programados no confirma su implementación en estos documentos.

**Contraseñas:**
- La contraseña nueva viaja en claro por correo; no hay enlace de un solo uso.
- Sin expiración ni límite de intentos en `forgotpassword`.
- Se usa MD5 por defecto en `hashPassword`.

**Verificación de correo:**
- Sin probar en Android.
- `change-email` con contraseña real lo debe probar Luis.
- El caso de dominio mal escrito, de punta a punta, sigue sin probar.
- El aviso de correo a 52 usuarios aparece pendiente en §12-octies; según §12-nonies ya se envió.
- El script acepta un backup viejo.

**Android y herramientas:**
- `image_gallery_saver`→`saver_gallery`: reporta éxito pero deja el archivo en la caché en Android 13+, y `saver_gallery` es una dependencia muerta.
- `share_plus` 12, Kotlin 2.1 e iOS deployment target 13→15.
- `USE_FULL_SCREEN_INTENT` duplicado y `android.enableR8` obsoleto.
- Quitar el opt-out de edge-to-edge cuando haya un Android 15 para probar.
- `_verifyAppVersion()` solo está en `chronometer_page.dart:421`, después del login, y depende de la red, así que la actualización forzada no está garantizada.

**Otros:**
- Aviso de «deactivated widget's ancestor» al ir del calendario al carousel.
- Plan de renombrado (`REFACTORING_PLAN`) solo parcialmente aplicado: siguen las rutas `/singin` y los archivos `cmp_*`.

## Para la 2.5: conservar / mejorar / no repetir

**Modo desconectado y sincronización**
- **Conservar:** UI que siempre lee de la base local; escritura local optimista con `syncStatus` y cola; PULL que no pisa registros con cambios pendientes. Esta regla hay que generalizarla a todas las entidades, no solo a notificaciones.
- **Mejorar:**
  - Cola con reintentos acotados y backoff.
  - Campos de sincronización uniformes en cada tabla (`syncStatus`, `lastSync`) y esquema local derivado del de MySQL, con una prueba automática de paridad para no repetir los casos de `createdBy`, `isRead` y `status`.
  - Sync incremental por `updatedAt` en vez de `syncNow()` completo en cada pantalla.
  - Throttle del PULL al abrir pantallas.
  - Mensaje de log honesto cuando el sync se difiere por media pendiente.
- **No repetir:** la conversión automática de UPDATE a CREATE ante un 403 o 404. Mejor IDs UUID creados en el cliente y un upsert idempotente en el API.

**Restaurar al cambiar de teléfono (la nube como respaldo)**
- Restaurar desde el API con un mapa explícito de campos, como hace `initial_sync_service.dart:137`. Evita que campos desconocidos entren a SQLite.
- Verificar que viajen todos los campos (`profileMedia`, `createdBy`).
- Al borrar la cuenta, limpiar las 9 tablas locales y el servidor sin dejar huérfanos.

**Sesión y aparato**
- Una sola clave de token (`wa_token`) centralizada. Prohibir cualquier lectura directa del storage fuera del servicio de autenticación.
- Interceptor 401 con reautenticación biométrica.
- `ModuleController` como única autoridad de navegación, pero sin mezclar `home:` declarativo con `pushNamedAndRemoveUntil((r)=>false)`. La 2.5 debe escoger un router declarativo (go_router con `redirect`) para que los gates (onboarding, verificación, sync inicial) no se puedan saltar.
- Navegar desde notificaciones solo cuando el árbol ya esté listo, con una ruta pendiente en el router y no con un retraso de 500 ms.

**Permisos**
- Resolver la ubicación con un solo paquete. La 2.3.1 tiene dos versiones contradictorias: `permission_handler locationWhenInUse` y `Geolocator`.
- Ofrecer en la app la guía de batería para Samsung (enlace a ajustes y `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`).
- Revisar si `USE_EXACT_ALARM` y `SCHEDULE_EXACT_ALARM` cumplen la política de Play.

**Notificaciones**
- No depender de `Future.delayed`. Usar `zonedSchedule` con `inexactAllowWhileIdle` o WorkManager, reprogramar en `BOOT_COMPLETED` y al arrancar desde la tabla local, y obtener el timezone con IANA.
- Unificar el payload (`typeElement` + IDs), versionarlo y validarlo.
- Corregir el contrato `isNew`/`status` y el backend `UPDATE notification SET status=? WHERE idUser=?`, que no filtra por `idNotification`.
- iOS en primer plano: `willPresent`.

**Media**
- Sincronizar el workout solo cuando su media ya esté en S3, pero sin bloquear al usuario 13 s: la cola debe ser por archivo y el workout se guarda de inmediato con rutas locales.
- Garantizar el orden «agregar la ruta y después bajar el flag».
- Una sola lista de capturas, para que no haya duplicados.
- Migrar a `saver_gallery`, que guarda bien en Android 13+.

**Workouts programados**
- Aplicar la propuesta: misma fila, `executionStatus` pasa de 0 a 1 y se guarda como UPDATE. Encaja con la regla de la 2.5: un workout sin lapsos solo si está programado a futuro.

**Placeholders y datos**
- Conservar el ID cero para el caballo sin asignar y el usuario borrado, excluido de las listas.

**Backend**
- Una sola función `sanitizeUser`.
- El JWT no debe firmarse con la fila completa del usuario: debe llevar solo los claims mínimos.
- Proteger `lastAccessDate ON UPDATE` en cualquier UPDATE masivo.
- Necesitamos staging: hoy nodemon publica cada `.js` directo en producción, con 2-3 s de 502.
- Separar la vigencia del token de la fecha de gracia.

**UI con Provider**
- Mantener la regla de providers locales.
- Usar `Selector` o `listen:false` y no poner `notifyListeners` en cada `onChanged`.
- El cronómetro no debe reconstruir el Scaffold en cada tick.

## Contradicciones entre documentos

1. **Valor de `isNew` al marcar como leída.** `NOTIFICATION_FIX_IMPLEMENTATION` y `SCHEMA_COMPARISON` (2025-10-15) envían `isNew: 1`. `NOTIFICATION_RACE_CONDITION_FIX` (2025-11-12, más reciente) dice que el repositorio envía `isNew=0` para marcar como leída. Hay que verificarlo en el código. Además el backend citado (`user.controller.js:1597-1642`) hace `UPDATE … WHERE idUser = ?`, sin filtrar por `idNotification`.
2. **Mecanismo de programación.** `NOTIFICATION_PACKAGES_INFO` (2025-10-15) describe `zonedSchedule` con `exactAllowWhileIdle` como lo vigente y «completado». `NOTIFICATION_FIX_SAMSUNG` (mismo día) lo reemplaza por `Future.delayed`. El Samsung es el que corresponde al cambio de código.
3. **Columnas de notificación.** La guía Samsung dice que en `notification_local` se guardan `scheduledDateTime` e `isScheduled`. El esquema v9 certificado ese mismo día no tiene esas columnas.
4. **SDK mínimo.** `NOTIFICATION_PACKAGES_INFO` (oct-2025): minSdk 21, target 35. `PLAN_MIGRATION_ANDROID_16` (ago-2026): minSdk 24. El más reciente es el de 2026.
5. **Ruta destino al tocar una notificación.** El fix de timing (2025-10-18) navega a `/workout-detail`. `PENDING_TASKS` (2025-10-03) dice que esa ruta no existe. `PENDING_ACTIONS` (2025-10-18) dice que se cambió a `/workoutcarousel`. Este último es el vigente.
6. **Permiso de ubicación en iOS.** `PERMISSION_WIDGET_FIX` (2025-10-18) usa `permission_handler.locationWhenInUse`. `PENDING_ACTIONS` (mismo día) dice «usar Geolocator en lugar de permission_handler».
7. **Corrección del video.** `RESUMEN_SESION_2025_10_29` (madrugada) espera el procesamiento con 13 s de bloqueo. `SESSION_COMPLETE_2025_10_29_TARDE` identifica como causa raíz el orden del flag. No queda claro si la espera de 13 s se mantuvo.
8. **Formulario de perfil.** `PROFILE_FIELDS_RESET_FIX` propone un Selector global sobre isSaving o isUploadingImage. `PROFILE_FORM_FLICKERING_FIX` (mismo día, posterior) lo declara antipatrón y lo elimina.
9. **Frecuencia de sincronización.** Se repite «cada 5 minutos», pero el escenario del race condition muestra un PULL automático a T=1s y a T=30s. Hay más disparadores (PULL al abrir pantallas, sync inmediato) que los docs no concilian.
10. **Cifras de la migración de correo.** 268/13/506 en la simulación (11-ago) contra 270/14/507 en la ejecución (13-ago). La causa es el tiempo transcurrido. También hay discrepancias de 787, 788, 789 y 790 usuarios según el día. El §12-octies deja el aviso a 52 usuarios como pendiente, mientras que el §12-nonies (16-ago) dice que «los 52» ya lo recibieron. El más reciente es el 12-nonies.
11. **`accessType` por defecto.** El esquema local usa `'Guest'` y el sync inicial usa `?? 'Owner'`. Ningún documento lo resuelve.
12. **Placeholder de usuario.** `PLACEHOLDER_STRATEGY` (2025-10) dice que se usa en unos 30 caballos y en «cantidad variable» de workouts. `PLAN_EMAIL_VERIFICATION` (2026) dice que la cuenta tiene 24 workouts.
13. **Modelo de workout programado.** La propuesta usa `executionStatus` 0/1. El esquema MySQL documentado el 2025-10-15 tiene `isCalendar` y no `executionStatus`. Hay que confirmar contra el esquema real.
14. **Endpoint de perfil.** `PROFILE_OFFLINE_FIRST` envía a `POST /api/user/profile`. Ningún otro documento del lote lo confirma. La ruta de perfil en Flutter también pasó de `/profile_new` (oct-1) a `ProfilePage` dentro de `MorePage`.
