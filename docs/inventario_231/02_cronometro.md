# Inventario 2.3.1 — Área 2: el cronómetro

Fecha: 2026-12-07 (16:21, hora de Costa Rica). Fuente de código: repo 2.3.1 en `../../v2.0/eworkout` (solo lectura).

## Cómo leer este documento

- **El código manda.** Si un documento de `lectura_231/` y el código discrepan, aquí vale el código y la diferencia va en «Discrepancias doc vs código».
- Las rutas `lib/...` son relativas al repo 2.3.1. «CP» = `lib/src/features/workouts/chronometer_page.dart`; «PRV» = `lib/src/features/workouts/chronometer_provider.dart`; «PREV» = `lib/src/features/workouts/widgets/chronometer_camera_preview.dart`; «CAM» = `lib/src/features/workouts/camera_provider.dart`.
- Sin credenciales. La key del clima vive en `lib/src/core/constants/app_constants.dart:37` ([credencial omitida]).
- Lo que no se pudo comprobar leyendo va marcado **NO VERIFICADO EN CÓDIGO**.

---

## Archivos de código leídos completos

| Archivo | Líneas | Lectura |
|---|---|---|
| `lib/src/features/workouts/chronometer_page.dart` | 4.291 | completa, por partes |
| `lib/src/features/workouts/chronometer_provider.dart` | 916 | completa |
| `lib/src/features/workouts/stopwatch/dependencies.dart` | 32 | completa |
| `lib/src/features/workouts/stopwatch/currenttime.dart` | 10 | completa |
| `lib/src/features/workouts/stopwatch/horseicons.dart` | 19 | completa |
| `lib/src/features/workouts/stopwatch/videotimer.dart` | 54 | completa (código muerto) |
| `lib/src/features/workouts/stopwatch/timerclock.dart` | 212 | completa |
| `lib/src/features/workouts/stopwatch/clockpainter.dart` | 596 | completa |
| `lib/src/features/workouts/widgets/chronometer_camera_preview.dart` | 513 | completa |
| `lib/src/features/workouts/widgets/chronometer_laps.dart` | 259 | completa |
| `lib/src/features/workouts/widgets/chronometer_weather_info.dart` | 205 | completa |
| `lib/src/features/workouts/widgets/workout_dialog_distance_confirm.dart` | 129 | completa |
| `lib/src/features/workouts/widgets/chronometer_zoom_control.dart` | 112 | completa |
| `lib/src/features/workouts/widgets/chronometer_video_timer.dart` | 56 | completa |
| `lib/src/features/workouts/widgets/chronometer_recording_controls.dart` | 97 | completa (código muerto) |
| `lib/src/features/workouts/camera_provider.dart` | 618 | completa |
| `lib/src/features/workouts/data/camera_repository.dart` | 105 | completa |
| `lib/src/features/workouts/chronometer_stream_provider.dart` | 783 | completa, sin las líneas `debugPrint` y de comentario |
| `lib/src/features/workouts/chronometer_stream_page.dart` | 770 | completa, sin `debugPrint` ni comentarios (712-770 es código comentado) |
| `lib/src/features/workouts/data/workout_stream_repository.dart` | 108 | completa |
| `lib/src/services/weather_service.dart` | 375 | completa, sin `debugPrint` |
| `android/app/src/main/kotlin/com/stelliscorp/eworkout/MainActivity.kt` | 27 | completa |
| `ios/Runner/AppDelegate.swift` | 56 | completa (no toca el volumen) |
| `packages/ed_screen_recorder/lib/src/ed_screen_recorder/ed_screen_recorder_plugin.dart` | 92 | completa |
| `packages/ed_screen_recorder/ios/Classes/SwiftEdScreenRecorderPlugin.swift` | 269 | completa |
| `packages/ed_screen_recorder/android/.../EdScreenRecorderPlugin.java` | 394 | completa |
| `packages/ed_screen_recorder/android/src/main/AndroidManifest.xml` | 34 | completa |

**Solo buscado o leído en parte** (dato, no lectura completa): `widgets/chronometer_controls.dart` (1-40 de 208, código muerto), `widgets/workout_horseselector.dart` (grep, código muerto), `services/workout_stream_service.dart` (1-60 de 335 y grep; código muerto), `widgets/workout_track_screenshot.dart` (grep: sin llamadas), `core/constants/app_constants.dart` (31-41, 100-175, 488-531), `core/utils/app_utilities.dart` (835-1030), `models/mdl_weatherdata.dart` (grep), `models/mdl_workouttime.dart` (98-112), `models/mdl_workout.dart` (grep), `components/cmp_preferences.dart` (grep de claves), `routes.dart` (50-100, 160-185), `main.dart` (186, 555-660), `features/horses/data/horse_repository.dart` (1178-1215), `features/loading/loading_page.dart` (grep), `pubspec.yaml` (grep), `lib/l10n/intl_es.arb` / `intl_en.arb` (claves extraídas). Las clases vendidas de HBRecorder (`HBRecorder.java`, `ScreenRecordService.java`, 1.500 líneas) **no se leyeron**. `cmp_audiorecorder.dart` no se leyó (es del área de media).

Total: **27 de 27** archivos del área leídos completos; 14 más consultados en parte.

---

## Pantallas y flujos

### P1. Cronómetro (`/chronometer`, clase `Chronometer`)

**Cómo se llega**
- Es el *home* de la app con sesión iniciada y datos locales (`lib/src/modulecontroller.dart:222`).
- Tras signin, signup, verificación de correo o sync inicial: `pushNamedAndRemoveUntil('/chronometer')` (`features/auth/signin_page.dart:110,150`; `signup_page.dart:97,109`; `email_verification_page.dart:119`; `routes.dart:173`).
- Desde el carrusel: `pushNamed('/chronometer')` (`workout_carousel_page.dart:533,1069`).
- Desde el calendario, al tocar un trabajo programado (`isCalendar != 0`): `pushNamed('/chronometer', arguments: {"workout": …})` (`features/calendar/calendar_page.dart:197-201`). La ruta también acepta `{"horse": Horse}` (`routes.dart:63-75`), pero **nadie pasa `horse`** (grep).
- Después de guardar, y al cerrar Preferencias sin trabajo iniciado: `pushReplacementNamed('/loading')` con 1.500 ms y destino `/chronometer` (CP:4259-4266, CP:2692-2699).

**Qué muestra (modo normal)**: AppBar con logo y menú, selector de caballos, línea de clima, fila color + superficie + transmitir, la pista con el reloj, la barra de indicadores, la lista de parciales y un pie fijo con 5 botones.

**Al entrar** (CP:398-461, en orden):
1. Suma el contador estático `_activeWidgetCount` (CP:407).
2. Activa `WakelockPlus.enable()`: la pantalla no se apaga (CP:460). Se apaga en `dispose` (CP:533).
3. Crea un `CameraProvider` propio (CP:457) y registra el observador de ciclo de vida (CP:454).
4. Tras el primer frame: verificación de versión obligatoria (CP:421), color del caballo «sin asignar» desde preferencias si no viene trabajo programado con caballo (CP:425-427), carga del trabajo programado (CP:430-432), carga de caballos (CP:435), estado del GPS (CP:439-440), inicialización de los botones de volumen (CP:445) y keepalive (CP:448).

#### P1.a Tabla de elementos — modo normal

