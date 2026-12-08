# Inventario 2.3.1 — Área 4: caballos, accesos y compartir

Fecha: 2026-12-07 (16:21, hora de Costa Rica). Fuente: el repo de la 2.3.1 en `../../v2.0/eworkout` (solo lectura). Las rutas del código son relativas a ese repo.

## Cómo leer este documento

- **El código manda.** Cuando un documento dice otra cosa, aquí vale el código y la diferencia va en «Discrepancias doc vs código».
- `lib/...:NNN` remite a la línea del código. `lectura_231/lote_NN.md:NNN` remite a la síntesis de la documentación. Lo que solo sale de los documentos lleva la marca **NO VERIFICADO EN CÓDIGO**.
- El backend no se leyó. Todo lo que se dice del API sale de `lectura_231` y lleva esa marca.
- No hay credenciales. En `assetlinks.json` solo se anotó cuántas huellas trae, no su valor.
- Vocabulario: **acceso** = `userhorse.accessType`. **Bloqueado** = `Blocked` o `Suspended`, que el código trata como lo mismo (`lib/src/core/constants/app_constants.dart:502-514`).

---

## Archivos de código leídos completos

**Del área (16 de 16):**

| Archivo | Líneas |
|---|---|
| `lib/src/features/horses/horselist_page.dart` | 1634 |
| `lib/src/features/horses/horselist_provider.dart` | 565 |
| `lib/src/features/horses/horsedetails_page.dart` | 840 |
| `lib/src/features/horses/horsedetails_provider.dart` | 697 |
| `lib/src/features/horses/horseworkouts_page.dart` | 1157 |
| `lib/src/features/horses/horseworkouts_provider.dart` | 175 |
| `lib/src/features/horses/horsetrends_page.dart` | 1189 |
| `lib/src/features/horses/horsetrends_provider.dart` | 187 |
| `lib/src/features/horses/horseusers_page.dart` | 651 |
| `lib/src/features/horses/horseusers_provider.dart` | 246 |
| `lib/src/features/horses/data/horse_repository.dart` | 1234 |
| `lib/src/features/horses/widgets/horse_header.dart` | 95 |
| `lib/src/features/horses/widgets/horse_dropdownfilter.dart` | 95 |
| `lib/src/features/horses/widgets/horse_dialogshare.dart` | 634 |
| `lib/src/services/deep_link_service.dart` | 170 |
| `lib/main.dart` | 1263 |

**Complementarios, leídos completos:** `lib/src/models/mdl_horsedetails.dart` (392), `lib/src/features/workouts/widgets/workout_dialogshare.dart` (781), `ios/Runner/Runner.entitlements` (14), `assetlinks.json` (estructura, sin huellas).

**Leídos por partes (solo las secciones citadas):** `mdl_horsewithdetails.dart:60-130`, `mdl_horse.dart:160-230`, `mdl_workout.dart:299-312`, `mdl_workoutdetails.dart:175-215`, `app_constants.dart:490-533`, `api_database_service.dart:1105-1160, 1240-1295, 1675-1720`, `sync_service.dart:165-260, 1114-1215`, `workout_repository.dart:384-470, 768-900`, `workout_carousel_provider.dart:240-300`, `workout_carousel_page.dart:1146-1170, 1955-2030, 2170-2215`, `chronometer_page.dart:828-845, 2880-2920`, `calendar_addevent.dart:158-170`, `signin_page.dart:80-185`, `routes.dart:105-135`, `cmp_floatingactionbutton.dart:55-90`, `cmp_bottomnavigationbart.dart:43-47`, `initial_sync_service.dart:225-240`, `AndroidManifest.xml:105-161`, `Info.plist:34-37`, `pubspec.yaml` (grep). También grep de `Unassigned`, `accessType`, `customColor`, `isNew` y de las llaves del almacenamiento seguro en todo `lib/`.

---

## Pantallas y flujos

### Mapa

```
Barra inferior, pestaña 1 (Caballos) ─┐   (cmp_bottomnavigationbart.dart:44)
Drawer «Caballos» ────────────────────┼─> /horselist  HorseListPage
Enlace de caballo compartido ─────────┘   (main.dart:1026)
   │ tap / botón Workouts ─────────> HorseWorkoutsPage (historial)
   │ tap sin workouts / doble tap ─> /chronometer {horse}
   │ ícono de calendario naranja ──> /chronometer {workout agendado}
   │ botón Tendencias ─────────────> /horsetrends HorseTrendsPage
   │ botón Calendario ─────────────> diálogo CalendarAddEvent
   │ botón Editar ─────────────────> HorseDetailsPage (edición)
   │ botón Usuarios ───────────────> HorseUsersPage
   │ botón Compartir (cabecera) ───> diálogo HorseDialogShare
FAB «Agregar caballo» ───────────> /horsedetails HorseDetailsPage (alta)   (cmp_floatingactionbutton.dart:68-71)
Carrusel, tap en el caballo ─────> HorseWorkoutsPage (validando acceso)    (workout_carousel_page.dart:1957-2030)
```

Rutas registradas: `/horselist`, `/horsedetails`, `/horsetrends` y `/horseworkout` (`lib/src/routes.dart:113-133`). **No** hay ruta para `HorseUsersPage`, que se abre con `MaterialPageRoute` (`horselist_page.dart:342-350`).

---

### 1. Lista de caballos — `HorseListPage` (`/horselist`)

**Cómo se llega:** desde la pestaña 1 de la barra inferior (`cmp_bottomnavigationbart.dart:44`), desde el drawer (`cmp_drawer.dart:215`) o al aceptar un enlace de caballo (`main.dart:1026`).

**Arranque:** el proveedor `HorseProvider` es local a la página (`horselist_page.dart:39-44`). Después del primer frame corre `SyncService().syncNow()` (`:100-112`), luego `loadHorses`, que a su vez llama `syncHorsePermissions` (`horselist_provider.dart:118`) y lee de SQLite (`:124-137`). Si falla, ambos pasos siguen en silencio.

**Qué muestra:** una barra con logo, el título «Caballos» (`horses`), un buscador con filtro de favoritos, píldoras de resumen y una tarjeta por caballo. Pagina de 20 en 20 (`horselist_provider.dart:35`).

