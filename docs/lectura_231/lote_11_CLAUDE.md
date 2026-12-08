# Lectura 2.3.1 — lote 11: CLAUDE.md (bitácora oct-2025 → dic-2026, reglas, arquitectura offline-first)

## Reglas de trabajo del proyecto 2.3.1

Cómo trabajaba Claude con Luis, según el propio `CLAUDE.md` (secciones fijas al final del archivo + lecciones dispersas en las sesiones):

- **Ciclo de vida de la app es de Luis.** Prohibido sin pedido explícito: `flutter run`, matar procesos (`pkill flutter`, `adb shell am force-stop`), `adb uninstall`, `flutter clean`. «El usuario maneja el ciclo de vida de la app. Tú solo escribes código.» Luis hace los hot restart y las pruebas en dispositivo, y certifica con frases («ya quedó», «Excelente, ahora sí»).
- **Explicar antes de tocar.** Caso registrado (23-nov-2025): «¡Explícame primero el cambio! Yo apruebo si estoy de acuerdo» → «¡Procede!». Las decisiones de diseño (p. ej. el screenshot del 29-oct-2025, opciones A/B/C) se dejan abiertas hasta que Luis elige.
- **Respaldos obligatorios (regla crítica desde 29-dic-2025):** antes de modificar cualquier archivo, `backups/[descripcion_YYYYMMDD]/archivo.ext.backup`; verificar que existen y documentarlos. Antes de esa fecha se usaban `.tar.gz` en `/Users/lescalona/Development/Backups/` o sufijos `.backup_<motivo>_<fecha>` junto al archivo.
- **Despliegue al Droplet (regla nueva 6-feb-2026, tras tumbar el API):** 1) respaldar EN el Droplet (`cp archivo.js archivo.js.backup_pre_YYYYMMDD`), 2) `scp`, 3) `diff` contra el respaldo; después sincronizar la copia local desde el Droplet (la local había quedado desfasada: nov-2025 vs dic-2025, y `user.controller.js` local de nov-2025 vs Droplet de mar-2026). Cada despliegue anota el número de **PM2 restart**. En dic-2026 se agrega verificación por md5 de la copia local en `api_echronometer/backups/`.
- **Backend:** no meter logs de depuración sin pruebas exhaustivas (27-oct-2025 rompieron el parseo de media; se volvió al respaldo del 26-oct). Ante falla, rollback a la última versión estable conocida. En scripts de migración: simulación por defecto, reanudable, envío de correos tras bandera propia. En `UPDATE` masivos de `user`, proteger `lastAccessDate` (`on update CURRENT_TIMESTAMP`).
- **Protocolo de verificación de API:** todo uso de un método de `apidatabase.dart` exige verificar el endpoint en el Droplet o con curl (`docs/API_VERIFICATION_PROTOCOL.md`).
- **Verificación:** `flutter analyze` tras cada cambio («No issues found» en cada sesión). Comprobar estructuras con `find`/`ls` antes de documentarlas (23-nov-2025 Claude documentó carpetas `presentation/pages/` que no existían; Luis: mala documentación = tiempo y dinero perdidos).
- **Certificación dual-plataforma (regla en MEMORY.md desde 28-may-2026):** todo cambio se certifica en iOS + Android < 13 + Android 13+ antes de aplicarse. Validar el manifiesto real con `./gradlew :app:processReleaseManifest` antes de subir el AAB.
- **Zonas intocables:** carpeta `/stopwatch/` (`timerclock.dart`, `clockpainter.dart`, `dependencies.dart`) por indicación de Luis; plugin nativo `ed_screen_recorder` se revirtió a original tras intentos fallidos en ObjC.
- **Versiones y builds:** bump en 7–11 ubicaciones: `pubspec.yaml`, `local.properties`, `android/app/build.gradle` (name y code), `app_constants.dart`, `cmp_drawer.dart`, `project.pbxproj` (3× `MARKETING_VERSION`, 3× `CURRENT_PROJECT_VERSION`, target Runner; `RunnerTests` se deja en 1.0/1). iOS y Android con el mismo build number desde el 147. Trampas: `flutter pub get` no regenera `local.properties` y este manda sobre el `versionName`; el `versionCode` lo manda solo el fallback de gradle. Google Play no permite reutilizar un `versionCode` (151 subido por error a prueba abierta → se saltó a 152). Pista interna (≤100 probadores, minutos, sin revisión) ≠ pista abierta (pública, revisión de días). Desactivar el *phased release* de iOS antes de promover a producción.
- **Compilación:** Android local (emuladores y Samsung A34/A21s); iOS en MacBook local o MacinCloud ($35/mes, sin simuladores: `flutter build ipa --release` → Diawi o Transporter/App Store Connect). Periodo dic-2025 en Windows por reparación del MacBook.
- **Documentación:** todo `.md` en `docs/` (nunca en la raíz), un `SESSION_LOG_*` por sesión, informes mensuales (`MONTHLY_REPORT_*`, luego `INFORME-ACTIVIDADES-*`). El `CLAUDE.md` es bitácora inversa con estado al inicio.
- **Git:** repo inicializado el 2-ene-2026 contra GitHub (`aa3aaf4` = commit inicial v2.2.3, 29-dic-2025); commits con convención `feat:`; Luis los pide.
- **Arquitectura obligatoria:** patrón `profile` (un repository en `data/` que habla con SQLite + `sync_queue`, sin capas domain/datasource); providers de feature locales (no en `app.dart`, que solo tiene `UserProvider`, `GeneralProvider`); Provider en vez de RxDart para lo nuevo; `ModuleController` como autoridad de navegación.
- **Regla de datos (1-dic-2026):** confirmar éxito al cliente solo cuando esté demostrado que no hay nada que perder.