| Elemento | Qué hace / cuándo se ve (condición exacta) | Fuente |
|---|---|---|
| AppBar | Solo si `!_showVideoDisplay`. Título `chronometer` = «Cronómetro», logo, campana de notificaciones, menú lateral (`CmpDrawer`), sin perfil | CP:1197-1206 |
| Botón «⇇» (doble flecha) en AppBar | `pushNamed('/workoutcarousel')` (apila, no reemplaza). Sin texto, solo ícono | CP:1207-1235 |
| Texto de ayuda del selector | `horseSelectorHelperText` = «Selecciona caballo(s) o déjalo vacío» | CP:1641-1651 |
| Selector de caballos (multi) | `CmpDropDownSearch` con búsqueda, multiselección y botón limpiar. Lista = caballos con `canTrain` (Owner, Trainer o Admin) más «No Asignado» (`id=''`) al inicio. Etiqueta: `selectHorses` = «Seleccionar Caballos» o «N Caballo(s)» | CP:1662-1672, CP:839-853, `models/mdl_horsedetails.dart:178-180` |
| Selector — bloqueo | `AbsorbPointer` + opacidad 0,5 cuando `provider.startWatchExecuted` | CP:1635, CP:1658-1661 |
| Selector — cargando | `CmpWaitingShimmer` (shimmer) mientras `_isLoadingHorses` | CP:1656-1657 |
| Selector — más de 6 | Al elegir más de 6 muestra error `maxHorsesPerSession` = «Máximo 6 caballos por sesión», **pero guarda la selección**; el bloqueo real ocurre al iniciar | CP:1690-1701 |
| Selector — color | Al cambiar, el color del caballo de la pista es el del **primer** caballo; sin caballos, el color «sin asignar» de preferencias | CP:1703-1711, CP:1054-1074 |
| Crear caballo desde el selector | `onPressedAdd`: deshabilitado si `_isCreatingHorse` o ya hay 6 elegidos. Crea `Horse` con género y color `Unassigned`, raza `Thoroughbred`, lo agrega a la selección. Toast `horseCreatedSuccessfully` = «Caballo creado exitosamente»; vacío → `horseNameRequired` | CP:1714-1720, CP:1076-1179 |
| Línea de clima | `ChronometerWeatherInfo`: 4 estados (ver P1.e) | CP:1466-1470 |
| Botón paleta (color del trabajo) | `CmpDialog.showColorPicker`; guarda en preferencia `workoutColor` (**global**, no solo de este trabajo). Deshabilitado si `startWatchExecuted` | CP:1743-1780, PRV:256-260 |
| Superficie | `CmpOptionSelectorHelpers.custom` (hoja modal) con `Artificial`, `Dirt`, `Turf`. Guarda en preferencia `workoutSurface`. Bloqueada si `startWatchExecuted` | CP:1785-1806, PRV:263-267, `app_constants.dart:494` |
| Botón transmitir (sensor) | Blanco con borde = apagado (`sensors_off_outlined`); rojo con ícono blanco = en vivo (`sensors`). Llama `_handleGoLive`. **Deshabilitado si `startWatchExecuted`** (solo se puede salir al aire antes de iniciar; en pantalla completa no, ver P1.b) | CP:1811-1856 |
| Insignia de espectadores | Sobre el botón transmitir si `isLive && viewerCount > 0`: ojo + número en rojo | CP:1857-1896 |
| Spinner del botón transmitir | `CircularProgressIndicator` mientras `_isTogglingStream` | CP:1838-1845 |
| Pista (TimerClock) 220 px | Toque **antes de iniciar** = `toggleStartIn()` (mueve el punto de salida). Después de iniciar el toque en la pista no hace nada en modo normal | CP:1480-1510, PRV:290-306 |
| Barra de indicadores | 4 estados (ver P1.d). Lee `isSaveOnStop` del almacenamiento en un `FutureBuilder` en cada build | CP:2209-2317 |
| Área de indicadores + parciales: TOQUE | Si corre: `addLap()` si `canAddLap()`. Si no corre: valida máximo 6 caballos y llama `provider.start()` | CP:1516-1540 |
| Lista de parciales | `ChronometerLaps`: «Lap nº XX», velocidad «X.X mph», parcial «MM:SS.CC», total «MM:SS.CC». Colores de preferencias. Vacío: `pressStartWorkout` o `tapStartWorkout` según `useVolumeButtons` | CP:1549-1560, `widgets/chronometer_laps.dart:150-246` |
| Deslizar ARRIBA / ABAJO | En toda la página (GestureDetector translúcido que envuelve la columna). Ver tabla de gestos | CP:1257-1456 |
| Pie fijo (`persistentFooterButtons`) | Solo si `!_showVideoDisplay`. Cinco botones de 40 px de alto, solo ícono | CP:1237-1239, CP:3203-3464 |
| Pie 1: Ayuda (`help_outline`) | `HelpPage(currentHelp: 3)` | CP:3216-3226 |
| Pie 2: Configuración (`settings_outlined`) | Hoja modal al 90 % con `CmpPreferences`. Al cerrar, **si no se ha iniciado**, recarga el cronómetro vía `/loading` (1.500 ms) | CP:3228-3233, CP:2622-2702 |
| Pie 3: Cámara (`Camera01`) | Pide permisos de cámara y micrófono; si faltan abre la hoja «Permisos» (`CmpPermission`). Si están, inicia cámara y entra a pantalla completa. Deshabilitado con `_showVideoDisplay` o `_isInitializingCamera` (spinner) | CP:3235-3299, CP:3503-3558, CP:2705-2770 |
| Insignia azul de cámara | Si `_recordedPhotoPaths` o `_recordedVideoPaths` no están vacías: cuenta fotos + videos. **Los videos nunca se cuentan** (ver defectos) | CP:3268-3293 |
| Pie 4: Comentarios (`Message01`) | Diálogo de comentarios (ver P1.f) | CP:3301-3354 |
| Insignia naranja de comentarios | «1» si `_commentsController.text.isNotEmpty` | CP:3323-3348 |
| Pie 5: Micrófono | `CmpAudioRecorder` compacto; al terminar agrega la ruta a `_recordedAudioPaths` (visibilidad `team`). Si se transmite, sube el audio a S3 y lo manda al stream. Toast `audioCommentSaveAndUploadedSuccessfully` o `recordingError` | CP:3356-3426 |
| Insignia verde del micrófono | Número de audios si `_recordedAudioPaths.isNotEmpty` | CP:3428-3453 |
| Capa «Guardando…» (modo normal) | Si `_isSavingWorkout && !_showVideoDisplay && !_isCustomLoader`: barrera negra 70 % + tarjeta con `CircularProgressIndicator` y `savingWorkout` = «Guardando entrenamiento...» | CP:1580-1609 |
| Capa con logo | Si `_isCustomLoader`: barrera negra 60 % + `assets/logo_blue.png` 120 px | CP:1612-1620 |
| Diálogo de versión obligatoria | Ver P1.h | CP:774-810 |

#### P1.b Modo video a pantalla completa (`_showVideoDisplay = true`)

Se entra con el botón Cámara del pie. `SystemUiMode.immersiveSticky`, sin AppBar, sin menú, sin pie (CP:3538-3558, CP:1186-1239). Mientras la cámara no está lista: fondo negro con spinner blanco (CP:1909-1925).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Vista de cámara | `CameraPreview` a toda la pantalla. Cámara trasera, `ResolutionPreset.high`, sin audio en el controlador, JPEG | PREV:128-132, CAM:112-163 |
| Logo Equitime | Círculo blanco 40 px arriba a la izquierda, siempre visible (va en el video grabado) | PREV:347-363 |
| Insignia LIVE | Si `isStreaming`: arriba a la izquierda (20, 20), roja, «LIVE» + ojo y número si `viewerCount > 0`. Animación de escala 0,8→1,0 una sola vez (el «pulso» no se repite) | PREV:159-242 |
| Control de zoom | `AnimatedToggleSwitch`: niveles 1, 1.5, 2, 2.5, 3 y además 3.5-5 si `maxZoom > 3`. Oculto si `maxZoom <= 1`. Vertical: arriba a la derecha; horizontal: abajo a la izquierda. Activo en ámbar | `widgets/chronometer_zoom_control.dart:45-110`, PREV:135-147 |
| Tope de zoom | Se limita a 5x aunque el equipo dé más | CAM:142-147, CAM:570-586 |
| Temporizador de grabación | `CmpVideoTimer` «HH:MM:SS» con punto rojo, solo si `isRecording` | PREV:150-156, `widgets/chronometer_video_timer.dart` |
| Clima | Sobre la pista (derecha, `bottom: 370`) | PREV:284-289 |
| Pista | 200×160 a la derecha (`bottom: 225`) | PREV:292-314 |
| Indicadores compactos | 200 px de ancho (`bottom: 190`) | PREV:276-281, CP:2173-2176 |
| Parciales | 200×170 abajo a la derecha, sin columna «Lap nº», texto 11-12 px, `IgnorePointer` | PREV:250-273, CP:2184-2199, `chronometer_laps.dart:144-145` |
| Botón foto (`camera_alt_outlined`) | Solo si **no** se graba. Toma foto, la guarda en documentos (`uuid_timestamp.jpg`) y la agrega a `_recordedPhotoPaths`. Toast «Foto capturada» (texto fijo en español). Si se transmite, la sube a S3 y la manda al stream | PREV:409-418, CP:3582-3626, `data/camera_repository.dart:19-35` |
| Botón micrófono (3 estados) | No grabando: alterna audio del video (rojo `mic` / gris `mic_off`). Grabando con audio: rojo y bloqueado. Grabando sin audio: `CmpAudioRecorder` para notas de voz (visibilidad `additional`) | PREV:370-403, CP:1966-1990 |
| Botón transmitir | Siempre visible. Deshabilitado si `isRecording || isTogglingStream`. **No se bloquea al iniciar el trabajo** (en modo normal sí) | PREV:424-451 |
| Botón grabar/detener | Blanco `radio_button_checked` / rojo `stop`; spinner y deshabilitado mientras `isStoppingVideo` | PREV:454-483 |
| Botón cerrar (X) | Si se graba: error `stopRecordingBeforeClose` = «Detén la grabación antes de cerrar». Si no, sale del modo video | PREV:486-494, CP:3561-3579 |
| Disposición de botones | Vertical: columna a la izquierda (`left: 5, bottom: 15`). Horizontal: fila centrada (`bottom: 30`). Un GestureDetector opaco bloquea los toques sobre los botones | PREV:319-344, PREV:497-511 |