| Elemento | Qué hace / cuándo se ve (condición exacta) | Fuente |
|---|---|---|
| Barra superior | Título `horses` «Caballos», logo y sin flecha atrás. | `horselist_page.dart:381-392` |
| Espera inicial de la cabecera | Mientras `_isFirstLoadText` está activo se ven 2 shimmers en lugar del buscador. | `:485-495` |
| Buscador | `TextField` con la pista `searchName` «Buscar por Nombre». Espera 500 ms entre teclas. Busca sin distinguir mayúsculas en `name`, `registrationNumber`, `sire`, `dame` y `breed`. | `:529-546`, `:147-159`; `horse_repository.dart:54-64` |
| Botón X para limpiar | Se ve si `provider.searchQuery.isNotEmpty`. Limpia la búsqueda **y también el filtro de favoritos** (`clearFilters`). | `:549-558`, `:161-173`; `horselist_provider.dart:208-212` |
| Filtro de favoritos (corazón) | Alterna `showFavoritesOnly`. Se pone rojo si está activo. Tooltip `showAllHorses` «Mostrar todos los caballos» o `showFavoritesOnly` «Mostrar solo favoritos». | `:567-591`; `horselist_provider.dart:202-205` |
| Píldora del total | `horsesCount` «{count} de {total} caballos». Si `totalHorses == 0`, `horsesCountZero` «0 caballos». Usa el ícono `caballo_karelis.png`. | `:622-631` |
| Píldora de agendados | Se ve si `scheduledCount > 0`: `scheduledCountLabel` «{count} agendados», en naranja. **Cuenta solo la página ya cargada.** | `:604-612`, `:634-640` |
| Píldora de favoritos | Se ve si `favoriteCount > 0`: `favoritesCountLabel` «{count} favoritos». **Cuenta solo la página cargada.** | `:604`, `:643-649` |
| Indicador «Filtrado» | Se ve si `showFavoritesOnly`: `filtered` «Filtrado». | `:651-682` |
| Cargando | Si `provider.isLoading`, 8 shimmers de 365 px de alto. | `:395-404` |
| Vacío | Si `horses.isEmpty && !isLoading`. Con búsqueda: `noHorsesFound` / `adjustSearchTerms`. Con favoritos: `noFavoriteHorses` / `markHorsesAsFavorites`. Si no: `noHorsesYet` «Aún no hay caballos» / `addHorseMessage` «Añade tu primer caballo para empezar». | `:405-422` |
| Cargar más | Scroll infinito cuando `extentAfter < 300`. Muestra un indicador con `loadingMoreHorses` «Cargando más caballos...». | `:128-137`, `:743-759` |
| Fin de la lista | Si `!hasNextPage && horses.isNotEmpty && !isLoading`: `allHorsesLoaded` «Todos los caballos cargados». | `:446-460` |
| Barra inferior | `CmpBottomNavigationBar(currentIndex: 1)`. Se esconde al hacer scroll. | `:466-469` |
| FAB | `CmpFloatingActionButton(currentHelp: 10)`: agregar caballo, agregar workout, agendar, ayuda, soporte. | `:470-473`; `cmp_floatingactionbutton.dart:64-89, 158-193` |
| Error de carga | Toast en inglés fijo «Failed to load horses. Please try again.» | `horselist_provider.dart:148-153` |

**Tarjeta del caballo:**

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Fondo resaltado | Si `isNewHorse` (`isNew == 1`), fondo y borde con el color primario. | `:851-858`; `mdl_horsedetails.dart:110` |
| Tap | Si `details.hasWorkouts` (cualquier workout, **también agendados**), abre `HorseWorkoutsPage`. Si no y `canTrain`, abre `/chronometer {horse}`. Si no, muestra el diálogo `noPermissionToTrain` «No tienes permiso para entrenar este caballo». | `:236-262`, `:847` |
| Doble tap | Si `canTrain`, siempre abre `/chronometer {horse}`. Si no, muestra el diálogo `noPermissionToTrain`. | `:264-279`, `:848` |
| Deslizar para eliminar | Solo si `details.canModify` (Owner, Trainer o `admin`). En ambas direcciones, con fondo rojo y `delete` «Eliminar». Pide confirmar con `confirm` + `confirmDeleteHorse` «¿Está seguro que desea eliminar {horseName}?». | `:765-837` |
| Nombre | `horse.displayName`: nombre, o registro, o «Unnamed horse» (fijo en inglés). | `:901-910`; `mdl_horse.dart:209-213` |
| Pedigrí | Se ve si `fullPedigree.isNotEmpty`: «by X out of Y», en inglés fijo. | `:913-923`; `mdl_horse.dart:202-207` |
| Datos físicos | `physicalInfo`: género, edad, color y raza. | `:926-934`; `mdl_horsewithdetails.dart:97-109` |
| Nacimiento | «Born: MMM-dd-yyyy» o, sin `dob`, «Age: Unknown» en cursiva. Ambos fijos en inglés. | `:937-949` |
| Tipo de acceso | `accessTypeDisplayName` (Owner/Trainer/Guest/Viewer/Administrator o el valor crudo), en el color primario. | `:952-958`; `mdl_horsedetails.dart:133-148` |
| Insignia «Nuevo» | Si `isNewHorse`: `newBadge` «Nuevo», en rojo. | `:971-990` |
| Botón Compartir (cabecera) | **Siempre visible, sea cual sea el acceso (también Guest y bloqueado).** Muestra un spinner de 300 ms y abre `HorseDialogShare`. | `:991-1006`, `:1595-1632` |
| Corazón de favorito | **Siempre visible.** Rojo si `isFavorite`. Alterna en local y lo encola. | `:1009-1027`, `:184-193` |
| Ícono de calendario naranja | Se ve si algún workout tiene `isCalendar == 1`. Abre el primer agendado en `/chronometer {workout}` si `canTrain`; si no, muestra el diálogo. | `:1033-1052`, `:281-308` |
| Contador de workouts | Se ve si `hasWorkouts`. Muestra `totalWorkouts` en una píldora (**incluye agendados**). Abre el historial. | `:1055-1093`, `:310-340`; `horse_repository.dart:165-166` |
| Miniatura | Primera imagen de `media` (100×100). Si no hay o falla, un avatar con iniciales y color según `horse.color` (brown, black, white, bay). | `:1254-1345` |
| Último workout | Si `hasWorkouts && lastWorkout != null`: `lastWorkout` «Último entrenamiento», fecha y hora, distancia • superficie, tipo y tiempo `mm:ss.s` (si `workoutTime` ≠ `00:00:00.00`). | `:1120-1190`; `mdl_horsedetails.dart:118-125` |
| «Listo para entrenar» | Si no hay workouts: `readyToTrain` «Listo para entrenar», en azul. | `:1191-1221` |
| Aviso de usuarios bloqueados | Si `totalUsersBlocked > 0` y yo no estoy bloqueado: `usersBlockedCount` «Usuarios bloqueados: {count}». **En local `totalUsersBlocked` es siempre 0**, así que el aviso nunca aparece. | `:1224-1246`; `horse_repository.dart:116` |
| Pie para Owner/Trainer | `accessType == 'Owner' \|\| 'Trainer'`. Muestra: Workouts/Entrenar (siempre), Tendencias (siempre), Calendario (si `canTrain`), Editar (si `canEdit`), Usuarios (si `canModify`) y Eliminar (si `canModify`). **Solo íconos, de 50 px: el `label` se recibe pero no se dibuja.** | `:1365-1458`, `:1513-1562` |
| Pie para bloqueado | Si `isBlockedAccess`: dos alertas rojas y el texto «{accessType} - {lastAccessDate AAAA-MM-DD}». Usa `horse.lastAccessDate`, no la fecha del bloqueo. | `:1461-1490` |
| Pie para Guest (y cualquier otro valor) | Un solo botón: `viewWorkouts` «Ver Entrenamientos» o `viewDetails` «Ver Detalles». Llama a `_handleHorseTap`. | `:1492-1510` |
| Agendar desde la tarjeta | Abre `CalendarAddEvent(daySelected: hoy, horseWithDetails)`. Al crear, recarga la lista. **El aviso `workoutScheduledSuccessfully` solo sale dentro del `catch`**, es decir, solo cuando falla la recarga. | `:1566-1593` |

**Orden local:** `ORDER BY h.name ASC` (`horse_repository.dart:140`). Los favoritos y los nuevos no van primero.

---

### 2. Alta y edición de caballo — `HorseDetailsPage` (`/horsedetails`)