## Cronología

- **2025-10-07** Carousel: comentarios condicionales, formateador TitleCase en 10 campos.
- **2025-10-08** Pulido UI del cronómetro: footer persistente, íconos swipe, barra de indicadores siempre visible.
- **2025-10-09** `SyncService` inicializado en `main.dart` (timer 5 min + listener de conectividad); carrusel solo workouts con ≥1 lapso (`INNER JOIN workouttime_local`).
- **2025-10-10** Máximo 8 lapsos; persistencia de comentarios (`ValueNotifier`); cámara con patrón eAuction v1.0; Joi `.lowercase()` en surface/workoutType; permisos: el creador siempre manda.
- **2025-10-11** Limpieza de campos internos de media antes del API; upload a S3 actualiza `workout_local` y `sync_queue.data`; se elimina `isDuringWorkout`.
- **2025-10-13** Lapsos encolados en `sync_queue` (`entityType='workouttime'`); clave `isSaveOnStop`; 74 workouts sin lapsos borrados del servidor; fix de `/api/migration/migrate`.
- **2025-10-14** Lapsos viajan dentro del `POST` del workout (`times`) — atomicidad; regla UPDATE→CREATE ante 403/404; 872 workouts descargados; default `Breezing`.
- **2025-10-15** Clima automático (OpenWeatherMap) y patrón de parseo JSON dual String/Map.
- **2025-10-17** FCM fase 3 (tokens), `ea_token`→`wa_token`, payload `workoutId`.
- **2025-10-18** Permisos de workout con `LEFT JOIN` y 4 fuentes; revocar = `Blocked` en vez de borrar; selectores con `pageSize: 1000`.
- **2025-10-19** Anti-duplicado de guardado (`_isSavingWorkout`); PULL con `ConflictAlgorithm.abort` + fallback UPDATE; `thread-id` iOS.
- **2025-10-20** APNS en Firebase; Universal/App Links; endpoints `GET /api/horse/share` y `/api/workout/share`; se quita `content-available`.
- **2025-10-22** Triggers de `workouttimestream` con milisegundos; sync doble (inmediato + tras S3); `stopStream` copia lapsos a `workouttime`.
- **2025-10-26/27** Se elimina `WorkoutStreamProvider`; merge acumulativo de media en el broadcaster.
- **2025-10-28** `camera` 0.11.2+1 y `ResolutionPreset.high`; stream se detiene después de enviar datos finales; notificaciones `stream_start` persistidas.
- **2025-10-29** Ruta predictiva del video; endpoint público de caballo compartido (HTML/JSON); screenshot de pista sin resolver.
- **2025-10-30** Actualización forzada con `app_version_update` (`mandatory: true`).
- **2025-11-03** Interceptor 401/403, guardado de credenciales biométricas, auto-login al reanudar.
- **2025-11-04** Auto-login eliminado; los PULL no borran el token en 401.
- **2025-11-05** Signup con bcrypt; borrado de cuenta completo (SQLite + MySQL).
- **2025-11-06** Validación de token corregida (sesión 60 días); selector de caballo condicional.
- **2025-11-12** Carrera de notificaciones leídas (respeta `syncStatus`).
- **2025-11-20** Velocidad en tiempo real (200 m/lapso); posición de salida desde calendario; Volume DOWN = `stopWithLap`; auto-guardado a 8 lapsos.
- **2025-11-22/23/24** Botones de volumen: ventana de 500 ms, contador de instancias, `isCurrent`, `MainActivity` Android, keepalive 60 s; formato dual de lapsos en Trends; badge del ícono.
- **2025-11-25** Screenshot con trazo (fix en `routes.dart` de `captureMode`); taps en landscape.
- **2025-11-26** Sesiones multi-caballo (`sessionId`, SQLite v10); tope de 6 caballos.
- **2025-11-28** Share de workout por header `Accept`; caballo compartido guardado local + protección 5 min; versión 2.0.1.
- **2025-12-17** Trends: filtros bajo «Analysis by Period».
- **2025-12-23** `Blocked`=`Suspended`; persistencia de `accessType`; ventana 5 min en notificaciones; columna `status` inexistente en `userhorse`; migración a Windows; 2.2.7.
- **2025-12-29** Búsqueda de caballos (orden de argumentos SQL); barras de sistema Android; streaming sin modal; receptor no reinicia; commit inicial `aa3aaf4`.
- **2026-01-02** GitHub, Flutter 3.29.3→3.38.5, soporte 16 KB (AGP 8.5.1, NDK 28).
- **2026-01-16** Deep links con validación de sesión y enlace pendiente.
- **2026-01-30** Workout compartido completo (sync antes de compartir + permiso local + lapsos); páginas web de share responsivas; 2.2.5.
- **2026-02-06** Default `Unassigned` (género/color `#3A4DB0`); Title Case de workoutType/surface; triggers respetan `actualDistanceFurlongs`; crash de video definitivo; incidente de despliegue; cambio de IP del Droplet; 2.2.6.
- **2026-02-07** Swipe UP con autoSave ON perdía el workout; video duplicado.
- **2026-02-10** Color por defecto en migración de usuarios.
- **2026-02-26** Temperatura en °F.
- **2026-03-25** `accesslog` con IP y geolocalización (server-side).
- **2026-04-14** Deduplicación de `accesslog` (ventana 2 s) + query PHP.
- **2026-05-27** Overflow del signin; estado vacío del cronómetro; workouts de Etnico sin caballo; logs `[UNASSIGNED-WORKOUT-*]` (que introducen el bug `getClientIp`).
- **2026-05-28** Rechazo de Play por `READ_MEDIA_*`; 2.2.8/148.
- **2026-06-04** Commit `a59b305`: regresión del cronómetro en blanco (`IntrinsicHeight`).
- **2026-08-10** 2.3.0/149: API 36, fix `getClientIp` (1.804 fallos), iOS mínimo 15.0; inicio de la verificación de correo.
- **2026-08-11** Columna `emailGraceUntil`; build 150; overflow del switch de términos.
- **2026-08-13** Migración de verificación ejecutada (270 indultados, 507 con gracia, 14 desactivados).
- **2026-08-16** Aviso a 52 usuarios; rediseño del envoltorio `nodemailer`.
- **2026-08-20** 508 usuarios pasan a bloqueados.
- **2026-08-28** Fuga del gate corregida; build 152 (2.3.1) a TestFlight y pista interna. Último desarrollo de la app.
- **2026-11-02** Retiro de sitios Alisotec/Stellis del Droplet.
- **2026-12-01** Idempotencia del `POST /api/workout/`; Luis congela la 2.3.1 y aplaza el resto a «la 2.0» (ene–feb 2027).