#### P1.c Gestos y botones de volumen — la tabla que manda

Umbrales: modo normal ARRIBA `velocity < -300`, ABAJO `velocity > 200` (CP:1269-1271); pantalla completa ±500 (PREV:113,119). En modo normal, si `!startWatchExecuted` todo deslizamiento se ignora (CP:1264-1267); en pantalla completa no existe esa guarda.

`autoSave` = preferencia `isSaveOnStop`. **Los deslizamientos la leen del almacenamiento en cada gesto** (CP:1273-1274, CP:2068-2069, CP:2111-2112); **el volumen usa la copia cargada al crear el provider** (`provider.isSaveOnStop`, CP:743, PRV:221-227).

| Gesto | Estado | autoSave ON | autoSave OFF | Fuente |
|---|---|---|---|---|
| **Toque** zona indicadores/parciales (normal) | No iniciado | Valida ≤ 6 caballos; `start()` | igual | CP:1528-1539 |
| | Corriendo | `addLap()` si `canAddLap()`; si no, nada | igual | CP:1521-1527 |
| | **Detenido sin guardar** | (no aplica: ya se guardó) | **Llama `start()` otra vez: el cronómetro se reanuda** (defecto D1) | CP:1528-1539, PRV:354-386 |
| **Toque** en la pista (normal) | No iniciado | `toggleStartIn()` | igual | CP:1480-1486 |
| | Iniciado | nada | nada | CP:1483 |
| **Toque** resto de pantalla (video) | No iniciado | Valida ≤ 6; `start()` y **arranca la grabación** si no se graba | igual | CP:1997-2019 |
| | Iniciado | `addLap()` (no hace nada si está detenido) | igual | CP:2021-2023, PRV:477-480 |
| **Toque** en la pista (video) | No iniciado | `toggleStartIn()` (no arranca) | igual | CP:2026-2030 |
| | Iniciado | `addLap()` si `canAddLap()` | igual | CP:2031-2034 |
| **Toque** en los parciales (video) | No iniciado | igual que el resto de pantalla: inicia + graba | igual | CP:2037-2059 |
| | Iniciado | `addLap()` | igual | CP:2060-2063 |
| **ARRIBA** (normal) | Iniciado | Si no está guardando: `_isSavingWorkout=true`, capa «Guardando…», `stopWithLap()`, confirmación de distancia, `_saveWorkout()` | Si corre y `canAddLap()`: `stopWithLap()`. Si se transmite, manda media, comentarios y clima al stream **sin cerrarlo**. Si no corre o no puede agregar lapso: nada | CP:1284-1416 |
| **ABAJO** (normal) | Iniciado | Bloqueado: aviso `swipeUpToSave` = «Usa Swipe ARRIBA para guardar (AutoGuardado activado)» | Si está detenido y no guarda: capa «Guardando…», confirmación de distancia (si no se confirmó antes), `_saveWorkout()`. Si corre: nada (hay que detener primero) | CP:1419-1451 |
| **ARRIBA** (video) | Cualquiera | Si no guarda: `stopWithLap()` si corre, capa con logo, detiene el video, confirmación de distancia, `_saveWorkout()`. **Sin guarda de «no iniciado»** | Solo `stopWithLap()` si corre. **El video sigue grabando**. No manda datos al stream | CP:2066-2107 |
| **ABAJO** (video) | Cualquiera | Bloqueado con el aviso `swipeUpToSave` | Si no guarda: capa con logo, detiene video, confirmación de distancia, `_saveWorkout()` (que hace `stopWithLap()` si aún corría). **No exige estar detenido** | CP:2109-2148, CP:3838-3841 |
| **Volumen ARRIBA** | No iniciado | Valida ≤ 6 caballos; `start()` | igual | CP:687-701 |
| | Corriendo y `_downPressCount == 0` | `addLap()` si `canAddLap()` | igual | CP:705-714 |
| | Esperando 2.º ABAJO | ignorado | ignorado | CP:716-717 |
| **Volumen ABAJO** | Guardando | ignorado | ignorado | CP:731-734 |
| | No corre y contador 0 | ignorado | ignorado | CP:737-740 |
| | Corriendo | `stopWithLap()` + confirmación de distancia + `_saveWorkout()` | 1.ª pulsación: `stopWithLap()` + confirmación de distancia; contador = 1 | CP:743-762 |
| | Contador = 1 | — | 2.ª pulsación: `_saveWorkout()` | CP:763-768 |
| Volumen (cualquier tecla) | Pantalla completa o grabando | ignorado | ignorado | CP:214-217 |
| Volumen «capture» (iOS 17.2+) | — | sin acción | sin acción | CP:234-236 |
| **8 lapsos (tope)** | Al llegar al tope | `addLap()` hace `stop()` (sin lapso extra) y `didChangeDependencies` guarda **siempre**, sin mirar autoSave: capa con logo, detiene video si graba, confirmación de distancia, `_saveWorkout()` | igual | PRV:547-552, CP:477-508 |

Notas sobre la tabla:
- `stopWithLap()` detiene **antes** de agregar el lapso final, para que no suene el galope (PRV:407-425). El lapso final se agrega sin `canAddLap()`.
- El tope «8 lapsos» no es fijo: `canAddLap()` permite `8` lapsos si `startIn < 0`, y `8 − startIn` si `startIn >= 0` (PRV:282-287). Ver tabla de distancias.
- Si con autoSave OFF el `stopWithLap()` completa el tope, `didChangeDependencies` dispara el guardado obligatorio aunque el usuario esperaba deslizar ABAJO (CP:477-481).

#### P1.d Barra de indicadores (4 estados)

| Estado | Condición exacta | Ícono y texto | Fuente |
|---|---|---|---|
| 1 Inicial | `!startWatchExecuted` | toque · `selectToStart` = «Presione en la pista para seleccionar punto de partida» | CP:2241-2248 |
| 2 Corriendo | `isRunning && canAddLap()` | toque · `tapAddLap` = «Tap → Agregar Parcial»; deslizar arriba · `stopAndSave` = «Detener + Guardar» (autoSave ON) o `stop` = «Detener» | CP:2254-2274 |
| 3 Detenido manual | `!autoSave && startWatchExecuted && !isRunning && workoutTimeList.isNotEmpty` | deslizar abajo · `save` = «Guardar» | CP:2281-2292 |
| 4 Completado | `autoSave && startWatchExecuted && !isRunning && workoutTimeList.isNotEmpty` | check verde · `completed` = «Completado» (negrita) | CP:2297-2308 |
| — | cualquier otro | vacío | CP:2310-2311 |

Tamaños: ícono 28 / texto 12 (normal); ícono 20 / texto 10 (compacto en video). Texto en una línea con `FittedBox` (CP:2319-2362).

#### P1.e Clima (`ChronometerWeatherInfo`)

