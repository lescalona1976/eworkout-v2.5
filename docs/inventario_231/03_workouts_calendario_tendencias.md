# Inventario 2.3.1 — Trabajos guardados, calendario y tendencias

Fecha: 7-Dic-2026 (16:21 hora de Costa Rica). Código fuente: `../../v2.0/eworkout/lib/` (2.3.1, build 152), solo lectura.
Rutas relativas a `lib/`. **El código manda**; lo que viene solo de documentos va marcado NO VERIFICADO EN CÓDIGO.
Fuera de esta área: el cronómetro y la transmisión en vivo (se citan solo los puntos donde tocan esta área).

## Archivos de código leídos completos (16 de 16 del área)

| Archivo | Líneas |
|---|---|
| `src/features/workouts/workout_carousel_page.dart` | 3220 |
| `src/features/workouts/workout_carousel_provider.dart` | 427 |
| `src/features/workouts/data/workout_repository.dart` | 1092 |
| `src/features/workouts/widgets/workout_galleryview.dart` | 949 |
| `src/features/workouts/widgets/workout_dialogshare.dart` | 781 |
| `src/features/workouts/widgets/workout_horseselector.dart` | 306 |
| `src/features/workouts/widgets/workout_track_screenshot.dart` | 217 |
| `src/components/cmp_audiorecorder.dart` | 329 |
| `src/components/cmp_audioplayer.dart` | 832 |
| `src/features/calendar/calendar_page.dart` | 1043 |
| `src/features/calendar/calendar_provider.dart` | 213 |
| `src/features/calendar/data/calendar_repository.dart` | 325 |
| `src/features/calendar/widgets/calendar_addevent.dart` | 1079 |
| `src/features/trends/trends_page.dart` | 1018 |
| `src/features/trends/trends_provider.dart` | 297 |
| `src/features/trends/data/trends_repository.dart` | 832 |

**Leídos solo por tramos** (para reglas que cruzan de área): `chronometer_page.dart` 405-461, 856-990, 1205-1222,
3822-3828, 4000-4260; `core/utils/app_utilities.dart` 930-1010 (`getStartIn`, `getWorkoutDistance`, colores);
`core/constants/app_constants.dart` 485-530 (`AppDropdownOptions`); `stopwatch/clockpainter.dart` 280-335, 440-500;
`routes.dart` 63-115; `main.dart` 650-705; `services/sync_service.dart` 360-420 y 1214-1253;
`models/mdl_workout.dart` (getters de media, `hasActualDistance`, `hasSession`); `models/mdl_workoutdetails.dart` 265-273;
`l10n/intl_es.arb` (claves citadas). **Solo buscado con grep:** usos de `toggleFavorite`, `rating`, `showWorkout`,
`captureMode`, `WorkoutHorseSelector`, `WorkoutTrackScreenshot`, rutas a `/workoutcarousel`.

Fuentes de documentación consultadas: `lectura_231/lote_01.md` (calendario, compartir, cámara), `lote_05.md` (campo
`media`), `lote_06.md` (notificaciones locales, workouts programados), `lote_08.md` (workouts, selector de caballo,
web de compartir), `lote_09.md` (Trends, reglas de laps), `lote_10.md` (media, compartir, captura de pista).

---

## Pantallas y flujos

### 0. «Lista de workouts»: no existe como pantalla

- La lista de la v1 (`/workoutlist`) está **comentada**; la reemplaza el carrusel (`routes.dart:91-93`).
- La lista por caballo es `HorseWorkoutsPage` (área de caballos); aquí solo se cita como destino y origen.

### 1. Carrusel de workouts — `/workoutcarousel` (`WorkoutCarouselPage`)

**Cómo se llega** (ruta con argumentos `horseFilter`, `initialWorkout`, `startAtLast`, `captureMode`, `routes.dart:95-111`):

- Barra inferior, botón 0 (`components/cmp_bottomnavigationbart.dart:44`) y menú lateral (`components/cmp_drawer.dart:214`).
- Botón de doble chevrón del cronómetro (`chronometer_page.dart:1211-1215`).
- Calendario: tocar un workout ejecutado (`calendar_page.dart:190-195`) y compartir en modo captura (`:253-260`).
- `HorseWorkoutsPage` (`horses/horseworkouts_page.dart:120, 160`), transmisión (`chronometer_stream_page.dart:104, 150`),
  centro de notificaciones (`notifications_page.dart:324, 370`), push y deep link (`main.dart:541, 612, 620, 696, 1195`).
- Hoja de «Sesión compartida» del propio carrusel (`workout_carousel_page.dart:1270-1274`).

**Qué muestra:** un `PageView` horizontal con un workout por página, ordenados del más reciente al más viejo
(`workout_repository.dart:739`). Cada página tiene una cabecera con el caballo y tres pestañas: **Pista**, **Info** y **Media**.

**Qué workouts entran** (`workout_repository.dart:663-770`):

- `status = 1`, `isCalendar = 0` y **al menos un lap** (`INNER JOIN workouttime_local`).
- Permiso por una de tres vías:
  - `createdBy = yo`;
  - fila en `userhorseworkout_local` (sin filtrar por `idUser` en el JOIN);
  - `userhorse_local` mío con `accessType NOT IN ('Blocked','Suspended')`.

#### 1.1 Barra superior

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Título «Workouts» (`S.workouts`), logo, cajón, campana de notificaciones | Siempre. Sin foto de perfil: en su lugar va el doble chevrón | `workout_carousel_page.dart:513-526` |
| Botón doble chevrón (`ArrowRightDouble`) | Abre `/chronometer` | `:528-552` |
| Altura 160 o 120 | 160 si `canViewActionButtons`, si no 120 | `:512, 523-524` |
| Píldoras de superficie: Todos · Dirt · Turf · Artificial | `applyFilter(surface:)`. Recarga la lista. «Dirt/Turf/Artificial» van en inglés fijo, sin l10n | `:624-646`; `workout_carousel_provider.dart:306-316` |
| Píldoras de distancia: «Short (1-3F)», «Medium (4-6F)», «Long (7-10F)» | Short = 01–03, Medium = 04–06, Long = 07–10 **más Gate A y Gate B**. Textos en inglés fijo | `:657-673`; `workout_repository.dart:691-709` |
| **Regla oculta:** tocar una distancia borra el filtro de superficie | `applyFilter(distance:)` pasa `surface` nulo, y al revés también | `workout_carousel_provider.dart:311-313` |
| Botón de basurero rojo «Limpiar filtros» (`clearFilters`) | Solo si `hasActiveFilters`. No toca el filtro por caballo | `:676-687`; provider `:319-325` |
| Filtro por días (`_filterDays`) | Existe en el provider; **no tiene botón** en la UI | provider `:45, 309-313` |
| Mientras carga | Dos shimmers en la barra | `:582-583, 601-612` |
| Fila de acciones: Ayuda, Compartir, Eliminar (40×40, con contorno) | Solo si `canViewActionButtons` y hay workout actual | `:592-595, 693-749` |
| Ayuda | `HelpPage(currentHelp: 7)` | `:705-720` |
| Compartir | Ver §1.6 | `:725-733, 782-889` |
| Eliminar (rojo) | Ver §1.7 | `:738-746, 892-930` |

#### 1.2 Cuerpo y estados

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cargando | Shimmer de tres bloques (`CmpWaitingShimmer`) | `:558-559, 1097-1119` |
| Vacío | `CmpDataNoAvailable`, `noWorkoutsAvailable` = «No hay entrenamientos disponibles» y `startByCreating` = «Comienza creando un nuevo entrenamiento» | `:560-561, 1121-1128` |
| Error | `errorMessage` se guarda pero **no se muestra**: sin usuario se ve el estado vacío | provider `:153-155` |
| Gesto: swipe horizontal | Cambia de workout (`goToWorkout`) | `:940-945` |
| Al abrir (modo normal) | `SyncService().syncNow()` sin bloquear y luego carga los caballos. **No recarga los workouts tras el sync** | `:148-174, 181-193` |
| Posición inicial | Si viene `initialWorkout`, se busca su índice (si no está, página 0). Con `startAtLast`, el más viejo. Si no, el más reciente | provider `:117-143` |
| Shimmer por página | Mientras `getHorseForWorkout` resuelve | `:948-953` |
| Caballo compartido que no está en la base local | `GET /api/horse/:id/basic`; se agrega «Nombre (Shared)» **solo a la lista del selector**, en memoria y con caché | `:347-389, 957-960` |