## Archivos leídos completos

- `/Users/lescalona/Development/MobileApps/eworkout/v2.0/eworkout/CLAUDE.md` — 8.206 líneas, ~385 KB, leído de la línea 1 a la 8.206. Bitácora en orden inverso desde «Estado al 1 de diciembre de 2026» hasta octubre de 2025, seguida de las secciones permanentes (reglas críticas, arquitectura offline-first, estructura, SQLite, navegación, constantes, convenciones, sincronización, comandos, plataformas, historial de versiones; «Última actualización: Noviembre 2025» al pie, desfasado). **Contiene datos sensibles en claro:** identificadores de la llave APNS (nombre de archivo `.p8`, Key ID y Team ID) [credencial omitida], IP pública del Droplet (vieja y nueva) [omitida], correos personales de usuarios reales [omitidos], ruta del `.env` con credenciales MySQL y del `firebase-service-account.json` (solo rutas, no valores).

## Funciones y comportamiento de la app y del API

**Cronómetro (`chronometer_page.dart`, `chronometer_provider.dart`).** Tap inicia/agrega lapso; swipe UP = stop (con autoSave ON además guarda); swipe DOWN = guardar (autoSave OFF). Preferencia `isSaveOnStop` (no `autoSave`). Máximo **8 lapsos**: al llegar, `stop` y guardado automático obligatorio (desde 24-nov-2025 sin mirar autoSave), con indicador «Swipe down to save» en manual. Siete flujos de guardado documentados (Volume DOWN ×2, Normal Swipe UP ×2, Swipe DOWN, Fullscreen Swipe UP, 8 lapsos); matriz de 12 combinaciones (normal/fullscreen × gesto × autoSave). `stopWithLap()` agrega el lapso final; faltaba en Normal Swipe UP autoSave ON → «No hay data para salvar» y **workout perdido** (7-feb-2026). Confirmación de distancia (`_checkDistanceConfirmation`) si los lapsos registrados no coinciden con la distancia elegida → `actualDistanceFurlongs`. Velocidad calculada al instante: `WorkoutConstants.lapDistanceMeters = 200`, mph = (200/1609.34)/(s/3600), igual al trigger MySQL. Columnas de lapsos: Lap nº → Speed → Partial → Total (en video se oculta Lap nº). Colores por preferencia (lap/partial/total/speed font color, `FlutterSecureStorage`). Comentarios con visibilidad. Clima capturado en `start()` (OpenWeatherMap, GPS, °C guardado, °F mostrado desde 26-feb-2026); aviso ámbar si GPS apagado. Actualización forzada al abrir el cronómetro (`app_version_update`, iOS `6444242846`, Android `com.stelliscorp.eworkout`). Mensaje vacío según `useVolumeButtons`.