| Estado | Condición | Texto | Fuente |
|---|---|---|---|
| Capturando | `isCapturing` | spinner + `capturingWeather` = «Capturando clima...» | `widgets/chronometer_weather_info.dart:36-75` |
| GPS apagado | `isGpsDisabled` | ámbar, `gps_off` + `gpsDisabledWeatherUnavailable` = «GPS desactivado - Clima no disponible» | `:41-43`, `:103-126` |
| Sin datos | `weatherData == null` | gris, `cloud_off` + `weatherNotCaptured` = «Clima no capturado» | `:45-47`, `:77-100` |
| Tarjeta | con datos | ícono por condición + temperatura en **°F**, humedad %, viento en **km/h**; color por condición | `:128-204`, `models/mdl_weatherdata.dart:132-136` |

- El estado del GPS se consulta al entrar (CP:439-440, PRV:133-144).
- El clima se captura **solo al iniciar** y solo si aún no hay (`start()` → `captureWeather()` sin esperar) (PRV:360-363). No hay botón de refrescar.
- Flujo: GPS encendido → permiso (lo pide si está `denied`) → `getCurrentPosition` precisión media, 10 s → OpenWeatherMap `/data/2.5/weather?lat&lon&appid&units=metric`, 10 s (`services/weather_service.dart:89-230`, `app_constants.dart:36-41`).
- Se guarda temperatura (°C), humedad, viento (m/s × 3,6 = km/h), dirección (8 rumbos), condición (mapa de códigos OWM), visibilidad (km), presión y `recordedAt` (`weather_service.dart:256-374`).
- El permiso de ubicación también se pide al arrancar la app (`main.dart:186`, `weather_service.dart:31-65`).
- Si se transmite, el clima capturado se manda al stream (PRV:177-182).

#### P1.f Diálogo de comentarios

| Elemento | Detalle | Fuente |
|---|---|---|
| Diálogo | `Dialog` 90 % ancho, 70 % alto máx. Encabezado con degradado, `comments` = «Comentarios», `addNotesAboutWorkout` = «Agregar notas sobre este entrenamiento», X | CP:2365-2457 |
| Campo | `CmpTextFormField` multilínea 8-15 líneas, comparte el `_commentsController` de la página (el texto persiste aunque se cierre sin guardar) | CP:2467-2477, CP:2373-2375 |
| Interruptor de visibilidad | `commentsVisibleToShared` = «Comentarios visibles para usuarios compartidos» / `commentsPrivateOnly` = «Comentarios privados (solo tú puedes ver)». Valor inicial `provider.isCommentsVisible` | CP:2482-2524 |
| Cerrar | Botón con contorno, `close` = «Cerrar» | CP:2543-2566 |
| Guardar | `provider.updateComments(text, visible)`; toast fijo en inglés «Comments saved successfully». Si se transmite y es visible, manda comentarios al stream; si se marca privado, los borra del stream | CP:2570-2587, PRV:317-347 |

#### P1.g Transmitir en vivo (GO LIVE) desde el cronómetro

Orden exacto de `_handleGoLive` (CP:2777-3054):
1. Ignora toques repetidos con `_isTogglingStream` (CP:2779-2784).
2. Sin `userId`: error fijo en inglés «User session expired. Please login again.» (CP:2796-2805).
3. **Si ya está en vivo**: confirmación «Stop Live Stream / Are you sure you want to stop broadcasting?»; sí → `stopStream()` y toast «🏁 Stream stopped» (CP:2810-2831).
4. Conectividad (`connectivity_plus`, solo interfaz): sin red → «No internet connection. Please check your network.» (CP:2835-2844, CP:3192-3200).
5. Necesita al menos un caballo con `id` (no «No Asignado»): si no, error (CP:2852-2863). Si hay más de uno elegido: aviso «Streaming only supports 1 horse. Using "X" for this stream.» y usa el **primero válido** (CP:2866-2877).
6. El caballo debe estar compartido con al menos 2 usuarios activos (dueño + 1, sin Blocked/Suspended) vía `GET /api/horse/:id/shared-users` (CP:2885, `horse_repository.dart:1178-1210`). Si no: confirmación «Horse Not Shared…»; sí → `HorseDialogShare`; luego vuelve a verificar; si sigue sin compartir: error (CP:2888-2958).
7. Crea `_scheduledWorkout ??= Workout.empty()` con id nuevo, caballo, creador y fecha, lo inserta en SQLite (CP:2962-2984) y llama `SyncService().syncNow()` + 500 ms (CP:2992-3002).
8. `POST /api/workout/stream/start {workoutId, horseId, startPoint=startIn}` (CP:3005-3018, PRV:716-745). Éxito: polling de espectadores cada 5 s (`GET /api/workout/stream/:id/status`, campo `usersOnline`) (PRV:865-908).
9. `_sendInitialDataToStream`: sube a S3 videos (de la lista de página, siempre vacía), fotos (`public`), audios normales (`team`) y de pantalla completa (`additional`); manda media + comentarios + `isVisibleComments` + clima con `PUT /api/workout/stream/:id/update` (CP:3058-3189, PRV:814-858).
10. Toast «🔴 You are now LIVE! Broadcasting to followers...» o «Failed to start live stream. Please try again.» (CP:3037-3047).

Durante la transmisión: `start()` manda `isRunning:true`; cada lapso `POST /api/workout/stream/:id/lap {lapId, furlong=n.º de lapso, time, total}`; `stop`/`stopWithLap` mandan `isRunning:false`; cambiar el punto de salida manda `startPoint` (PRV:366-369, 396-399, 417-421, 463-471, 535-544, 300-304). La media se **acumula** en el cliente y se reenvía completa en cada `update` (PRV:830-843).

Cierre: `_saveWorkout()` siempre cierra el stream (CP:3770-3786); al salir de la página sin cerrar, `dispose` lo cierra sin esperar (CP:573-602). `stopStream` limpia el estado aunque falle (PRV:773-783).

#### P1.h Verificación de versión

`AppVersionUpdate.checkForUpdates(appleId: '6444242846', playStoreId: 'com.stelliscorp.eworkout')` en **cada** entrada al cronómetro (también tras cada guardado, porque se vuelve a crear la página). Si `canUpdate`: `showAlertUpdate(mandatory: true)` sin cancelar, botón `yes` = «Sí», `versionUpdateTitle` = «¡Una nueva versión de Equitime Chronometer está disponible!», `versionUpdateMessage`. Errores se tragan (CP:774-810, CP:421).

#### P1.i Permisos y perfiles

| Perfil | Efecto | Fuente |
|---|---|---|
| Sin sesión | El cronómetro no es alcanzable como home (`modulecontroller.dart`); si `currentUserId` es nulo, no carga caballos; GO LIVE pide iniciar sesión; guardar falla con `error` | CP:821-827, CP:2796-2805, CP:3807-3818 |
| Owner / Trainer (y Admin) | Sus caballos aparecen en el selector (`canTrain`) | CP:839, `mdl_horsedetails.dart:178-180` |
| Guest / Blocked | Sus caballos **no** aparecen; puede cronometrar «No Asignado» | CP:839-853 |
| Transmitir | Solo con caballo propio con `canTrain` y compartido con ≥ 1 persona activa | CP:2852-2958 |
| Permisos del sistema | Cámara + micrófono antes de la cámara (si faltan, hoja `CmpPermission`); ubicación para el clima; Android pide consentimiento de MediaProjection en cada grabación (plugin) | CP:3511-3518, `EdScreenRecorderPlugin.java:340-353` |

### P2. Visor en vivo (`/chronometer-stream`, `ChronometerStreamPage`)

**Cómo se llega**: solo desde la notificación push `stream_start` (`main.dart:558-650`). Antes de navegar consulta `GET /api/workout/stream/:id/status`: si `status == 3 || isStoped == 1`, sincroniza y abre el carrusel con ese trabajo; si está activo, o si la consulta falla, abre el visor con `{workoutId, horseId}`.