**Cómo se llega:** con el FAB «Agregar caballo» (`cmp_floatingactionbutton.dart:68-71`, sin `onSaveComplete`) o con el botón Editar de la tarjeta (`horselist_page.dart:195-211`, con `onSaveComplete` que recarga la lista).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Título | Edición: `editHorse` «Editar Caballo». Alta: `newHorse` «Nuevo Caballo». Subtítulo: `modifyHorse`/`updateHorseInformation` o `addHorse`/`registerNewHorse` «Registrar un nuevo caballo en tu cuadra». | `horsedetails_page.dart:255-316, 333` |
| Ayuda | Botón «?» que abre `HelpPage(currentHelp: 11)`. | `:167-176, 296-310` |
| Foto | Círculo con tap y un botón de cámara. Abre una hoja con `camera` y `gallery`. Muestra la foto local si hay una elegida, si no la de la red, si no el ícono `CmpHorseIcon`. | `:136-165, 380-490` |
| Nombre * | Obligatorio, mínimo 2 caracteres. Se capitaliza cada palabra (`TitleCaseTextFormatter`). Errores en inglés fijo: «Horse name is required» y «Name must be at least 2 characters». | `:510-520`; `horsedetails_provider.dart:321-329` |
| Registro | Opcional, capitalizado. | `:523-532` |
| Género * | Hoja de opciones: Unassigned, Stallion, Mare, Gelding, Colt y Filly. Por defecto `unassigned`, que se acepta aunque lleve asterisco. | `:535-568`; `horsedetails_provider.dart:60, 339-342` |
| Nacimiento | Selector de fecha de **2000** a hoy, formato `dd/MM/yyyy`. Pista `selectDateOfBirth`. | `:178-201, 571-610` |
| Color * | Hoja con muestra de color: Unassigned (#3A4DB0), Black, Chestnut, Brown / Dark Brown, Grey / Roan y White. En un alta se precarga con la preferencia `unassignedHorseColor` o, si no hay, con `Unassigned`. Error «Color is required». | `:203-220, 633-641`; `horsedetails_provider.dart:221-254, 331-337` |
| Peso (kg) y alto (manos) | Numéricos opcionales. | `:643-679` |
| Padre / Madre | `sireFather` «Padre» y `dameMother` «Madre», capitalizados. | `:700-722` |
| **Mi tipo de acceso** | Sección `accessLevel` «Nivel de Acceso» con el selector `myAccessType` y **solo dos opciones, Owner y Trainer**. Se ve en un alta y, en edición, si mi acceso original era Owner o Trainer. Al guardar, si cambió, escribe `userhorse_local` y encola `POST /api/horse/:id/access-type`. | `:731-763`; `horsedetails_provider.dart:97-101, 418-425`; `horse_repository.dart:385-429`; `sync_service.dart:1160-1172` |
| Guardar | Deshabilitado si está guardando o si `!isFormValid` (nombre y color). Muestra `saving`, `saveChanges` o `create`. Al terminar sale el aviso de éxito (el mensaje en inglés del proveedor) y la página se cierra. | `:112-134, 769-811` |
| Cancelar | Se ve si `hasUnsavedChanges` (en un alta, siempre). Es un botón con contorno rojo que descarta los cambios; en un alta también cierra la página. | `:812-836`; `horsedetails_provider.dart:140-157, 679-685` |
| Error | Aviso con `errorMessage`, que puede incluir la excepción («Error saving horse: $e»). | `:131-133`; `horsedetails_provider.dart:484-488` |

**Alta:** `Uuid().v4()`, `createHorse(..., accessType: _accessType)` en `horse_local`, más `userhorse_local` con `isNew=1`, `isFavorite=0` y `createdBy=userId`, y se encola `horse CREATE` (`horsedetails_provider.dart:436-482`; `horse_repository.dart:293-343`).
**Foto:** sube enseguida a `POST /api/utilities/uploadfile` con el token `wa_token` y la guarda con `visibility: public` (`horsedetails_provider.dart:524-610`).

---

### 3. Historial del caballo — `HorseWorkoutsPage`

**Cómo se llega:** con un tap en la tarjeta o en el contador (si hay workouts), con el botón Workouts o «Ver Entrenamientos», o desde el carrusel tocando el caballo (`workout_carousel_page.dart:1957-2030`). La ruta `/horseworkout` existe, pero nadie la usa.

**Datos:** usa `horseWithDetails.details.workouts` (lo que trajo la lista) filtrado por `isCompleted && isCalendar != 1` y ordenado del más nuevo al más viejo (`horseworkouts_provider.dart:35-64`). `isCompleted` = tiene lapsos y `workoutTime != '00:00:00.00'` (`mdl_workout.dart:309`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera | `workoutHistory` «Historial de Entrenamientos», «{n} Completados», `HorseHeader` y píldoras. | `horseworkouts_page.dart:308-367` |
| Filtro | `all` «Todos» / `withMedia` «Con Multimedia» (`hasMedia`). | `:369-439`; provider `:102-119` |
| Cargando / error / vacío | 5 shimmers. Error: `errorLoadingWorkouts` + texto + `retry`. Vacío: `noCompletedWorkouts`/`completeYourFirstWorkout` o `noWorkoutsWithMedia`/`completeWorkoutWithMedia`. | `:275-282, 441-527` |
| Tarjeta: tap | Abre `/workoutcarousel {initialWorkout}`. | `:117-123, 556` |
| Tarjeta: datos | Fecha, hora, insignia de tipo con su color (breezing/breeze azul, gallop rojo, handily verde, work naranja), distancia • superficie, tiempo total, clima (si lo hay), comentarios (3 líneas) y hasta 5 lapsos con «+N `moreLaps`». **Los comentarios se muestran siempre, sin mirar `isVisibleComments`.** | `:585-780` |
| Clima | Ícono por condición y «Wind: … • Humidity: …» en inglés fijo. | `:782-888` |
| Botón Detalles | Hoja con fecha, hora, tipo, distancia, superficie, duración, clima completo y comentarios. | `:125-134, 918-925, 1030-1157` |
| Botón Compartir workout | **Visible para todos los que llegan.** Captura la pista en modo invisible (`/workoutcarousel captureMode`) y abre `WorkoutDialogShare`. | `:136-196, 928-934` |
| Botón Multimedia | Con insignia del total de fotos, videos y audios. Abre `WorkoutGalleryView` en una hoja arrastrable. `canManage = details.canModify`. | `:198-246, 937-944` |
| Botón Eliminar | Solo si `canManage` (Owner/Trainer). Confirma con `deleteWorkout` «¿Eliminar este entrenamiento?». **Borra por API, sin tocar SQLite.** | `:98-115, 947-955`; provider `:124-150` |
| Fin | `allWorkoutsLoaded`. | `:285-297` |

---

### 4. Tendencias del caballo — `HorseTrendsPage` (`/horsetrends`)

**Cómo se llega:** con el botón Tendencias del pie, que solo ven Owner y Trainer (`horselist_page.dart:1386-1397`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera | `performanceTrends`, `performanceAnalytics`, `performanceAnalyticsSubtitle` y `HorseHeader`. | `horsetrends_page.dart:157-167, 216-275` |
| Tarjetas KPI | «Age», «Completed» y «Scheduled» (**en inglés fijo**), más `activityLevel`, `avgTime` y `bestTime`. El nivel de actividad sale de la frecuencia: ≥1 «Very high», ≥0,5 «High», ≥0,2 «Medium», >0 «Low» y si no «No activity», todo en inglés. | `:397-509`; `horsetrends_provider.dart:58-138` |
| Periodo | 7d, 30d, 90d, 1y y All (el texto «All» va fijo). | `:277-395`; provider `:141-161` |
| Gráfico | Barras apiladas por lapso de los últimos 10 workouts del periodo, en segundos. Tocar una barra abre el detalle. Sin datos: «Not enough data for chart». Subtítulo «Showing last N workouts (…)», en inglés. | `:594-769` |
| Recientes | Hasta 10 tarjetas con tap que abre el detalle. Vacío: «No workouts found» / «No workouts in the selected period». **La lista incluye los agendados** (no los filtra). | `:970-1149`; provider `:141-151` |
| Vacío total | `noPerformanceData` / `startTrainingAnalytics`. | `:1171-1181` |
| Fin | «All trends loaded», fijo. | `:193-205` |

---

### 5. Usuarios del caballo — `HorseUsersPage`

**Cómo se llega:** con el botón Usuarios, que solo aparece si `canModify` (Owner/Trainer) (`horselist_page.dart:1427-1437`). **Solo trabaja en línea, sin SQLite**, por privacidad (`horseusers_provider.dart:12-20`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Título | «Manage Users» y «{n} users with access», en inglés fijo. | `horseusers_page.dart:213, 291-301` |
| Lista | `GET /api/horse/:id/shared-users`, quitando al usuario actual. | provider `:71-100`; `api_database_service.dart:1264-1277` |
| Tarjeta | Inicial, nombre («Unknown User»), correo, «Shared MMM dd, yyyy», e insignia del acceso con ícono y color (Owner corona naranja, Trainer cronómetro verde, Guest ojo azul, Blocked/Suspended alerta roja). Borde rojo si está bloqueado. | `:411-541, 70-84` |
| Cambiar acceso | Solo si `canManage`. Selector con **4 opciones: Owner, Trainer, Guest y Blocked**. Confirma con «Change X's access from A to B?» (inglés). Ejecuta **unshare + 500 ms + share**. | `:544-592, 618-650`; provider `:108-158`; `app_constants.dart:504` |
| Quitar acceso | Botón con basurero. Confirma con «Remove access for X?» y hace `DELETE /api/horse/:id/share/:userId`. | `:171-196, 593-611`; provider `:161-201` |
| Vacío | «No users yet» / «This horse hasn't been shared with anyone». **También sale cuando no hay red**, porque `getSharedUsers` devuelve `[]` ante cualquier error. | `:384-394`; `api_database_service.dart:1273-1276` |
| Error | «Error loading users» + reintentar. En la práctica no se alcanza, por la razón de la fila anterior. | `:333-382` |
| Agregar usuario por correo | **No existe en la UI.** `HorseUsersProvider.shareHorse` y `HorseProvider.shareHorse/unshareHorse` existen, pero nadie los llama. | provider `:204-245`; `horselist_provider.dart:453-564` |

---

### 6. Compartir caballo por enlace — `HorseDialogShare`

**Cómo se llega:** con el botón Compartir de la cabecera de la tarjeta (visible para todos) o desde GO LIVE cuando el caballo no está compartido (`chronometer_page.dart:2884-2920`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera | `shareHorse`, nombre, botón X y `HorseHeader` en blanco. | `horse_dialogshare.dart:84-112` |
| Nivel de acceso | `selectAccessLevel` y `chooseAccessLevelMessage`. Opciones: `guestAccess` «Acceso de Invitado» (solo lectura), `trainerAccess` «Puede ver, entrenar y modificar…» y `ownerAccess` «Acceso completo…». Por defecto Guest. **No depende de mi propio acceso.** | `:36, 41-45, 114-180` |
| No / Generar | `no` con contorno rojo y `generateLink` «Generar» con check. | `:281-312` |
| Generar | Crea `Uuid v4` como `referenceId` y llama `shareHorseLink`: primero `syncHorse`, luego encola `sharehorse CREATE` y `syncShareHorse` (`POST /api/horse/:id/shared-link {referenceId, accessType}`). Arma `{baseUrl}/api/horse/share?ref={uuid}`. | `:315-359`; `horse_repository.dart:666-723`; `sync_service.dart:1114-1138` |
| Éxito | `shareLinkGenerated`, `horseSharedSuccessfullyWith`, `referenceLabel`, el enlace seleccionable, `copyLink` y `share`, y `done`. | `:182-279` |
| Compartir | **iOS:** captura una tarjeta invisible (logo, `HorseHeader`, nivel, `tapLinkToViewDetails`, `sharedViaEquitime`) y la comparte como PNG con texto. **Android:** solo texto (`checkOutThisHorse`, nivel y enlace). | `:368-444, 470-609` |
| Error | «Failed to generate share link: $error», con la excepción a la vista. | `:351-354` |

---

### 7. Compartir workout por enlace — `WorkoutDialogShare`

**Cómo se llega:** desde el historial del caballo (`horseworkouts_page.dart:136-196`), el carrusel y el calendario (área de workouts).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera | `shareWorkout`, «Caballo - fecha» o `noHorseAssigned` «Sin Caballo Asignado», y chips de tiempo, distancia y tipo. | `workout_dialogshare.dart:94-142` |
| Qué se comparte | Interruptores: Información básica (encendido), Notas de voz (si hay audios), Fotos (si hay), Videos (si hay) y Más información. | `:158-203` |
| Sí | Deshabilitado si no hay nada marcado. | `:315-347` |
| Generar | Si el workout no está sincronizado, primero `syncWorkout` (y **corta si falla**). Luego encola `shareworkout` y `syncShareWorkout`; si falla, `syncFailedRetry` «Sincronización fallida. Por favor intenta nuevamente.». Enlace `{baseUrl}/api/workout/share?ref={uuid}`. | `:350-410`; `workout_repository.dart:384-470` |
| Compartir | En iOS va la tarjeta PNG con los elementos compartidos; en Android, solo texto. | `:419-734` |

---

### 8. Enlaces universales y deep links

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Paquete | `app_links ^6.4.1`. | `pubspec.yaml:84` |
| Inicio | `DeepLinkService().initialize` en `main()`, **antes de `runApp`**: procesa `getInitialLink()` y escucha `uriLinkStream`. Guarda el manejador global en `ContextUtility.deepLinkHandler`. | `main.dart:189-199`; `deep_link_service.dart:29-53` |
| Hosts aceptados | `api.echronometer.gelfensteinfarm.com` y el heredado `api.eworkout.stalliscorp.com` (sic: «stalliscorp»). Solo `https`. | `deep_link_service.dart:125-136` |
| Tipos | `/api/workout/share` → `workout_share`; `/api/horse/share` → `horse_share`; `/api/user/email` → `email_verification` (rama que no hace nada). Exige `?ref=`. | `deep_link_service.dart:139-168`; `main.dart:884-905` |
| Sin sesión | Si faltan `wa_idUser` o `wa_token`, guarda el enlace en `pending_deep_link` (almacén seguro) y avisa «Please log in to view shared content» (inglés). | `main.dart:813-846`; `deep_link_service.dart:65-83` |
| Correo sin verificar | Guarda el enlace y lleva a `/emailverification`. | `main.dart:849-857, 402-414` |
| Enlace pendiente | **Solo se consume después de iniciar sesión** (manual o biométrico), a los 1,5 s. No se consume al terminar la verificación del correo ni se borra al cerrar sesión. | `signin_page.dart:114, 154, 163-184`; `deep_link_service.dart:87-100` |
| Enlace de caballo | Spinner, `GET /api/horse/share?ref=`, toma `horse`, `sharedBy` (texto JSON o mapa) y `accessType` (por defecto Guest). Si el caballo ya está en local: «You already have "X" in your list!»; si no, `saveSharedHorse` (con `syncStatus=synced` e `isNew=1`) y «Horse "X" added successfully!». Al final, `pushNamed('/horselist')`. | `main.dart:921-1050`; `horse_repository.dart:610-660` |
| Enlace de workout | `GET /api/workout/share?ref=`. Si no existe en local, `createWorkoutWithTimes`; si existe, no lo sobrescribe. Crea `userhorseworkout_local` (marcado como sincronizado, sin encolar), abre `/workoutcarousel` y avisa «Workout loaded successfully!». | `main.dart:1053-1229`; `workout_repository.dart:850-893` |
| Errores | «Error loading shared horse: $e» y «Error loading shared workout: $e», con la excepción a la vista. | `main.dart:1043-1049, 1222-1228` |
| Android | Dos `intent-filter autoVerify="true"` con `path` exacto `/api/workout/share` y `/api/horse/share` sobre el host nuevo. `flutter_deeplinking_enabled=false`. | `AndroidManifest.xml:111, 139-159` |
| iOS | `applinks:api.echronometer.gelfensteinfarm.com` en `Runner.entitlements`. `FlutterDeepLinkingEnabled=false`. | `ios/Runner/Runner.entitlements`; `Info.plist:35-36` |
| assetlinks | `assetlinks.json` en la raíz del repo: `handle_all_urls`, `com.stelliscorp.eworkout`, 1 huella SHA-256 [credencial omitida]. El AASA **no está en el repo**; se sirve desde el droplet (NO VERIFICADO EN CÓDIGO, `lectura_231/lote_11_CLAUDE.md:100`; `lote_09.md:128-129`). | `assetlinks.json` |

---

### 9. El caballo «Unassigned» y los workouts sin caballo

| Elemento | Qué hace | Fuente |
|---|---|---|
| Representación | Un workout sin caballo lleva `idHorse = ''`. El UUID cero que viene del servidor se normaliza a `''` en la sync inicial. | `initial_sync_service.dart:231-235`; `workout_repository.dart:773-780` |
| Registro en el servidor | Existe el caballo «Unassigned Horse» con UUID cero, creado por la migración (NO VERIFICADO EN CÓDIGO, `lote_05.md:56`; `lote_12_droplet.md:97`). | — |
| En la lista de caballos | **No aparece.** No hay tarjeta Unassigned: la consulta exige `userhorse`. | `horse_repository.dart:48, 137-139` |
| En el cronómetro | Primera opción `unassigned` «No Asignado» del selector (id `''`). Si no se elige ninguno, se crea un workout unassigned. GO LIVE lo rechaza con «"Unassigned" cannot be used for streaming.» | `chronometer_page.dart:849-852, 1668, 2851-2860, 3823-3828, 4103-4106` |
| Color propio de Unassigned | La preferencia `unassignedHorseColor` (por defecto `Unassigned` #3A4DB0) se elige en `CmpPreferences`. Colorea el `TimerClock` (gif `horse_running_unassigned_*`), el carrusel (allí el valor por defecto es «Grey / Roan») y el **color inicial de un caballo nuevo**. | `cmp_preferences.dart:28-29, 158-178`; `timerclock.dart:103-105`; `workout_carousel_page.dart:2791-2812`; `horsedetails_provider.dart:22-23, 223-254` |
| Carrusel | Workouts sin caballo siempre accesibles. Con caballo, botones de acción solo para el creador. El selector de caballo se puede editar solo si no hay caballo y, una vez asignado, queda de solo lectura (NO VERIFICADO EN CÓDIGO a fondo, `lote_08.md:88`). Comentarios: creador o `isVisibleComments`. | `workout_carousel_page.dart:1150-1153, 2181-2197`; `workout_carousel_provider.dart:256-268` |
| Nombres | Calendario `'Unassigned'`, Trends `'UNASSIGNED'` → `unassigned`, modelo «Not assigned» / «Unassigned horse» (inglés), compartir `noHorseAssigned`. | `calendar_repository.dart:93`; `trends_page.dart:698-699`; `mdl_workoutdetails.dart:181-193`; `workout_dialogshare.dart:113` |
| `customColor` por caballo | La columna `userhorse.customColor` se lee y se sincroniza, pero **ninguna pantalla deja editarla**. El «color propio» real es `horse.color`, la preferencia `unassignedHorseColor` y `workout.customColor`. | `horse_repository.dart:110, 315, 640`; grep de `customColor` |

---

## MATRIZ DE PERMISOS «acción × tipo de acceso»

**Cómo calcula la app los permisos** (`mdl_horsedetails.dart:170-180`; `mdl_horsewithdetails.dart:121-124`):

- `canModify` = owner **o trainer** o admin, comparando en minúsculas.
- `canTrain` = trainer, owner o admin.
- `canEdit` = `canModify && horse.status == 1`.
- `canView` = `accessType != 'blocked'`: deja pasar a `Suspended`, pero ninguna pantalla lo usa.
- `isBlockedAccess` = `'Blocked' || 'Suspended'`, que se comparan con mayúscula inicial (`app_constants.dart:512-514`).
- `Viewer` y `Administrator` **solo existen como texto en pantalla** (`accessTypeDisplayName`). Ningún flujo los asigna y la base solo admite Owner, Trainer, Guest, Blocked y Suspended (`app_constants.dart:508`). `Jockey` aparece en la documentación de la v1, pero no en el código (`lote_01.md:199`).

Leyenda: ✅ puede · ❌ no puede / no ve · ⚠️ puede, pero no debería (defecto) · — no aplica. «Sin sesión» = sin `wa_idUser`/`wa_token`.

### A. En la app (cliente)

| # | Acción | Owner | Trainer | Guest | Blocked / Suspended | Sin sesión | Fuente |
|---|---|---|---|---|---|---|---|
| 1 | Ver el caballo en la lista | ✅ | ✅ | ✅ | ✅ (pie rojo) | ❌ | `horse_repository.dart:48, 137-139`; `horselist_page.dart:1461-1490` |
| 2 | Abrir el historial (tap o contador) | ✅ | ✅ | ✅ | ⚠️ ve **todos** los workouts, también los posteriores al bloqueo | ❌ | `horselist_page.dart:236-248, 310-322`; `horse_repository.dart:936-943` |
| 3 | Entrenar con tap o doble tap → cronómetro | ✅ | ✅ | ❌ diálogo | ❌ diálogo | ❌ | `horselist_page.dart:249-279`; `mdl_horsedetails.dart:178-180` |
| 4 | Ejecutar un workout agendado (ícono naranja) | ✅ | ✅ | ❌ diálogo (el ícono se ve) | ❌ diálogo | ❌ | `horselist_page.dart:281-308, 1033-1052` |
| 5 | Elegir el caballo en el cronómetro o al agendar | ✅ | ✅ | ❌ (filtrado) | ❌ (filtrado) | — | `chronometer_page.dart:831-839`; `calendar_addevent.dart:161-169` |
| 6 | Botón Agendar (Calendario) en la tarjeta | ✅ | ✅ | ❌ | ❌ | — | `horselist_page.dart:1400-1410` |
| 7 | Tendencias del caballo | ✅ | ✅ | ❌ (sin botón) | ❌ | — | `horselist_page.dart:1386-1397, 1492-1510` |
| 8 | Editar los datos del caballo | ✅ | ✅ | ❌ | ❌ | — | `horselist_page.dart:1413-1423`; `mdl_horsewithdetails.dart:121` |
| 9 | Cambiar **mi** acceso (Owner↔Trainer) al editar | ✅ | ⚠️ puede subirse a Owner | — | — | — | `horsedetails_provider.dart:97-101`; `horsedetails_page.dart:751-760` |
| 10 | Eliminar el caballo (botón o deslizar) | ✅ | ⚠️ ✅ | ❌ | ❌ | — | `horselist_page.dart:765, 1440-1450` |
| 11 | Abrir Usuarios del caballo | ✅ | ✅ | ❌ | ❌ | — | `horselist_page.dart:1427-1437` |
| 12 | Cambiar el acceso de otro usuario (también a Owner o Blocked) | ✅ | ⚠️ ✅, también a un Owner | ❌ | ❌ | — | `horseusers_page.dart:200, 544-592` |
| 13 | Quitar el acceso a otro usuario | ✅ | ⚠️ ✅ | ❌ | ❌ | — | `horseusers_page.dart:593-611` |
| 14 | Generar un enlace del caballo como **Guest** | ✅ | ✅ | ⚠️ ✅ | ⚠️ ✅ | ❌ | `horselist_page.dart:991-1006`; `horse_dialogshare.dart:41-45` |
| 15 | Generar un enlace del caballo como **Trainer u Owner** | ✅ | ⚠️ ✅ (Owner) | ⚠️ ✅ | ⚠️ ✅ | ❌ | ídem |
| 16 | Marcar favorito | ✅ | ✅ | ✅ | ✅ | ❌ | `horselist_page.dart:1009-1027` |
| 17 | Historial: ver detalle o multimedia | ✅ | ✅ | ✅ | ✅ | — | `horseworkouts_page.dart:918-944` |
| 18 | Historial: compartir un workout por enlace | ✅ | ✅ | ⚠️ ✅ | ⚠️ ✅ | — | `horseworkouts_page.dart:928-934` |
| 19 | Historial: borrar un workout o gestionar su multimedia | ✅ | ✅ | ❌ | ❌ | — | `horseworkouts_page.dart:232, 250, 947-955` |
| 20 | Historial: ver comentarios | ✅ | ✅ | ✅ (sin mirar `isVisibleComments`) | ✅ | — | `horseworkouts_page.dart:707-722, 1106-1120` |
| 21 | Carrusel: botones de acción del workout | ✅ | ✅ | ❌ (salvo que sea el creador) | ⚠️ ✅ en workouts **anteriores** al bloqueo; ❌ en los posteriores (ocultos) | — | `workout_carousel_provider.dart:256-300` |
| 22 | Carrusel: ver comentarios | ✅ | ❌ si no son visibles (ni siendo Trainer) | ❌ si no son visibles | según `isVisibleComments` | — | `workout_carousel_page.dart:2200-2210` |
| 23 | Carrusel: lista de la sesión | ✅ | ✅ | ✅ | ❌ **todos** excluidos (contradice la fila 21) | — | `workout_carousel_page.dart:1155-1167` |
| 24 | Del carrusel al historial del caballo | ✅ | ✅ | ✅ | ❌ toast `noPermissionToTrain` | — | `workout_carousel_page.dart:1957-2030` |
| 25 | GO LIVE (transmitir) | ✅ si hay ≥2 activos | ✅ si hay ≥2 activos | ❌ (no puede elegir el caballo) | ❌ | — | `horse_repository.dart:1178-1217`; `chronometer_page.dart:2880-2920` |
| 26 | Abrir un enlace de caballo o workout | ✅ | ✅ | ✅ | ✅ | ⏸ se guarda para después del login | `main.dart:813-846` |
| 27 | Workout sin caballo: editar o ver botones | solo el creador | solo el creador | solo el creador | — | — | `workout_carousel_provider.dart:256-268` |

### B. En el backend (según `lectura_231`, NO VERIFICADO EN CÓDIGO)

| Acción | Regla | Fuente |
|---|---|---|
| Editar un workout o agregar lapsos | `checkWorkoutPermission` exige Owner o Trainer. Quien no tiene `userhorse` cuenta como Guest por `COALESCE`. Devuelve 403 aunque el workout no exista. | `lote_04.md:145`; `lote_07.md:65, 150` |
| Sincronizar lapsos | Además exige una fila en `userhorseworkout` (si no, 403). | `lote_05.md:85` |
| Cambiar el propio `accessType` (`POST /:id/access-type`) | Owner o Trainer desde el 23-12-2025; antes solo Owner. La ruta solo está montada en el droplet. | `lote_07.md:151, 200`; `lote_12_droplet.md:183-186` |
| Ver workouts (`searchWorkouts`) | Fila en `userhorseworkout`, o acceso no bloqueado en `userhorse`, o bloqueado con `w.date < uh.registerDate`, o `shareworkout` dirigido a él, o workout sin caballo creado por él. | `lote_08.md:96-104` |
| Lista de caballos | `totalUsersBlocked` cuenta Blocked y Suspended. Orden: `isFavorite DESC, isNew DESC, registerDate DESC`. Si no hay caballos, 404. `pageSize` máximo 100. | `lote_01.md:76-86` |
| Usuarios del caballo | `shared-users` devuelve solo usuarios con `u.status=1`. | `lote_04.md:110` |
| Consumir un enlace de caballo | `GET /api/horse/share` con `optionalAuth`. Con usuario inserta `userhorse` con el `accessType` del enlace, `isNew=1` y `createdBy`, **solo si no existía**, y agrega al usuario al CSV `userShared`. | `lote_02.md:119`; `lote_12_droplet.md:30, 181` |
| Consumir un enlace de workout | Solo agrega al usuario al CSV de `shareworkout`; no crea la relación usuario-workout. | `lote_02.md:120`; `lote_10.md:104-110` |
| Crear un enlace del caballo con nivel X | **Desconocido:** no consta si el backend valida que quien comparte tenga al menos ese nivel. | — (abierto) |
| Borrar el caballo, compartirlo con un usuario o quitarle el acceso | **Desconocido:** no consta qué acceso exige el backend. | — (abierto) |

---

## Reglas de negocio en el código (con fuente)

1. **Un permiso revocado se bloquea, no se borra.** `syncHorsePermissions` compara los caballos locales con `POST /api/horse/search` (página 1, 100 por página). Lo que falta en el API pasa a `accessType='Blocked'`, salvo que `registerDate` tenga menos de 5 minutos (para proteger un caballo recién compartido) (`horse_repository.dart:998-1163`).
2. **Si el acceso cambió en el servidor, se actualiza en local**, salvo que la fila tenga cambios sin sincronizar (`syncStatus == 0`) (`horse_repository.dart:1122-1146`).
3. **Blocked = Suspended** (`app_constants.dart:502-514`). El selector ofrece 4 opciones (sin Suspended) (`:504`).
4. **Caballo nuevo = Owner**, o Trainer si así se eligió en el alta (`horse_repository.dart:293`; `horsedetails_provider.dart:54`). El acceso por defecto al leer es `Guest` (`horse_repository.dart:916`; `mdl_horsedetails.dart:58`).
5. **Caballo compartido = al menos 2 usuarios activos** según el API, sin contar bloqueados. Es requisito para GO LIVE (`horse_repository.dart:1178-1217`).
6. **Un caballo recibido por enlace** se guarda con `syncStatus=synced` e `isNew=1`; no se duplica si ya existe (`horse_repository.dart:610-660`; `main.dart:984-1024`).
7. **Borrar un caballo** = `horse_local.status=0` y `horse DELETE` encolado. No toca `userhorse` ni los workouts (`horse_repository.dart:432-470`).
8. **Favorito** = `userhorse_local.isFavorite` + `POST /api/horse/:id/favorite {isFavorite: bool}` (`horse_repository.dart:503-545`; `sync_service.dart:1174-1183`).
9. **Los workouts de un caballo** se cargan si los creó el usuario o si tiene una fila en `userhorseworkout_local`, sin mirar el acceso (`horse_repository.dart:936-943`).
10. **Para compartir, el caballo y el workout tienen que estar en la nube.** El caballo se sincroniza «si puede» y el workout de forma obligatoria (`horse_repository.dart:686-693`; `workout_repository.dart:410-420`).
11. **El enlace** es `{ApiConstants.baseUrl}/api/{horse|workout}/share?ref={uuid v4}` (`horse_dialogshare.dart:322, 336-337`; `workout_dialogshare.dart:357, 380-381`).
12. **La lista de usuarios** del caballo vive solo en el API, por privacidad (`horseusers_provider.dart:12-20`).
13. **Antes de entrar a la lista de caballos** se fuerza una sincronización completa (`horselist_page.dart:100-112`).

---

## Comportamiento sin red / con la cola de sincronización

| Acción | Sin red | Al volver la señal | Fuente |
|---|---|---|---|
| Abrir la lista | `syncNow` y `syncHorsePermissions` fallan en silencio y se muestra lo local, sin cambios de acceso. | Se aplican bloqueos o cambios en la próxima carga. | `horselist_page.dart:100-112`; `horse_repository.dart:1156-1162`; `api_database_service.dart:1144-1150` |
| Crear, editar, borrar o marcar favorito | Funciona: se escribe en local y se encola. | La cola sube. | `horse_repository.dart:293-545` |
| Foto del caballo | **Falla:** la subida es directa. En una edición, `mediaList` queda en null y **se pierde la foto anterior**. | — | `horsedetails_provider.dart:382-391, 524-610` |
| Cambiar mi acceso | Se encola. | `POST /access-type`. | `horse_repository.dart:385-429` |
| Generar el enlace del caballo | **Muestra un enlace que todavía no sirve**: `shareHorseLink` devuelve `true` aunque no se haya sincronizado. | La cola sube `sharehorse`; mientras tanto, quien lo abre recibe «Horse Not Available» (NO VERIFICADO EN CÓDIGO). | `horse_repository.dart:686-718` |
| Generar el enlace del workout | Falla con `syncFailedRetry`. | Hay que reintentar a mano. | `workout_dialogshare.dart:391-404` |
| Usuarios del caballo | Lista vacía con «No users yet» (engaña). Cambiar o quitar muestra un toast de error. | — | `api_database_service.dart:1273-1276`; `horseusers_provider.dart:144-155` |
| Borrar un workout desde el historial | Falla (solo API). **En línea borra en el servidor pero no en SQLite**: reaparece al volver. | — | `horseworkouts_provider.dart:124-150` |
| GO LIVE | `isHorseShared` = false y pide compartir. | — | `horse_repository.dart:1213-1216` |
| Abrir un enlace | Toast con la excepción cruda. | Hay que volver a tocar el enlace. | `main.dart:1036-1049, 1215-1228` |

---

## Deuda y defectos visibles en el código (con fuente)

**Permisos (los más graves):**

1. **Escalada por enlace.** Cualquiera (Guest, Blocked o Suspended) ve el botón Compartir y puede generar un enlace con acceso **Owner** (`horselist_page.dart:991-1006`; `horse_dialogshare.dart:41-45`). Que el backend lo impida es desconocido.
2. **Un Trainer se sube a Owner** desde Editar (`horsedetails_page.dart:753`; `horsedetails_provider.dart:97-101`). El backend lo permite desde el 23-12 (`lote_07.md:151`).
3. **Un Trainer** gestiona usuarios (puede bloquear o degradar a un Owner) y borra el caballo, porque `canModify` incluye a trainer (`mdl_horsedetails.dart:170-172`).
4. **Cambiar el acceso de un usuario no es atómico** (unshare, 500 ms, share). Si el segundo paso falla, el usuario pierde el acceso (`horseusers_provider.dart:121-128`).
5. **Bloqueos falsos.** `syncHorsePermissions` pide una sola página de 100: con más de 100 caballos, el resto queda bloqueado. Un caballo que no se pueda leer también se bloquea (`horse_repository.dart:1018-1022`; `api_database_service.dart:1131-1141`).
6. **Un bloqueado ve en el historial todos los workouts**, incluidos los posteriores al bloqueo (`horse_repository.dart:936-943`). El carrusel lo filtra con dos reglas que se contradicen (`workout_carousel_page.dart:1155-1167` frente a `workout_carousel_provider.dart:279-290`, que además le **muestra los botones de acción** en los workouts anteriores).
7. **Los comentarios** se muestran sin mirar `isVisibleComments` en el historial (`horseworkouts_page.dart:707-722`). En el carrusel solo el Owner los ve si no son visibles: el Trainer no (`workout_carousel_page.dart:2204-2210`).
8. **Mayúsculas y minúsculas:** `trends_repository.dart:33-34` compara con `'owner'` (el valor guardado es `Owner`), así que siempre da 0. `calendar_repository.dart:105, 210, 303` fija `'accessType': 'owner'`.

**Datos y flujo:**

9. **Borrar un workout desde el historial no toca SQLite** (`horseworkouts_provider.dart:131-136`).
10. **Si falla la subida de la foto al editar, se pierde la foto que había** (`horsedetails_provider.dart:382-391`).
11. **`isNew` nunca se limpia en local:** la insignia «Nuevo» y el fondo resaltado quedan para siempre (`markAsViewed` no tiene quién lo llame).
12. **`totalWorkouts` y `hasWorkouts` cuentan los agendados.** Un caballo con solo agendados abre un historial vacío, y su contador dice «1» (`horse_repository.dart:165-166`; `horseworkouts_provider.dart:46-48`).
13. **El aviso de usuarios bloqueados nunca sale**: en local `totalUsersBlocked` es 0 (`horse_repository.dart:116`).
14. **Las píldoras** de favoritos y agendados cuentan solo la página cargada (`horselist_page.dart:603-613`).
15. **El aviso de «agendado con éxito»** solo sale cuando falla la recarga (`horselist_page.dart:1580-1587`).
16. **Al crear un caballo desde el FAB, la lista no se recarga**: no hay callback (`cmp_floatingactionbutton.dart:68-71`). Probable; no se verificó ejecutando.
17. **`fullPedigree` está invertido** si falta el padre: escribe «by {dam}» (`mdl_horse.dart:204`).
18. **La consulta local ordena por nombre**, no por favoritos y nuevos como el API (`horse_repository.dart:140`).
19. **`HorseTrendsProvider.recentWorkouts` incluye agendados** en el gráfico y en la lista (`horsetrends_provider.dart:141-151`).
20. **Al recibir un caballo que ya existe**, su `accessType` local no se actualiza (`main.dart:984-995`).
21. **El enlace pendiente** no se consume después de verificar el correo, no se borra al cerrar sesión y puede pasar a otra cuenta (`deep_link_service.dart:65-100`; `signin_page.dart:163-184`; `main.dart:849-857`).
22. **Carrera en el arranque en frío:** el enlace se procesa antes de `runApp`, con 500 ms de espera fija (`main.dart:189-199, 863-869`).
23. **Llaves de almacenamiento inconsistentes:** `wa_idUser` en los enlaces, `wa_userId` en los avisos y `userId` en el badge (`main.dart:45, 82, 818`).
24. **Borrar un caballo** deja sus workouts con un `idHorse` que no resuelve (`getHorseById` filtra `status = 1`), y se ven como «sin caballo» (`workout_repository.dart:786-790`).

**Código muerto y estilo:**

25. **Código muerto:** `HorseDropdownHorseFilter` (sin referencias), `HorseProvider.shareHorse/unshareHorse/cleanupInvalidHorses`, `HorseUsersProvider.shareHorse`, `getSharedUsersLocal`, `canView`, la ruta `/horseworkout` y las analíticas de `HorseDetails` (`activityLevel`, etc.).
26. **`unshareHorse` del repositorio borra la fila** `userhorse_local`, al contrario de la regla de bloquear (`horse_repository.dart:726-766`). No se usa.
27. **Textos fijos en inglés**, fuera de l10n: los mensajes de los proveedores, «Born:», «Age: Unknown», «Unnamed horse», «by … out of …», «Manage Users», «No users yet», «All trends loaded», los KPI «Age/Completed/Scheduled», «Wind/Humidity», «Please log in…», «Horse "X" added…», los errores de validación y los diálogos de cambio de acceso.
28. **Excepciones a la vista del usuario** en los toasts (`horse_dialogshare.dart:353`; `main.dart:1046, 1225`; `horsedetails_provider.dart:485`).
29. **Diseño:** shimmer en todas las esperas; botones de solo ícono de 50 px sin texto; `Icons.camera_alt`, `photo_library` y `help_outline` de Material; colores fijos (`Colors.red.shade600`, `0xFF8D6E63`, `_luxuryColors`); el diálogo de compartir no es una hoja modal; «No» rojo en lugar de «Cancelar» con contorno.
30. **El selector de nacimiento empieza en el año 2000** (`horsedetails_page.dart:182`).

---

## Discrepancias doc vs código

| Documento | Dice | Código | Vale |
|---|---|---|---|
| `lote_09.md:127` | `_handleDeepLink` en `main.dart:518-578` navega al caballo con `/horselist {horseId}`. | Está en `main.dart:792-915` y hace `pushNamed('/horselist')` **sin argumentos** (`:1026`). | Código |
| `lote_01.md:96-101` | Universal Links v1.8.6 en `utils.dart`/`modulecontroller.dart`, con patrones `/share/workout/<id>`, `/email/<id>` y `/share/horse/<id>`. | Solo `/api/{workout\|horse}/share?ref=` en `deep_link_service.dart:139-158`. El tipo `/email` ya no existe. | Código (lo de 2025 es de la v1) |
| `lote_04.md:113` | Plan de `https://echronometer.app/horse/{id}`. | El host es `api.echronometer.gelfensteinfarm.com` (`deep_link_service.dart:126`). | Código |
| `lote_02.md:118` | Consumir el enlace pide `checkauth`. | La app manda el token si lo tiene; el droplet usa `optionalAuth` (`lote_12_droplet.md:181`). | Droplet (NO VERIFICADO EN CÓDIGO) |
| `lote_01.md:85` | El API ordena por favorito y nuevo. | El orden local es por nombre (`horse_repository.dart:140`). | Código, para lo que ve el usuario |
| `lote_01.md:199-201` | Valores Owner, Trainer, **Jockey**, Guest, Blocked y Suspended; Guest/Jockey solo ven `userhorseworkout`. | No existe Jockey. Guest ve en el historial todo lo que trae `userhorseworkout_local` o lo que creó. | Código |
| `lote_09.md:148` | «Guest solo ve». | Guest además comparte el caballo (con cualquier nivel) y comparte workouts. | Código |
| `lote_11_CLAUDE.md:109` | «El bloqueado solo ve workouts anteriores al bloqueo.» | Solo se cumple en el proveedor del carrusel. El historial y la sesión del carrusel aplican otras reglas (defecto 6). | Código |
| `lote_04.md:111` | `_handleHorseShare` hace upsert de `horse_local`. | Si ya existe, no hace nada: ni upsert ni actualizar el acceso (`main.dart:984-995`). | Código |
| `lote_08.md:88` | 4 opciones en el selector y 5 en la base. | Correcto. Pero el alta y la edición del caballo solo ofrecen Owner y Trainer (`horsedetails_page.dart:753`). | Los dos |
| `lote_11_CLAUDE.md:100` | El receptor del workout guarda «permiso en `userhorseworkout_local`». | Es cierto, pero marcado como sincronizado y sin encolar (`workout_repository.dart:884`). Si cambia de teléfono, depende de `shareworkout` en el servidor. | Código |

---

## Propuesta para la 2.5 por elemento (PROPUESTA: decide Luis)

| Elemento | Propuesta | Cómo / por qué |
|---|---|---|
| Lista con búsqueda en 5 campos y filtro de favoritos | **Conservar** | Con drift y paginación. El orden debe igualar al API: favoritos, nuevos, nombre. |
| Píldoras de resumen | **Mejorar** | Contar sobre el total con un COUNT en drift, no sobre la página. |
| Tap, doble tap y calendario naranja → cronómetro | **Conservar** | Con regla única `canTrain`. El doble tap se documenta en la ayuda. |
| Contador de workouts | **Mejorar** | Que cuente solo los ejecutados y muestre los agendados aparte. |
| Insignia «Nuevo» | **Mejorar** | Limpiar `isNew` al abrir el caballo y sincronizarlo. |
| Pie de acciones según el acceso | **Mejorar** | Botones de 38×38 con ícono y texto (regla de diseño); acciones secundarias en una hoja «Más». |
| Pie del bloqueado | **Mejorar** | Mostrar la fecha real del bloqueo (`userhorse.registerDate`), no `lastAccessDate`. |
| Deslizar para eliminar | **Conservar** | Solo para el Owner (ver Preguntas). Confirmación en rojo. |
| Alta y edición del caballo | **Conservar** | Con foto en la cola local (subida diferida) sin perder la anterior; validaciones en l10n. |
| «Mi tipo de acceso» en el formulario | **Proponer retirar** | Que nadie cambie su propio nivel. Lo cambia un Owner desde Usuarios. |
| Historial del caballo | **Conservar** | Borrar en local primero y luego la cola. Respetar `isVisibleComments` y el corte por fecha de bloqueo. |
| Tendencias del caballo | **Conservar** | Excluir los agendados; textos en l10n. ¿Abrirlas también al Guest? (Preguntas) |
| Usuarios del caballo | **Conservar** | Cambio de acceso atómico (un endpoint). Mostrar «sin conexión» en lugar de «sin usuarios». |
| Agregar usuario por correo | **Proponer retirar** | No existe en la UI; es código muerto. O implementarlo, si Luis lo quiere. |
| Compartir caballo por enlace | **Mejorar** | Solo los niveles ≤ al mío, validado también en el backend. Hoja modal. Si no hay red, «se generará al tener conexión» en vez de un enlace muerto. |
| Compartir workout por enlace | **Conservar** | Con las opciones por tipo de media; tarjeta PNG también en Android. |
| Tarjeta PNG solo en iOS | **Mejorar** | Usarla en las dos plataformas. |
| Enlace pendiente antes del login | **Mejorar** | Consumirlo también después de verificar el correo y después de la sync inicial; borrarlo al cerrar sesión; caducidad. |
| Deep links (`app_links`, AASA, assetlinks) | **Conservar** | Mismos hosts y rutas para no romper enlaces ya enviados. Quitar el host heredado si Luis confirma que no hay enlaces vivos. |
| Navegar a `/horselist` tras aceptar un caballo | **Mejorar** | Abrir el caballo recibido o resaltarlo. |
| Rama `email_verification` del parser | **Conservar como está** | Decisión documentada en `main.dart:884-905`. |
| Workouts sin caballo (`idHorse=''`) | **Conservar** | Regla «solo el creador». El UUID cero no entra a drift. |
| Preferencia `unassignedHorseColor` | **Conservar** | Unificar el valor por defecto (el carrusel usa «Grey / Roan»; el resto, «Unassigned»). |
| `userhorse.customColor` | **Proponer retirar o implementar** | Hoy no se edita en ninguna parte. |
| Bloquear en lugar de borrar al revocar | **Conservar** | Paginar `syncHorsePermissions` completo; no bloquear por un error de lectura. |
| GO LIVE exige caballo compartido | **Conservar** | Sin red, decir «sin conexión», no «comparte el caballo». |
| Código muerto y textos fijos | **Proponer retirar** | Todo a l10n; los mensajes del API traducidos por `code`. |

---

## Preguntas abiertas para Luis

1. **¿Qué puede hacer un Trainer?** Hoy puede editar el caballo, borrarlo, gestionar usuarios (incluso bloquear a un Owner), subirse a Owner y compartir con nivel Owner. ¿Se mantiene o se reserva para el Owner?
2. **Compartir según el nivel:** ¿puede un Guest compartir el caballo? Si puede, ¿solo como Guest? ¿Y un bloqueado no debería ver el botón?
3. **¿Borrar un caballo lo borra para todos o solo «me lo quita»?** ¿Quién puede hacerlo?
4. **Comentarios:** ¿el Trainer ve los comentarios no visibles? ¿Y el historial debe respetar `isVisibleComments` como el carrusel?
5. **El bloqueado**: ¿ve los workouts anteriores al bloqueo y además con botones de acción, como hace hoy el carrusel? ¿O solo lectura?
6. **Tendencias para el Guest:** hoy no tiene botón. ¿Se le abre en solo lectura?
7. **`customColor` por usuario y caballo:** ¿se implementa el color propio por caballo o se retira la columna?
8. **¿Se reactiva «Agregar usuario por correo»** (el endpoint existe) o compartir sigue siendo solo por enlace?
9. **Host heredado `api.eworkout.stalliscorp.com`:** ¿quedan enlaces vivos con él o se retira?
10. **Caducidad del enlace de caballo:** hoy no vence y cualquiera que lo tenga obtiene el acceso. ¿Se le pone vigencia o uso único?
11. **«Viewer» y «Administrator»:** aparecen solo como texto. ¿Se retiran del modelo de la 2.5?