**Botones de volumen.** Volumen fijado a 50% y restaurado tras cada pulsación con ventana de ignorar 500 ms (`_isRestoringVolume`); `ModalRoute.of(context)?.isCurrent` para no disparar desde otras pantallas (el plugin `volume_listener ^0.1.0` no remueve el listener); contador estático `_activeWidgetCount` para no remover el listener del widget nuevo; keepalive cada 60 s con reinit preventivo a los 5 min sin eventos; en Android `MainActivity` extiende `FlutterFragmentActivity` (biometría) con `onKeyDown()` copiado de `VolumeListenerActivity`. Volume UP inicia/lapso; DOWN = `stopWithLap` (+guardar con autoSave ON; 2.º toque guarda con OFF). Se desactiva el listener durante la grabación de video (causa del crash `NSInternalInconsistencyException` de ReplayKit, 6-feb-2026).

**Cámara y media.** `camera` 0.11.2+1, `ResolutionPreset.high` (max crasheaba en sensores 48 MP); permisos antes de `availableCameras()`. Video/foto/audio con nombre `uuid_timestamp.ext` conocido desde el inicio; el video agrega la ruta predictiva en `startVideoRecording()` y `stopVideoRecording()` la **reemplaza** (fix duplicado 7-feb-2026); subida a S3 (DigitalOcean Spaces `eworkoutspace`) en segundo plano, actualizando `workout_local` y `sync_queue.data`. Campo `media` = arreglo JSON directo `{type, filename, uploadedAt, uploadedBy, visibility (public/private/team/additional), description, syncStatus}`; `description` nunca null hacia el API. Grabación de pantalla con `ed_screen_recorder` (HBRecorder 3.0.9).

**Streaming en vivo.** Broadcaster = `ChronometerProvider` (`startStream`, `stopStream`, `addLapToStream`, `updateStreamData` → `/api/workout/stream/start|stop|:id/lap|:id/update`); viewer = `ChronometerStreamProvider` con polling cada 2 s. El backend hace REPLACE de `media`, así que el broadcaster acumula `_streamMedia` y envía la lista completa. Último lapso enviado inmediatamente; al guardar se reenvían todos los lapsos (`ON DUPLICATE KEY UPDATE`) y solo después `stopStream()` (status=3, `isStoped`=1); `stopStream` en el servidor copia `workouttimestream` → `workouttime`. Al guardar, el stream se cierra solo (sin modal, 29-dic-2025). Estados al viewer: `isRunning=false` (detiene reloj y audio) y `isStopped=true` (polling final). El viewer: sincroniza su reloj con el total del último lapso, no reinicia tras stop (`_workoutWasStopped`), redirige al carrusel si el stream ya terminó al entrar, sin galería de video. Badge de espectadores. FCM `stream_start` a los usuarios con quienes se comparte el caballo (`userIds`, validados por `GET /api/horse/:id/shared-users`), persistido en SQLite para unirse después.