| Elemento | Qué hace / cuándo | Fuente |
|---|---|---|
| AppBar | `liveWorkout` = «Entrenamiento en Vivo», logo, notificaciones, menú; botón «⇇» → `pushNamed('/workoutcarousel')` | `chronometer_stream_page.dart:135-173` |
| Cargando | `CircularProgressIndicator` mientras `isLoading` | `:182-188` |
| Error | ícono rojo, `error`, mensaje, botón `goBack` = «Volver» | `:191-218` |
| Ya terminado al entrar | Aviso `streamEndedBroadcasterStopped` = «Transmisión finalizada - El emisor detuvo la transmisión» y a los 500 ms `pushReplacementNamed('/workoutcarousel', {workoutId})` | `:89-110`, `chronometer_stream_provider.dart:156-180` |
| Termina mientras se mira | Mismo aviso, una vez; detiene el polling | `:113-124` |
| Encabezado | Campo de solo lectura `liveWorkoutTo` con el nombre del caballo (o `unassignedHorse`), fecha `yyyy-MMM-dd hh:mm a`, padre/madre, color del caballo | `:239-358` |
| Clima | `ChronometerWeatherInfo` si `weatherData != null` | `:363-368` |
| Etiqueta de estado | Roja «EN VIVO» si `isTransmitting && !hasEnded`; gris `streamEnded` = «TRANSMISIÓN FINALIZADA» en otro caso | `:371-409` |
| Pista | `TimerClock` con `startPoint` del emisor, lapsos recibidos y tiempo local; el caballo corre solo si `streamData.isRunning && !hasEnded` | `:422-461` |
| Parciales | `timeLaps` = «Tiempos Parciales»; velocidad **recalculada en el visor** con 200 m (no la del emisor); alto `n × 35` | `:505-572` |
| Audios | «Comentarios de Audio (n)» con `CmpAudioPlayer.semiCompact` (red); vacío: imagen `no_audio_available.png` | `:578-642` |
| Foto | «Foto (n)»: solo la **primera** foto, visible a partir de 15 s; antes o vacío: `no_foto_available.png` | `:648-711`, `chronometer_stream_provider.dart:728-746` |
| Video | Comentado: no se muestra en el visor | `:229-230`, `:712-770` |
| Sonidos | `first_call.wav` al entrar, `paddock.wav` al arrancar, `horse_running.wav` 1-2 s después, `beep-3.wav` en cada lapso (FlutterSound) | `chronometer_stream_provider.dart:188, 348-385, 397` |
| Polling | Cada 2 s: estado + lapsos; fusiona media sin duplicar; tras el fin hace 5 sondeos finales (10 s); fallback: 5 sondeos sin cambios con `isStopped` cierran | `chronometer_stream_provider.dart:213-327, 459-541` |
| Cronómetro local | `Timer` de 10 ms sobre un `Stopwatch` sincronizado con el `total` del servidor; corrige si el desfase pasa de 100 ms | `:593-645` |
| Contador de espectadores | `joinStream` al entrar y `leaveStream` en `dispose` | `:185`, `:774-776`, `workout_stream_repository.dart:80-99` |
| Sin red | Durante 30 s usa el último dato en memoria; después muestra error | `workout_stream_repository.dart:42-57` |

El visor **no** activa wakelock (no hay `WakelockPlus` en el archivo).

---

## Reglas de negocio en el código (con fuente)

### Formatos y fórmulas

| Regla | Valor exacto | Fuente |
|---|---|---|
| Formato de tiempo guardado | `HH:MM:SS.CC` (centésimas). `hundreds = ms/10`; las horas se calculan `% 60` (sin efecto práctico) | `stopwatch/dependencies.dart:10-22` |
| Lapso parcial | `time` = total actual − total anterior, en centésimas, re-formateado `HH:MM:SS.CC`; el primero es igual al total | PRV:436-444, PRV:642-697 |
| Nombre del lapso guardado | `lap` = `"01"`, `"02"`… (`padLeft(2,'0')`). En pantalla: «Lap nº 01» (extrae el número con regex) | PRV:438, `chronometer_laps.dart:175`, `mdl_workouttime.dart:98-106` |
| Orden de la lista | Inversa: el último lapso va al inicio (`insert(0)`); `workoutTime` del trabajo = `workoutTimeList.first.total` | PRV:459, CP:3973-3975 |
| Reloj en la pista | «MM : SS» (40 px) + fracción en quintos: 1-20 cs «1/5», 21-40 «2/5», 41-60 «3/5», 61-80 «4/5», 81-99 «5/5», 0 «0/0» | `timerclock.dart:203-204`, `app_utilities.dart:841-849` |
| Lapso en la lista | parcial y total como «MM:SS.CC» (sin horas) | `chronometer_laps.dart:48-82` |
| Lapso = distancia | **200 m** (`lapDistanceMeters`), aunque el furlong real mide 201,168 m | `app_constants.dart:112-120` |
| Velocidad | `mph = (200 / 1609.34) / (t_s / 3600) ≈ 447,387 / t_s`. Ej.: 10,24 s → 43,69 mph. `t <= 0` → nulo | `app_constants.dart:128-132`, PRV:596-639 |
| Velocidad en pantalla | «X.X mph»; nula → «N/A» | `chronometer_laps.dart:85-88` |
| Velocidad corregida | Si `_confirmedDistanceFurlongs != null && != lapsos && lapsos > 0`: `mph × (furlongsConfirmados / lapsosRegistrados)` para cada lapso | CP:3992-4012, `app_constants.dart:136-140` |
| Velocidad del trabajo | `speed: null` (no se calcula en el cliente) | CP:4065, CP:4132 |
| Máximo de caballos | 6 por sesión, incluido «No Asignado». Bloquea al iniciar (toque o volumen) con `length > 6`; crear caballo se bloquea con `>= 6` | CP:133, CP:689, CP:1086, CP:1530, CP:2004 |

### Punto de salida, distancia y tope de lapsos

`toggleStartIn` recorre `0→1→2→3→4→5→-3→-2→-1→0` (PRV:290-306). `setStartIn` acepta −3…5 (PRV:309-314).

| `startIn` | Etiqueta en la pista | `distance` guardada | Lapsos esperados (`getStartIn`) | Tope de lapsos (`canAddLap`) |
|---|---|---|---|---|
| −3 | Gate B (abajo izq.) | `Gate B` | 2 | 8 |
| −2 | Gate A (arriba der.) | `Gate A` | 2 | 8 |
| −1 | 1200 m | `06 Furlongs` | 6 | 8 |
| 0 (por defecto) | 1000 m | `05 Furlongs` | 5 | 8 |
| 1 | 800 m | `04 Furlongs` | 4 | 7 |
| 2 | 600 m | `03 Furlongs` | 3 | 6 |
| 3 | 400 m | `02 Furlongs` | 2 | 5 |
| 4 | 200 m | `01 Furlongs` | 1 | 4 |
| 5 | Meta | `02 Furlongs Plus` | 2 | 3 |

Fuentes: `app_utilities.dart:953-967` y `996-1010`; PRV:282-287; posiciones del caballo en `clockpainter.dart:447-468`; etiquetas en `clockpainter.dart:323-384`.

- La distancia se calcula **desde el punto de salida**, no desde los lapsos (CP:4020).
- Desde el calendario, `distance` del programado fija el punto de salida con `getStartIn` (CP:971-986). Distancia desconocida → `[0, 5]`.

### Confirmación de distancia (`actualDistanceFurlongs`)

- Se llama tras detener: ARRIBA con autoSave ON, ABAJO con autoSave OFF (si no se confirmó antes), volumen ABAJO, tope de lapsos y pantalla completa (CP:505, 748, 760, 1306, 1444, 2095, 2142).
- Si `lapsos >= esperados` no pregunta y devuelve nulo (CP:3731).
- Si faltan: `AlertDialog` no descartable `distanceConfirmTitle` = «Confirmar Distancia», `distanceConfirmMessage` = «Registraste {n} lapso(s), pero el trabajo estaba configurado para {m} furlongs.», `distanceConfirmQuestion` = «¿Cuántos furlongs trabajó realmente el caballo?», chips `1F…mF` (por defecto m) y botón `distanceConfirmConfirm` = «Confirmar» (`widgets/workout_dialog_distance_confirm.dart`).
- El valor va a `actualDistanceFurlongs` del trabajo y recalcula velocidades (CP:4074, CP:4123, CP:3992-4012).

### Guardado (`_saveWorkout`, CP:3756-4289)

