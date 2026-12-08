# Lectura 2.3.1 — lote 05: login, campo media, migración v1→v2, informes mensuales ene–may 2026, sesión multicaballo, notificaciones

Fuente: `/Users/lescalona/Development/MobileApps/eworkout/v2.0/eworkout/docs/`. Se leyeron 24 de 24 archivos completos, de principio a fin.

## Archivos leídos completos

| # | Archivo | Fecha | Qué es |
|---|---------|-------|--------|
| 1 | `LOGIN_FLOW_COMPLETE_2025_10_15.md` | 15-oct-2025 | Flujo de arranque y login: ModuleController → checkAuthStatus → SignIn → InitialSync/Chronometer, almacenamiento seguro, biometría |
| 2 | `MEDIA_FIELD_SPEC.md` | oct-2025 | Especificación del campo JSON `media` (arreglo directo) para usuario, caballo, workout y workoutstream |
| 3 | `MIGRATION_ACTIVITY_LOG.md` | 1-oct-2025 | Bitácora de la primera migración por usuario (endpoints `/api/migration/*`), defectos y su arreglo. **Contiene credenciales en claro** |
| 4 | `MIGRATION_COMPLETE_GUIDE.md` | oct-2025 (sin día) | Guía de despliegue de la migración por usuario; ejemplo de media con el formato viejo `photos/videos/audios` |
| 5 | `MIGRATION_COMPLETE_SUMMARY.md` | 6-oct-2025 | Resultado de la migración masiva `migrate_standalone.mjs` (24.862 registros, 7 tablas, placeholders) |
| 6 | `MIGRATION_DOCUMENTATION.md` | oct-2025 | Arquitectura de migración, login contra BD legacy, MD5/BCrypt, esquemas SQLite `*_local` |
| 7 | `MIGRATION_ENDPOINT_FIX_2025_10_13.md` | 13-oct-2025 | Arreglo de la consulta de workouts de `/api/migration/migrate` (permisos reales vs metadatos) |
| 8 | `MIGRATION_LOG.md` | oct-2025 (3 sesiones + hotfix del 3-oct) | Paso a arquitectura por features, notificaciones offline, cambio de contraseña, subida de foto, Art Gallery directo al API. **Contiene contraseñas de prueba en claro** |
| 9 | `MIGRATION_MAPPING.md` | oct-2025 | Mapeo campo a campo v1 (`eWorkout`) → v2 (`echronometer`) |
| 10 | `MIGRATION_PLAN_V1_TO_V2.md` | 5-oct-2025 (cert. 9-oct) | Plan en 2 fases (masiva + incremental), cálculo de velocidad por lapso, fix de permisos. **Contiene credencial en claro** |
| 11 | `MIGRATION_WORKOUT_PERMISSIONS_FIX.md` | 13-oct-2025 | Error 403 al sincronizar lapsos; arreglo en backend y SQL retroactivo (4.315 permisos). **Contiene credencial en claro** |
| 12 | `MONTHLY_REPORT_JANUARY_2026.md` | 30-ene-2026 | v2.2.7: deep links, compartir workout, cuelgue de video iOS, páginas web de compartir, Android 16 KB |
| 13 | `MONTHLY_REPORT_FEBRUARY_2026.md` | 2-mar-2026 | Arreglo definitivo del video en iOS, confirmación de distancia, normalización de WorkoutType/Surface, `Unassigned` |
| 14 | `MONTHLY_REPORT_MARCH_2026.md` | 31-mar-2026 | Registro de accesos (`accesslog`) con IP y geolocalización en el servidor |
| 15 | `MONTHLY_REPORT_APRIL_2026.md` | 30-abr-2026 | Duplicados en `accesslog` (arreglo en 3 capas); contexto del panel PHP de administración |
| 16 | `MONTHLY_REPORT_MAY_2026.md` | 31-may-2026 | v2.2.8 build 147; overflow en SignIn; estado vacío del cronómetro; caso Etnico (workouts con `idHorse=''`); logs de auditoría |
| 17 | `MULTI_HORSE_SESSION_PLAN_2025_11_25.md` | 25-nov-2025 | Plan para cronometrar varios caballos a la vez (un workout por caballo, mismo `sessionId`) |
| 18 | `NOTIFICATIONS_ARCHITECTURE_PROPOSAL_2025_10_15.md` | 15-oct-2025 | Propuesta de Luis (push + local + sincronización) y refinamiento: flujo asimétrico, PULL cada 5 min |
| 19 | `NOTIFICATIONS_CLEANUP_LOG_2025_10_15.md` | 15-oct-2025 | Respaldo y TRUNCATE de 1.360 notificaciones legacy en MySQL. **Contiene credencial en claro** |
| 20 | `NOTIFICATIONS_REVIEW_2025_10_15.md` | 15-oct-2025 | Revisión: "95 %" implementado; faltan el PULL y que el handler de push guarde en SQLite |
| 21 | `NOTIFICATIONS_STATUS_2025_10_15.md` | 15-oct-2025 | Estado de notificaciones antes de la limpieza; plan de limpieza. **Contiene credencial en claro** |
| 22 | `NOTIFICATION_BADGE_ANALYSIS.md` | 15-oct-2025 | Análisis del badge del AppBar, que solo leía del servidor; 3 opciones |
| 23 | `NOTIFICATION_BADGE_FIX_2025_10_15.md` | 15-oct-2025 | Badge híbrido implementado (primero SQLite, después reconciliación con el servidor) |
| 24 | `NOTIFICATION_CERTIFICATION_2025_10_15.md` | 15-oct-2025 | Certificación: los campos `isRead/readAt` locales no calzan con `status/lastAccessDate` del servidor; correcciones pendientes |