#### 1.3 Pie: navegación

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Flecha izquierda | Va al workout **más viejo** (página + 1). Gris si ya está en el último | `:995, 1006-1034` |
| Contador «N of M» | Texto con «of» en inglés fijo | `:1037-1053` |
| Flecha derecha | Va al **más reciente** (página − 1). En el más reciente se vuelve doble chevrón y abre `/chronometer` | `:996, 1057-1086` |
| Pie oculto | Si la lista está vacía | `:564-566` |

#### 1.4 Cabecera de cada workout

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| **Workout con caballo** (`idHorse` no vacío) | Campo de solo lectura con la cabeza de caballo, `horse?.name ?? «No Asignado»` y chevrón | `:1547-1574` |
| Tocar el caballo | Lleva a `HorseWorkoutsPage` si hay fila en `userhorse_local` y no está Blocked/Suspended | `:1957-2063` |
| Sin permiso para abrir el caballo | Toast `noPermissionToTrain` = «No tienes permiso para entrenar este caballo» (texto que no corresponde a la acción) | `:1988-1996, 2004-2013` |
| **Workout sin caballo** | `CmpDropDownSearch` con búsqueda, «No Asignado» primero y la lista de caballos del usuario (página de 100, **sin filtrar por `canTrain`**) | `:1578-1675, 291-339` |
| Elegir caballo | Guarda al instante: `updateWorkout` va a local y a la cola. Toast «Caballo: X»; si falla, `failedToUpdateHorseAssignment` | `:1601-1667` |
| «+» crear caballo desde el selector | Valida el nombre (`horseNameRequired`) y crea el caballo en TitleCase (Unassigned/Thoroughbred). Se asigna al workout y avisa `horseCreatedSuccessfully` | `:391-500, 1668-1674` |
| Selector habilitado | `canEditHorse`: siempre `true` sin caballo. No depende de `canViewActionButtons` | `:1325-1350, 1584` |
| Una vez asignado | El caballo queda de solo lectura: no hay forma de reasignarlo ni de volver a «No Asignado» | `:1547` |
| Mientras cargan los caballos | Shimmer de 56 | `:1545-1546` |
| Línea de datos con scroll horizontal | Fecha «MMM dd, yyyy • HH:mm» (siempre); género con ícono macho/hembra; color; raza (solo si no es Thoroughbred); edad «N yrs» (año actual − año de `dob`); clima con ícono y °F | `:1679-1843, 1928-1953` |
| Insignia «Sesión Compartida» (`sharedSession`) | Si `sessionId` no está vacío. Al tocar abre la hoja de §1.4.1 | `:1705-1731` |

##### 1.4.1 Hoja «Sesión Compartida (n)»

- Lista los workouts con el mismo `sessionId`. Solo entran los que son sin caballo o los de caballos que tengo sin
  bloqueo (`:1132-1170`).
- El actual va resaltado con check. Tocar otro anima el `PageView` si está en la lista; si no, hace `pushReplacementNamed`
  al carrusel con ese workout (`:1211-1278`).
- El subtítulo muestra la hora y `workoutTime` (`:1239-1241`).

#### 1.5 Pestañas

**Indicador de la pestaña Media:** un círculo con la cantidad de media, solo si `hasMedia`. Cambia de color si la
pestaña está activa (`workout_carousel_page.dart:1465, 1500-1526`).

**Pestaña Pista** (`_TrackVisualization` y `_WorkoutLapTimesList`, `:1895-1917, 2772-3061`):

| Elemento | Regla | Fuente |
|---|---|---|
| Dibujo de la pista `TimerClock` (alto 220, solo lectura) | Distancia por defecto «05 Furlongs» y superficie por defecto Dirt | `:2847, 2853, 2912-2927` |
| Color del caballo | `horse.color`. Sin caballo, la preferencia `unassignedHorseColor` (por defecto «Grey / Roan») | `:2791, 2801-2814, 2851` |
| Color del trazo | `customColor` del workout | `:2900` |
| Punto de salida | `getStartIn(distance)` → `[startIn, totalLaps]` | `:2856-2858` |
| Laps dibujados con distancia real confirmada | `laps = actualDistanceFurlongs` y `startIn += totalLaps − laps`: se cuenta hacia atrás desde la meta | `:2864-2869` |
| Laps dibujados sin distancia confirmada | El mayor entre los laps reales y `totalLaps` | `:2870-2872` |
| Tiempo para mover el caballo | `workoutTimeFormatted`. Si está vacío o en cero, el `total` del último lap (caso de workouts compartidos) | `:2877-2895` |
| Captura | Si recibió `screenshotController`, que solo se pasa a la página activa para no duplicar la GlobalKey | `:962-975, 2933-2938` |
| Tabla de laps `ChronometerLaps` | Alto 240 con scroll y columna Lap. Ordenada por `lap DESC` (texto). Usa los colores de usuario `lapFontColor`, `partialFontColor`, `totalFontColor` y `speedFontColor` (por defecto negro `4278190080`) | `:2978-3038` |

**Pestaña Info** (`_WorkoutInfoForm`, `:2070-2770`). Se edita solo si `canEdit = canViewActionButtons`
(`:1919-1925`); si no, todo queda deshabilitado.

| Campo / elemento | Regla | Fuente |
|---|---|---|
| «Información General» (`generalInformation`) | | `:2329-2334` |
| Tipo de workout | Combo con Gallop, Handily, Breezing y Work (**no hay «Breeze»**), más el valor actual si es otro | `:2121, 2139-2141, 2338-2355`; `app_constants.dart:491` |
| Distancia | 01–10 Furlongs, Gate A y Gate B. **Si hay `actualDistanceFurlongs`, muestra esa** («04 Furlongs») y no la de salida | `:2122, 2131-2134, 2360-2377`; `app_constants.dart:523` |
| Superficie | Artificial, Dirt y Turf | `:2123, 2382-2399` |
| Condición de pista | Las 6 del enum (Fast…Frozen), con la primera letra en mayúscula | `:2404-2426` |
| Hipódromo, Entrenador, Jinete | `TextFormField` con `TitleCaseTextFormatter`, bajo el título «Equipo» (`team`) | `:2431-2474` |
| **Comentarios** | Solo si `_canViewComments` (ver Reglas). Hint `addYourObservations` = «Agrega tus observaciones...»; de 2 a 4 líneas; **TitleCase forzado** | `:2479-2500, 2159-2223` |
| Interruptor de visibilidad de comentarios | **No existe en el carrusel.** `isVisibleComments` solo lo fija el cronómetro | `chronometer_page.dart` (UPDATE `isVisibleComments: comments no vacío ? 1 : 0`) |
| Tarjeta del clima (solo lectura) | Si hay `weatherData`. Condición, hora de registro, temperatura (°F y °C), humedad, viento (mph, rumbo y km/h), visibilidad, presión y aptitud con color e ícono. Las etiquetas «Temperature/Humidity/Wind/Visibility/Pressure» van en inglés fijo | `:2503-2647, 2715-2769, 3150-3220` |
| Botón «Guardar Cambios» (`saveChanges`) | Si `canEdit`. Se habilita solo con cambios; gris si no los hay; spinner mientras guarda | `:2651-2684` |
| Botón «Cancelar» (contorno rojo, ícono deshacer) | Solo si hay cambios: deshace | `:2687-2705, 2292-2306` |
| Guardar | `copyWith` con TitleCase en textos → `updateWorkout` (local y cola) → actualiza la lista sin recargar. Toast `workoutUpdatedSuccessfully`; si falla, «Error: …» sin traducir | `:2244-2290` |