1. Si se transmite, cierra el stream (CP:3770-3786).
2. Sin `startWatchExecuted` o sin lapsos → `noWorkoutDataToSave` = «No hay datos del entrenamiento para guardar» (CP:3792-3802).
3. Sin usuario → `error` (CP:3807-3818).
4. Si aún corre, `stopWithLap()` (CP:3838-3841).
5. Espera hasta 15 s (30 × 500 ms) a que termine de procesarse el video (CP:3864-3879).
6. Arma la media con **rutas locales** y `syncStatus: 0`: videos `public` (de `CameraProvider`), fotos `public`, audios del modo normal `team`, audios de pantalla completa `additional` (CP:3857-3955).
7. **Modo UPDATE** (si hay `_scheduledWorkout`: viene del calendario **o se creó al transmitir**): conserva id, fecha programada, `registerDate`, `createdBy` y `sessionId`; une la media vieja y la nueva; cambia el caballo solo al primero elegido; pone `isCalendar: 0`; `updateWorkoutWithTimes` (CP:4033-4096).
8. **Modo CREATE**: un trabajo por cada caballo elegido (o uno «Unassigned» si no hay); `sessionId` = UUID nuevo solo si hay más de un caballo; cada uno con su copia de lapsos y la misma lista de media; `createWorkoutWithTimes` (CP:4098-4169).
9. Valores fijos en ambos modos: `workoutType: 'Breezing'`, `trackCondition: good`, `trainer`/`jockey`/`racecourse` vacíos, `speed: null`, `isVisibleComments = texto no vacío ? 1 : 0`, `customColor = workoutColor` (CP:4058-4072, CP:4125-4139).
10. `SyncService().syncWorkout(id)` para cada trabajo, sin bloquear si falla (CP:4174-4191).
11. `provider.reset()`, limpia selección, media y comentarios; cierra el modo video (CP:4194-4214).
12. Sube la media en segundo plano por trabajo (`MediaUploadService.uploadWorkoutMediaInBackground`) (CP:4222-4232).
13. Toast `workoutSavedSuccessfully` = «Entrenamiento guardado exitosamente» o «N entrenamientos guardados exitosamente»; 500 ms; navega a `/loading` (1.500 ms) → `/chronometer` nuevo (CP:4242-4266).
14. `finally` apaga `_isSavingWorkout` y `_isCustomLoader` siempre (CP:4278-4288).

### Audio del cronómetro (preferencias)

- `isPaddock`: suena `paddock.wav` al iniciar (PRV:372-374).
- `isHorseRunning`: `horse_running.wav` 2 s después de iniciar y 1 s después de cada lapso si aún se pueden agregar (PRV:376-380, PRV:525-529).
- Cada lapso: `beep-3.wav` siempre (PRV:489).
- `isFirstCall` se carga pero **no se usa** en el cronómetro (PRV:226; grep).
- Otras preferencias que lee el cronómetro: `workoutColor`, `lapFontColor`, `totalFontColor`, `partialFontColor`, `speedFontColor`, `workoutSurface`, `unassignedHorseColor`, `isSaveOnStop`, `useVolumeButtons` (por defecto `true`) (PRV:206-235, CP:1039).

### Dibujo de la pista (`ClockPainter`)

- Óvalo con superficie exterior del color de la superficie (36 px), interior verde, separador blanco, gates A y B con 3 rayas blancas e ícono `gatehorse` (blanco en Turf, negro en otras) (`clockpainter.dart:148-318`).
- Postes verdes y uno rojo; con `startIn == -3` se intercambian (`:277-293`).
- El trazo del recorrido usa `workoutColor`, 3 px, y avanza un segmento por lapso según `laps + startIn` (`:389-523`).
- El caballo: GIF animado de su color (Black, Chestnut, Brown/Dark Brown, Grey/Roan, White, Unassigned) mientras corre; ícono estático del color al estar quieto (`timerclock.dart:87-132`, `clockpainter.dart:430-441`).
- `shouldRepaint` siempre `true` (`:593-595`). El refresco continuo depende de que el `ImageStreamListener` del GIF llama `setState` en cada cuadro (inferido de `timerclock.dart:111-131`; no hay `Ticker` ni `Timer` en el cronómetro). **NO VERIFICADO EN EJECUCIÓN.**
- La pista mide 220 px de alto y `min(85 % del ancho, 350)` en vertical; 350 en horizontal (`app_utilities.dart:915-920`).

### Botones de volumen

- Paquetes: `volume_listener ^0.1.0` y `flutter_volume_controller ^1.3.4` (`pubspec.yaml:89-90`).
- Android: `MainActivity` extiende `FlutterFragmentActivity` (para `local_auth`) y sobreescribe `onKeyDown` para mandar `"up"`/`"down"` al `eventSink` del plugin; devuelve `super`, así que el volumen del sistema también cambia (`MainActivity.kt:7-26`). iOS: nada en `AppDelegate.swift`.
- Al iniciar: si se graba o `useVolumeButtons` es falso, no se inicia; fija el volumen al **50 %** con una ventana de 500 ms que ignora eventos (`_isRestoringVolume`), y agrega el listener sin `setState` (CP:612-676).
- Tras cada pulsación válida, vuelve a 50 % con otra ventana de 500 ms (CP:239-265).
- Filtros en orden: `mounted`, ruta visible (`ModalRoute.isCurrent`), `_isVolumeListenerActive`, ventana de restauración, preferencia/video/grabación (CP:186-217).
- Keepalive cada 60 s con `getVolume()`; si falla, o si van 5 min sin eventos, reinicia el listener (quita, 300 ms, vuelve a iniciar) (CP:279-370). Al volver a primer plano también reinicia, salvo si se graba (CP:378-396).
- Al grabar video se quita el listener (choque con ReplayKit) y se repone 500 ms después de detener (CP:3631-3643, CP:3702-3714).
- `dispose`: quita siempre el listener y resta el contador (CP:543-565). El contador `_activeWidgetCount` ya no decide nada (comentario en CP:552-553).

### Video (grabación de pantalla)

- Es grabación **de pantalla** con `ed_screen_recorder` 0.0.13 local (`packages/ed_screen_recorder`), que captura la vista de cámara con la pista, los parciales y el logo encima (CAM:241-319).
- Nombre `uuid_epochms`; ruta prevista `.mp4` (Android) o `.mov` (iOS) que se agrega a la lista **al iniciar** (CAM:268-282). Resolución = tamaño lógico de la pantalla; 30 fps, 3 Mbps (plugin, valores por defecto).
- Detener: devuelve la ruta al instante y procesa en segundo plano: 2 s + (Android: `stopRecord` sin esperar + 8 s; iOS: `stopRecord`) + 3 s (CAM:323-367, 370-552).
- Android busca el archivo: `.mp4` exacto, sin extensión, o **el `.mp4` más reciente del directorio** (CAM:404-458). El plugin agrega un sufijo de fecha (`addTimeCode` por defecto `true`), así que lo normal es caer en la tercera opción (`EdScreenRecorderPlugin.java:386-393`, `ed_screen_recorder_plugin.dart:20`).
- Guarda en la galería con `ImageGallerySaver.saveFile` y copia a documentos con nombre nuevo `uuid_timestamp.mp4`; reemplaza la ruta prevista en la lista (CAM:509-537, `camera_repository.dart:43-59`).
- iOS: el plugin además guarda el video en Fotos con `PHAssetChangeRequest` al terminar (`SwiftEdScreenRecorderPlugin.swift:257-262`).
- Android: cada grabación abre el diálogo del sistema de MediaProjection (`EdScreenRecorderPlugin.java:340-353`); el servicio corre en primer plano con tipo `mediaProjection` (`AndroidManifest.xml` del plugin).
- Al tocar la pantalla en modo video para iniciar, la grabación arranca sola (CP:2014-2018, 2054-2058).

### Sesión multi-caballo

- Selección múltiple; `sessionId` UUID solo si hay más de un caballo en modo CREATE (CP:4100).
- Al abrir un programado con `sessionId`, preselecciona los caballos de todos los trabajos de esa sesión (`LocalDatabase().getWorkoutsBySessionId`), ignorando los vacíos y los que el usuario no puede entrenar; el color es el del primero (CP:910-961).
- La media se comparte por referencia entre los N trabajos y se sube por cada trabajo (CP:4135, CP:4222-4231).

---

## Comportamiento sin red / con la cola de sincronización