**Carrusel / historial.** Solo workouts con lapsos; selector de caballo editable solo si no hay caballo (guarda al cambiar); tap en caballo → `HorseWorkoutsPage` validando `userhorse_local` y no bloqueado; badge «Shared Session» por `sessionId`; captura de pista con `captureMode` (desde calendario/historial navega al carrusel, salta PULL, captura y sube a S3); trazo hacia atrás desde el finish cuando hay `actualDistanceFurlongs`.

**Caballos.** Búsqueda multi-campo (name, registrationNumber, sire, dame, breed). Tope de 6 caballos seleccionados por sesión. `Unassigned` como género/color por defecto; colores: Unassigned `#3A4DB0`, Grey/Roan `#8E8E8E`, GIFs propios. Nombres en TitleCase.

**Calendario.** Distancias `'01 Furlongs'`…`'06 Furlongs'`, `'Gate A'`, `'Gate B'`; `getStartIn()` → startIn 4…−1, Gate A −2 (2 lapsos), Gate B −3 (2 lapsos). Workout agendado (`isCalendar=1`) abre el cronómetro en modo UPDATE conservando `sessionId`.

**Trends.** Resumen global sin filtro + «Analysis by Period» (7d/30d/90d/1y/All); best times con ambos formatos de lapso; distribución por superficie con color propio.

**Autenticación y sesión.** JWT en `wa_token` + `wa_idUser` (FlutterSecureStorage), vida **60 días**; sin auto-login (eliminado 4-nov-2025: bucle de Face ID); biometría manual en SignIn con email+password guardados si «Remember Me»; interceptor 401/403 hace logout salvo en los PULL certificados (`POST /api/user/fetchallnotifications`, `GET /api/workout/?…`, `POST /api/migration/migrate`); `SyncService` valida token antes de correr. Signup → `needsInitialSync: true` siempre → InitialSync → `GET /api/user/me`. Cuenta borrada: SQLite limpia 10 tablas con WHERE; servidor borra caballos/workouts no compartidos (`NOT EXISTS`). Verificación de correo (2.3.0/2.3.1): gate `/emailverification`, `emailGraceUntil` fijada solo en signup, token con `?ref=`, `resend` y `change-email` no extienden la gracia; reversión global `emailGraceUntil = NULL`. `accesslog` server-side en signIn/signUp/`/me`/refresh con dedup de 2 s.

**Compartir y deep links.** `GET /api/horse/share?ref=` y `/api/workout/share?ref=`: HTML para navegador, JSON si `req.user` o `Accept: application/json`; registran al receptor en `userhorse` (accessType del share, `isNew=1`) y anotan `userShared` (CSV). La app: si no hay sesión guarda el enlace (`savePendingDeepLink`, uso único) y lo procesa tras login con 1,5 s; caballo se guarda localmente al instante; workout: el emisor sincroniza antes de generar el link, el receptor guarda workout + lapsos + permiso en `userhorseworkout_local`. AASA y assetlinks servidos desde el Droplet; `FlutterDeepLinkingEnabled=false` en iOS.

**Notificaciones.** Fase 1 PULL (tabla MySQL), fase 2 FCM PUSH, fase 3 tokens (`fcmToken`, auto-limpieza de inválidos). APNS sin `content-available` (choca con `alert`), `mutable-content`, sonido `first_call.caf`, `thread-id` por caballo/stream/updates, `collapseKey`/`tag` en Android, canal `equitime_chronometer_id`; imagen JPG con `https://` (los MP4 superan 1 MB). Badge del ícono reseteado con `app_badge_plus` en 3 puntos. Diálogo de carga se cierra antes de navegar.

## Reglas de negocio y del dominio