## Funciones y comportamiento de la app y del API

### Arranque, sesión y login (`LOGIN_FLOW_COMPLETE_2025_10_15.md`)
- **ModuleController** (`modulecontroller.dart:45-71`): `initializeLanguage()` → `_runSyncQueueMigration()` → `userProvider.checkAuthStatus()`. La pantalla se decide en este orden (`:135-162`): Splash si aún no inicializa; luego Onboarding; luego SignIn si `isLoggedIn != true`; luego SignIn→InitialSync si `needsInitialSync`; y si no, Chronometer. `MIGRATION_LOG.md` fija la regla de que **el ModuleController es la única autoridad de navegación**: las features solo cambian banderas y navegan a `/`.
- **checkAuthStatus()** (`user_provider.dart:264-308`): lee `wa_idUser` de FlutterSecureStorage y busca ese usuario en `user_local`. Si existe, `_isLoggedIn=true`. **No vuelve a validar el token con el servidor y no fija `needsInitialSync`.**
- **signIn()** (`user_provider.dart:364-402`) → `ApiDataBase.signIn()` hace `POST /api/user/signin` con `{email,password}`, guarda el token y arma `User.fromJson`. Para calcular **needsInitialSync** cuenta las filas de `userhorse_local WHERE idUser=?`: si hay 0, hace falta la sincronización inicial. Un usuario sin caballos siempre vuelve a la sincronización inicial.
- Validaciones: el correo usa una regex y la contraseña pide **mínimo 6 caracteres** (`isSignInFormValid`). Hay switch de Remember Me y botón de ayuda (`/help`, `currentHelp:1`).
- Errores: 401 muestra "Invalid email or password". Una DioException muestra "Connection error: Unable to connect to server". **No existe login sin conexión**: sin red no se puede entrar, aunque haya datos locales.
- Biometría (`signin_page.dart:96-109, 306-338`): `signInWithBiometrics()` lee **`wa_biometric_email` y `wa_biometric_password`** (la contraseña guardada tal cual en secure storage) y llama al mismo `signIn()`.
- Claves de secure storage: `wa_token`, `wa_refreshToken`, `wa_idUser`, `wa_biometric_email`, `wa_biometric_password`, `wa_biometrics`, `wa_isonboarding`. Ojo: `setToken()` (`api_database_service.dart:184-189`) escribe en **`ea_token`**, un prefijo distinto.
- Red: `_connectTimeout=15 s`, `_receiveTimeout=60 s`, `_maxRetries=3`. El interceptor reintenta solo cuando el error es un timeout (`:133-157`).
- Al cerrar sesión se repone `wa_isonboarding='true'` (`rxd_user.dart`, en `MIGRATION_LOG.md`).
- `MONTHLY_REPORT_APRIL_2026.md` describe 8 escenarios de autenticación: signup (POST /signup → GET /me), login con datos locales (solo /signin), login sin datos locales (/signin → GET /me), biometría, arranque en frío con token guardado (`GET /api/user/me`), resume y minimizado (sin llamadas), refresh. **`refreshToken()` está definido pero Flutter nunca lo llama.** El signup fija **`needsInitialSync: true`** en código (`api_database_service.dart:579`), e InitialSync siempre llama `GET /api/user/me` (`initial_sync_service.dart:383`).

### Campo `media` (`MEDIA_FIELD_SPEC.md`, `MIGRATION_MAPPING.md`)
- Es un arreglo JSON directo, sin envoltorio, en `user_local.profileMedia`, `horse_local.media`, `workout_local.media` y `workoutstream_local.media`. Cada objeto lleva `type` (MIME), `filename` (URL completa o ruta relativa; `fullUrl` le antepone el bucket de DigitalOcean Spaces `eworkoutspace.sfo3`), `uploadedAt` (ISO 8601), `uploadedBy`, `visibility`, `description` y `syncStatus` (0 pendiente, 1 sincronizado, 2 error).
- `visibility` admite `public`, `private`, `team` (audio grabado **durante** el workout) y `additional` (audio grabado **después**). Reemplaza al campo eliminado `isDuringWorkout` y al `isAditional` de v1 (0→team, 1→additional).
- En el modelo `mdl_media.dart` hay extensiones `images/videos/audios/teamAudios/additionalAudios/primaryImage`. El lector acepta también el formato viejo con envoltorio `{"media":[...]}`.