| Situación | Qué pasa | Fuente |
|---|---|---|
| Cronometrar y guardar | Funciona: se escribe en SQLite primero; `syncWorkout` falla sin bloquear y queda para el reintento en segundo plano | CP:4084-4087, CP:4151-4154, CP:4174-4191 |
| Media | Se guarda con ruta local y `syncStatus: 0`; la subida en segundo plano reintenta después | CP:3887-3955, CP:4222-4232 |
| Clima | Sin red, la llamada falla en 10 s y queda «Clima no capturado». **No se reintenta** ni se completa después | PRV:361-363, `weather_service.dart:204-229` |
| Carga de caballos | Lee la base local (`HorseRepository.getHorses`), funciona sin red | CP:831-834 |
| Verificación de versión | Falla en silencio | CP:806-809 |
| GO LIVE | Bloqueado si la interfaz no tiene red. Si hay interfaz pero no internet: `isHorseShared` devuelve `false` y pide **compartir el caballo** (mensaje engañoso) | CP:2835-2844, `horse_repository.dart:1186-1213` |
| GO LIVE crea trabajo vacío | Se inserta en SQLite y se encola aunque luego falle `startStream` | CP:2962-3002 |
| Stream activo y se va la red | Lapsos y actualizaciones fallan en silencio (`false`); el lapso local sí se guarda. `addLap` **espera** la respuesta HTTP antes del auto-stop por tope | PRV:535-552, PRV:787-811 |
| Cerrar stream sin red | Limpia el estado local aunque el servidor no se entere | PRV:773-783 |
| Visor | 30 s con datos en memoria; luego error | `workout_stream_repository.dart:42-57` |

---

## Deuda y defectos visibles en el código (con fuente)

| # | Defecto | Efecto | Fuente |
|---|---|---|---|
| D1 | **Tocar tras detener con autoSave OFF reanuda el cronómetro.** El toque en la zona de parciales llama `start()` si `!isRunning`; `start()` reanuda el `Stopwatch` (no lo reinicia), borra `_workoutTimeList` pero conserva `savedTimeList` | Se pierden de la vista los lapsos ya tomados; los nuevos siguen la numeración vieja; al guardar solo van los nuevos, con un total acumulado. Un toque accidental antes de deslizar ABAJO basta | CP:1528-1539, PRV:354-386 |
| D2 | **Transmitir con varios caballos guarda uno solo.** GO LIVE crea `_scheduledWorkout`, y el guardado entra en modo UPDATE con el primer caballo; los demás se descartan sin aviso al guardar | Pérdida silenciosa de trabajos | CP:2962-2968, CP:4033-4096 |
| D3 | **Sesión programada multi-caballo: solo se ejecuta un trabajo.** En modo UPDATE solo se actualiza el trabajo abierto desde el calendario; los otros de la sesión siguen como programados y los caballos extra elegidos se ignoran | Trabajos que no quedan ejecutados | CP:4033-4096 |
| D4 | **El interruptor «privado» de comentarios no se guarda.** `isVisibleComments` del trabajo = texto no vacío, sin mirar `provider.isCommentsVisible` | Comentarios «privados» quedan visibles | CP:4072, CP:4139, CP:2573-2576 |
| D5 | **Tipo de trabajo fijo `Breezing`** y `trackCondition: good`; además pisa el tipo, superficie y distancia del programado | No hay forma de elegir tipo en el cronómetro | CP:4063-4066, CP:4130-4133 |
| D6 | **Videos nunca cuentan en la insignia ni se mandan al iniciar el stream**: la lista `_recordedVideoPaths` de la página nunca se llena (los videos viven en `CameraProvider`) | Insignia incompleta; GO LIVE tras grabar no manda video | CP:149, CP:3078, CP:3268-3284 |
| D7 | Pantalla completa, ARRIBA con autoSave ON **sin trabajo iniciado**: abre la confirmación de distancia con 0 lapsos y luego falla con «No hay datos…» | Diálogo absurdo | CP:2066-2098, CP:3725-3744 |
| D8 | Volumen ABAJO no activa `_isSavingWorkout` ni la capa de guardado; con autoSave OFF un 3.er ABAJO durante el guardado vuelve a llamar `_saveWorkout` (el contador se pone en 0 después del `await`) | Riesgo de duplicado (inferido; **NO VERIFICADO EN EJECUCIÓN**) | CP:725-769 |
| D9 | Android: si el archivo no se encuentra por nombre, toma **el `.mp4` más reciente del directorio**, que puede ser de un trabajo anterior | Video equivocado | CAM:428-444 |
| D10 | iOS: el video se guarda **dos veces** en Fotos (plugin + `ImageGallerySaver`) | Duplicado en la galería (inferido; **NO VERIFICADO EN EJECUCIÓN**) | `SwiftEdScreenRecorderPlugin.swift:257-262`, CAM:511-515 |
| D11 | Autoguardado al tope y `stopWithLap` con autoSave OFF: si el lapso final completa el tope, guarda sin el deslizamiento ABAJO | Cambio de comportamiento inesperado | CP:477-508, PRV:407-425 |
| D12 | Dos fuentes de autoSave: deslizamientos leen el almacenamiento; volumen usa la copia del provider. Si cambia con un trabajo iniciado (no recarga), divergen | Gestos y volumen no coinciden | CP:1273, CP:743, CP:2686-2700 |
| D13 | `_buildIndicatorsBar` hace `FutureBuilder` sobre el almacenamiento en cada build (decenas por segundo) | Rendimiento | CP:2218-2221 |
| D14 | Pantalla completa: el botón transmitir no se bloquea con el trabajo iniciado (modo normal sí) | Reglas distintas por modo | PREV:433, CP:1847 |
| D15 | Zoom: los niveles 1-3 se ofrecen aunque `maxZoom` sea menor (p. ej. 2x) | Niveles que el equipo no cumple (se recortan en `setZoomLevel`) | `chronometer_zoom_control.dart:46-49`, CAM:575-576 |
| D16 | Insignia LIVE: el «pulso» corre una sola vez (`onEnd` vacío) | Animación que no anima | PREV:163-174 |
| D17 | Textos fijos sin l10n: todo GO LIVE en inglés; «Foto capturada», «Grabación iniciada», «Error al iniciar grabación», «Error al capturar foto», «Error al inicializar cámara: …» en español; «Comments saved successfully»; «LIVE»; «Gate A/B», «Finish», «+200mts» en la pista | Idioma mezclado | CP:2801-3046, CP:3532, 3592, 3624, 3655, 3659, 2584; PREV:204; `clockpainter.dart:306-383` |
| D18 | Esperas con `CircularProgressIndicator` y shimmer (`CmpWaitingShimmer`) | Contra la regla `AppSpinner` | CP:1595, 1657, 1841, 1917; `timerclock.dart:210` |
| D19 | Verificación de versión en cada entrada (y tras cada guardado) | Llamadas a tiendas repetidas | CP:421 |
| D20 | Clima con unidades mezcladas: °F y km/h | Confuso | `chronometer_weather_info.dart:147-159` |
| D21 | `isFirstCall` se carga y no se usa en el cronómetro | Preferencia sin efecto aquí | PRV:220, 226 |
| D22 | Código muerto: `ChronometerControls`, `CmpRecordingControls`, `WorkoutHorseSelector`, `VideoTimer`, `WorkoutStreamService` (SSE), `WorkoutTrackScreenshot`; en `CameraProvider`: `_recordedPhotoPaths`, `toggleVideoDisplay`, `clearMediaLists`, `updateOrientation` | Ruido | grep de usos; CAM:77, 96-104, 593-605 |
| D23 | Botones de 48×48 con solo ícono; ícono de caballo `CmpHorseIcon`; pie sin texto | Contra las reglas de diseño 2.5 | CP:1746-1747, 3203-3464 |
| D24 | Bandera `_isSavingWorkout` vs `_isCustomLoader`: tres caminos de guardado con capas distintas (normal, logo, ninguna por volumen) | Experiencia distinta según el gesto | CP:1296-1299, 2084-2087, 725-769 |
| D25 | `addLap` espera el POST del stream antes de detener por tope; `start()` espera el audio paddock antes de limpiar la lista | Retardos visibles con red lenta | PRV:535-552, PRV:372-383 |
| D26 | Volumen en Android: `onKeyDown` devuelve `super`, el sistema cambia el volumen y una pulsación sostenida repite eventos; la app lo compensa restaurando a 50 % | Frágil | `MainActivity.kt:19-26` |
| D27 | `chronometer_page.dart` mezcla UI, volumen, cámara, stream, guardado y sync en 4.291 líneas | Mantenimiento | CP completo |
| D28 | El visor no mantiene la pantalla encendida | Se apaga durante la transmisión | `chronometer_stream_page.dart` (sin wakelock) |
| D29 | GO LIVE deja un trabajo sin lapsos en SQLite (y en la cola) si el usuario sale sin guardar | Basura en la base | CP:2962-3002 |