- **Lapso = 1 furlong = 200 m** en la app y en los triggers `tr_workouttime_calculate_speed`/`_update_speed` (y sus gemelos de stream). Si el workout tiene `actualDistanceFurlongs`, el trigger no pisa la velocidad: corregida = base × actual / lapsos registrados.
- Formatos de lapso vivos: `'01'` y `'Lap nº 01'` (nov-2025: 3.633 viejos + 251 nuevos; dic-2026: 14.534 `Lap nº` + 3.726 `01`). Toda comparación debe aceptar ambos.
- **workoutType** canónico: `Gallop`, `Handily`, `Breezing`, `Work` (sin `Breeze`, `Handling`→`Handily`); **surface**: `Artificial`, `Dirt`, `Turf` (synthetic/all_weather/sand → Artificial). `WorkoutFieldNormalizer` en 5 puntos (PUSH, PULL, initial sync, guardado local, migración `fix_workout_types.dart`); backend `toTitleCase()` para apps viejas. Default de workout nuevo: `Breezing`.
- **Accesos:** `Owner`, `Trainer`, `Guest`, `Blocked` en UI; `Suspended` = `Blocked` en BD (`isBlockedAccess()`, SQL `NOT IN ('Blocked','Suspended')`). Revocar = bloquear (no borrar) y el bloqueado solo ve workouts anteriores a la fecha de bloqueo. Botones de acción: 1) creador, 2) sin caballo, 3) Owner/Trainer. Permiso de ver workout: `userhorseworkout`, `userhorse`, `shareworkout` o `createdBy`. Crear lapsos exige Owner/Trainer.
- Workout sin caballo es legítimo (dinámica de hipódromo); se guarda `idHorse: ""`. Un workout sin lapsos no se muestra (incompleto); un agendado vive con `isCalendar=1` y entra a PULL.
- `sessionId`: UUID compartido entre workouts de varios caballos cronometrados juntos.
- Tabla `userhorse`: `id, idUser, idHorse, customColor, accessType, isNew, isFavorite, registerDate, createdBy` (sin `status` ni `updatedAt`).
- Género MySQL: `ENUM('unassigned','stallion','mare','gelding','colt','filly') DEFAULT 'unassigned'`.

## Decisiones de Luis (con fecha y fuente)

- **1-dic-2026** (`CLAUDE.md` §Estado): «Lo demás lo hacemos en la versión 2.0». Arreglo de reintentos partido a propósito; nada más se toca en la 2.3.1; versión nueva siguiendo eAuction 2.0 en ene–feb 2027.
- **Ago-2026:** gate de verificación es empujón de producto, no frontera de seguridad → ante error de lectura, dejar pasar. Aviso por correo solo a 52 usuarios con acceso en 90 días (cuenta Gmail sin historial de envío masivo). D2: mantener `windowOptOutEdgeToEdgeEnforcement` hasta probar en Android 15.
- **6-feb-2026:** color Unassigned = azul de marca `#3A4DB0` (rechazó lavanda: «el dueño me va a escupir»).
- **2026-02-26:** temperatura en °F.
- **Dic-2025:** `Blocked` y `Suspended` son lo mismo; selector de acceso en sección propia «Access».
- **4-nov-2025:** fuera el auto-login biométrico; el usuario controla la biometría. **5-nov:** al borrar cuenta, DELETE con WHERE, no DROP de tablas.
- **26/29-oct-2025:** el viewer de streaming no muestra video (se ve después en el carrusel); los workouts agendados se ejecutan «en limpio», sin media previa.
- **Oct/nov-2025:** velocidad en 2.ª columna; 8 lapsos siempre guardan; no tocar `/stopwatch/`; textos de la web de share en inglés.

## Defectos encontrados, causa y cómo se resolvieron