**Pestaña Media**: ver §2. Se le pasa `canManage = canViewActionButtons` (`:1438-1449`).

#### 1.6 Compartir desde el carrusel

1. Muestra un spinner modal. Pide el caballo y construye `HorseWithDetails` con `HorseDetails.empty()` (`:790-816`).
2. Captura el `TimerClock` **visible** (`pixelRatio 1.0`, 10 ms) y lo guarda en un `.png` temporal. Lo sube con
   `MediaUploadService.uploadMediaFile` y borra el temporal (`:818-860`).
3. Si la captura falla, comparte sin imagen (`:862-864`). Abre `WorkoutDialogShare` (§3) con `surfaceUrl` (`:866-881`).

#### 1.7 Eliminar desde el carrusel

- Pide confirmación con `CmpDialog.showConfirm`: `confirmDeleteWorkout` más la fecha como `DateTime` sin formato
  (`:897-903`).
- `deleteWorkout` hace borrado lógico (`status = 0`) y encola `DELETE` (`workout_repository.dart:251-288`).
- Después llama `provider.loadWorkouts()` **sin el filtro de caballo** (`:913`).
- Toast `workoutDeletedSuccessfully` o `errorDeletingWorkout` (`:915-929`).

#### 1.8 Modo captura (`captureMode: true`)

- Se usa desde el calendario y `HorseWorkoutsPage` para compartir.
- No hace sync; carga los caballos, espera 500 ms, captura la página activa, sube a S3 y hace `pop(s3Url)`
  (`:148-169, 230-289`).
- La ruta se empuja de forma normal (`routes.dart:102-110`), así que la página **sí se ve** un momento, aunque los
  comentarios del código digan «invisible».

---

### 2. Galería de media del workout (`WorkoutGalleryView`, pestaña Media)

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Encabezado | Ícono, `workoutMedia` = «Multimedia del Entrenamiento» y «N items» (inglés fijo) | `workout_galleryview.dart:594-624` |
| Botón «+» (Add media) | Solo si `canManage` | `:620` |
| Rejilla | 2 columnas en vertical y 4 en horizontal. Orden: más nueva primero (`uploadedAt`) | `:133-136, 659-676` |
| Vacío | Ícono y `noMediaYet` = «Sin multimedia aún»; botón `addMedia` si `canManage` | `:642-657` |
| Cargando | 4 shimmers | `:626-640` |
| **Sin filtro por `visibility`** | Une imágenes, videos y audios (`team` y `additional`) y los muestra a todo el que ve el workout | `:133` |
| Foto | Toque → `CmpPhotoView` a pantalla completa (archivo local si existe en la galería del teléfono; si no, la red) | `:720-732` |
| Video | Miniatura con botón de reproducir. Toque → diálogo a pantalla completa con `CmpVideoPlayer` (autoplay y botón cerrar) | `:733-786` |
| Audio | `CmpAudioPlayer.semiCompact`: barra, tiempos y play/pausa, sin ±10 s. Usa caché local si existe | `:787-802` |
| Etiqueta de tipo | «Photo», «Video», «Audio» o «File» (inglés fijo) | `:808-831` |
| Botón borrar (rojo) | Si `canManage`. Confirma con `deleteMultimediaFile` = «¿Está seguro de que desea eliminar este archivo multimedia de su galería?». Quita el elemento del arreglo `media` y hace `updateWorkout` (local y cola). **El archivo en S3 no se borra** | `:471-517, 703, 859-865` |
| Botón subir (nube) | Se ve si hay archivo local **y no hay red** (`!_isNetworkAvailable`) | `:691, 702, 867-873, 946-948` |
| Progreso de subida | Círculo con el avance | `:875-883` |
| Hoja «Agregar Multimedia» | Tomar foto, Elegir foto, Grabar video, Elegir video y Grabar audio | `:885-944` |
| Foto o video | `ImagePicker` → **subida obligatoria a S3** (`sendFileAPIServer`) → `Media` con `visibility public` y `syncStatus 1`; tipo forzado `image/jpeg` o `video/mp4` | `:223-338` |
| Error al subir | «Failed to upload photo/video. Please try again.» (inglés fijo) | `:269-276` |
| Grabar audio | Diálogo con `CmpAudioRecorder`; al detener se sube a S3 → `visibility additional`, tipo `audio/mp3` (el archivo es `.m4a`). Se borra el temporal y salen **dos** toasts de éxito | `:340-469` |
| Al cambiar media | Notifica al carrusel con `onMediaChanged` → `updateWorkoutInList` | `:315-317`; carrusel `:1445-1448` |

#### 2.1 Grabador de notas de voz (`CmpAudioRecorder`)

- Botón grande con pulso; el ícono cambia de micrófono a stop. Muestra «Grabando» y un contador mm:ss
  (`cmp_audiorecorder.dart:280-327`).
- Archivo `'{uuid}_{epochms}.m4a'` en Documents (`:135-137`), con `RecordConfig()` por defecto y sin tope de duración.
- Permiso de micrófono: si falta, intenta provocar la solicitud. Si no se concede, muestra el diálogo `permissionRequired`
  / `microphonePermissionRequired` (`:110-133, 187-210`).
- Si la grabación falla, diálogo `recordingError` (`:212-235`).
- Tiene un modo compacto para el pie del cronómetro (`:250-277`).
- El diálogo de la galería se puede cerrar tocando fuera (`barrierDismissible: true`) con la grabación en curso
  (`workout_galleryview.dart:344`).

#### 2.2 Reproductor (`CmpAudioPlayer`)

- Tres modos: compacto, semicompacto y pantalla completa (`cmp_audioplayer.dart:101-121`).
- Pantalla completa: velocidad de 0.5× a 2×, volumen, repetir (avisa `loopEnabled` / `loopDisabled`), descargar y
  compartir (`:662-793`).
- Reintenta una vez a los 2 s en errores de red (`:232-240`). El mensaje de error depende de si fue tiempo de espera,
  red o archivo (`:502-512`).
- Botones «anterior» y «siguiente»: el siguiente **no hace nada** (`:593-612`).

---

### 3. Diálogo «Compartir Entrenamiento» (`WorkoutDialogShare`)

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera | `shareWorkout`, «caballo - fecha» o `noHorseAssigned`, botón cerrar y chips de tiempo, distancia y tipo | `workout_dialogshare.dart:94-142` |
| Interruptor Información Básica | Encendido por defecto. «Incluye datos del caballo, tiempos, parciales y diagrama del entrenamiento» | `:47, 169` |
| Interruptor Nota de Voz (n) | Solo si hay audios | `:172-173` |
| Interruptor Foto (n) | Solo si hay imágenes | `:176-177` |
| Interruptor Videos (n) | Solo si hay videos | `:180-181` |
| Interruptor Más Información | «Incluye datos del entrenador, jinete, tipo de entrenamiento e hipódromo» | `:184` |
| Botón «No» (contorno rojo) | Cierra | `:322-329` |
| Botón «Sí» | Deshabilitado si no hay nada elegido. **No hay spinner ni bloqueo de doble toque** (`_isLoading` no se usa) | `:315, 333-344, 53-54` |
| Generar enlace | Crea un `ref` UUID nuevo en cada intento → `shareWorkout` (§Reglas) → enlace `{eworkoutEndPoint}/api/workout/share?ref={uuid}`. Toast `shareLinkGeneratedSuccessfully`; si falla, `syncFailedRetry` = «Sincronización fallida. Por favor intenta nuevamente.» | `:350-410` |
| Éxito | Check verde; `shareLinkGenerated`; elementos compartidos; enlace en `SelectableText`; botones «Copiar enlace» (toast `linkCopiedToClipboard`) y «Compartir»; «Listo» | `:205-312, 412-417` |
| Compartir en iOS | Imagen de una tarjeta renderizada fuera de pantalla (logo, «Equitime Chronometer», caballo, fecha, chips y elementos) más el texto. Si falla, solo texto | `:419-536, 539-734` |
| Compartir en Android | Solo texto: `checkOutThisWorkout`, tipo, distancia, tiempo, elementos y enlace | `:432-457` |
| Destinatarios | `targetUserIds: []`, siempre vacío | `:369` |