### Migración v1 → v2
- Primera versión, por usuario al hacer login (`MIGRATION_ACTIVITY_LOG.md`, 1-oct): `POST /api/migration/check {email}`, `POST /api/migration/migrate {userId}`, `GET /api/migration/stats/:userId`, y `DELETE /api/migration/clean/:userId` solo para desarrollo. Se probó con el usuario de Luis: 25 caballos, 646 workouts, 3.613 lapsos, unos 20 s. Más adelante `/migrate` devuelve **todos los datos en una sola respuesta** y Flutter los inserta en SQLite dentro de una transacción (`MIGRATION_DOCUMENTATION.md`). El signin del API probaba primero en v2 y, si no encontraba al usuario, buscaba en legacy con `checkUserInLegacy` y validaba con MD5 o BCrypt según `password_type`.
- Plan del 5-oct (`MIGRATION_PLAN_V1_TO_V2.md`): la migración por usuario no traía las relaciones `userhorse` de los demás usuarios, así que los caballos compartidos no aparecían. Por eso se pasó a una **migración masiva antes del lanzamiento**, más un sync incremental desde v1 con fecha de corte `2025-10-15`.
- Migración masiva ejecutada el 6-oct con `scripts/migrate_standalone.mjs` (`MIGRATION_COMPLETE_SUMMARY.md`): user 579 (+1 placeholder "Deleted User", id `00000000-…`), horse 460 (+1 "Unassigned Horse"), userhorse 519, workout 2.970, workouttime 15.189, userhorseworkout 3.984 y notification 1.361. El script **borra todo v2 antes de migrar**, usa `ON DUPLICATE KEY UPDATE`, desactiva las FK, y elimina los triggers de velocidad para recrearlos al final. El JSON `permissions` de `userhorse` se convierte en las columnas `customColor`, `accessType`, `isNew` e `isFavorite`.
- El 13-oct se corrigió la consulta de workouts de `/migrate` (`MIGRATION_ENDPOINT_FIX_2025_10_13.md`). Antes usaba `JOIN userhorseworkout`, que son metadatos. Ahora usa `WHERE w.createdBy = ? OR EXISTS (SELECT 1 FROM userhorse uh WHERE uh.idHorse=w.idHorse AND uh.idUser=?)`. Para Luis pasó de 820 a **871 workouts**: 236 solo propios, 309 propios y compartidos, 326 solo compartidos. El carrusel filtra con `INNER JOIN workouttime_local` y `isCalendar=0`, por lo que muestra unos 820. La app v1 mostraba unos 630.

### Perfil, ajustes y Art Gallery (`MIGRATION_LOG.md`)
- **Cambio de contraseña** (`profile_provider.dart`): validaciones de mínimo 6 caracteres, distinta de la actual y con confirmación. La contraseña **no se guarda en `user_local`**, pero viaja **en texto plano dentro de `sync_queue.data`** (`user_provider.dart:641-660`). El `sync_service.dart:230-245` manda el centinela `__KEEP_CURRENT_PASSWORD__` cuando no hay cambio.
- **Foto de perfil**: `POST {baseUrl}/api/utilities/uploadfile` (multipart, campo `upload`, nombre `profile_<id>_<ms>.jpg`). Del servidor se toma `key` y se guarda un `Media` con `syncStatus:1`. Requiere red y no tiene cola para trabajar sin conexión.
- **Art Gallery**: el voto pasó de SQLite + sync_queue a llamar al API directamente: `POST /api/user/fetchartgalleryrating` (total global más `hasVoted`) y `PUT /api/user/setartgallery` (`votes:'1'`). La tabla `art_gallery_votes` quedó obsoleta sin borrarse. La tabla `galleryrating` en MySQL tiene `id, photo varchar(10), idUser, votes`.
- **Interruptores de ajustes**: FirstCall Sound, Paddock Sound, Horse Running Sound, Save On Stop. **Permisos visibles**: Notifications, Camera, Microphone, Storage, Photos, Videos.
- El patrón Profile es la referencia: un solo repositorio en `data/` que habla con SQLite y encola en `sync_queue`. El provider vive dentro de la página y no en `routes.dart`.

