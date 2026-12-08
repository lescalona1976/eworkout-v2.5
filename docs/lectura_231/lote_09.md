# Lectura 2.3.1 — lote 09: streaming en vivo, sincronización, workoutType, sesión/token, Trends, Universal Links, tokens FCM

## Archivos leídos completos

34 de 34 archivos, leídos de principio a fin, en `v2.0/eworkout/docs/`.

**Streaming (13)**
- `STREAMING_COMPLETE_CERTIFICATION_2025_10_22.md` (22-oct-2025): certificación de start/stop del stream, badge LIVE en pantalla completa, botón de streaming durante la grabación, doble toque en HorseList y corrección de los parámetros del lap.
- `STREAMING_COMPLETE_DATA_FIX_2025_10_23.md` (23-oct): migración que agrega a `workoutstream` 11 campos de `workout` (Fix #6) y la copia completa en `startStream` (Fix #7).
- `STREAMING_REALTIME_UPDATES_COMPLETE_2025_10_23.md` (23-oct): Fixes #6 a #10. Crea `PUT /stream/:id/update`, valida que el caballo esté compartido y agrega `updateStreamData()`. **Trae una credencial en claro**: la contraseña root de MySQL [credencial omitida].
- `STREAMING_IMPLEMENTATION_STATUS_2025_10_25.md` (25-oct): inventario de lo que está implementado y lo que falta. Confirma 3 defectos.
- `STREAMING_VIEWER_COMPLETE_FIX_2025_10_25.md` (25-oct): 6 correcciones del viewer (formato de lap, colores, caballo, clima, `startPoint`, logs de media).
- `STREAMING_VIEWER_DETECTION_FIX_2025_10_25.md` (25-oct): defecto #2. El viewer no detectaba el fin del stream; se agrega una salida de respaldo de 10 s.
- `STREAMING_FIX_COMPLETE_2025_10_26.md` (26-oct, 04:36 UTC): `getStreamStatus` consultaba la tabla `workout` en vez de `workoutstream`.
- `STREAM_PROVIDERS_ANALYSIS_2025_10_26.md` (26-oct): diagnóstico de dos providers que se solapaban. Propone separar broadcaster y viewer.
- `STREAMING_REORGANIZATION_2025_10_26.md` (26/27-oct): elimina `WorkoutStreamProvider` y pasa el streaming del broadcaster a `ChronometerProvider`.
- `STREAMING_MEDIA_ISSUE_2025_10_26.md` (26-oct): el audio grabado antes de GO LIVE se perdía; el diagnóstico quedó abierto.
- `STREAMING_COMPLETE_FIX_2025_10_26.md` (26-oct, noche): fusión de media en el viewer, envío del último lap, reenvío de todos los laps, `stopStream`, navegación según el estado del stream y retiro del video del viewer.
- `STREAMING_MEDIA_MERGE_FIX_2025_10_27.md` (27-oct): el broadcaster acumula `_streamMedia` y envía la lista completa. Certificado.
- `STREAMING_MEDIA_RESTORE_SUCCESS_2025_10_27.md` (27-oct, 14:30–16:30): rollback del backend al backup `backup_LAPS_20251026_213430` (PM2 #13).

**Sincronización (8)**
- `SYNC_SOLUTION_DEFINITIVA.md` (13-oct): `media[].description` null producía un 400 de Joi. **Trae una credencial en claro**: la contraseña root de MySQL [credencial omitida].
- `SYNC_UPSERT_CHANGES.md` (14-oct): propone UPSERT (PUT y, si da 404, POST) contra los duplicados. Ya se habían borrado 32 duplicados del Droplet.
- `SYNC_ERROR_ANALYSIS_2025_10_15.md` (15-oct): un 400 por `workoutType = "Handling"`.
- `SYNC_ERROR_SOLUTION_2025_10_15.md` (15-oct): la solución propuesta para ese 400 (constantes, saneo y migración).
- `SYNC_FIX_IMPLEMENTATION_2025_10_15.md` (15-oct): la solución aplicada en 4 capas más una migración `FixWorkoutTypes`.
- `SYNC_FIX_2025_10_18.md` (18-oct): el PULL periódico no bajaba workouts ni caballos por 3 errores de mapeo.
- `SYNC_COMPLETE_FIX_2025_10_18.md` (18-oct): 11 errores corregidos en `sync_service.dart`.
- `SYNC_CERTIFICATION_ANDROID_DROPLET_2025_10_22.md` (22-oct): certificación con logs de Android y del Droplet. **Contiene un correo personal y un userId** [omitidos].

**Pruebas, notificaciones y sesión (3)**
- `TESTING_PLAN_2025_10_23.md` (22/23-oct): plan para probar los triggers con milisegundos, el FCM inmediato y la copia de laps. **Trae una credencial en claro**: la contraseña MySQL [credencial omitida].
- `TEST_NOTIFICATION.md` (sin fecha): pruebas de notificaciones locales programadas en un Samsung A34.
- `TOKEN_PERSISTENCE_ROOT_CAUSE_ANALYSIS.md` (6-nov): pérdida de sesión antes de los 60 días. **Trae en claro el JWT_KEY del backend** [credencial omitida] y un correo personal [omitido].

**Trends (3)**
- `TRENDS_FIX_CERTIFICATION.md` (6-oct): filtro de "Gate A/B" y restauración de las centésimas (15.178 registros). **Trae una credencial en claro**: la contraseña MySQL [credencial omitida].
- `TRENDS_FEATURE_DOCUMENTATION.md` (sin fecha): diseño de la pantalla global de Trends.
- `TRENDS_DUAL_LAP_FORMAT_HOTRESTART_FIX_2025_11_23.md` (23-nov): dos formatos de lap y el arranque solo del cronómetro en hot restart. **Contiene el hostname privado de la base de datos administrada** [omitido].

**Universal Links y tokens FCM (7)**
- `UNIVERSAL_LINKS_PLAN.md` (20-oct): plan inicial con el dominio `share.echronometer.com`, que nunca se usó.
- `UNIVERSAL_LINKS_V1.8.6_ANALYSIS.md` (20-oct): cómo eran los links en la v1.8.6.
- `UNIVERSAL_LINKS_SUMMARY.md` (20-oct): resumen de la v1.8.6.
- `UNIVERSAL_LINKS_INDEX.md` (20-oct): índice del análisis de la v1.8.6.
- `UNIVERSAL_LINKS_MIGRATION_PLAN_V2.md` (20-oct): plan de migración a la 2.0 con `DeepLinkRouter` y las tablas `shareworkout` y `sharehorse`.
- `UNIVERSAL_LINKS_IMPLEMENTATION_2025_10_20.md` (20-oct): implementación real con `app_links` 6.4.1, AASA y assetlinks. **Trae en claro la contraseña del keystore de firma Android** [credencial omitida].
- `USERTOKEN_MIGRATION_CERTIFICATION.md` (17-oct): migración de 335 tokens FCM de la base v1 a la v2.

## Funciones y comportamiento de la app y del API

### Streaming en vivo (broadcaster → viewer)

**Endpoints del API** (`workout_stream.controller.js`):

| Endpoint | Qué hace |
|---|---|
| `POST /api/workout/stream/start` | Recibe `{workoutId, horseId, startPoint}`. Crea o reutiliza el `workout`, crea la fila en `workoutstream` copiando trainer, jockey, racecourse, `workoutType` (por defecto `'breezing'`), `trackCondition` (por defecto `'fast'`), weatherData, media, comments e `isVisibleComments`. Valida que el caballo esté compartido (`accessType NOT IN ('Blocked','Suspended')`). Envía FCM a los seguidores (log: "Sent 7 FCM notifications"). |
| `POST /api/workout/stream/:id/lap` | Joi `{lapId: uuid, furlong: int 1..12, time: string}`. Inserta en `workouttimestream` con `ON DUPLICATE KEY UPDATE` y actualiza `lastActivityAt`. |
| `GET /api/workout/stream/:id/status` | Después del fix del 26-oct: `SELECT ws.*` con JOIN a `horse` (name, sire, dame, color, breed, media) y a `user` (`createdByName`). Laps ordenados con `ORDER BY CAST(lap AS UNSIGNED)`. Respuesta PLANA: `{...stream, usersOnline: guestsOnline, laps}`. |
| `PUT /api/workout/stream/:id/update` | Joi `updateStreamSchema`, después ampliado con `isStoped`, `media` y `startPoint`. Exige que el stream exista, que quien llama sea el creador (`createdBy == userId`) y que `status == 1`. El UPDATE es dinámico y toca `updatedBy` y `lastActivityAt`. **`media` se REEMPLAZA completa.** |
| `POST /api/workout/stream/stop` | Pone `status = 3` e `isStoped = 1`, copia los laps de `workouttimestream` a `workouttime` y calcula la duración (log: "Duration 00:01:14 – Total guests 0"). |
| `POST /stream/:id/guest/join` y `/guest/leave` | Llevan la cuenta de invitados (`guestsOnline` / `totalGuests`). |

**La tabla `workoutstream`** tenía `id, idHorse, date, surface, distance, workoutTime, speed, customColor, createdBy, status, media, guestsOnline, isStoped, totalGuests, startedAt, endedAt, lastActivityAt, startPoint`. El 23-oct se le agregaron `trainer, jockey, racecourse, workoutType, trackCondition ENUM('fast','good','yielding','soft','heavy','frozen'), weatherData JSON, comments VARCHAR(999), isVisibleComments, updatedBy, isCalendar, registerDate`.

Los valores de `status` son: 0 = no iniciado, ≥1 = transmitiendo, 3 = terminado.

**Broadcaster** (`chronometer_page.dart` + `chronometer_provider.dart`, después de la reorganización del 26-oct):
- `startStream`, `stopStream`, `addLapToStream({lapId, furlong, time, total})` y `updateStreamData({weatherData, comments, isVisibleComments, media})` viven en `ChronometerProvider` con `_isStreaming` y `_streamId`. El broadcaster no hace polling.
- `_handleGoLive()` sigue estos pasos: verifica la conexión, que haya caballo y que el caballo esté compartido. Si no lo está, abre `HorseDialogShare` y vuelve a verificar. Luego crea el workout en SQLite, lo sincroniza, llama a `startStream` y después a `_sendInitialDataToStream()`. Esta función sube a S3 los videos, las fotos y los audios (modo normal con `visibility:'team'`, pantalla completa con `'additional'`) y llama a `updateStreamData`.
- Hooks: la foto y el audio se suben a S3 y luego se llama a `updateStreamData(media:[nuevo])`. `captureWeather()` (se dispara en el START) y `updateComments()` empujan los datos solo si `_isStreaming`.
- `_addLapInternal()` envía el lap final de inmediato (`chronometer_provider.dart:392-401`).
- `_saveWorkout()` reenvía todos los laps (`chronometer_page.dart:2670-2680`), envía media, comentarios y clima, y llama a `stopStream()` (`:2717-2720`).
- Antes de guardar aparece el diálogo "Stop Live Stream?".
- UI: badge LIVE pulsante, escala 0.8→1.0 cada 500 ms, también en pantalla completa (`chronometer_camera_preview.dart:153-213`). El botón del stream siempre está visible y queda deshabilitado mientras se graba video (`:316-332`).

**Viewer** (`ChronometerStreamPage` + `ChronometerStreamProvider` + `workout_stream_repository.dart`):
- Hace polling cada 2 s. El cronómetro local se sincroniza así: `_elapsedTime = parse(serverTime) + stopwatch` y refresca cada 10 ms. Arranca solo cuando `status >= 1`.
- Reproduce los sonidos `first_call.wav`, `paddock.wav`, `horse_running.wav` y `beep-3.wav`.
- Cuando `status == 3` corta y lanza un "final polling" de 5 consultas × 2 s = 10 s.
- Salida de respaldo: si llegan 5 consultas con `isStopped`, sin laps nuevos y el cronómetro detenido, da el stream por terminado.
- Fusiona media por `filename` (`chronometer_stream_provider.dart:315-337` y `395-421`).
- Los colores salen de FlutterStorage (`lapFontColor`, `partialFontColor`, `totalFontColor`) mediante `GeneralProvider`.
- Los laps se muestran como `furlong.padLeft(2,'0')`. El caballo arranca en `startPoint` (0-7) y se detiene con `isTransmitting && !hasEnded`.
- Muestra el clima con `ChronometerWeatherInfo`. Las fotos aparecen a los 15 s y los videos a los 30 s; el video después se quitó del viewer.
- Filtros de media: `photos` = `isImage`, `audioComments` = `isAudio && visibility == team`.
- Navegación inteligente al tocar el push (`main.dart:452-520`): consulta `/status`. Si `status == 3` o `isStoped == 1` abre `/workoutcarousel` con `initialWorkout`; si no, abre `/chronometer-stream`.

### Sincronización (2.0/2.3)

- **Ciclo de `_performSync()`**: PUSH de `sync_queue`, luego PULL de notificaciones, de caballos (`POST /api/migration/migrate {userId, entities:['horses']}`) y de workouts (`GET /api/workout/?idUser&pageNumber=1&pageSize=100&dateFrom=<-30 días>&isCalendar=0`).
- Hay un `Timer.periodic` de 5 minutos (`SYNC_FIX_2025_10_18.md`). También se sincroniza al abrir la app y con pull-to-refresh.
- Los registros de `sync_queue` tienen `entityType, entityId, action, data(JSON), syncStatus 0/1, retryCount, createdAt`.
- Los laps se suben por separado con `POST /api/workout/:id/times` (201).
- Un workout cuya media sigue siendo un archivo local se salta ("PENDING LOCAL FILE – will skip workout") hasta que termina la subida en segundo plano a S3. El servicio de subida (`upload_media_file_service.dart:202-233`) reescribe la `media` en todos los registros de la cola (CREATE + UPDATE) del mismo workout.
- Si `PUT /api/workout/:id` responde 403 porque el workout programado solo existía en SQLite, se cae a `POST /api/workout/` (201).
- Mapeos que tuvieron que corregirse en el PULL (`sync_service.dart:1125-1401`):
  - `commentsPublic` → `isVisibleComments`.
  - `furlong` → `lap` (por defecto '01'), más `total` y `speed`.
  - En caballo: `registrationNumber, weight, height, status, createdBy, updatedBy`, y `dam` → `dame`.
  - `owner` y `trainer` se quitaron porque no existen en `horse_local`.
  - `breed ?? 'Thoroughbred'`.
  - `media` anidada: `horse['media']['media']`.
  - Los permisos (`customColor, accessType, isFavorite, isNew`) llegan planos en el objeto horse desde el JOIN, no como un array `permissions`.
  - `userhorse_local.id = '${userId}_$horseId'` y `lastAccessDate` se quitó.
- La regla que quedó fue que `sync_service.dart` debe ser idéntico a `initial_sync_service.dart`.
- La carga inicial usa `/api/migration/migrate` y devuelve `user, horses, workouts, workoutTimes, notifications`.

### Sesión y token
- El JWT dura 60 días (`expiresIn:'60d'`) y no hay refresh token. Se guarda en FlutterSecureStorage con las claves `wa_token` y `wa_idUser`. `wa_refreshToken` es código muerto: nunca se escribe ni se lee.
- La validación con el backend lee `response['user']['id']`; el defecto era que leía `response['id']`.
- Solo dos lugares borran las tres claves: el logout y el interceptor ante 401/403 (`api_database_service.dart:194-196`).

### Trends (`lib/src/features/trends/`: `trends_page.dart`, `trends_provider.dart`, `data/trends_repository.dart`)
- Es 100 % local (SQLite, sin API). El provider se crea en la página, no globalmente.
- Filtro de periodo: 7d, 30d, 90d, 1y y All.
- KPIs: Total Horses, Completed, Scheduled y Active Horses.
- Best Times: First, Last y Plus para 200 y 400 m, más una tabla por distancia.
- Hay 10 queries en el repositorio, pero los gráficos (Performance, AccessType, Surface, Heatmap, Distance) no están en la UI.
- Regla: 1 lap = 200 m. Para "First 200" busca `lap IN ('Lap nº 01','01')`.

### Universal Links (2.0)
- Las URLs son `https://api.echronometer.gelfensteinfarm.com/api/workout/share?ref={UUID}` y `/api/horse/share?ref={UUID}`. Se arman en `workout_dialogshare.dart:322` y `horse_dialogshare.dart:297`.
- `DeepLinkService` (`lib/src/services/deep_link_service.dart`) usa `app_links` 6.4.1, porque `uni_links` 0.5.1 rompía la compilación en Android.
- `_handleDeepLink` en `main.dart:518-578` espera 500 ms y luego navega: el workout a `/workoutcarousel {workoutId}` y el caballo a `/horselist {horseId}`.
- La AASA usa el appID `<TeamID>.com.stelliscorp.eworkout`. `assetlinks.json` se sirve con `express.static('.well-known')` (`app.js:99`). En Android hay `intent-filter autoVerify` por path exacto.
- En el plan de migración, el workout compartido tiene los flags `shareBasicInfo`, `shareVoiceNotes`, `sharePhotos`, `shareVideos` y `shareMoreInfo`.

### Tokens FCM
- La tabla `usertoken` v2 tiene `id UUID PK, idUser FK CASCADE, token TEXT, tokenType ENUM('device','fcm'), lastAccessDate` y UNIQUE sobre `(idUser, token(255), tokenType)`. Soporta varios aparatos por usuario.
- Se migraron 335 de 338 tokens (293 usuarios), pero solo 7 estaban activos en los últimos 7 días y 20 en los últimos 30.

### UX del cronómetro
- Doble toque en la tarjeta de un caballo abre `/chronometer` con el caballo ya cargado, siempre que `canTrain` (`horselist_page.dart:264-279`, `:821`).
- Botones de volumen: el volumen se fija en 50 % y se ignoran los cambios programáticos mediante la ventana `_isRestoringVolume` de 500 ms (`chronometer_page.dart:464-489`).

## Reglas de negocio y del dominio

- **Laps y furlongs**: 1 lap = 1 furlong = 200 m (Trends). En el stream, `furlong` es un entero de 1 a 12. `lap` es texto y convive en dos formatos: `'Lap nº 01'` (viejo, 3.633 registros por posición) y `'01'` (nuevo, 251). Ambos están en SQLite y en MySQL.
- `distance` se guarda como texto, por ejemplo `"02 Furlongs"`. Hay basura heredada: `"Gate A"` y `"Gate B"` son puntos de salida, no distancias, y Trends los filtra con `NOT LIKE 'Gate%'`.
- Los tiempos usan `HH:MM:SS.cc`. Las centésimas son críticas: en el hipismo 18.30 < 18.45.
- `speed` lo calcula un trigger MySQL (`tr_workouttime_calculate_speed`, `tr_workouttimestream_calculate_speed`). Sus versiones viejas usaban `TIME_TO_SEC`/`str_to_date`, truncaban las centésimas y daban 500 con milisegundos.
- **`workoutType`**: la API acepta solo `gallop, breeze, handily, breezing, work` o vacío, en minúsculas (Joi `.lowercase()`). La UI muestra `Gallop, Breeze, Handily, Breezing, Work`. `'Handling'` era un error y se mapea a `handily`.
- **Superficies**: Artificial, Dirt y Turf.
- **`trackCondition`**: fast, good, yielding, soft, heavy y frozen.
- **Calendario**: `isCalendar = 1` es un workout programado y `0` uno ejecutado. Ejecutar un workout programado lo pasa a 0 (UPDATE). El carrusel exige `isCalendar = 0`, `status = 1` y al menos un lap.
- **Accesos**: Guest solo ve. Trainer ve, entrena y modifica workouts. Owner tiene todo, incluido editar el caballo. Blocked y Suspended no cuentan. Entrenar exige `canTrain`.
- **Streaming**: solo se puede transmitir un caballo compartido. `isHorseShared` cuenta `COUNT(DISTINCT idUser)` en `userhorse_local`, excluye Blocked y Suspended, y exige al menos 2.
- Solo el creador del stream puede actualizarlo, y solo mientras `status == 1`.
- **Visibilidad de media**: `team` son los audios del modo normal, `additional` los de pantalla completa y `public` las fotos. El viewer solo muestra audios `team`.
- `media` es JSON con `type, filename(URL S3), uploadedAt, uploadedBy, visibility, description`. `description` debe ser string, nunca null.
- El PULL de workouts trae solo los ejecutados de los últimos 30 días, como máximo 100.

## Decisiones de Luis (con fecha y fuente)

- **23-oct-2025**: "El streaming debe capturar y transmitir TODA la información del workout en tiempo real" (`STREAMING_COMPLETE_DATA_FIX`).
- **25-oct**: pidió quitar del viewer los badges de superficie y el contador de espectadores, y marcó como "¡Grave!" que no se vieran fotos y audios (`STREAMING_VIEWER_COMPLETE_FIX`).
- **26-oct**: el video no se muestra en el viewer; se ve después en el carrusel (`STREAMING_COMPLETE_FIX`). El documento lo registra como decisión sin atribuirla por nombre.
- **26-oct**: el patrón de arquitectura es provider local de la página, no global. La estructura `presentation/` "como usuario mencionó" (`STREAMING_REORGANIZATION`). Esto choca con la estructura real; ver Contradicciones.
- **26 y 27-oct**: Luis certificó con sus propios aparatos la preservación de media y la llegada del último lap. El 27-oct reportó "EL DROPLET ESTA ROTO" y se decidió el rollback (`STREAMING_MEDIA_RESTORE_SUCCESS`).
- **6-oct**: preguntó si debía reinstalar para recibir los datos corregidos. La respuesta fue que no: basta con pull-to-refresh (`TRENDS_FIX_CERTIFICATION`).
- **23-nov**: se quejó con dureza de la documentación falsa sobre la estructura de carpetas ("es tiempo y dinero perdido"). Exigió "Explícame primero el cambio, yo apruebo"; aprobó con "Procede!" y certificó con "Listo, ya quedó" (`TRENDS_DUAL_LAP_FORMAT_HOTRESTART_FIX`).
- **Trends**: offline primero, sin llamadas al API, sin provider en `app.dart` y sin colores fijos en el código (`TRENDS_FEATURE_DOCUMENTATION`).

## Defectos encontrados, causa y cómo se resolvieron

1. **400 en los laps del stream**: el cliente enviaba `{lap:"01", time, total}` y el API esperaba `{lapId uuid, furlong int, time}`. Se corrigió el cliente (22-oct). Requería hot restart y quedó varios días "al 99 %".
2. **Faltaba información en el stream**: `workoutstream` no tenía trainer, jockey, weather y demás. Se resolvió con el ALTER de 11 columnas y la copia en `startStream` (23-oct, PM2 #17 y #18).
3. **Fotos, audio y video invisibles en el viewer**: `getStreamStatus` leía `media` de `workout`, que todavía no existe durante el stream, y devolvía una estructura anidada. Se pasó a consultar `workoutstream` con JOINs y respuesta plana, y los laps a orden numérico (26-oct, PM2 #23).
4. **El viewer no se enteraba del STOP**: la detección de `status == 3` era débil y guardar con `isRunning:false` no cambiaba `status`. Se resolvió con salida temprana, la salida de respaldo de 10 s y un `stopStream()` explícito al guardar.
5. **No llegaba el último lap**: `_addLapInternal` no lo enviaba. Ahora se envía al detener y se reenvían todos al guardar; el API usa `ON DUPLICATE KEY UPDATE`.
6. **La media se perdía**:
   - El 26-oct se supuso que el API hacía append, pero hacía REPLACE. Cada foto pisaba el audio anterior; la base solo tenía un archivo de media por stream.
   - El primer intento fue fusionar en el backend; falló y dejó la media vacía.
   - La solución certificada el 27-oct fue que el broadcaster acumule `_streamMedia`, deduplique por `filename` y siempre envíe la lista completa. El viewer, además, fusiona.
   - "Cinco días de debugging" en esto.
7. **Dos providers con responsabilidades mezcladas**: `WorkoutStreamProvider` hacía polling cada 3 s también en el broadcaster. Se eliminó (26-oct), lo que dejó 16 errores de compilación en el viewer por imports `presentation/...`.
8. **Laps en el viewer**: mostraba "1F" en vez de "01", colores fijos, el caballo no se detenía, no había clima y `startPoint` estaba fijo en 0. Se corrigió el 25-oct.
9. **Push que llega con el stream ya terminado**: abría un viewer en blanco. Ahora la navegación depende del estado del stream.
10. **`media[].description` null**: daba un 400 de Joi. Se fuerza `?? ''` en `mdl_media.dart:56` y en `sync_service`. Los workouts viejos requirieron SQL manual o reinstalar (13-oct).
11. **Duplicados en el servidor**: si el POST se reintentaba después de un fallo al marcar la cola, se duplicaba. Se propuso UPSERT (14-oct); se habían limpiado 32 duplicados.
12. **`workoutType` "Handling"**:
   - Las constantes de la app estaban mal: faltaban Breeze y Handily.
   - `workout_carousel_page.dart:1477` agregaba al dropdown cualquier valor inválido.
   - Se resolvió con saneo en el repositorio y en la sincronización, la migración de arranque `FixWorkoutTypes` y la corrección de las constantes (15-oct).
13. **El PULL periódico no bajaba workouts ni caballos**: 11 errores de mapeo (18-oct). Durante el arreglo, un `sed` dañó `local_database.dart`, que se restauró desde un backup.
14. **Centésimas truncadas en la base v2**: la migración se hizo con los triggers que usan `TIME_TO_SEC` activos. Se resolvió con el script `fix_workouttime_decimals.js`: se bajaron los triggers, se restauraron 15.178 registros desde la v1 y se recrearon los triggers (6-oct).
15. **Error 500 `str_to_date` en `workouttimestream` con milisegundos**: se corrigió el trigger (22-oct). El workout `00a7dd71` se perdió sin laps.
16. **Workouts guardados vacíos** (sin `workoutType` ni `surface` y tiempo 00:00:00.00): el cronómetro no validaba. Solo quedó una recomendación (22-oct).
17. **Pérdida de sesión antes de 10 días**:
   - La validación del token leía `response['id']` en vez de `response['user']['id']`, así que siempre fallaba y deslogueaba. Se corrigió el 6-nov.
   - Además, `checkAuthStatus()` marcaba la sesión como iniciada sin verificar `wa_token`.
18. **Best Times First 200/400 vacíos**: la consulta solo buscaba `'Lap nº 0X'`. Se agregó `OR` con `'0X'` (23-nov).
19. **El cronómetro arrancaba solo en hot restart**: el `setVolume(50 %)` del init llegaba como evento UP. Se abre la ventana `_isRestoringVolume` 500 ms antes (23-nov).
20. **`uni_links` no compilaba en Android**: se cambió a `app_links` (20-oct).
21. **GO LIVE nunca llegaba al servidor** (26-oct): no hubo llamada a `/stream/start`. Las hipótesis eran que la validación de caballo compartido se canceló, que `startStream` falló o que el spinner `_isTogglingStream` se quedó pegado. No hay cierre explícito; el defecto quedó absorbido por el arreglo de media del 27-oct.

## Pendientes y deuda que quedaron abiertos

- **El FCM push no llega a iOS** (26-oct, CRÍTICO). El backend reportaba "1 success, 1 failed" con un token iOS inválido y `onMessage` no se disparaba. Se dijo "Ready for Production: NO". No se ve resuelto en este lote.
- Validar en el carrusel el video que se subió en segundo plano. Probar la matriz de aparatos iOS↔Android. Confirmar que el caballo se detiene.
- Los hooks de stop y start del cronómetro hacia el stream (`isStoped` 0/1) y la sincronización de trainer y jockey en vivo figuraban como NO implementados el 25-oct. El 26-oct solo se agregaron clima, comentarios, foto, audio y laps.
- Defecto #1, carrera en `update`: 404 "Stream not found" justo después del START. Se propuso un reintento con backoff, sin evidencia de que se aplicara.
- Logs de depuración temporales por todas partes (`🐴 [TIMER CLOCK]`, `[MEDIA DEBUG]`, `[POLLING]`).
- Validar los campos obligatorios en el cronómetro y calcular `workoutTime` a partir de los laps.
- Sincronizar de inmediato los workouts programados para evitar el 403.
- UPSERT: el documento lo deja "⏳ aplicar"; el 22-oct se ve el fallback 403→POST funcionando.
- `checkAuthStatus` debe validar `wa_token`. No se explicó por qué `wa_token` desaparecía mientras `wa_idUser` seguía presente.
- Universal Links:
  - Bajar del API los workouts o caballos que no están en local.
  - Falta una página de detalle de caballo.
  - El flujo de verificación por email es solo un placeholder.
  - Faltan `getWorkoutByShareReference` y `getHorseByShareReference`, y el flujo "Request Access".
- Trends: faltan los 5 gráficos y quizá una pestaña en la barra inferior.
- Notificaciones locales programadas que no aparecen en Samsung: el documento lista permisos de alarmas y recordatorios y la optimización de batería; el diagnóstico queda abierto.
- FCM Phase 2: actualizar `setUserToken` al PK UUID, crear `PUT /api/user/fcm-token` y probar el circuito completo.
- Solo 20 de 335 tokens estaban activos. Hacen falta limpieza y renovación de tokens.

## Para la 2.5: conservar / mejorar / no repetir

**Conservar**
- El cronómetro guarda primero en SQLite y sube después, y la subida de media a S3 corre en segundo plano sin bloquear la UI.
- Un workout cuya media sigue siendo un archivo local no se sincroniza hasta que la media sube a S3. En la 2.5 esto debe ser explícito en la cola: dependencia media → workout → laps.
- Idempotencia en el servidor: `ON DUPLICATE KEY UPDATE` en los laps e IDs UUID generados en el cliente. Es la base para reintentar sin duplicar.
- Navegación desde el push según el estado real del recurso (stream vivo o terminado).
- La tabla `usertoken` multi-aparato. En la 2.5, "un usuario por equipo" hay que traducirlo a sesión y token por aparato, con limpieza de tokens viejos.
- Validar `workoutType`, `trackCondition` y `surface` con listas cerradas compartidas entre cliente y API, de un solo origen.
- La ventana `_isRestoringVolume` para los botones de volumen.

**Mejorar**
- **Sincronización**:
  - Un solo servicio en vez de `sync_service` + `initial_sync_service`, que divergieron y causaron 11 errores.
  - Un solo contrato de mapeo SQLite↔MySQL con nombres idénticos; nada de `commentsPublic` contra `isVisibleComments`, ni `furlong` contra `lap`, ni `dam` contra `dame`.
  - Crear y actualizar con un UPSERT real en el servidor (`PUT` idempotente), no con fallbacks que dependen de leer un 403 o 404 en un string.
  - Fijar `retryCount` y una política de "dead letter" visible al usuario. El workout con "Handling" quedaba en la cola para siempre.
- **El workout programado** debe subirse al crearlo (es el único caso de workout sin laps, según la regla de la 2.5). Así su ejecución es un UPDATE válido.
- **Sesión**:
  - Validar el token presente y vigente al arrancar.
  - Sin conexión, no desloguear por errores de red; solo ante 401 real.
  - Parsear las respuestas con modelos tipados (el defecto `response['id']`).
  - Decidir de entrada refresh token o JWT largo, y no dejar `wa_refreshToken` muerto.
- **Formato de lap**: normalizar a uno solo (entero `furlong` + `lap` "01"), con migración de los 3.633 `'Lap nº XX'`. Guardar los tiempos como milisegundos enteros además del texto, para no depender de `TIME_TO_SEC` ni de `CAST(... AS REAL)`.
- **Streaming**:
  - Si se conserva en la 2.5, definir el contrato de `media` como operaciones (append/remove por id), no como un REPLACE de la lista completa.
  - Un único endpoint de estado con un esquema versionado.
  - Separar el broadcaster del viewer desde el diseño.
  - El stream es una función que requiere conexión; definir qué pasa cuando se cae la red a mitad (hoy no está contemplado).
- **Permisos**:
  - Pedir y verificar notificaciones y "Alarmas y recordatorios" de Android, y advertir sobre la optimización de batería.
  - Hay notificaciones locales programadas y también por email (patrón v1.8.6).
- **Deep links**: si el recurso no está en local, bajarlo bajo demanda y respetar el acceso (Guest/Trainer/Owner); también resolver "Request Access".

**No repetir**
- Modificar el controller del backend en producción sin pruebas. Hubo rollbacks en cadena: PM2 #11, #13 y #23, y 4 backups del mismo archivo en 24 h.
- Documentos que declaran "100 % / listo para producción" con pendientes críticos (iOS push), o que afirman una estructura de carpetas sin verificarla. Luis lo señaló como pérdida de tiempo y dinero.
- Credenciales en documentos: contraseña de MySQL, JWT_KEY y contraseña del keystore aparecen en claro en 6 documentos de este lote. En la 2.5 deben ir en secretos o variables de entorno, y conviene rotar las expuestas.
- Arreglar datos con SQL manual en el aparato, `adb push` de la base o "reinstalar y perder los workouts no sincronizados". En la 2.5 lo local es la fuente de verdad: las migraciones deben ser código versionado.
- Usar `sed` para editar código.
- Agregar al dropdown valores fuera de catálogo.

## Contradicciones entre documentos

- **Append o replace de la media en `PUT /stream/:id/update`**:
  - `STREAMING_REORGANIZATION` (26-oct) asume que el backend hace append y simplifica los hooks para enviar solo el archivo nuevo.
  - `STREAMING_MEDIA_MERGE_FIX` (27-oct) afirma que hace REPLACE: el arreglo de backend falló, se revirtió al backup `20251027_071210` y la solución quedó en el broadcaster.
  - `STREAMING_MEDIA_RESTORE_SUCCESS` (27-oct, más tarde) dice que el arreglo de backend que hace MERGE sí guardaba bien (PM2 #11), pero que `getStreamStatus` devolvía vacío, y que se restauró `backup_LAPS_20251026_213430` (PM2 #13). Además cita como evidencia las mismas pruebas de las 07:07 y 07:43 que el documento anterior atribuye al arreglo del broadcaster, y cambia los roles: dice "Broadcaster Android / Viewer iPhone".
  - Lo más reciente indica que en producción quedó el controller del 26-oct a las 21:34 más la acumulación en el cliente. Qué backup está vigente es ambiguo.
- **Polling**: 3 s (`WorkoutStreamProvider`, 22-oct) contra 2 s (viewer, desde el 25-oct). El provider de 3 s se eliminó el 26-oct.
- **Laps del stream**: el 22-oct el payload era `{lapId, furlong, time}` sin `total`; desde el 25-oct `addLapToStream` envía también `total`.
- **Ruta del viewer**: los documentos del 25-oct usan `lib/src/features/workouts/presentation/providers/chronometer_stream_provider.dart`. La reorganización del 26-oct dice que los archivos están directamente en `workouts/` y que los imports `presentation/` están rotos. El 23-nov Luis exige verificar la estructura antes de documentar.
- **Campos agregados a `workoutstream`**: "11 campos" (`STREAMING_COMPLETE_DATA_FIX`) contra "28 campos totales (18 + 10)" (`STREAMING_REALTIME_UPDATES`).
- **Intervalo de sincronización**: Timer de 5 min (`SYNC_FIX_2025_10_18`) contra WorkManager cada 15 min (`TRENDS_FIX_CERTIFICATION`, 6-oct, más viejo).
- **Endpoints de laps**: `POST /api/workout/:id/times` (logs del 22-oct) contra `POST /api/workout/time/create|update|delete` (`TRENDS_FIX_CERTIFICATION`, 6-oct). Gana el más reciente, que además tiene logs.
- **UPSERT**: el documento del 14-oct propone fallback solo con 404. El del 22-oct muestra el fallback ante 403.
- **Lista de `workoutType`**: `SYNC_FIX_IMPLEMENTATION` dice "ordenados alfabéticamente", pero el orden real es Gallop, Breeze, Handily, Breezing, Work. Por otro lado, `SYNC_CERTIFICATION` recomienda por defecto "Breezing" y `startStream` usa `'breezing'`.
- **Dominio de los Universal Links**:
  - `UNIVERSAL_LINKS_PLAN` propone `share.echronometer.com/horse/{id}`.
  - `MIGRATION_PLAN_V2` y `IMPLEMENTATION` usan `api.echronometer.gelfensteinfarm.com/api/{workout|horse}/share?ref=`.
  - El dominio de la v1.8.6 aparece escrito como `stelliscorp` y como `stalliscorp` según el documento.
  - El índice de `pathSegments` no coincide: `[2]` en la v1.8.6 contra `[1]` en el router de la 2.0.
  - La implementación (más reciente) manda.
- **Paquete de deep links**: `UNIVERSAL_LINKS_IMPLEMENTATION` dice que migró a `app_links` 6.4.1, pero su propia lista de archivos dice `uni_links: ^0.5.1` en `pubspec.yaml:81`. El documento se actualizó a medias.
- **El deep link de caballo** abre `/horselist {horseId}` en la implementación, mientras el plan pedía `selectedHorseId` y una página de detalle.
- **Token**: el encabezado de `TOKEN_PERSISTENCE_ROOT_CAUSE_ANALYSIS` dice "RESUELTO" por el parseo de `user.id`, pero el cuerpo concluye que la causa de la pérdida de `wa_token` sigue "PENDIENTE".
- **Estado del streaming**: el 22-oct se declara "FEATURE 100 % IMPLEMENTADA". El 25-oct se dice "70 %, faltan hooks". El 26-oct, "95 %, no apto para producción por iOS push". El 27-oct, "listo para producción" solo para la media.
- **Nombre de la base**: `echronometer` (Droplet, en la mayoría de los documentos) contra `echronometer_v2` en una base administrada (23-nov). Es probable que la base se haya mudado entre octubre y noviembre; el dato reciente es el de noviembre.
- **Ordenamiento en Trends**: `ORDER BY CAST(wt.total AS REAL)` sobre textos `HH:MM:SS.cc`. En SQLite eso da 0 para casi todos los valores, lo que contradice la afirmación "ordenamiento correcto (18.30 < 18.45 < 19.00)" de `TRENDS_FIX_CERTIFICATION`. Es probable que el "mejor tiempo" sea arbitrario; conviene verificarlo en código.