---

### 4. Calendario — `/calendar` (`CalendarPage`)

**Cómo se llega:** barra inferior, botón 3 (`cmp_bottomnavigationbart.dart:44`). Al guardar un evento se vuelve a
`/calendar` limpiando la pila (`calendar_addevent.dart:630-633`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Barra | «Calendario» y logo. Contenido: ícono, `workoutCalendar` y «N total workouts» (inglés fijo) | `calendar_page.dart:337-348, 378-435` |
| Píldoras Todos · Completados · Agendados | `changeFilter`: completados `isCalendar 0`, agendados `isCalendar 1` | `:437-473`; `calendar_provider.dart:52-61, 105-109` |
| Primera carga | Shimmers en la barra hasta que termina | `:62, 384-394` |
| `TableCalendar` | Del 2020 al 2030; arranca en mes; semana desde el lunes; botón de formato visible; hasta 3 marcadores por día; hoy y el día elegido resaltados | `:545-605` |
| Tocar un día | Lo selecciona | `:606-611` |
| Pasar de mes | `onPageChanged` | `:617-619` |
| **Long press en un día (cualquiera, también pasado)** | Selecciona el día y abre «Programar entrenamiento» | `:620-624` |
| Cargando | 3 shimmers de 120 | `:630-640` |
| Día vacío | Ícono y fecha. Hoy: `noWorkoutsScheduledToday`; futuro: `noWorkoutsScheduled`; pasado: `noWorkoutsOnThisDay` | `:642-713` |
| Botón «Programar entrenamiento» | Solo hoy o en el futuro | `:687-708` |
| Lista del día | Fecha más una pastilla con el número de workouts | `:715-759` |
| Tarjeta agendada | Borde y fondo naranja, ícono de reloj e insignia «Entrenamiento Agendado» | `:765-823, 897-918` |
| Tarjeta ejecutada | Check, tiempo `workoutTimeFormatted` y superficie | `:919-944` |
| Contenido de la tarjeta | Caballo (o «No Asignado»), «tipo • distancia», hora «hh:mm a» y comentarios (2 líneas) | `:830-851, 874-890, 946-957` |
| Corazón (favorito) | Rojo si es favorito. Alterna `userhorseworkout_local.isFavorite` y encola; **si falla, no avisa** | `:855-864, 293-306`; `calendar_provider.dart:176-212` |
| Tocar la tarjeta | Ejecutado → carrusel con `initialWorkout`. Agendado → `/chronometer` con `workout`. **Sin revisar `canTrain`** | `:188-204` |
| Menú ⋮ → Compartir | Siempre visible. Busca el caballo; **si no hay caballo, no hace nada**. Si lo hay: spinner → carrusel en modo captura → `WorkoutDialogShare` | `:962-990, 228-291` |
| Menú ⋮ → Eliminar (rojo) | Visible si `details.canModifyWorkout`, que **es siempre verdadero** (ver Deuda). Confirma con `confirmDeleteCalendarWorkout` → borrado lógico y cola. Si falla, diálogo `failedToDeleteWorkout` | `:1011-1030, 206-226` |
| Ayuda | Botón flotante `currentHelp: 13` | `:371-374` |
| Barra inferior | Se oculta al hacer scroll | `:367-370` |
| Al abrir | `syncNow()` → `assignSessionIdToScheduledWorkouts()` → `loadWorkouts()` | `:75-87` |
| Al volver del segundo plano | (desde el segundo resume) `syncNow` → `syncNow` otra vez → `refreshWorkouts` | `:98-129` |

**Qué entra en el calendario** (`calendar_repository.dart:26-140`):

- Todo workout con `status = 1` y el mismo permiso de tres vías que el carrusel.
- **No exige laps**, así que aparecen también ejecutados sin laps.
- Se ordena por `date DESC` y se agrupa por día local (`calendar_provider.dart:126-139`).

### 5. Diálogo «Programar entrenamiento» (`CalendarAddEvent`)

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Modal | `barrierDismissible: false` y alto máximo del 60 % | `calendar_page.dart:173-176`; `calendar_addevent.dart:708-748` |
| Fecha y hora | Toque → `showDatePicker` (de hoy a +365 días) y luego `showTimePicker`. Si el día viene a medianoche, se pone la hora actual. **No valida que la hora sea futura** | `:116-129, 651-701, 790-845` |
| Caballos (multiselección) | Solo caballos con `canTrain`, **sin «No Asignado»**; con búsqueda y botón limpiar | `:142-213, 910-1015` |
| Contador n/6 | Naranja al llegar a 6 | `:925-943` |
| Más de 6 caballos | Toast `maxHorsesPerSession` = «Máximo {count} caballos por sesión» | `:989-996` |
| «+» crear caballo | Bloqueado con 6 elegidos. Nombre con `trim()`, **sin TitleCase** | `:215-321, 1002-1008` |
| Distancia | 01–08 Furlongs, Gate A y Gate B; por defecto «05 Furlongs». **No ofrece 09 ni 10** | `:75-87, 847-908` |
| Botón «No» (contorno rojo) | Cierra | `:1021-1037` |
| Botón «Programar» | Deshabilitado si está guardando, creando un caballo, sin fecha o sin caballo. Muestra «Guardando…» con spinner | `:1039-1075` |
| Guardar | Ver Reglas: agendar | `:493-649` |
| Éxito | Toast `workoutScheduledSuccessfully` (con «n» delante si son varios) → `/calendar` limpiando la pila | `:621-634` |
| Error | `failedToCreateCalendarEvent`; `failedToLoadHorses`; `failedToCreateHorse` | `:636-643, 210, 310-314` |
| Sin permiso de notificaciones | Toast `notificationPermissionRequired`; **el workout queda creado igual** | `:356-368` |
| Sin permiso de alarma exacta | Toast `scheduleAlarmPermissionRequired`; **el workout queda creado igual** | `:372-384` |

### 6. Tendencias — `/trends` (`TrendsPage`)

**Cómo se llega:** barra inferior, botón 2 (`cmp_bottomnavigationbart.dart:44`). Todo es local, en SQLite; **no hace sync al abrir**.

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Barra | «Tendencias»; contenido `performanceTrends` / `globalStatisticsOverview` | `trends_page.dart:149-160, 277-315` |
| Cargando | Shimmers | `:163-164, 375-394` |
| Error | Toast con `errorMessage` («User not logged in» o «Failed to load trends data», en inglés fijo) | `:133-140`; provider `:99, 115` |
| Resumen Global (**sin filtro de periodo**) | 4 tarjetas: Caballos (`totalHorses`), Completados, Agendados y Activo (caballos con workouts en los últimos 30 días) | `:447-511`; `trends_repository.dart:24-94` |
| Barras «Caballos por Tipo de Acceso» | Conteo por `accessType` | `:513-519`; repo `:577-601` |
| «Análisis por Periodo» | Píldoras 7d (por defecto), 30d, 90d, 1y y All (inglés fijo) | `:317-369, 620-637`; provider `:30, 122-131` |
| Mejores Tiempos - Primeros | Tarjetas «Primeros 200mts» y «Primeros 400mts» | `:183-195` |
| Mejores Tiempos - Últimos | 200 y 400 | `:197-210` |
| Tabla «Mejores Tiempos por Distancia» | Caballo, fecha (MMM dd), distancia («Furlongs» → «F») y tiempo. Muestra 10 de 20 y **excluye Gate** | `:213-218, 778-881` |
| Mejores Tiempos - Plus | 200 y 400 | `:220-233` |
| Gráficos | «Entrenamientos por Superficie» (hasta 5, color de la superficie) y «Distribución de Distancia» | `:236-241, 884-909` |
| Tarjeta de mejor tiempo | Etiqueta, caballo («No Asignado» si no tiene), fecha y tiempo `M:SS.CC` (máximo 8 caracteres). Sin datos: `CmpDataNoAvailable(noData)` | `:677-772, 46-68` |
| Pie | `allTrendsLoaded` | `:244-256` |
| Ayuda | Botón flotante `currentHelp: 6` | `:263` |
| Tocar una tarjeta o fila | **No hace nada** (no lleva al workout) | `:677-881` |
| Se calculan y no se muestran | Rendimiento en el tiempo y mapa de actividad | provider `:47-48, 247-257`; repo `:668-768` |

---

## Reglas de negocio en el código (con fuente)

### Permisos en el carrusel

`canViewActionButtons` gobierna Ayuda, Compartir, Eliminar, la edición de Info y la gestión de media
(`workout_carousel_provider.dart:241-299`):

1. Sin usuario: no.
2. **Creador del workout: sí**, sin importar su acceso al caballo (`:257-261`).
3. Workout sin caballo y que no es suyo: no (`:264-268`).
4. Owner o Trainer del caballo: sí (`:274-276`).
5. **Blocked o Suspended:** si la fecha del workout es anterior a la fecha de acceso (`registerDate` de `userhorse`),
   `showWorkout = true` y **`canViewActionButtons = true`**; si no, ambos falsos (`:279-290`).
   - `showWorkout` **no lo usa ninguna pantalla** (grep).
6. Guest: no. Ve las tres pestañas en solo lectura, sin Ayuda ni Compartir.

### Visibilidad de comentarios (`workout_carousel_page.dart:2159-2223`)

- Workout sin caballo: los ve el creador, o cualquiera si `isVisibleComments == 1`.
- Workout con caballo: los ve el **Owner**, o cualquiera si `isVisibleComments == 1`.
  - El creador que no es Owner (por ejemplo un Trainer) **no ve su propio comentario** si `isVisibleComments == 0`.
- `isVisibleComments` se fija en el cronómetro: 1 si el comentario no está vacío (`chronometer_page.dart`, UPDATE y
  CREATE). En los agendados se fija en 0 (`calendar_addevent.dart:567`).

### Workouts y laps

- Repositorio local primero: escribe en `workout_local` y encola en `sync_queue` (CREATE, UPDATE o DELETE)
  (`workout_repository.dart:101-177, 251-288`).
  - `workoutType` y `surface` se normalizan a Title Case (`:33-42, 71-73`).
  - Un `workoutTime` vacío se guarda como `00:00:00.00` (`:74`).
- **Borrar es lógico:** `status = 0` (`:257-265`).
- Lap local: id `'{workoutId}_{lap}'`, con `lap` tal cual («Lap nº 01» o «01»); en la cola va como «01»
  (`:1026-1072`).
- `updateWorkoutWithTimes` borra los laps locales **y los laps pendientes en la cola** (`entityId LIKE workoutId%`) y
  los vuelve a crear (`:982-1022`).

### Ejecución de un workout programado: mismo id

Abrirlo desde el calendario o desde una notificación lleva a `/chronometer` con `{'workout': w}` (`calendar_page.dart:196-203`;
`main.dart:657-705`). La notificación decide: si `isCalendar == 0` o ya tiene laps → carrusel; si no → cronómetro.

**Al entrar** (`chronometer_page.dart:894-985`):

- Precarga el comentario (el texto «Entrenamiento agendado para X»).
- Preselecciona el caballo, o **todos los caballos de la sesión** si tiene `sessionId`.
- Fija `startIn = getStartIn(distance)[0]`.

**Al guardar (modo UPDATE)** (`chronometer_page.dart:4033-4090`):

| Campo | Qué pasa |
|---|---|
| `id` | El **mismo id** |
| `date` | Se conserva la **fecha programada**, no la de ejecución |
| `registerDate` y `createdBy` | Se conservan |
| `isCalendar` | Pasa de 1 a **0** |
| `idHorse` | El **primer caballo elegido** (`firstHorseId`, `:3825`) |
| `distance` | Se recalcula desde `startIn` |
| `workoutType` | `'Breezing'` fijo |
| `trackCondition` | `good` fijo |
| `media` | La existente más la nueva |
| Laps | Con `updateWorkoutWithTimes` |

Solo se actualiza **ese** workout (`createdWorkoutIds.add(workoutId)`). Los otros workouts agendados de la sesión no se
ejecutan ni reciben laps (`:4084-4096`). No existe el campo `executionStatus`.

### Agendar (`calendar_addevent.dart:493-649`)

- Un workout por caballo, con UUID nuevo:
  - `isCalendar = 1`, `surface ''`, `workoutType 'Breezing'`, `workoutTime '00:00:00.00'`, `trackCondition fast`, sin
    media y sin laps;
  - comentario «Entrenamiento agendado para {caballo}», más «(Sesión Compartida)» si son varios;
  - `isVisibleComments 0`.
- Con más de un caballo, `sessionId` compartido. Máximo 6 caballos (`:72`).
- `createWorkout` → local y cola (CREATE). Luego, por cada workout:
  - **Dos recordatorios locales:** uno 5 minutos antes (si todavía no pasó; id + 10000) y otro a la hora.
    - Id = `Random().nextInt(1000)`; payload `{typeElement: 'calendar_workout', workoutId, horseId}`.
    - Textos traducidos con `S` (`:329-447`).
  - Una fila en `notification_local` con `typeElement 'schedule_workout'`, `status 0` y `upsertNotification`
    (`:451-491`).
- Al final hace `syncNow()` para que el servidor mande el FCM a los demás (`:612-619`).
- Los recordatorios usan `Future.delayed` (lote_06; comentario en `:434-436`):
  - si se mata la app, se pierden;
  - el comentario dice que «se reprograman al siguiente arranque», pero **ningún código los reprograma** (grep `reschedul`).
- Borrar un agendado **no cancela** sus recordatorios locales (`calendar_provider.dart:152-171`: sin llamada a `cancel`).

### Sesión multicaballo al abrir el calendario

`assignSessionIdToScheduledWorkouts()` (`workout_repository.dart:181-248`, llamada en `calendar_page.dart:79`):

- Busca los agendados **de hoy** sin `sessionId`. Si hay 2 o más, les asigna **un mismo `sessionId` nuevo a todos**,
  aunque no tengan relación (otras horas u otros creadores).
- Escribe solo en local, **sin encolar**: el servidor no se entera.

### Favorito y rating

- Favorito por usuario y workout en `userhorseworkout_local.isFavorite`; al crear la fila se le pone un id compuesto.
  Encola `entityType 'userhorseworkout'` UPDATE (`workout_repository.dart:485-550`).
- En el sync va a `POST /api/workout/:id/status {isFavorite}` (`sync_service.dart:1214-1253`).
- **Solo se usa en el calendario** (grep `toggleFavorite`). No hay favorito en el carrusel ni filtro de favoritos de workouts.
- `rating`: la columna existe en `userhorseworkout_local` y el calendario la lee (`calendar_repository.dart:52, 110`),
  pero **no hay UI que la muestre ni que la cambie** (grep). El modelo tiene helpers sin usar (`mdl_workoutdetails.dart:422-449`).

### Compartir (`workout_repository.dart:384-479`)

1. Si `workout_local.syncStatus == 0`, primero `syncWorkout(id)`. Si falla, se detiene.
2. Encola `shareworkout` CREATE con `referenceId`, `targetUserIds`, `surfaceUrl` y los flags `sharePhoto`, `shareVideo`,
   `shareAudio`, `shareBasicInfo` y `shareDetailedInfo`.
3. `syncShareWorkout` **inmediato**; si falla, devuelve `false`.

Necesita red de punta a punta.

### Media

- `visibility`: `public` para fotos y videos de la galería; `additional` para el audio grabado después
  (`workout_galleryview.dart:286, 393`).
- En la galería, la subida a S3 es **obligatoria y previa**; el `filename` es la URL completa y `syncStatus 1` (`:259-289`).
- La galería no filtra por visibilidad (`:133`).

### Distancias, punto de salida y Gate A/B (uso real)

`distance` es el **punto de salida**, no los laps corridos. El cronómetro lo calcula desde `startIn` con
`getWorkoutDistance` (`chronometer_page.dart:4013-4018`; `app_utilities.dart:998-1010`):

| `startIn` | Distancia | Salida |
|---|---|---|
| 0 | 05 Furlongs | 1000 m |
| 1 | 04 Furlongs | 800 m |
| 2 | 03 Furlongs | 600 m |
| 3 | 02 Furlongs | 400 m |
| 4 | 01 Furlongs | 200 m |
| 5 | 02 Furlongs Plus | Finish |
| −1 | 06 Furlongs | 1200 m |
| −2 | Gate A | |
| −3 | Gate B | |

`getStartIn` hace el camino inverso y devuelve `[startIn, totalLaps]` (`app_utilities.dart:953-967`):

- Gate A = `[-2, 2]` y Gate B = `[-3, 2]`.
- **07, 08, 09 y 10 Furlongs no están en el mapa**: caen en `[0, 5]` y la pista los dibuja como 5F.

**Gate A y Gate B son puntos de salida vigentes**, no basura heredada:

- El dibujo los rotula y tiene postes, posición inicial y trazo propios (`clockpainter.dart:289-314, 324-329, 449-452, 476-491`).
- Se ofrecen en Info (`app_constants.dart:523`) y al agendar (`calendar_addevent.dart:85-86`).

**Cómo los trata cada consumidor:**

| Consumidor | Trato de Gate A/B | Fuente |
|---|---|---|
| Filtro del carrusel | Entran en «Long (7-10F)» | `workout_repository.dart:698-707` |
| Trends Last 200/400 | `finishLap = 6` (igual que 06–10F) | `trends_repository.dart:197, 254` |
| Trends Plus | `finishLap = 6` | `:373, 432` |
| Tabla por distancia | Excluidos (`NOT LIKE 'Gate%'`) | `:541` |
| Distribución de distancia | Excluidos | `:798` |

### Cómo ordena Trends los mejores tiempos (`trends_repository.dart`)

Todas las consultas usan el permiso de tres vías e `isCalendar = 0`. El filtro de periodo compara `date` como texto ISO
(`:819-831`).

**First 200 / 400** (`:101-159`):

- Toma el lap «01» (o «Lap nº 01») para 200, y el «02» para 400, del que usa `total` (el acumulado).
- Ordena con `ORDER BY CAST(wt.total AS REAL) ASC`. Sobre un texto «00:00:12.34», SQLite da 0, así que **el orden no
  es por tiempo** (ver Deuda).
- No mira el punto de salida: el lap 1 de cualquier workout.

**Last 200** (`:180-235`):

- `finishLap` sale de la distancia: 01–05 → 1–5; 06–10 y Gate → 6.
- Toma el `time` (el parcial) del lap `finishLap`.
- Ordena por segundos calculados con `substr` sobre el formato `HH:MM:SS.cc`.

**Last 400** (`:237-327`): suma los parciales de `finishLap−1` y `finishLap` (exige los 2) y ordena por la suma.

**Plus 200** (`:354-411`):

- Toma el lap `finishLap+1`, es decir, el lap de después de la meta.
- `finishLap`: 01–06 → 1–6; 07–09 → 7; 10 y Gate → 6.

**Plus 400** (`:413-505`): suma los laps `+1` y `+2`. Para 07–09, `finishLap = 0`, así que quedan excluidos.

**Tabla por distancia** (`:514-570`):

- Toma `MIN(workoutTime)` como texto por distancia, que funciona porque el ancho es fijo.
- Luego hace JOIN por `distance` y `workoutTime`; el JOIN externo **no aplica el filtro de periodo**.
- Va en orden alfabético de distancia, con `LIMIT 20`, y la UI muestra 10.

**KPI** (`:24-94`):

- `totalHorses` cuenta los caballos con `userhorse` mío y `uh.status = 1`.
- `ownedHorses` (`accessType = 'owner'`, en minúsculas) y `male`/`femaleHorses` se calculan y **no se muestran**.
- Completados y Agendados **exigen laps**.

**Distribución de distancia** (`:771-812`) usa `LIKE '%1%Furlong%'`, así que «10 Furlongs» cae en «1-2F».

### Velocidad y laps

`ChronometerLaps` muestra Lap, Speed, Partial y Total con los colores del usuario (`workout_carousel_page.dart:3029-3037`).
El cálculo de mph es del cronómetro (lote_08; no se verifica aquí).

---

## Comportamiento sin red / con la cola de sincronización

| Acción | Sin red | Fuente |
|---|---|---|
| Ver carrusel, calendario y Trends | Funciona: todo lee de SQLite. El sync al abrir falla en silencio | `workout_carousel_page.dart:181-193`; `calendar_page.dart:132-144` |
| Nombre de un caballo compartido que no está en local | No se obtiene (`/basic` falla en silencio) | `:385-388` |
| Editar Info, asignar o crear caballo, borrar workout, favorito, agendar | Funciona: escribe local y encola | `workout_repository.dart`; `calendar_addevent.dart:577` |
| Agregar foto, video o audio en la galería | **Falla.** S3 es obligatorio antes de guardar; el archivo capturado no queda asociado al workout. Toast de error | `workout_galleryview.dart:259-276, 378-383` |
| Botón «subir» de la galería | Aparece justo **cuando no hay red** (lógica invertida) | `:691, 702, 946-948` |
| Borrar media | Local y cola; el objeto en S3 queda | `:471-517` |
| Compartir | **Falla:** pide sync del workout y del registro de compartir. La captura de pista también necesita S3 | `workout_repository.dart:421-471`; carrusel `:841` |
| Recordatorios del calendario | Locales: funcionan sin red, pero se pierden si se mata la app | `calendar_addevent.dart:434-436` |
| FCM a otros usuarios al agendar | Sale cuando el sync logre subir el workout | `:612-619` |
| `sessionId` asignado al abrir el calendario | Solo local; nunca sube | `workout_repository.dart:231-236` |

---

## Deuda y defectos visibles en el código (con fuente)

1. **Compartir un agendado desde el calendario captura otro workout.**
   - El menú Compartir está en todas las tarjetas, también en las agendadas.
   - El modo captura busca `initialWorkout` en el carrusel, que excluye `isCalendar = 1` y los workouts sin laps.
   - Al no encontrarlo usa la página 0 y captura la pista del workout más reciente
     (`calendar_page.dart:983-989, 253-260`; `workout_carousel_provider.dart:124-136`).
2. **Eliminar en el calendario lo ve todo el mundo.** `calendar_repository.dart` fija `accessType: 'owner'` e
   `isCreator: 1` (`:105, 113`), de modo que `canModifyWorkout` siempre es verdadero (`mdl_workoutdetails.dart:265-267`).
   Un Guest puede borrar workouts ajenos.
3. **Blocked/Suspended con permiso de edición** sobre los workouts anteriores al bloqueo (`workout_carousel_provider.dart:284-286`).
   `showWorkout` no se usa.
4. **Sesión multicaballo programada:** al ejecutarla, el workout abierto recibe el **primer** caballo de la sesión, que
   puede ser otro (`chronometer_page.dart:3825, 4056`). Los demás caballos no generan workout. *A verificar con prueba.*
5. **`assignSessionIdToScheduledWorkouts`** agrupa en una sesión todos los agendados de hoy sin sesión, aunque no tengan
   relación, y no sincroniza (`workout_repository.dart:181-248`).
6. **Trends First 200/400 no ordena por tiempo:** `CAST('00:00:12.34' AS REAL)` da 0 (`trends_repository.dart:144`).
7. **KPI «Agendados» siempre en 0:** la consulta exige `EXISTS` laps y un agendado no tiene laps (`trends_repository.dart:45-56`).
8. Trends: `ownedHorses`, `male` y `female` comparan con `'owner'`, `'male'` y `'female'`, que nunca coinciden
   (`:33-36`; no se muestran). La distribución manda «10 Furlongs» a «1-2F» (`:786`).
9. **Info: guardar con distancia confirmada sobrescribe la distancia de salida.** El combo muestra
   `actualDistanceFurlongs` y al guardar lo escribe en `distance` (`workout_carousel_page.dart:2131-2134, 2252`).
   La pista vuelve a ajustar `startIn` sobre un valor ya ajustado (`:2864-2869`).
10. `getStartIn` no conoce 07–10 Furlongs (los dibuja como 5F), y el combo de Info sí los ofrece (`app_utilities.dart:953-967`).
11. Después de un sync, el carrusel **no recarga** los workouts (`workout_carousel_page.dart:171-173`).
12. Borrar en el carrusel recarga **sin el filtro de caballo** (`:913`).
13. Después de cambiar un filtro, el `PageController` no salta a la página 0, porque el listener se quitó tras la
    primera carga (`:195-215`). El provider y la vista pueden quedar desfasados.
14. El nombre «(Shared)» obtenido del API no se ve en la cabecera de solo lectura: ahí se muestra
    `horse?.name ?? «No Asignado»` (`:1558` frente a `:373-383`).
15. El selector de caballo (sin caballo) lista caballos donde el usuario es Guest y no exige `canViewActionButtons`
    (`:308-313, 1584`). Quien recibe un workout compartido sin caballo podría asignarle uno.
16. Galería:
    - botón «subir» con la lógica invertida (`workout_galleryview.dart:691`);
    - tipos MIME forzados: `image/jpeg`, `video/mp4`, y `audio/mp3` para un `.m4a` (`:282, 389`);
    - dos toasts de éxito al grabar audio (`:427, 444`);
    - el diálogo de grabación se cierra tocando fuera aunque esté grabando (`:344`);
    - `dispose` intenta un `Navigator.pop` que nunca se ejecuta porque ya no está `mounted` (`:107-114`).
17. Compartir:
    - sin spinner ni bloqueo de doble toque, así que cada «Sí» crea un `ref` nuevo (`workout_dialogshare.dart:350-410`);
    - en el calendario, compartir un workout sin caballo no hace nada y no avisa (`calendar_page.dart:984-989`);
    - en el carrusel, un Guest no puede compartir (botón dentro de `canViewActionButtons`).
18. Recordatorios:
    - id aleatorio entre 0 y 999, con posibles choques (`calendar_addevent.dart:387`);
    - no se cancelan al borrar;
    - no se reprograman tras matar la app.
19. Agendar:
    - se puede elegir una hora pasada de hoy;
    - un long press en un día pasado abre el selector con `initialDate` anterior a `firstDate`, lo que viola un `assert`
      en debug (`calendar_page.dart:620-624`; `calendar_addevent.dart:652-656`). *A verificar con prueba.*
20. Tocar un agendado abre el cronómetro **sin revisar `canTrain`** (`calendar_page.dart:196-203`). La lista de caballos
    sí lo revisa (lote_08).
21. La visibilidad de comentarios excluye al creador no Owner en workouts con caballo (`workout_carousel_page.dart:2199-2214`).
    Los comentarios se pasan a TitleCase al guardar (`:2258`).
22. Código muerto:
    - `WorkoutHorseSelector` (sin usos);
    - `WorkoutTrackScreenshot`, sin usos y con `laps: workout.workoutTime.length`, que es la longitud del texto
      (`workout_track_screenshot.dart:141`);
    - `getWorkoutsByCalendarStatus` y `getWorkoutsByDateRange`, sin filtro de permisos;
    - `getPerformanceOverTime` y `getActivityHeatmap`;
    - `onEventCreated` (nunca se llama porque se navega antes);
    - el botón «siguiente» del reproductor;
    - `_isLoading` del diálogo de compartir.
23. Textos sin l10n:
    - en inglés fijo: «N of M», «N items», «N total workouts», «Photo/Video/Audio», «Temperature…Pressure»,
      «Short/Medium/Long», «Dirt/Turf/Artificial», «7d…All»;
    - mensajes de error y éxito de la galería y del selector de caballo.
24. Esperas con shimmer en todo el área. La regla de la 2.5 es `AppSpinner`.
25. Selecciones con combo (`DropdownButtonFormField`, `DropdownButton` y `PopupMenuButton`). La regla de la 2.5 es hoja modal.
26. Las consultas del carrusel y de Trends hacen LEFT JOIN a `userhorseworkout_local` sin filtrar por `idUser`.
    - No abre permisos: el OR exige `uwh.idUser = yo`.
    - Pero multiplica filas. El carrusel lo corrige con `DISTINCT`; las consultas de mejores tiempos no lo usan
      (`workout_repository.dart:727-740`; `trends_repository.dart:133, 202`).

---

## Discrepancias doc vs código

| Documento dice | Código hace | Fuente |
|---|---|---|
| Los textos del recordatorio van fijos en inglés (`lote_01`) | Van traducidos con `S.of(context)` | `calendar_addevent.dart:343-349, 470-471` |
| Los gráficos Performance, AccessType, Surface, Heatmap y Distance no están en la UI (`lote_09`) | AccessType, Surface y Distance **sí se muestran**; Performance y Heatmap no | `trends_page.dart:514-519, 890-905` |
| Gate A/B son «basura heredada, no distancias» (`lote_09`) | Son puntos de salida vigentes del cronómetro, de Info y de agendar | `app_utilities.dart:961-963, 1005-1006`; `clockpainter.dart:289-314` |
| Ejecutar un programado usa `executionStatus` 0→1 (propuesta, `lote_06`) | No existe `executionStatus`: es `isCalendar` 1→0, con el mismo id y la fecha programada | `chronometer_page.dart:4039-4078` |
| La propuesta de programados «no confirma su implementación» (`lote_06`) | Está implementada (modo UPDATE) | `chronometer_page.dart:4033-4096` |
| El «pull al abrir pantallas» es una propuesta (`lote_06`) | Implementado en el carrusel y el calendario | `workout_carousel_page.dart:172`; `calendar_page.dart:76` |
| Selector de caballo de solo lectura «con check» (`lote_08`) | Lleva chevrón y abre `HorseWorkoutsPage` | `workout_carousel_page.dart:1552-1573` |
| `CalendarAddEvent` usa `ValueKey(_selectedHorseItem?.id)` (`lote_01`) | Multiselección con `ValueKey(_selectedHorseItems.length)` | `calendar_addevent.dart:976` |
| `workoutType` por defecto en `calendar_addevent.dart:298` (`lote_08`) | Está en la línea 556 | `calendar_addevent.dart:556` |
| El API acepta gallop, breeze, handily, breezing y work (`lote_09`) | La UI ofrece 4, sin «Breeze» | `app_constants.dart:491` |
| El viewer solo muestra audios `team` (`lote_09`) | En la galería del carrusel se ven todos los audios (`team` y `additional`) | `workout_galleryview.dart:133` |
| La media se sube en segundo plano con `syncStatus 0` (`lote_10`, cronómetro) | En la galería del carrusel la subida es síncrona y obligatoria (`syncStatus 1`) | `workout_galleryview.dart:259-289` |
| El modo captura es «invisible» (comentarios y `lote_10`) | Se empuja una ruta normal, que se ve | `routes.dart:102-110` |
| «Se reprograman al siguiente arranque» (comentario) | No hay código que lo haga | grep `reschedul` |

---

## Propuesta para la 2.5 por elemento (PROPUESTA; decide Luis)

### Carrusel / detalle

- **Conservar** el carrusel por swipe, la cabecera del caballo, las tres pestañas, la insignia de media, la hoja de
  sesión compartida, el pie con navegación y contador, y el doble chevrón al cronómetro.
- **Mejorar:**
  - contador y textos en l10n;
  - `AppSpinner` en lugar de shimmer;
  - recargar después del sync (con drift reactivo, la lista se actualiza sola);
  - mantener el filtro de caballo al borrar;
  - sincronizar el `PageController` con los filtros.
- **Filtros:**
  - **Conservar** superficie y distancia.
  - **Mejorar:** que se puedan combinar (hoy se excluyen), mostrar el filtro de días que ya existe y mover la
    selección a una hoja modal.
  - **Abierto:** si Gate A/B van en «Long».
- **Cabecera del caballo:**
  - **Conservar** el salto a `HorseWorkoutsPage` y la asignación de un workout sin caballo con creación rápida.
  - **Mejorar:** un mensaje propio de «sin acceso al caballo»; mostrar el nombre «(Compartido)» en la cabecera;
    limitar el selector a caballos `canTrain` y a quien tiene `canViewActionButtons`.
- **Pista:**
  - **Conservar** `TimerClock`, el ajuste por distancia confirmada y la tabla de laps con los colores del usuario.
  - **Mejorar:** que `getStartIn` cubra 07–10F, o retirar 07–10F de las listas.
- **Info:**
  - **Conservar** todos los campos y la tarjeta del clima.
  - **Mejorar:**
    - selección en hoja modal;
    - separar «distancia de salida» de «distancia confirmada», sin que una sobrescriba a la otra;
    - no forzar TitleCase en comentarios;
    - **agregar el interruptor de visibilidad de comentarios**, que hoy no tiene UI;
    - que el creador siempre vea su comentario.
- **Permisos:**
  - **Mejorar:** Blocked/Suspended en solo lectura, sin edición. Usar o retirar `showWorkout`. Abierto: si un Guest
    puede compartir.
- **Eliminar:** **Conservar** el borrado lógico con confirmación (rojo) y formatear la fecha del mensaje.

### Galería y notas de voz

- **Conservar** las cinco fuentes (tomar/elegir foto, grabar/elegir video, grabar audio), los visores, el borrado con
  confirmación y el reproductor con velocidad, repetir, descargar y compartir.
- **Mejorar (local primero):**
  - guardar en el teléfono primero y subir en segundo plano (`syncStatus 0`), como ya hace el cronómetro;
  - arreglar el botón «subir»;
  - MIME real del archivo;
  - un solo toast;
  - no cerrar el diálogo mientras se graba;
  - visor dentro de `AppViewerScaffold` con compartir.
- **Abierto:** el filtro por `visibility` (`team`/`additional`) en la galería.

### Compartir

- **Conservar** los cinco interruptores, el enlace, copiar y compartir, la tarjeta-imagen de iOS y la captura de pista.
- **Mejorar:**
  - spinner y bloqueo de doble toque;
  - reutilizar el `ref` si no cambió nada (abierto);
  - aviso claro de «necesita conexión»;
  - en el calendario, no ofrecerlo para los agendados (sin laps), o capturar bien;
  - permitir compartir un workout sin caballo.
- **Proponer retirar** `WorkoutTrackScreenshot` y `WorkoutHorseSelector`: son código muerto.

### Calendario

- **Conservar** `TableCalendar` con formatos y marcadores; los filtros Todos, Completados y Agendados; el long press
  para agendar; el estado vacío por día; las tarjetas con favorito, compartir y eliminar; y el sync al volver del
  segundo plano.
- **Mejorar:**
  - el permiso real en Eliminar (quitar los valores fijos `owner` / `isCreator`);
  - revisar `canTrain` antes de abrir el cronómetro;
  - avisar si falla el favorito;
  - retirar el agrupado automático de sesión de hoy, o hacerlo sincronizado (abierto);
  - menú ⋮ como hoja modal.
- **Agendar:**
  - **Conservar** la multiselección de hasta 6 con `sessionId`, la distancia, los dos recordatorios (−5 min y a la hora)
    y la notificación en el centro.
  - **Mejorar:**
    - validar fecha y hora futuras (regla 2.5: sin lapsos solo si es programado a futuro);
    - long press solo en días válidos;
    - ids de notificación deterministas;
    - **cancelar los recordatorios al borrar o ejecutar**;
    - recordatorios con `zonedSchedule` cuando el equipo lo permita, con respaldo;
    - ofrecer 09–10F o unificar la lista con Info.

### Ejecución de un programado

- **Conservar** la ejecución con el **mismo id** (UPDATE), `isCalendar` 1→0 y la media combinada.
- **Mejorar:** cada workout de la sesión recibe su propio caballo y sus laps (hoy solo se actualiza uno, con el primer
  caballo).
- **Abierto:** que la fecha sea la de ejecución y no la programada; no forzar Breezing ni `good`; no heredar el
  comentario «Entrenamiento agendado para…».

### Favorito y rating

- **Conservar** el favorito por usuario y agregarlo también al carrusel (abierto).
- **Abierto:** el `rating` existe en datos pero sin UI. Retirarlo o diseñarlo.

### Tendencias

- **Conservar** el resumen global con 4 KPI, caballos por acceso, los periodos, los mejores tiempos (Primeros, Últimos y
  Plus de 200/400), la tabla por distancia y los dos gráficos.
- **Mejorar:**
  - ordenar First por segundos;
  - KPI «Agendados» sin exigir laps;
  - corregir la distribución de 10F;
  - aplicar el periodo también al JOIN de la tabla;
  - tocar una tarjeta o fila abre el workout;
  - textos en l10n.
- **Proponer retirar** Performance y Heatmap (se calculan y nadie los ve), salvo que Luis los quiera en pantalla.
- **Abierto:** la regla de `finishLap` para 07–10F y Gate A/B (hoy es 6 en Last y varía en Plus).

---

## Preguntas abiertas para Luis

1. **Fecha de un programado ejecutado:** ¿se queda la fecha programada (como hoy) o pasa a la fecha y hora reales de ejecución?
2. **Sesión multicaballo programada:** al ejecutarla, ¿se esperan N workouts (uno por caballo, cada uno con su id
   programado)? Hoy solo se actualiza uno.
3. **Agrupado automático de sesión** de los agendados de hoy (`assignSessionIdToScheduledWorkouts`): ¿se retira?
4. **Gate A y Gate B:** ¿cuál es su `finishLap` real (laps hasta la meta) para Últimos y Plus? ¿Deben entrar en la tabla
   por distancia y en el filtro «Long»?
5. **07–10 Furlongs:** la pista no los dibuja. ¿Se agregan a `getStartIn` o se retiran de las listas? ¿Y «02 Furlongs
   Plus», que el cronómetro genera y ninguna lista ofrece?
6. **Comentarios:** ¿quién los ve (Owner, creador, Trainer)? ¿Se agrega el interruptor de visibilidad en el detalle?
7. **Guest y Blocked:** ¿un Guest puede compartir? ¿Un Blocked conserva la edición de sus workouts anteriores al bloqueo?
8. **Rating** de workouts: ¿se diseña o se retira?
9. **Favorito** de workouts: ¿también en el carrusel y como filtro?
10. **Galería:** ¿los audios `additional` y `team` se ven igual para todos, o se filtran por visibilidad y perfil?
11. **Compartir:** ¿un `ref` por envío (como hoy) o reutilizar el último si no cambió la selección?
12. **Recordatorios:** ¿se aceptan perderlos al matar la app (limitación de Samsung), o se busca una alarma exacta
    persistente con permiso?
13. **Agendar sin caballo:** el código lo prohíbe (`calendar_addevent.dart:503-509`), pero el calendario y el
    cronómetro aceptan agendados sin caballo. ¿Se permite?