1. **Ciclo infinito de reintentos (dic-2026):** la app hace `PUT`, y con 403/404 asume «no existe» y hace `POST` (regla introducida el 14-oct-2025 en `sync_service.dart`). Siete workouts ajenos en SQLite sin caballo → 403 legítimo → `Duplicate entry 'workout.PRIMARY'`, 365 rechazos, cola sin tope. Fix servidor: `reconcileDuplicateWorkout` (compara lapsos por número y media por filename; 200 si nada falta, **409** y `[STUCK-FOREIGN-LAPS]` si falta). Responder éxito ciego habría borrado datos: el éxito marca `entityId LIKE '<workoutId>%'` como sincronizado (13 lapsos solo en teléfonos, uno un 5F de 1:05.04).
2. **`getClientIp is not defined` (27-may → 10-ago-2026):** los logs de auditoría en `workout.controller.js` llamaban una función que solo existía en `user.controller.js` (CommonJS vs ESM); todo workout **sin caballo** daba 500: 1.804 fallos, 2 rescatados.
3. **Cronómetro en blanco (4-jun → 10-ago-2026):** `IntrinsicHeight` sobre `ListView` tras quitar `height ?? 286`; fix `height ?? (showingLapsList ? 286 : null)`.
4. **Gate de correo:** causa A (`fetchCurrentUser()` leía el envoltorio `{success,user}`), B (una sola columna para vigencia del token y gracia), C (`pushNamedAndRemoveUntil('/singin', (r)=>false)` destruía la ruta del gate) y fuga del 28-ago (notificaciones/deep links hacían `pushNamed` sobre el gate; `_desviarAlGateSiHaceFalta()` en dos puntos que cubren 11 navegaciones). Incidente: la migración reescribió `lastAccessDate` en 788 filas; restaurado del respaldo.
5. **Rechazo de Google Play `READ_MEDIA_*`:** el merger inyectaba los permisos de `ed_screen_recorder`; `tools:node="remove"`, `isFileGallery()` sin PhotoManager en Android 13+, `cmp_permission.dart` por plataforma.
6. **Sincronización:** lapsos con 403 por carrera (se mandan dentro del POST); duplicados por swipes rápidos y por PULL; notificaciones leídas que volvían a no leídas (dos fixes: `syncStatus` y ventana 5 min por `lastAccessDate`); `accessType` local pisado por `syncHorsePermissions()`; caballos recién compartidos bloqueados por demora de propagación (5 min); PULL excluía agendados (`isCalendar: 0`); `sessionId` omitido en initial sync, SELECT del backend y `CalendarRepository`.
7. **Token:** se borraba en 401 de PULL; la validación buscaba `response['id']` en vez de `response['user']['id']` (logout antes de 10 días); bcrypt declarado pero MD5 usado; clave `ea_token` vs `wa_token`.
8. **Streaming/video:** `stopStream()` prematuro, media sobrescrita, contexto desmontado tras async, crash ReplayKit por el listener de volumen, doble pulsación por handler `inactive`, overlay pegado por `return` antes del `try` (antipatrón documentado), video sin guardar por bandera bajada antes de agregar la ruta.
9. **Despliegue 6-feb-2026:** `scp` de un `horse.controller.js` local desfasado tumbó el API (`updateAccessType` undefined); restaurado de `backup_owner_check_20251223`.
10. **Otros:** orden de argumentos SQL en `getHorses()`; `captureMode` ignorado por `routes.dart`; SnackBars sin auto-cierre (`fixed`+`SnackBarAction`); overflow en español (signin 15 px, signup 3,6 px); erratas del nombre de la app; `content-available` con `alert` en APNS; imagen de FCM sin `https://` o MP4 > 1 MB; `accesslog` duplicado; columna `status` inexistente en `userhorse`; photoview tras la barra de gestos (`bottom: 20 + padding.bottom`).

## Pendientes y deuda que quedaron abiertos

- La app no distingue «no autorizado» de «no existe» (`sync_service.dart`); la cola de sync **no tiene tope de reintentos**.
- 13 lapsos de workouts ajenos en tres teléfonos (decisión de producto).
- 558 bloqueados por el gate de correo, crece ~12–21/mes; gate y migración SQLite v12→v13 solo certificados en iOS.
- `pm2-logrotate` no instalado (logs 38 MB, disco 78%).
- Contraseña nueva viaja en claro en el correo de recuperación; botón de verificar bajo el primer scroll del correo de bienvenida.
- D2 edge-to-edge en Android 15; endpoint de UPDATE de stream devolvía 404 (oct-2025, sin cierre documentado); Android App Links sin validar (oct-2025); causa raíz de los workouts de Etnico con `idHorse=''` nunca determinada; workout `00a7dd71` sin lapsos irrecuperable.
- Muchas pruebas quedaron «⏳ Testing requerido» sin certificación posterior registrada (video duplicado, orientación 8 lapsos, deep link sin sesión, FCM Android `onMessage`).
- Migración v1→v2 (`scripts/migrate_all_v1_to_v2.js`, `validate_migration.js`, `rollback_migration.js`) debía correr antes de la 2.0.

## Para la 2.5: conservar / mejorar / no repetir

**Modo desconectado y sincronización**
- *Conservar:* SQLite como única fuente de verdad, UI optimista, `sync_queue` con `syncStatus` 0/1/2; workout + lapsos + media en una sola petición atómica; normalización en todos los puntos de entrada; IDs UUID generados en el cliente.
- *Mejorar:* la cola necesita tope de reintentos, backoff y estado de «atascado» visible; distinguir 403 (no autorizado) de 404 (no existe) y 409 (conflicto). El `POST` debe ser idempotente por diseño (el 1-dic-2026 lo fue por parche). Marcar lapsos como sincronizados por id exacto, no por `LIKE '<id>%'`. Un solo formato de lapso. Reemplazar las «ventanas de 5 minutos» (notificaciones, caballos compartidos) por versionado/`updatedAt` y reglas de conflicto explícitas.
- *No repetir:* enviar «éxito» sin comprobar que el servidor tiene todo; guardar workouts ajenos en el SQLite del usuario como si fueran propios; PULL que pisa cambios locales pendientes; filtros de PULL que excluyen tipos (agendados).
- Con «un usuario por equipo» y la nube como respaldo: el borrado local al cerrar sesión (10 tablas) y la recuperación al cambiar de teléfono (InitialSync) son las piezas a rediseñar; la 2.3.1 ya probó que InitialSync omitía campos (`sessionId`).