### Notificaciones (documentos del 15-oct)
- Lado cliente: `notification_repository.dart` (lectura local paginada de 20 en 20 con búsqueda; `getUnreadCount`; `markAsRead/markAllAsRead/deleteNotification` que escriben en local y encolan en sync_queue; `upsertNotification`; `batchInsertNotifications`), `notifications_provider.dart`, `push_notification_service.dart` (FCM, flutter_local_notifications, APNS, canal Android) y `local_notification_service.dart`. La versión de la BD local subió de 2 a 3 con `notification_local` y sus índices; la certificación menciona luego las versiones 8 y 9.
- API: `POST /api/user/fetchnotification`, `fetchallnotifications` (20 por página, búsqueda, orden por `registerDate DESC`), `fetchtotalnotification`, `PUT /api/user/setstatusnotification` (`{idUser,idNotification,isNew,isMarkAll}`) y `DELETE /api/user/deletenotification` (`{idUser,idNotification}`, valida el dueño). Si no hay notificaciones, `fetchallnotifications` responde `success:false`, "No notifications available".
- Faltaban dos cosas: el **PULL** periódico y que los 4 handlers de push (`onMessage`, `_firebaseBackgroundMessage`, `onMessageOpenedApp`, `initialMessage`, en `main.dart`) **guarden en SQLite**.
- **Badge** (`cmp_appbarmain.dart:189-249`): primero muestra el conteo local (`getUnreadCount`) y después `_syncWithServer()` sin await. Si el servidor da otro número, se **impone el número del servidor**.