---

## Discrepancias doc vs código

| Doc dice | Código dice | Fuente |
|---|---|---|
| «Un toque en la pista arranca el cronómetro (y el video si está en pantalla completa)» (`lote_02.md:71`) | Antes de iniciar, el toque en la pista **solo mueve el punto de salida**, en ambos modos. Arranca el toque en la zona de parciales (normal) o en el resto de la pantalla / parciales (video) | CP:1480-1486, CP:2026-2030, CP:1997-2019 |
| «En pantalla completa de video: swipe UP también detiene la grabación» (`lote_01.md:117`) | Solo con autoSave ON. Con autoSave OFF, ARRIBA solo detiene el cronómetro y el video sigue | CP:2066-2107 |
| «Swipe UP detiene el cronómetro y la grabación sigue» en pantalla completa (`lote_10.md:91`) | Solo con autoSave OFF | CP:2071-2106 |
| «Volumen DOWN detiene» (`lote_04.md:126`) | Con autoSave ON también guarda; con OFF el 2.º ABAJO guarda | CP:743-768 |
| «Máximo 8 laps por workout» (`lote_07.md:128`, `lote_10.md:120`, `lote_08.md:98`) | 8 solo con salida en `startIn <= 0`; con salida positiva el tope es `8 − startIn` (de 7 a 3) | PRV:282-287 |
| «El caballo arranca en startPoint (0-7)» (`lote_09.md:86`) | El rango es −3…5 | PRV:290-314 |
| «Furlong = 1/8 de milla = 201,168 m» (`lote_04.md:159`) | El cálculo usa 200 m | `app_constants.dart:115` |
| «`stopVideoRecording()` bloquea unos 13 s» (`lote_02.md:79`) | Devuelve al instante; la espera (hasta 15 s) está en `_saveWorkout` | CAM:323-354, CP:3864-3879 |
| Zoom «de 1x a 6x» / «1.5x … 6x» en las imágenes (`lote_10.md:40-41`) | Tope 5x | CAM:146, `chronometer_zoom_control.dart:46-49` |
| «El botón del stream siempre está visible y queda deshabilitado mientras se graba video» (`lote_09.md:77`) | Cierto en pantalla completa; en modo normal se deshabilita al iniciar el trabajo | PREV:433, CP:1847 |
| «Distancias `'01 Furlongs'`…`'08 Furlongs'`» (`lote_01.md:152`) | El cronómetro produce `01`-`06 Furlongs`, `02 Furlongs Plus`, `Gate A`, `Gate B` | `app_utilities.dart:996-1010` |
| «Los videos se leen solo de `_cameraProvider.recordedVideoPaths`» (`lote_02.md:79`) | Cierto en el guardado; en GO LIVE se lee la lista vacía de la página | CP:3884, CP:3078 |
| «Gesto DOWN con autoSave OFF → shows save confirmation» (planes del 21-nov, `lote_10.md:243`) | No hay confirmación: guarda directo (salvo el diálogo de distancia si faltan lapsos) | CP:1427-1446 |
| `lote_07.md:142` cita `chronometer_page.dart:3904` para `sessionId` | La línea actual es 4073 (deriva de números de línea) | CP:4073 |

---

## Propuesta para la 2.5 por elemento (decide Luis)

| Elemento | Propuesta | Cómo / por qué |
|---|---|---|
| Toque = iniciar / agregar lapso | **Conservar** | Corregir D1: tras detener, el toque no reanuda nunca |
| Toque en la pista antes de iniciar = punto de salida | **Conservar** | Y mostrar la distancia elegida en texto grande (usuarios mayores) |
| Deslizar ARRIBA / ABAJO y autoSave | **Mejorar** | Un solo servicio de «acciones del trabajo» (iniciar, lapso, detener, guardar) que usen toque, deslizar, volumen y tope; misma semántica en modo normal y video; una sola fuente de `isSaveOnStop` |
| Volumen ARRIBA/ABAJO | **Conservar** la especificación del 20-nov | **Mejorar**: servicio de entrada de hardware fuera del widget (ya propuesto en `lote_10.md:221`) |
| Tope de lapsos y autoguardado obligatorio | **Conservar** | Hacer explícito el tope `8 − startIn` en pantalla; evitar D11 |
| Confirmación de distancia | **Conservar** | Hoja modal en vez de `AlertDialog`; no mostrar con 0 lapsos (D7) |
| Fórmulas (200 m, mph, `HH:MM:SS.CC`) | **Conservar** | Guardar además milisegundos enteros (propuesta `lote_09.md:244`); decidir 200 vs 201,168 m |
| Reloj con quintos de segundo | **Conservar** | Es el uso hípico; revisar «0/0» y «5/5» |
| Pista dibujada | **Conservar** | Zona intocable según Luis (`lote_11_CLAUDE.md:15`); textos de la pista a l10n |
| Selector multi-caballo (máx. 6) | **Conservar** | En hoja modal; corregir D2 y D3 |
| Crear caballo desde el selector | **Conservar** | — |
| Color del trabajo y superficie | **Conservar** | Superficie como catálogo; aclarar si el color es preferencia global o del trabajo |
| Tipo de trabajo | **Mejorar** | Hoy fijo `Breezing` (D5); agregar selector o heredar del programado |
| Clima automático al iniciar | **Conservar** | Reintentar al volver la red; unidades coherentes (D20); key detrás del API propio |
| Comentarios con visibilidad | **Conservar** | Corregir D4 |
| Audio, foto y video | **Conservar** | Corregir D6, D9, D10 |
| Grabación de pantalla con `ed_screen_recorder` | **Mejorar** o **proponer retirar** | Paquete sin mantenimiento (oct-2023) y con 13 s de esperas fijas; evaluar alternativa. Decide Luis |
| Zoom | **Conservar** | Niveles según el equipo (D15); no tapar el área segura (`lote_10.md:41`) |
| GO LIVE y visor | **Conservar** | Textos a l10n; wakelock en el visor (D28); no crear trabajo vacío antes de tener éxito (D29) |
| Verificación de versión obligatoria | **Conservar** | Una vez por arranque, no por entrada al cronómetro (D19); patrón `UpdateRequiredDialog` de eAuction |
| Wakelock en el cronómetro | **Conservar** | — |
| Pie con 5 herramientas | **Mejorar** | Botones 38×38 con ícono y texto (regla 2.5) |
| Capa de guardado | **Mejorar** | Una sola, con `AppSpinner` |
| Código muerto (D22) | **Proponer retirar** | No tiene uso |
| `isFirstCall` en el cronómetro | **Preguntar** | No tiene efecto aquí (D21) |

---

## Preguntas abiertas para Luis

1. **Toque tras detener (D1):** con autoSave OFF y el cronómetro detenido, ¿un toque debe no hacer nada, o pedir confirmación para reanudar?
2. **Semántica única de gestos:** ¿quiere que ARRIBA en pantalla completa con autoSave OFF también detenga el video, como en algunos documentos, o que siga grabando como hoy?
3. **Multi-caballo y transmisión (D2):** ¿transmitir con varios caballos debe guardar un trabajo por caballo (y transmitir solo uno), o se prohíbe elegir varios al transmitir?
4. **Sesión programada (D3):** al ejecutar un trabajo programado de una sesión, ¿se ejecutan todos los de la sesión a la vez?
5. **Tipo de trabajo (D5):** ¿se agrega un selector en el cronómetro, se hereda del programado, o se queda «Breezing»?
6. **Distancia por lapso:** ¿200 m (hoy) o 201,168 m (furlong real)? Afecta velocidades históricas.
7. **Tope de lapsos:** ¿se mantiene `8 − startIn`, o se pasa a «llegar a la meta» como regla explícita en pantalla?
8. **Grabación de pantalla:** ¿se conserva `ed_screen_recorder` o se evalúa grabar con la cámara y dibujar la pista encima al exportar?
9. **Clima:** ¿°F o °C, mph o km/h? ¿Se reintenta el clima si no se capturó al iniciar?
10. **Color del trabajo:** ¿es preferencia del usuario (como hoy, se guarda global) o propio de cada trabajo?
11. **Visibilidad de comentarios (D4):** ¿por defecto privados o visibles?
12. **`isFirstCall`:** ¿qué debía hacer en el cronómetro? Hoy no hace nada.