**Sesión y aparatos**
- Token 60 días sin auto-login; interceptor que no desloguea por fallos de sync en segundo plano. *Mejorar:* refresh token real (el log indica que `refreshTokenEndpoint` casi nunca se llama), no guardar email+password para biometría.
- Los guards de navegación deben ser únicos: la 2.3.1 mezcló gate declarativo con `pushNamed` imperativo y falló dos veces (causa C y fuga del 28-ago). Deep links pendientes guardados hasta tener sesión: conservar.

**Permisos**
- Patrón dual-plataforma de eauction: iOS un solo toggle Fotos/Videos, Android < 13 Storage, Android 13+ sin permisos de media (Photo Picker). Validar el manifiesto mergeado. Pedir ubicación al inicio, no durante el workout.

**Notificaciones**
- Conservar: payload APNS sin `content-available`, `thread-id`, canal Android, imagen JPG ≤ 1 MB, limpieza de tokens, badge a 0. Las notificaciones de un `UPDATE` reenvían FCM de workouts viejos (caso Etnico): evitarlo. Persistir `stream_start` localmente.

**Media**
- Conservar nombre conocido desde el inicio y subida en segundo plano; **no** duplicar rutas; la media viaja dentro del workout (nada se encola como `media` aparte) — decidir si la 2.5 la encola como entidad propia con su propio estado.

**Plataforma y proceso**
- minSdk real 24, target/compile 36, AGP 8.7.0, iOS mínimo 15.0, 16 KB, Flutter 3.38.5. Checklist de bump en un solo script. Desactivar phased release. Respaldos y diff antes de desplegar.

## Contradicciones entre documentos

- **Versión de SQLite:** sección permanente dice «Version actual: 3» (oct-2025); bitácora: v10 (26-nov-2025) y v12→v13 (ago-2026). Vale lo reciente.
- **SDK Android:** «Min SDK 21 / Target SDK 35» (permanente) vs `minSdkVersion 24` y target 36 (ago-2026). **AGP:** 8.5.1 (ene-2026 y entorno 2.2.8) vs «AGP real = 8.7.0, el 8.5.1 es código muerto» (ago-2026).
- **Valores de workoutType:** oct-2025 el API aceptaba lowercase `['gallop','breeze',…]` y Joi `.lowercase()`; desde 6-feb-2026 Title Case y sin `Breeze`.
- **Auto-login biométrico:** implementado el 3-nov-2025 y eliminado el 4-nov-2025; el «Version History» del pie aún lista «Auto-login on app resume» como logro de 2.0.1.
- **Estructura de carpetas:** la sección permanente prescribe `presentation/pages|providers|widgets`; la realidad verificada (23-nov-2025) es plana (`trends_page.dart` en la raíz del feature).
- **Numeración de versiones:** 2.2.7 aparece como dic-2025 y como abr-2026; 2.2.6 con tres fechas (6, 7 y 10-feb-2026); el commit inicial dice v2.2.3 (29-dic-2025) mientras el historial llama 2.0.1 a nov-2025. El encabezado «VERSION ACTUAL: 2.3.0/149» quedó debajo de la sección de la 2.3.1/152, que es la vigente.
- **Fix de notificaciones leídas:** «eliminada completamente» (12-nov-2025) y reaparece el 23-dic-2025 con otro parche.
- **Navegación:** la regla «`ModuleController` es la única autoridad» contrasta con los `pushNamed` imperativos que originaron los fallos del gate en 2026.
- **Ícono de caballo de la web de share:** filtro dorado `#DAA520` (oct-2025) frente al azul `#3A4DB0` adoptado en feb-2026 para Unassigned.
- **Captura de pantalla de pista:** 29-oct-2025 «pendiente de decisión (backend canvas recomendado)»; 25-nov-2025 resuelta en cliente navegando con `captureMode`.
- **Fecha de pie** «Última actualización: Noviembre 2025» frente a contenido hasta el 1-dic-2026.