### Informes mensuales (2026)
- **Enero (v2.2.7)**: el deep link verifica la sesión y, si no hay sesión, guarda el enlace pendiente y lo procesa después del login (manual o biométrico) (`deep_link_service.dart`, `main.dart`, `signin_page.dart`). Al compartir un workout se **sincroniza antes de generar el enlace**, porque con `syncStatus=0` el enlace salía roto, y se crea el permiso del destinatario al abrir el deep link (`workout_repository.dart`). Como el API no devuelve `workoutTime`, el caballo en la pista usa el `total` del último lapso. Las páginas web EJS `workout_share.ejs` y `horse_share.ejs` se hicieron responsive y se ajustó el CSP de Helmet. Soporte Android 16 KB: Flutter 3.38.5, AGP 8.5.1, NDK R28.
- **Febrero**: arreglo definitivo del cuelgue de video en iOS (`NSInternalInconsistencyException`): `FlutterVolumeController.setVolume()` chocaba con el `AVAssetWriter` de ReplayKit, y ahora el listener de volumen se apaga antes de grabar y se enciende después. **Confirmación de distancia** con `actualDistanceFurlongs`: los triggers MySQL lo respetan, y la traza se dibuja desde la meta (`startIn = original + (totalLaps - actualDistanceFurlongs)`). Los tipos y superficies se normalizaron a Title Case con `WorkoutFieldNormalizer`. `Unassigned` es ahora el valor por defecto de género y color (#3A4DB0). La temperatura se muestra en °F. Los SnackBar son flotantes y duran 3 s.
- **Marzo**: `getClientIp()` y `logUserAccessInternal()` en `user.controller.js` registran en `accesslog` (país, ciudad, ISP, lat/lon, zona horaria, vía ip-api.com con 5 s de timeout) en 4 puntos: signin, signup, `/me` y refresh.
- **Abril**: la deduplicación descarta un registro si ya hay otro del mismo usuario en los 2 s anteriores. Panel PHP "Equitime Chronometer Control Panel" en `/var/www/apps/eworkout/`: PHP 7.4, RBAC con `group/module/task/access`, módulos HORSE/WORKOUT/NOTIFICATION/REPORT, envío masivo por FCM, y Spaces con las carpetas `profiles/`, `notifications/` y `horses/`. Comparte la BD `echronometer` con el API Node.
- **Mayo (v2.2.8 build 147)**: el estado vacío del cronómetro depende de `useVolumeButtons` ("Presione el botón de subir volumen o toque la pantalla…" frente a "Toque la pantalla…"). El número de versión hay que cambiarlo en **11 lugares**; iOS estaba en build 1 y Android en 146. Logs de auditoría `[UNASSIGNED-WORKOUT-CREATE]` y `[UNASSIGNED-WORKOUT-UPDATE-WARNING]` en `workout.controller.js`.

### Sesión con varios caballos (`MULTI_HORSE_SESSION_PLAN_2025_11_25.md`, solo plan)
Un cronometraje se guarda como N workouts, uno por cada caballo elegido, incluido "Sin Asignar" (`idHorse=''`). Todos llevan el mismo `sessionId` (UUID), comparten las mismas URLs de `media` y **cada uno tiene su propia copia de los lapsos**. Se agrega la columna `sessionId` en `workout_local` y `workout` (VARCHAR(36), con índice), el selector `CmpDropDownSearch` pasa a `multiSelection:true` y se muestra un badge "Sesión compartida".

## Reglas de negocio y del dominio

- **Accesos**: `userhorse.accessType` ∈ Owner/Trainer/Guest, más `customColor`, `isNew` e `isFavorite` por usuario. Ejemplo: "Astrologo" tiene 9 usuarios (5 Owners y 4 Guests). En `horse_local` el `accessType` vale `'owner'` por defecto.
- **Quién ve un workout**: lo ve si lo creó (`createdBy`) o si tiene una relación `userhorse` con el caballo. `userhorseworkout` guarda `isFavorite`, `isNew` y `rating`. Sin embargo, el backend **también usa `userhorseworkout` como permiso de escritura**: sin esa fila, sincronizar los lapsos devuelve 403.
- Un **workout sin caballo** (`idHorse=''`) es válido para el creador ("track dynamics"), pero ningún Owner lo ve por `userhorse` (caso Etnico).
- Un workout de **calendario** se marca con `isCalendar=1` y no tiene lapsos. El carrusel excluye los workouts con `isCalendar=1` y los que no tienen lapsos.
- **Lapsos**: el texto se normaliza de "Lapso nº XX" a "Lap nº XX". El servidor guarda `time` como texto `HH:MM:SS.cc`. Un lapso se asume de 1 furlong: `calculate_lap_speed_mph()` usa **200 m** (no 201,168), y desde febrero de 2026 se usa `actualDistanceFurlongs` si existe. La velocidad se guarda en mph. Para la velocidad del workout completo, el mapeo usa 1 furlong = 201,168 m y factor 2,23694 de m/s a mph.
- **Género**: ENUM `stallion/mare/gelding/colt/filly`, al que se sumó `unassigned` en febrero de 2026. **Colores**: Unassigned #3A4DB0 y Grey/Roan #8E8E8E.
- **WorkoutType** canónicos: `Gallop`, `Handily`, `Breezing`, `Work`. Valores heredados: Breeze→Breezing, Handling→Handily. **Superficies**: `Artificial`, `Dirt`, `Turf`; synthetic, all_weather y sand pasan a Artificial. Colores en Trends: Turf verde, Dirt marrón, Artificial arena.
- **trackCondition** vale por defecto `'good'` en la migración y `'fast'` en el esquema y el mapeo. `weatherData` es JSON y es nulo en los datos migrados.
- **Compartir**: los deep links llevan a páginas web EJS. La tabla `share` de v1 pasó a llamarse `shareworkout` y existe `sharehorse`. Al compartir se crea el permiso del destinatario. Al actualizar un workout el servidor **vuelve a mandar push** a los usuarios del caballo, y esto confundió a Luis el 25-may-2026.
- **Notificaciones** en MySQL: `status` 0 = no leída y 1 = leída. `payload` lleva por ejemplo `typeElement:"new_workout"`.
- **Art Gallery**: cada usuario puede votar una sola vez por obra (`hasVoted`) y el total es global.
- La BD legacy `eWorkout` era **solo lectura**: nunca se escribía en ella.

## Decisiones de Luis (con fecha y fuente)

- **3-oct-2025** (`MIGRATION_LOG.md`, hotfix): "Debes siempre revisar los campos que estas manejando contra la BD v2 y la BD local". Regla de verificar el esquema antes de escribir SQL.
- **5/6-oct-2025** (`MIGRATION_PLAN_V1_TO_V2.md`, `MIGRATION_COMPLETE_SUMMARY.md`): se adopta la migración masiva antes del lanzamiento en lugar de la migración por usuario. No se atribuye a Luis de forma explícita, pero él ejecutó el plan.
- **15-oct-2025** (`NOTIFICATIONS_ARCHITECTURE_PROPOSAL_2025_10_15.md`), propuesta literal de Luis: "sistema mixto, locales y push, se guardan en el droplet y en la bd local la que corresponda al usuario… sincronizarse siempre y cada cierto tiempo en periodos cortos". Se le recomendó un flujo asimétrico con PULL cada 5 min; el documento cierra preguntando si está de acuerdo, sin registrar la respuesta.
- **15-oct-2025** (`NOTIFICATIONS_STATUS_2025_10_15.md`), "decisión de producto": **no migrar** las notificaciones de v1. Se respaldaron (670 KB) y se hizo TRUNCATE de 1.360 filas (`NOTIFICATIONS_CLEANUP_LOG_2025_10_15.md`).
- **25-nov-2025** (`MULTI_HORSE_SESSION_PLAN_2025_11_25.md`), requerimiento del cliente: varios caballos por sesión. Decisiones: sin límite de caballos (en la práctica 5–6), **no editable después**, media no duplicada, lapsos duplicados, el color en pista es el del primer caballo y "Sin Asignar" siempre está disponible.
- **6-feb-2026** (`MONTHLY_REPORT_FEBRUARY_2026.md`): valores por defecto `Unassigned` y color EquiTime Blue #3A4DB0 (antes se probaron dorado y plateado). Nueva regla tras el incidente: **respaldar en el Droplet antes de cualquier `scp`** y copiar luego la versión del Droplet al local.
- **26-feb-2026**: temperatura en Fahrenheit "per user preference".
- **27-may-2026** (`MONTHLY_REPORT_MAY_2026.md`): Luis confirmó la corrección del caso Etnico ("Si, si los veo"). Se decidió dejar logs de auditoría en lugar de alertas.

## Defectos encontrados, causa y cómo se resolvieron

1. **`photoUrl` no existía en el `user` de v2**: se transformó a `profileMedia` (1-oct-2025).
2. **FK de `createdBy` en la migración por usuario**: se usó el id del usuario que se migraba. En la migración masiva se usó un usuario placeholder `0000…`, y un `idHorse` vacío pasó al caballo placeholder. **Se pierde la autoría original.**
3. **El trigger `tr_workouttime_calculate_speed` fallaba** con `'00:00:07.87'`: se eliminó el trigger y, en la migración masiva, **se truncaron las centésimas** (`'00:00:01.34'→'00:00:01'`). Después, el UPDATE masivo de velocidad dio mín. 0, **máx. 41.425 mph y promedio 270 mph**. Eso indica lapsos de 0–1 s y datos dañados, aunque el 9-oct se dieron por "realistas".
4. **Formato de fecha ISO rechazado por MySQL**: se resolvió con `toMySQLDateTime`. Un género nulo o inválido pasó a `gelding`.
5. **`/migrate` traía los workouts por metadatos**: faltaban 51, y se corrigió con la consulta por permisos (13-oct).
6. **403 al sincronizar lapsos** de workouts creados desde el Calendario: `createUserWorkoutRelationships` solo creaba filas `userhorseworkout` para usuarios con `userhorse`. Ahora siempre inserta al creador, y un SQL retroactivo agregó 4.315 filas (13-oct).
7. **Art Gallery daba 500** por la columna `updated_at`, que no existe: se quitó y `lastVoted` pasó a ser `new Date()`. Ese valor es falso: es la hora actual, no la del voto (3-oct).
8. **URL de subida sin `/api/`**: daba 404/502 (oct-2025).
9. **La contraseña no se sincronizaba**: se agregó a sync_queue en texto plano.
10. **El badge leía solo del servidor**: se cambió a un esquema híbrido (15-oct).
11. **Notificaciones con esquemas incompatibles**: `isRead/readAt` en local frente a `status/lastAccessDate` en MySQL, `status DEFAULT 1` en local (las nuevas se ven como leídas) y sync que enviaba campos que el API no conoce. La certificación pide migrar la BD local de la versión 8 a la 9 y corregir el repositorio y el sync. No consta que se haya hecho.
12. **Video duplicado** al guardar: la ruta prevista se agregaba al iniciar y otra vez al detener; ahora al detener se reemplaza (7-feb-2026).
13. **Con autoSave ON y Swipe UP se perdían workouts**: faltaba `await provider.stopWithLap()` en 1 de los 7 flujos de guardado (7-feb-2026).
14. **El trigger de velocidad sobrescribía la distancia confirmada**: se corrigió para usar `actualDistanceFurlongs` (6-feb-2026).
15. **Mayúsculas y minúsculas mezcladas** (Joi aplicaba `.lowercase()`): se normalizó en 5 puntos (PUSH, PULL, InitialSync, guardado local, migración), con `toTitleCase()` en el backend y un UPDATE de 7 filas de `Handling`.
16. **Caída del API** al sobrescribir `horse.controller.js` local, que estaba desactualizado (faltaba `updateAccessType`): se restauró desde el backup del Droplet (6-feb-2026).
17. **`accesslog` duplicado** (signup o login sin datos seguido de `/me` en el mismo segundo, más un LEFT JOIN con MAX en PHP): se limpiaron 94→89 filas, se agregó la deduplicación de 2 s y se reescribió la consulta con desempate (14-abr-2026).
18. **Caso Etnico**: 3 workouts de Ivan del 23-may con `idHorse=''`, invisibles para el Owner. La causa no se determinó (posible fallo del selector). Se corrigió con un UPDATE manual y se agregaron logs de auditoría.
19. **UI**: overflow de 15 px en SignIn en español, que llevaba 5 meses; el estado vacío quedaba tapado por un `SizedBox(286)` dentro de un `Expanded`; los SnackBar no se cerraban solos (`SnackBarBehavior.fixed` con `SnackBarAction`, en 71 llamadas).

## Pendientes y deuda que quedaron abiertos

- **PULL de notificaciones** y **guardado de los push en SQLite**: pendientes al 15-oct, sin cierre documentado en este lote. También la migración de la BD local a la versión 9 para `status` y `lastAccessDate`.
- El **refresh de token** nunca se llama; no hay renovación de sesión documentada.
- Volver a cifrar con BCrypt las contraseñas MD5 en el primer login: solo se dejó como "mejora futura". Los usuarios migrados siguen con MD5.
- Los endpoints `/api/migration/*` **no tienen autenticación**: la guía advierte que no se deben exponer.
- Sync incremental desde v1 (`syncUserData`, corte 15-oct), analítica de la migración y rollback: planificados, sin cierre.
- Validar la corrección de `/migrate` reinstalando la app: quedó "pendiente usuario".
- Sesión con varios caballos: solo plan (11,5–16,5 h estimadas).
- Notificaciones: limpieza automática y límite de unas 100 locales; observar en vivo el conteo del badge.
- `art_gallery_votes` está por eliminarse (BD local "v4"). Faltan las pruebas de voto doble y de error.
- Copias locales del API desincronizadas con el Droplet (`user.controller.js`: local del 5-nov-2025 frente al 14-abr-2026 del Droplet). **Los despliegues se hacían por `scp` directo a producción, sin git.**
- La causa raíz del caso Etnico no se probó.
- Deuda técnica repetida en todos los informes: terminar la migración al patrón Provider (quedan RxDart y `rxd_user.dart`), cobertura de pruebas y un script único para subir la versión.
- Auditar otros endpoints que usen columnas inexistentes y crear `DATABASE_SCHEMA.md`.

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**
- SQLite como fuente de verdad para la UI, escritura optimista y cola de envío. Es el corazón de "local primero".
- Arreglo `media` unificado con `type` MIME, `visibility` (team/additional para audios) y `syncStatus` por archivo. Rutas relativas al bucket.
- Normalizador único de dominio (`WorkoutFieldNormalizer`) aplicado en todos los puntos de entrada y salida, con valores canónicos en Title Case.
- `actualDistanceFurlongs` y la traza dibujada desde la meta.
- Deduplicación de accesos en el servidor y logs de auditoría etiquetados (`UNASSIGNED-WORKOUT-*`).
- Regla de Luis: verificar los campos contra el esquema del servidor y el local antes de tocar SQL o API.
- Badge que muestra primero el conteo local.
- Deep link pendiente hasta que haya sesión.
- Respaldar antes de desplegar.

**Mejorar**
- **Sesión y aparatos**: permitir abrir la app **sin conexión** con la sesión guardada; hoy el login exige red. Implementar el refresh de token. Usar un solo prefijo de claves (no mezclar `wa_` y `ea_`). **No guardar la contraseña para la biometría**: usar un token o refresh token protegido por biometría. "Un usuario por equipo": al iniciar sesión con otro usuario hay que limpiar la BD local, porque hoy `needsInitialSync` cuenta `userhorse_local` por `idUser` y la BD podría mezclar datos de dos usuarios.
- **needsInitialSync**: decidirlo con una marca explícita (`initialSyncCompleted` o fecha del último pull) y no con "tiene caballos". Un usuario sin caballos no debe volver siempre a la sincronización inicial.
- **Restauración al cambiar de teléfono**: una descarga completa e idempotente, paginada (`/migrate` mandaba todo en una sola respuesta), en transacción y reanudable. Debe incluir los workouts por permiso real (`createdBy` OR `userhorse`) y los de calendario.
- **Permisos**: un solo modelo. La lectura y la escritura deben depender de `createdBy` más `userhorse.accessType`, no de la existencia de una fila de metadatos `userhorseworkout`. El 403 de los lapsos nació de esa dualidad.
- **Workout sin caballo**: dentro de la regla de la 2.5 ("un trabajo sin lapsos solo si es programado a futuro"), validar en el cliente y en el API que un workout con lapsos tenga caballo o que el "Sin Asignar" sea una decisión explícita y registrada. Avisar si un UPDATE quita el caballo.
- **Notificaciones**: un solo esquema (`status` + `lastAccessDate`), un id estable compartido entre push, servidor y local (hoy hay INT autoincremental, UUID TEXT y milisegundos temporales), PULL con `since`, y guardado en los 4 handlers de FCM. Evitar que un UPDATE de un workout viejo vuelva a notificar como si fuera nuevo.
- **Media sin conexión**: la foto de perfil se subía directo y sin cola. En la 2.5 toda subida debe ir a una cola con `syncStatus` 0/1/2, con reintento y progreso.
- **Contraseña**: no ponerla en `sync_queue`. El cambio de contraseña debe ser una llamada en línea y autenticada.
- **Datos globales** (votos de Art Gallery): mantener el criterio de llamar al API directo y no encolar, como excepción documentada a "local primero".

**No repetir**
- Credenciales en documentos y comandos con `-p'…'`.
- Truncar centésimas de los tiempos o calcular la velocidad con 200 m sin decirlo.
- Placeholders que borran la autoría.
- Triggers MySQL con lógica de negocio que pisan valores calculados en el cliente.
- `scp` directo a producción.
- Versión repartida en 11 archivos.
- `SizedBox` de altura fija dentro de un `Expanded`, y `Row` con texto traducible sin `Flexible`.
- El patrón SQL `LEFT JOIN … = (SELECT MAX(fecha))`.
- Endpoints sin autenticación.

## Contradicciones entre documentos

1. **Formato de `media`**: `MIGRATION_ACTIVITY_LOG.md` (1-oct) y `transformPhotoToMedia` en `MIGRATION_DOCUMENTATION.md` usan el envoltorio `{"media":[...]}`. `MIGRATION_COMPLETE_GUIDE.md` usa `{photos,videos,audios}` con `url`. `MEDIA_FIELD_SPEC.md` y `MIGRATION_MAPPING.md` exigen el arreglo directo. `MONTHLY_REPORT_APRIL_2026.md` (lo más reciente) dice que el móvil guarda `profileMedia` **con doble codificación JSON** y que el panel web usa el envoltorio con `url`. En la práctica conviven tres formatos.
2. **`isDuringWorkout`**: se eliminó en v2.1.0 (1-oct), pero el ejemplo de `MIGRATION_COMPLETE_SUMMARY.md` (6-oct) lo sigue mostrando (`visibility:"team", isDuringWorkout:true`).
3. **Mapeo de género**: en `MIGRATION_ACTIVITY_LOG.md` y `MIGRATION_MAPPING.md`, Male→stallion y el defecto es `stallion`. En `MIGRATION_DOCUMENTATION.md`, M/H/C→male/female/gelding con defecto `male`. En `MIGRATION_COMPLETE_SUMMARY.md` (6-oct, el que se ejecutó), un valor inválido pasa a `gelding`. Desde febrero de 2026 el defecto es `unassigned`.
4. **Fórmula de velocidad**: m/s sin convertir (`MIGRATION_DOCUMENTATION.md`, y el ejemplo `16.76 m/s` en el SUMMARY) frente a mph con 201,168 m/furlong (MAPPING) frente a mph con 200 m por lapso (función MySQL del PLAN). Febrero de 2026 agrega `actualDistanceFurlongs`.
5. **`trackCondition` por defecto**: `'good'` (SUMMARY) frente a `'fast'` (MAPPING y esquema `workout_local`).
6. **`workouttime.registerDate`**: el MAPPING dice que es un campo nuevo en v2; el ACTIVITY_LOG dice que v2 no lo tiene, y fue un error de la migración.
7. **Para qué sirve `userhorseworkout`**: según `MIGRATION_ENDPOINT_FIX_2025_10_13.md` es "solo metadata, NO permisos", pero `MIGRATION_WORKOUT_PERMISSIONS_FIX.md`, del mismo día, lo trata como permiso de escritura (el 403).
8. **Notificaciones v1**: se migraron 1.361 el 6-oct (SUMMARY dice "Push notifications disponibles") y se borraron 1.360 el 15-oct con la decisión de "no migrar".
9. **Esquema de `notification` en MySQL**: en CLEANUP (`DESCRIBE` real del 15-oct) el `id` es varchar(255) y hay `isRead`, sin `status` ni `token`. En REVIEW y CERTIFICATION el `id` es INT AUTO_INCREMENT y hay `status`, `token` y `lastAccessDate`. La propuesta de arquitectura inventa `type` y `createdBy` (el SUMMARY dice que `createdBy` no existe). El DESCRIBE es la evidencia más directa.
10. **Esquema de `notification_local`**: STATUS tiene `isRead` con defecto 0. BADGE_ANALYSIS tiene `status` con defecto 0. CERTIFICATION dice que conviven `isRead`, `readAt` y `status` con defecto **1**.
11. **Endpoint de "marcar leída"**: el código citado en REVIEW llama `/api/user/marknotificationasread`, pero el mismo documento y la certificación dicen `/api/user/setstatusnotification`. En ese endpoint, `isNew:1` significa "leída", un nombre que confunde.
12. **Endpoints de notificaciones "por crear"**: STATUS y CLEANUP proponen `POST/PUT/DELETE /api/notification/:id` como pendientes, mientras REVIEW dice que los endpoints `/api/user/*` ya existían.
13. **Versión de la BD local**: `MIGRATION_LOG.md` dice versión 3 (oct-2025) y CERTIFICATION, del mismo 15-oct, dice 8→9.
14. **Estado de notificaciones el 15-oct**: STATUS lo da por "100 % implementado", REVIEW por "95 %" y CERTIFICATION dice "requiere correcciones". El más reciente y prudente es CERTIFICATION.
15. **Versión en el informe de enero de 2026**: dice 2.2.7, mientras el de febrero dice que en febrero se pasó de 2.2.6 a 2.2.7.
16. **Velocidades "realistas"**: el PLAN las certifica el 9-oct ("26-49 mph") aunque su propia tabla muestra un máximo de 41.425 y un promedio de 270 mph.

**Nota de seguridad**: `MIGRATION_ACTIVITY_LOG.md`, `MIGRATION_PLAN_V1_TO_V2.md`, `MIGRATION_WORKOUT_PERMISSIONS_FIX.md`, `NOTIFICATIONS_STATUS_2025_10_15.md` y `NOTIFICATIONS_CLEANUP_LOG_2025_10_15.md` contienen la contraseña de MySQL en claro [credencial omitida]. `MIGRATION_ACTIVITY_LOG.md` y `MIGRATION_LOG.md` contienen contraseñas de la cuenta de prueba de Luis [credencial omitida]. Varios documentos traen la IP pública del Droplet, usuario SSH y rutas de llaves [omitido]. Conviene rotar esas credenciales y depurar los documentos.
