# Inventario 2.3.1 — Área 1: arranque, navegación y cuenta

Fecha del inventario: 2026-12-07 16:21 (hora de Costa Rica). Fuente de código: repo 2.3.1 de solo lectura,
`../../v2.0/eworkout`, `pubspec.yaml` `version: 2.3.1`. Las rutas `lib/...` son relativas a ese repo.

## Cómo leer este documento

- **El código manda.** Si una síntesis de `docs/lectura_231/` y el código difieren, vale el código y la diferencia
  queda en «Discrepancias doc vs código».
- Cada afirmación lleva `lib/ruta/archivo.dart:línea`. Lo que viene solo de documentos dice **NO VERIFICADO EN
  CÓDIGO** y cita el lote.
- «Inferido» significa que se deduce leyendo el código, pero no se probó en un teléfono. Esas cosas hay que
  certificarlas antes de usarlas como base.
- No hay credenciales en este documento. Las URL de los servidores se dejan como «[omitido]».
- Estas pantallas **no distinguen Owner, Trainer ni Guest**: esos permisos son por caballo y no se aplican aquí. Lo
  único que cambia el comportamiento es si hay sesión o no, y la verificación del correo.

---

## Archivos de código leídos completos

**Del área (31 de 34 completos):**

| Archivo | Líneas |
|---|---|
| `lib/main.dart` | 1263 |
| `lib/src/app.dart` | 79 |
| `lib/src/routes.dart` | 188 |
| `lib/src/modulecontroller.dart` | 225 |
| `lib/src/core/providers/user_provider.dart` | 1476 |
| `lib/src/features/splash/splash_page.dart` | 84 |
| `lib/src/features/loading/loading_page.dart` | 135 |
| `lib/src/features/onboarding/onboarding_page.dart` | 549 |
| `lib/src/features/onboarding/onboarding_provider.dart` | 149 |
| `lib/src/features/whats_new/features_page.dart` | 419 |
| `lib/src/features/whats_new/features_provider.dart` | 179 |
| `lib/src/features/auth/signin_page.dart` | 450 |
| `lib/src/features/auth/signup_page.dart` | 467 |
| `lib/src/features/auth/resetpassword_page.dart` | 256 |
| `lib/src/features/auth/email_verification_page.dart` | 362 |
| `lib/src/features/auth/widgets/auth_widgets.dart` | 266 |
| `lib/src/features/sync/initialsync_page.dart` | 289 |
| `lib/src/features/sync/initialsync_provider.dart` | 72 |
| `lib/src/features/profile/profile_page.dart` | 679 |
| `lib/src/features/profile/profile_provider.dart` | 621 |
| `lib/src/features/profile/data/profile_repository.dart` | 294 |
| `lib/src/features/settings/settings_page.dart` | 726 |
| `lib/src/features/settings/settings_provider.dart` | 73 |
| `lib/src/features/more/more_page.dart` | 304 |
| `lib/src/features/more/more_provider.dart` | 34 |
| `lib/src/features/help/help_page.dart` | 570 |
| `lib/src/features/help/help_provider.dart` | 201 |
| `lib/src/features/artgallery/artgallery_provider.dart` | 307 |
| `lib/src/features/notifications/notifications_provider.dart` | 353 |
| `lib/src/components/cmp_preferences.dart` | 388 |
| `lib/src/components/cmp_supportandsuggestions.dart` | 308 |

**Del área, leídos en parte (3):**

- `lib/src/features/artgallery/artgallery_page.dart` (718): líneas 1-588 completas; el resto (589-718, la tarjeta) por búsqueda.
- `lib/src/features/notifications/notifications_page.dart` (913): constructor, carga, toque, navegación, pie de tarjeta y colores.
- `lib/src/features/notifications/data/notification_repository.dart` (460): consultas, marcar leída, borrar, cola y `saveStreamNotification`.

**De apoyo, leídos completos:** `lib/src/core/providers/general_provider.dart` (130), `lib/src/services/local_auth_service.dart` (231),
`lib/src/components/cmp_bottomnavigationbart.dart` (170), `lib/src/components/cmp_drawer.dart` (331) y `lib/src/components/cmp_appbarmain.dart` (766).

**De apoyo, leídos en parte o solo buscados:** `api_database_service.dart` (líneas 93-345, 405-845 y 2029-2041 de 2151),
`initial_sync_service.dart` (30-175 y 560-600), `mdl_user.dart` (`needsEmailVerification`), `cmp_permission.dart`,
`cmp_floatingactionbutton.dart`, `cmp_networkstatusbanner.dart`, `cmp_customlanguagedropdown.dart`, `cmp_dialog.dart`,
`cmp_custompageroute.dart`, `deep_link_service.dart`, `push_notification_service.dart`, `weather_service.dart`,
`sync_service.dart` y `local_notification_service.dart`. También `lib/l10n/intl_es.arb`, para los textos en español.

**Síntesis consultadas:** `lectura_231/lote_01, 03, 05, 06, 08, 09, 10, 11`.

---

## 1. Arranque y decisión de pantalla inicial

### 1.1 `main()`: lo que pasa antes de dibujar nada (`lib/main.dart:105-303`)

El orden es estricto. Cada `await` retrasa la primera pantalla.

1. En **Android**, modo `immersiveSticky` (barras ocultas) con barras transparentes (`main.dart:118-135`). No se fija la orientación.
2. `FlutterNativeSplash.preserve`: la splash nativa sigue visible (`main.dart:138`).
3. `connectivityController.init()` y `syncService.initialize()` (`main.dart:141-145`). El motor arranca **antes** de saber si hay sesión.
4. Se pide el permiso de insignia en iOS y se llama **`flutterLocalNotificationsPlugin.cancelAll()`** (`main.dart:148-159`). Ver el defecto D-3.
5. Migración de una sola vez `FixWorkoutTypes.run()` (`main.dart:162-167`).
6. Firebase, `PushNotifications.initializeNotifications()` y `LocalNotificationService.init()` (`main.dart:171-180`).
   Firebase **pide el permiso de notificaciones al arrancar** (`push_notification_service.dart:51`).
7. `_resetBadgeIfNeeded()` (`main.dart:183`). Lee la clave `userId`, que nadie escribe (D-4).
8. `WeatherService.initializePermissions()`: **pide la ubicación al arrancar** si estaba en `denied` (`main.dart:186`, `weather_service.dart:43-48`).
9. Se registra el manejador de enlaces profundos (`ContextUtility.deepLinkHandler`) y se inicia `DeepLinkService` (`main.dart:191-198`).
10. `_cleanupOldSystemNotifications()`: limpieza de una sola vez de las notificaciones de la v1, con la marca `hasCleanedNotifications_v2` (`main.dart:202`, `:1232-1259`).
11. Oyentes del toque en una notificación local, de FCM en segundo plano, de FCM al abrir y de FCM en primer plano (`main.dart:205-273`).
12. `getInitialMessage()`: si la app se abrió desde una notificación push con la app cerrada, se navega **2 s después** (`main.dart:276-291`).
13. `runApp(const App())` y la splash nativa se quita **1 s después** (`main.dart:297-302`).

Los pasos 6-12 van dentro de un solo `try`: si falla Firebase, se saltan los oyentes y los enlaces profundos, y la
app arranca igual (`main.dart:292-294`).

### 1.2 `App` (`lib/src/app.dart`)

- Crea dos providers globales: `UserProvider` y `GeneralProvider` (`app.dart:53-59`).
- Dibuja `ModuleController` y, encima, `CmpNetworkStatusBanner` en un `Stack` (`app.dart:67-73`).
- Observa el ciclo de vida, pero no hace nada en ninguna fase (`app.dart:31-42`).

### 1.3 `ModuleController`: la decisión exacta (`lib/src/modulecontroller.dart`)

`_initialize()` corre después del primer cuadro (`modulecontroller.dart:44`, `:62-88`):

1. `generalProvider.initializeLanguage()`: lee `wa_language` (por defecto `en`) y `wa_isonboarding` (`general_provider.dart:47-66`).
2. `_runSyncQueueMigration()`: dos migraciones de una sola vez, con las marcas `sync_queue_lap_format_migrated` y
   `bad_laps_cleaned_up_v3` (`modulecontroller.dart:100-136`).
3. `userProvider.checkAuthStatus()` (sección 1.4).
4. `_isInitialized = true`. Si algo falla, se marca igual y la app sigue (`modulecontroller.dart:82-87`).

`MaterialApp.home` se decide así (`modulecontroller.dart:169-223`):

```
!_isInitialized  o  isOnboarding == null      -> SplashPage
isOnboarding == true                          -> OnboardingPage (con OnboardingProvider)
isLoggedIn != true                            -> SignInPage
currentUser.needsEmailVerification            -> EmailVerificationPage   (gate, va antes del sync a propósito)
needsInitialSync                              -> SignInPage   ("se queda en SignIn, que navegará")
en cualquier otro caso                        -> Chronometer
```

- `isOnboarding` vale `true` si la clave `wa_isonboarding` es `null` (primera instalación) o `'true'` (`general_provider.dart:53-54`).
- `onUnknownRoute` lleva a `SignInPage` (`modulecontroller.dart:164`).
- Tema: Material 3, fuente Poppins, semilla `kPrimaryColor`, `ThemeMode.system` (`modulecontroller.dart:144-153`).
- Idioma: `generalProvider.currentLocale`, con los delegados de `S` (`modulecontroller.dart:155-162`).
- Al volver de segundo plano solo se escribe en el log. **El auto-login se eliminó** (`modulecontroller.dart:54-59`, `:93-97`).
- **Rama `needsInitialSync` → `SignInPage`:** esa pantalla **no navega sola**. Solo navega cuando el usuario pulsa
  «Iniciar Sesión» (`signin_page.dart:71-118`). En un arranque en frío con `initialSyncCompleted != 1`, el usuario cae
  en el login aunque tenga sesión (D-9).

### 1.4 `checkAuthStatus()`: cómo se decide «hay sesión» (`user_provider.dart:272-393`)

En orden:

1. Lee `wa_idUser` y `wa_token` del almacenamiento seguro. Si alguno es `null` o vacío → `isLoggedIn = false` (`:281-323`).
2. Busca el usuario en `user_local`. Si no está → `false` (`:331-344`).
3. **Valida el token contra el servidor con `GET /api/user/me`** (`:350`, `:396-453`).
   - Si la respuesta no trae `user.id`, o hay **cualquier excepción (también la falta de red)** → `false`, **y se borran `wa_token` y `wa_refreshToken`** (`:352-362`, `:446-452`).
   - Si todo va bien, refresca en SQLite `emailVerified`, `emailVerificationExpires` y `emailGraceUntil` con lo que trae el servidor (`:442`, `:1409-1442`).
4. Carga el usuario desde SQLite y fija `needsInitialSync = (initialSyncCompleted != 1)` (`:367-373`).

**Consecuencia sin red (inferido):** un arranque en frío sin señal hace fallar el paso 3, borra el token y manda al
login. Y el login **exige red** (`api_database_service.dart:504-514`: «Connection error: Unable to connect to
server»). Resultado: **sin red, el usuario no puede abrir la app aunque tenga todo en el teléfono.** Contradice el
modelo «local primero» y la síntesis del lote 05.

---

## 2. Navegación

### 2.1 Tabla de rutas (`lib/src/routes.dart`)

Todas usan `CmpCustomPageRoute` con `scaleWithFade` de izquierda a derecha y 300 ms (`cmp_custompageroute.dart:20-21`).

| Ruta | Pantalla | Argumentos | Fuente |
|---|---|---|---|
| `/signup` | `SignUp` | — | `routes.dart:38-39` |
| `/resetpassword` | `ResetPassword` | — | `:41-42` |
| `/emailverification` | `EmailVerificationPage` | — | `:49-50` |
| `/onboarding` | `OnboardingPage` **sin** `OnboardingProvider` | — | `:52-53` |
| `/loading` | `LoadingPage` | `LoadingPageArguments(targetRoute, delayMilliseconds=1500, targetRouteArguments)` | `:55-61`, `loading_page.dart:125-135` |
| `/chronometer` | `Chronometer` | `workout` (agendado), `horse` (preseleccionado) | `:63-75` |
| `/chronometer-stream` | `ChronometerStreamPage` | `workoutId`, `horseId` | `:77-89` |
| `/workoutcarousel` | `WorkoutCarouselPage` | `horseFilter`, `initialWorkout`, `startAtLast`, `captureMode` | `:95-111` |
| `/horselist` | `HorseListPage` | — | `:113-114` |
| `/horsedetails` | `HorseDetailsPage` | `horseWithDetails`, `onSaveComplete` | `:116-121` |
| `/horsetrends` | `HorseTrendsPage` | `horseWithDetails` | `:123-127` |
| `/horseworkout` | `HorseWorkoutsPage` | `horseWithDetails` | `:129-133` |
| `/trends` | `TrendsPage` | — | `:135-136` |
| `/calendar` | `CalendarPage` | — | `:138-139` |
| `/more` | `MorePage` (pestañas Perfil / Configuraciones) | — | `:141-142` |
| `/feature` | `FeaturesPage` («¡Novedades!») | — | `:144-145` |
| `/notifications` | `NotificationsPage` | — | `:147-148` |
| `/artgallery` | `ArtGalleryPage` | — | `:150-151` |
| `/profile` | `ProfilePage` (sin `Scaffold`: pensada para ir dentro de Más) | — | `:153-154` |
| `/settings` | `SettingsPage` (sin `Scaffold`) | — | `:156-157` |
| `/initialsync` | `InitialSyncPage`; al terminar va a `/chronometer` y borra la pila; **sin `onSyncFailed`** | `userId`, `email` | `:159-181` |
| `/singin` (con la errata) y `default` | `SignInPage` | — | `:183-185` |

- `/help` **no existe como ruta**: `HelpPage(currentHelp: n)` se empuja con `Navigator.push` desde el login (1), el
  registro (0), restablecer contraseña (2), el cronómetro (3), Tendencias (6), el carrusel (7), el detalle del caballo
  (11), Perfil (14) y Configuraciones (15), además del FAB (`signin_page.dart:187-192`, `signup_page.dart:129-134`,
  `resetpassword_page.dart:75-80`, `more_provider.dart:24`, y lo que devuelve la búsqueda de `HelpPage(`).
- Nadie llama a `/onboarding`, `/profile` ni `/settings` como ruta (búsqueda de esos literales fuera de `routes.dart`).
  `/onboarding` fallaría si alguien lo usara, porque a la página le falta su provider (D-14).

### 2.2 Cómo se pasa de una pantalla a otra

- **Todo es imperativo.** `ModuleController` solo decide el `home:` del arranque. Después del login, del gate o del
  sync, cada pantalla navega con `pushNamedAndRemoveUntil(ruta, (r) => false)`, que **borra toda la pila, incluido el
  `home:`** (`signin_page.dart:100-110`, `email_verification_page.dart:108-121`, `routes.dart:172-175`).
  - Por eso existe la ruta `/emailverification` además del `home:` (comentario en `routes.dart:44-48`).
  - Por eso, después de cerrar sesión, `ModuleController` ya no gobierna lo que se ve.
- **La barra inferior y el menú lateral también vacían la pila** (`cmp_bottomnavigationbart.dart:47`, `cmp_drawer.dart:54`).
  Cambiar de sección destruye la anterior, y el botón «atrás» de Android en una sección raíz cierra la app (inferido).
- El botón de volver de `CmpAppBarMain` hace `pop` solo si `canPop()`. Si no se puede, no muestra nada
  (`cmp_appbarmain.dart:303-348`).
- `LoadingPage` hace de transición: espera `delayMilliseconds` (1500 por defecto) y hace `pushReplacementNamed`. Sin
  argumentos se queda en «Loading...» para siempre. La usa el cronómetro (`loading_page.dart:56-90`; la búsqueda la
  encuentra en `chronometer_page.dart:2694` y `:4261`).

### 2.3 Barra inferior (`lib/src/components/cmp_bottomnavigationbart.dart`)

Barra propia de 5 botones, 65 de alto, esquinas superiores de 20, etiquetas de 9 pt e íconos de 22 (`:66-157`).

| # | Etiqueta (l10n → es) | Ícono | Ruta | Fuente |
|---|---|---|---|---|
| 0 | `workouts` → «Entrenamientos» | `assets/cronometro_karelis.png` | `/workoutcarousel` | `:44`, `:53` |
| 1 | `horses` → «Caballos» | `assets/caballo_karelis.png` | `/horselist` | `:54` |
| 2 | `trends` → «Tendencias» | `assets/tendencia_karelis.png` | `/trends` | `:55` |
| 3 | `calendar` → «Calendario» | HugeIcons calendario | `/calendar` | `:56` |
| 4 | `more` → «Más» | HugeIcons dashboard | `/more` | `:57` |

- Sin insignias, sin doble toque y sin pulsación larga. El seleccionado lleva un fondo al 10 % y escala ×1,05 (`:122-140`).
- **Solo aparece en Caballos (1), Tendencias (2), Calendario (3) y Más (4).** El carrusel (pestaña 0) y el cronómetro
  no la tienen: usan el menú lateral (búsqueda de `CmpBottomNavigationBar(` y `bottomNavigationBar`).
- En Más, la barra se oculta al bajar con el dedo y reaparece al subir, con un umbral de 5 px y una animación de
  250 ms. Alto: 90 en iOS y `kBottomNavigationBarHeight` en Android (`more_page.dart:76-90`, `:136-144`).
- **No hay pestaña de cronómetro**, aunque el cronómetro es la pantalla de inicio con sesión.

### 2.4 Menú lateral (`lib/src/components/cmp_drawer.dart`)

Se usa en el cronómetro, el carrusel y la vista del espectador en vivo (búsqueda de `CmpDrawer(`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera con foto, nombre completo y correo | Toca → `/more` (borra la pila). Sin foto o con error → avatar genérico. Nombre por defecto `'User'` | `cmp_drawer.dart:101-192` |
| Insignia `tapToEditProfile` «Toca para editar perfil» | Siempre | `:145-149` |
| `addWorkout` «Agregar Entrenamiento» | `/chronometer` | `:213` |
| `workouts` «Entrenamientos» | `/workoutcarousel` | `:214` |
| `horses` «Caballos» | `/horselist` | `:215` |
| `trends` «Tendencias» | `/trends` | `:216` |
| `calendar` «Calendario» | `/calendar` | `:217` |
| `more` «Más» | `/more` | `:218` |
| `supportSuggestions` «Soporte y Sugerencias» | Cierra el menú y abre el diálogo de soporte (sección 3.17) | `:66-78`, `:251-271` |
| «Acerca de» (`about`) | `AboutListTile`: versión **escrita a mano `'2.3.1'`**, nombre «Equitime Chronometer», «Copyright © Gelfenstein Farm {año}» y los párrafos `aboutParagraph1..4`. Incluye las licencias de Flutter | `:277-320` |

Cada opción cierra el menú, espera 200 ms y hace `pushNamedAndRemoveUntil(ruta, false)` (`:48-56`).

### 2.5 Barra superior común (`lib/src/components/cmp_appbarmain.dart`)

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Logo `assets/logo_blue.png` | Si `showLogo`. Toque → `/feature` (Novedades) y al volver recarga la insignia | `:586-642`, `:753-765` |
| Insignia «NUEVO» (`newLabel`) sobre el logo | Si `wa_shownewfeature == 'true'`. Se recarga en `initState` y en `didChangeDependencies` | `:280-300`, `:615-632` |
| Campana de notificaciones | Si hay `currentUser` y `showNotifications`. Toque → `/notifications` | `:692-694`, `:703-745` |
| Insignia roja con el número de no leídas | Si `totalNotifications > 0`; muestra «99+» si pasa de 99. Lee `SQLite status = 0` y luego compara con el servidor; si difieren, espera 2 s y relee el local | `:193-277`, `:714-724` |
| Reinicio de la insignia del ícono de la app | Si hay 0 no leídas o si hubo error | `:225-228`, `:236-237` |
| Botón de perfil | Si hay `currentUser` y `showProfile`. Toque → `/more` (sin borrar la pila) | `:696-698`, `:731-750` |
| Botón de menú | Si `showDrawer` y hay `scaffoldKey`: abre o cierra el menú | `:657-669` |
| Botón de volver | Si `showLeading` y `canPop()` | `:325-348`, `:671-676` |
| Indicador «LIVE» | Código muerto: `isLive = false` fijo | `:428`, `:482-549` |

### 2.6 Botón flotante (FAB) (`lib/src/components/cmp_floatingactionbutton.dart`)

Se usa en Caballos, Tendencias, Calendario y Más. Se despliega con un velo oscuro; tocar el velo lo cierra (`:52-62`, `:106-124`).

| Opción (es) | Acción | Fuente |
|---|---|---|
| «Agregar Caballo» | `pushNamed('/horsedetails')` | `:68-71` |
| «Agregar Entrenamiento» | `pushNamed('/chronometer')` | `:72-75` |
| «Agendar entrenamiento en calendario» | Diálogo `CalendarAddEvent` con la fecha de hoy | `:76-79` |
| «Ayuda» | `HelpPage(currentHelp)`; solo si `currentHelp != null` | `:80-83`, `:91-95` |
| «Soporte y Sugerencias» | Diálogo `CmpSupportAndSuggestions` | `:84-87` |

### 2.7 Entradas desde fuera de la app (enlaces profundos y notificaciones)

**Enlaces profundos** (`main.dart:792-914`):

- Admite `.../api/workout/share?ref=` y `.../api/horse/share?ref=`.
- Sin sesión (sin `wa_idUser` o sin `wa_token`): guarda el enlace (`DeepLinkService.savePendingDeepLink`, uso único,
  `deep_link_service.dart:78-92`) y muestra el aviso **en inglés escrito a mano** «Please log in to view shared
  content» (`main.dart:826-847`).
- Si falta verificar el correo: guarda el enlace y desvía al gate (`main.dart:851-858`).
- Después del login (manual o biométrico), `_processPendingDeepLink()` espera 1,5 s y lo procesa (`signin_page.dart:113-114`, `:163-185`).
- **El gate no procesa el enlace pendiente al salir** (`email_verification_page.dart:108-121`, D-11).
- Caballo compartido: diálogo de espera → `GET /api/horse/share` → se guarda en local si no existía → `/horselist`.
  Mensajes en inglés: «You already have "X" in your list!», «Horse "X" added successfully!», «... Pull to refresh.» (`main.dart:921-1050`).
- Entrenamiento compartido: `GET /api/workout/share` → se guarda en local (con sus lapsos) si no existía → se crea
  el permiso `userhorseworkout` → `/workoutcarousel` y «Workout loaded successfully!» (`main.dart:1053-1229`).
- `email_verification`: el analizador lo reconoce, pero no hace nada, a propósito (`main.dart:884-905`).

**Toque en una notificación** (push o local, `main.dart:416-729`):

- Espera 500 ms y comprueba el gate antes que nada (`:422-429`).
- Muestra un diálogo de espera «Loading...» escrito a mano (`:436-467`).
- Solo acepta `new_workout`, `stream_start`, `schedule_workout` y `calendar_workout`. El resto se ignora (`:489-501`).

| Tipo | Destino | Fuente |
|---|---|---|
| `new_workout` | `syncNow()` → el entrenamiento por id → `/workoutcarousel`; si no está → `/calendar` | `main.dart:507-554` |
| `stream_start` | `GET /api/workout/stream/{id}/status`. Si `status == 3` o `isStoped == 1` → sync y carrusel; si sigue activo → `/chronometer-stream`. Si la consulta falla → espectador | `:559-652` |
| `schedule_workout`, `calendar_workout` | sync. Si ya se ejecutó (`isCalendar == 0` o tiene lapsos) → carrusel; si no → `/chronometer` con el `workout` | `:657-715` |

---

## 3. Pantallas y flujos

### 3.1 Splash (`SplashPage`)

**Cómo se llega:** es el `home:` mientras `ModuleController` no termina de inicializar (`modulecontroller.dart:171-173`).
**Qué muestra:** una de las 58 fotos `assets/backgrounds/0..57.jpg` al azar, que crece de 0,8 a 1,0 en 800 ms.

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Foto al azar | `Random().nextInt(58)`; si falla la carga, solo se anota en el log | `splash_page.dart:16`, `:35-38`, `:69-76` |
| Animación de escala | 800 ms, `easeOut` | `:40-54` |
| `onSplashComplete` | Parámetro que no se usa | `:6`, `modulecontroller.dart:172` |

Antes de esta pantalla se ve la splash nativa, que se quita 1 s después de `runApp` (`main.dart:138`, `:300-302`).

### 3.2 Introducción (`OnboardingPage`)

**Cómo se llega:** `home:` cuando `wa_isonboarding` es `null` o `'true'`. Pasa en la primera instalación, **después
de cada cierre de sesión** (el logout escribe `'true'`, `user_provider.dart:484`) y si se activa en Configuraciones
(`modulecontroller.dart:176-181`).

**Qué muestra:** 7 videos de red, `{onboardingEndPoint}/{i}_onboarding_{idioma}.mp4`, i = 0..6, en un `PageView`
(`onboarding_provider.dart:75-85`).

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Título `onboarding` «Introducción» | Siempre, con fundido | `onboarding_page.dart:170-179` |
| Interruptor `showAgain` «Mostrar Nuevamente» | Escribe `wa_isonboarding`. **Apagarlo saca de la introducción al instante**: `GeneralProvider` avisa y `ModuleController` reconstruye | `:180-208`, `onboarding_provider.dart:118-123`, `general_provider.dart:95-99` |
| Cargando | Indicador + `loading` «Cargando» | `:250-252`, `:266-286` |
| Vacío | `noData` + «No onboarding videos available» (inglés escrito a mano) | `:254-256`, `:288-297` |
| Video | Se reproduce solo si `isOnboardingEnabled`; con controles; sin bucle | `:299-349` |
| Video que falla | Aviso «Video N failed to load» (inglés escrito a mano) y una tarjeta de reemplazo con «Onboarding Step N», una descripción fija en inglés y los botones «Retry Video» y «Skip» | `:317-325`, `:351-416`, `onboarding_provider.dart:129-148` |
| Puntos indicadores | Tocar un punto lleva a ese video | `:422-442` |
| `skip` «Omitir» | Salta al último video (no termina la introducción) | `:116-119`, `:469-489` |
| `next` «Siguiente» | Video siguiente | `:109-114`, `:491-515` |
| `letGetStarted` «¡Comencemos!» | Solo en el último video: escribe `wa_isonboarding=false` y `ModuleController` pasa al login o al cronómetro | `:121-129`, `:517-548` |
| Gestos | Deslizar a los lados (`PageView`) | `:258-263` |
| Sin red | Los 7 videos fallan → 7 tarjetas de reemplazo. No hay contenido local (inferido) | `:309-347` |

### 3.3 Iniciar sesión (`SignInPage`)

**Cómo se llega:** `home:` sin sesión, `/singin`, `onUnknownRoute`, después de cerrar sesión, de borrar la cuenta o
de restablecer la contraseña.

**Qué muestra:** foto de fondo al azar y una tarjeta blanca (90 % de ancho, máximo 75 % de alto) con logo, título,
selector de idioma, correo, contraseña, «Recordarme», ayuda, botón de entrar, biometría y enlaces.

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Fondo | `assets/backgrounds/{0..57}.jpg` al azar | `signin_page.dart:67-69`, `auth_widgets.dart:19-31` |
| Logo `assets/logo_full.png` | Alto = 10 % de la pantalla; si falla, ícono `Icons.sports` | `auth_widgets.dart:94-112` |
| Título `signIn` «Iniciar Sesión» | Siempre | `signin_page.dart:236-241` |
| Selector de idioma ES / EN | Menú emergente; cambia `wa_language` y el idioma de toda la app al momento | `:242-252`, `cmp_customlanguagedropdown.dart:25`, `general_provider.dart:120-129` |
| Campo `email` «Correo Electrónico» | Valida con una regex; muestra «Invalid email format» (inglés escrito a mano) si no está vacío y no cumple | `:257-271`, `user_provider.dart:48-54`, `:117-120` |
| Campo `password` «Contraseña» | Oculta el texto y trae botón de mostrar; mínimo 6; error «Password must be at least 6 characters» (inglés escrito a mano) | `:273-288`, `user_provider.dart:121-124` |
| Interruptor `rememberme` «Recordarme» | Si está encendido **y el aparato tiene biometría**, guarda el correo y la **contraseña en claro** en el almacenamiento seguro. Si está apagado, los borra | `:302-306`, `user_provider.dart:636-648` |
| Botón de ayuda (31 × 31) | `HelpPage(currentHelp: 1)` | `:315-330`, `:187-192` |
| Botón `signIn` «Iniciar Sesión» | Activo si `isSignInFormValid && !isLoading`; muestra un indicador mientras carga | `:338-380`, `user_provider.dart:116` |
| Sección `biometricAuthentication` «Autenticación Biométrica» + huella | **Se ve si el aparato tiene biometría** (`hasBiometrics`), haya o no credenciales guardadas. Sin credenciales → error «No biometric credentials found» | `:382-414`, `api_database_service.dart:619-624` |
| Enlace `resetPassword` «Restablecer Contraseña» | `pushNamed('/resetpassword')` | `:426` |
| Enlace `signUp` «Registrarse» | `pushNamed('/signup')` | `:436` |
| Al entrar bien: gate | Si `needsEmailVerification` → `/emailverification` y se borra la pila | `:91-95` |
| Al entrar bien: sync inicial | Si `needsInitialSync` → `/initialsync` con `userId` y `email` | `:98-107` |
| Al entrar bien: cronómetro | Si no → `/chronometer` y se borra la pila | `:108-111` |
| Al entrar bien: enlace pendiente | Se procesa 1,5 s después | `:113-114` |
| Error | `CmpScaffoldMessenger.showError` con el texto del servidor o «Invalid email or password», «Connection error: Unable to connect to server» o «Unexpected error occurred» | `:115-117`, `api_database_service.dart:492-520` |
| Teclado | `resizeToAvoidBottomInset: false`; la tarjeta hace scroll | `:200-201`, `auth_widgets.dart:53-55` |

**Regla para decidir `needsInitialSync` en el login** (`api_database_service.dart:438-491`):
`needsInitialSync = true` si **no hay filas en `userhorse_local` de ese usuario**. Si sí las hay y el último
`lastSync` tiene 15 minutos o más (o es nulo), corre en segundo plano un **sync silencioso de permisos** que borra y
vuelve a insertar todos los `userhorse_local` del usuario (`:469-479`, `:736-806`).

### 3.4 Registro (`SignUp`)

**Cómo se llega:** enlace «Registrarse» del login o de restablecer contraseña (`pushNamed('/signup')`).

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Fondo, logo, título `signUp` «Registrarse», selector de idioma | Igual que el login | `signup_page.dart:142-197` |
| `name` «Nombre» | Obligatorio; `TitleCaseTextFormatter` | `:215-224`, `user_provider.dart:137-142` |
| `lastName` «Apellido» | Obligatorio; TitleCase | `:226-235` |
| `email` «Correo Electrónico» | Regex; error en inglés escrito a mano | `:237-251` |
| `password` «Contraseña» | Mínimo 6 | `:253-268` |
| `phoneNumber` «Número de Teléfono» | Opcional, sin validar | `:270-278` |
| Botón de ayuda | `HelpPage(currentHelp: 0)` | `:280-306`, `:129-134` |
| Interruptor `agreeTermsConditions` «Acepto los términos y condiciones» | **Obligatorio** para activar el botón | `:326-341`, `user_provider.dart:142` |
| Interruptor `enableBiometric` «Habilitar Biométrico» | Se ve si `hasBiometrics`. **No hace nada**: `ApiDataBase.signUp` recibe `enableBiometrics` y no lo usa | `:346-362`, `api_database_service.dart:557-610` |
| Botón `viewTermsConditions` «Ver Términos y Condiciones» | Abre `.../termsandconditions` en un WebView dentro de la app; si falla → `errorOpeningLink` «Error al abrir el enlace» | `:116-127`, `:365-382` |
| Botón `signUp` | Activo si el formulario es válido y no está cargando | `:390-432` |
| Enlace «Iniciar Sesión» | `pushNamed('/singin')`: **apila** otro login encima | `:444` |
| Enlace «Restablecer Contraseña» | `pushNamed('/resetpassword')` | `:453` |
| Al registrarse bien | `needsInitialSync` siempre es `true` → `pushReplacement` a `InitialSyncPage` con `onSyncCompleted` → `/chronometer` y `onSyncFailed` → `/singin` | `:85-110`, `api_database_service.dart:579` |
| Error | `showError` con el mensaje del servidor (por ejemplo, el 409) o «Failed to create account» | `:111-113`, `api_database_service.dart:581-608` |

- El cliente **genera el UUID** del usuario (`user_provider.dart:723`).
- Después del alta se guardan el token y `wa_idUser`, y se reintenta enviar el token de FCM (`api_database_service.dart:570-574`, `user_provider.dart:749`).
- El registro **no pasa por el gate**: un usuario nuevo está dentro de su plazo de gracia.

### 3.5 Restablecer contraseña (`ResetPassword`)

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Fondo, logo, título `resetPassword` «Restablecer Contraseña», idioma | Igual que el login | `resetpassword_page.dart:87-139` |
| Campo de correo | Valida con la regex | `:141-154` |
| Ayuda | `HelpPage(currentHelp: 2)` | `:75-80`, `:156-182` |
| Botón «Restablecer Contraseña» | Activo si el correo es válido. `POST /api/user/forgotpassword` | `:184-226`, `api_database_service.dart:524-554` |
| Éxito | `resetPasswordEmailSent` «Correo Electrónico enviado exitosamente»; 2 s después → `/singin` y se borra la pila | `:61-69` |
| Error | «Failed to send password reset email» o «Email not found in our records» (inglés escrito a mano) | `user_provider.dart:796`, `:809` |
| Enlaces «Iniciar Sesión» y «Registrarse» | `pushNamed`: apilan | `:236-249` |

- La consulta a `user_local` **no cambia nada**: las dos ramas llaman a la misma API (`user_provider.dart:777-811`).
- Según el lote 06, el servidor genera una contraseña nueva y la manda en claro por correo. **NO VERIFICADO EN CÓDIGO** (es del backend).

### 3.6 Gate de verificación de correo (`EmailVerificationPage`)

**Cuándo aparece:** `needsEmailVerification` = no verificado **y** `emailGraceUntil` no es nulo **y** ya pasó
(`mdl_user.dart:286-291`). Si `emailGraceUntil` es nulo, nunca bloquea.

Se entra por cuatro caminos: el `home:` en frío (`modulecontroller.dart:209-213`), el login manual o biométrico
(`signin_page.dart:91-95`, `:131-135`), el toque en una notificación y un enlace profundo (`main.dart:402-414`, `:429`, `:851-858`).

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Título `verifyYourEmail` «Verifica tu correo» | Siempre | `email_verification_page.dart:161-164` |
| Tarjeta `verificationSentTo(email)` «Necesitamos verificar {email}…» | Siempre | `:167-171` |
| Indicador de carga | Si `userProvider.isLoading`; sustituye a los 3 botones | `:174-178` |
| `alreadyVerified` «Ya verifiqué» | `GET /api/user/me`. Si ya está verificado → `emailVerifiedSuccess` y sale a `/initialsync` o `/chronometer`; si no → aviso `emailStillNotVerified` | `:89-121`, `user_provider.dart:1358-1397` |
| `resendVerificationEmail` «Reenviar correo» | `POST /api/user/resend-verification`. Éxito → `verificationEmailSent`; un 429 muestra «{mensaje} ({n} s)» | `:71-84`, `user_provider.dart:1266-1294`, `:1245-1260` |
| `wrongEmailChangeIt` «¿Correo incorrecto? Cámbialo» | Diálogo `changeEmailTitle`: nuevo correo + contraseña actual, `POST /api/user/change-email`, conserva las fechas de gracia → `emailChangedCheckInbox` | `:123-133`, `:246-362`, `user_provider.dart:1303-1348` |
| `signOut` «Cerrar sesión» | `logout()` → `/singin` y se borra la pila | `:217-228` |
| Validaciones del diálogo | `fieldRequired` «Este campo es obligatorio», `invalidEmail` «Escribe un correo válido» | `:313-334` |
| Botones del diálogo | `cancel` y `save`, desactivados mientras carga | `:338-359` |

- El gate se trata como **un empujón de producto, no como una barrera de seguridad**: si falla la lectura del estado, deja pasar (`main.dart:399-413`).
- El enlace del correo abre el **navegador**, no la app. «Ya verifiqué» es el camino principal de vuelta (`user_provider.dart:1350-1357`).

### 3.7 Sincronización inicial (`InitialSyncPage`)

**Cómo se llega:** después del login si `needsInitialSync`, desde el gate al salir, o después del registro.

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Ícono grande | Nube azul mientras trabaja; `check` verde al terminar; `error` rojo si falla | `initialsync_page.dart:94-102` |
| Título | `settingUpYourAccount` «Configurando Tu Cuenta», `migrationComplete` «¡Migración Completada!» o `syncFailed` «Sincronización Fallida» | `:104-113` |
| Subtítulo | `preparingToSync` «Preparando sincronización...», el mensaje de avance (**en inglés escrito a mano en el servicio**: «Fetching horses...», «Saving N workouts...»), `dataMigratedSuccessfully` o el error | `:115-126`, `initial_sync_service.dart:85-562` |
| Barra y porcentaje | Mientras no hay error ni ha terminado | `:152-171` |
| Lista de 5 etapas | `userProfile`, `horses` (cabeza `horseVariant`), `workouts`, `workoutTimes`, `finalizingSetup`; cada una con check verde, indicador si es la actual, o gris | `:214-288` |
| `pleaseWaitDownloading` | Mientras trabaja | `:194-204` |
| `continueButton` «Continuar» | Solo al terminar; ejecuta `onSyncCompleted` | `:128-151` |
| `retrySync` «Reintentar Sincronización» | Si hay error | `:175-187` |
| `skipForNow` «Omitir por ahora» | Solo si hay `onSyncFailed`: **existe en el camino del registro, pero no en la ruta `/initialsync`**. Desde el login, quien falla solo puede reintentar | `:188-192`, `routes.dart:167-176` |

- `performMigration`: si **ya existe `user_local`** → «Already synced» al 100 % sin bajar nada. Si no existe → descarga completa (`initial_sync_service.dart:81-105`).
- Al terminar se inserta `user_local` con `initialSyncCompleted = 1` (`initial_sync_service.dart:139-155`). Ese insert **no guarda `emailGraceUntil` ni `emailVerificationExpires`**, pero el siguiente arranque con red los repone (`user_provider.dart:1409-1442`).
- No se puede volver atrás ni cerrar sesión desde esta pantalla.
- `InitialSyncProvider` es **código muerto**: nadie lo usa (búsqueda de `InitialSyncProvider`).

### 3.8 Más (`MorePage`)

**Cómo se llega:** pestaña 4 de la barra inferior, cabecera del menú lateral, opción «Más» del menú, o botón de perfil de la barra superior.

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Barra superior con logo y título `more` «Más» | Plegable; sin botón de volver | `more_page.dart:105-122` |
| Pestañas `profile` «Perfil» / `settings` «Configuraciones» | `TabBar` con fondo azul en la elegida; también se cambia deslizando | `:160-261` |
| FAB | Ayuda 14 en Perfil y 15 en Configuraciones | `:145-152`, `more_provider.dart:20-26` |
| Barra inferior (índice 4) | Se oculta al bajar | `:136-144` |

El comentario de la clase dice «User session monitoring (redirect to sign in if logged out)», **pero eso no está implementado** (`more_page.dart:27`).

### 3.9 Perfil (`ProfilePage`, pestaña de Más)

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Foto de perfil circular (18 % del alto) | Orden: archivo recién elegido → archivo local → imagen de red (`CachedNetworkImage`, `no-cache`) → avatar genérico | `profile_page.dart:244-393` |
| Toque en la foto o en el botón de cámara | Hoja con `camera` «Cámara» y `gallery` «Galería» → `ImagePicker` → **sube al momento** con `POST /api/utilities/uploadfile` (multipart, `profile_{id}_{ms}.jpg`) → guarda un `Media` en `user_local` y lo encola | `:152-183`, `:134-150`, `profile_provider.dart:412-547` |
| Título «EDITAR PERFIL» | `edit` + `profile` en mayúsculas | `:399-409` |
| Nombre | Etiqueta **«First Name» en inglés escrito a mano**; TitleCase; obligatorio | `:414-421`, `profile_provider.dart:177-181` |
| `lastName` «Apellido» | TitleCase; obligatorio | `:422-429` |
| `email` | **Se puede editar libremente**, sin contraseña y sin volver a verificar (D-8) | `:430-437`, `profile_provider.dart:189-193` |
| `phoneNumber` | Opcional; `AppValidators.validatePhone` si no está vacío | `:438-445`, `:195-203` |
| Sección «Password» (escrito a mano) | `••••••••` y el botón `changePassword` «Cambiar Contraseña» | `:457-506` |
| Campos de contraseña | «Current Password», «New Password» y «Confirm New Password» (inglés escrito a mano); botón «Cancelar» | `:507-558` |
| Reglas de contraseña | Actual no vacía; nueva de 6 o más y distinta de la actual; confirmación igual. **La actual no se comprueba contra nada** (D-7) | `profile_provider.dart:270-309` |
| Interruptor `enableBiometric` «Habilitar Biométrico» | Se ve si `hasBiometricsAvailable`. Escribe `wa_biometrics`, **que nadie lee** (D-6) | `:216-227`, `:571-607`, `user_provider.dart:1043-1070` |
| Estado de sync | Oculto: `SizedBox.shrink` | `:609-612` |
| `saveChanges` «Guardar Cambios» | Activo si `isFormValid`. Guarda en `user_local` y encola un `UPDATE user` (con la contraseña nueva en claro si se cambió) → `syncNow()` → `profileUpdate` «Perfil actualizado exitosamente» | `:618-653`, `profile_provider.dart:316-388`, `user_provider.dart:857-935` |
| Cancelar (rojo, con contorno) | Si `hasUnsavedChanges`: descarta los cambios y recarga | `:654-675` |
| Errores | Textos del provider en inglés: «Please fix validation errors», «Failed to save profile», «Not authenticated», «Failed to upload image to server» | `profile_provider.dart:318-532` |

- La página se construye con `listen: false`. El botón «Guardar» y el indicador de guardado **no se redibujan con cada
  tecla**: los métodos `update*` no avisan a nadie, a propósito (`profile_page.dart:189`, `profile_provider.dart:180`,
  `:192`). Que el botón refleje la validez depende de otros redibujos (inferido; D-15).
- **La foto exige red**: si no hay, falla con «Error saving profile image: …» y no queda en cola (`profile_provider.dart:534-546`).
- El campo `language` del usuario y el idioma de la app **no están conectados**: Perfil guarda `_language` desde
  `user.language` (`profile_provider.dart:161`), mientras la app usa `wa_language`.

### 3.10 Configuraciones (`SettingsPage`, pestaña de Más)

Secciones en orden (`settings_page.dart:330-346`):

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| `language` «Idioma» | Selector ES / EN → `GeneralProvider.changeLanguage` | `:430-440`, `settings_provider.dart:54-59` |
| `onboardingAndNewFeatures` «Introducción y Nuevas Funciones» → `onboardingMessage` «Activar tutorial de introducción para el próximo inicio de aplicación» | Interruptor de `wa_isonboarding` (ver D-13) | `:442-466` |
| → `newFeaturesMessage` «Mostrar nuevamente el video de nuevas funciones» | Interruptor de `wa_shownewfeature`. **Solo enciende la insignia «NUEVO» del logo**; no abre nada por sí solo | `:468-485`, `cmp_appbarmain.dart:287-289` |
| `preferences` «Preferencias» | `CmpPreferences` (sección 3.11) | `:491-497` |
| `permissions` «Permisos» | `CmpPermission` (sección 3.12) | `:499-505` |
| `privacyPolicy` «Política de Privacidad» | Enlace `privacyPolicyMessage` → `.../privacypolicy` en un WebView | `:273-282`, `:507-528` |
| `syncNow` «Sincronizar Ahora» | `syncingYourData` → `SyncService().syncNow()` → `syncYourDataSuccessfully`, o `syncFailedRetry` si lanza un error | `:284-308`, `:536-569` |
| `notifications` «Notificaciones» | `pushNamed('/notifications')` | `:571-578` |
| `artGallery` «Galería de Arte» | `pushNamed('/artgallery')` | `:580-587` |
| `logout` «Cerrar Sesión» | Confirmación «Are you sure you want to logout?» (**inglés escrito a mano**) con Sí / No → `logout()` → `/singin` y se borra la pila | `:98-120`, `:589-595` |
| `deleteAccount` «Eliminar Cuenta» (zona roja) | Texto `deleteAccountMessage` y botón rojo | `:642-679` |
| Flujo de borrado | Confirmación `deleteAccountConfirmation` → diálogo rojo con la contraseña (vacía → `passwordIncorrect`) → `deleteAccount(password)` → diálogo `deleteAccountSuccessfully` → `/singin` | `:122-271` |
| Error al borrar | Si llega una excepción: `passwordIncorrect` si el texto contiene «403» o «Incorrect password»; si no, `errorDeletingAccount`. **Esa rama no se alcanza** (D-1) | `:151-163` |
| Mantenimiento «Clean Orphaned Media» | Comentado | `:681-725` |

### 3.11 Preferencias (`CmpPreferences`, dentro de Configuraciones)

Todo se guarda en `FlutterSecureStorage` del teléfono. **Nada viaja a la nube**, así que se pierde al cambiar de
teléfono (`cmp_preferences.dart:48-102`).

| Elemento (es) | Clave | Por defecto | Fuente |
|---|---|---|---|
| Aviso `preferenceMessage` | — | — | `:145-152` |
| `surface` «Superficie» (combo con `surfaceList`) | `workoutSurface` | `Dirt` | `:55`, `:301-330` |
| `unassignedHorseColor` «Color de Caballo No Asignado» (selector: Unassigned, Black, Chestnut, Brown / Dark Brown, Grey / Roan, White) | `unassignedHorseColor` | `Unassigned` (#3A4DB0) | `:65`, `:114-131`, `:159-182` |
| `workoutColor` «Color del Entrenamiento» | `workoutColor` | negro `4278190080` | `:58`, `:187-195` |
| `lapFontColor` «Color de Fuente del Parcial» | `lapFontColor` | negro | `:59`, `:198-206` |
| `partialFontColor` «Color de Fuente del Tiempo Parcial» | `partialFontColor` | negro | `:61`, `:209-217` |
| `totalFontColor` «Color de Fuente del Tiempo Total» | `totalFontColor` | negro | `:60`, `:220-228` |
| `speedFontColor` «Color de Fuente de la Velocidad» | `speedFontColor` | negro | `:62`, `:231-239` |
| `firstCallSound` «Sonido de Primera Llamada» | `isFirstCall` | `false` | `:243-251` |
| `paddockSound` «Sonido de Desfile» | `isPaddock` | `false` | `:254-262` |
| `horseRunningSound` «Sonido de Caballo Corriendo» | `isHorseRunning` | `false` | `:265-273` |
| `saveOnStopChronometer` «Guardar entrenamiento automáticamente al detener el cronómetro» | `isSaveOnStop` | `false` | `:276-284` |
| `useVolumeButtons` «Usar Botones de Volumen» + explicación | `useVolumeButtons` | `true` (si es nulo) | `:78`, `:287-296` |

- Los colores se eligen con `CmpDialog.showColorPicker` (paleta) y se ven en un cuadro de 32 × 32 (`:104-112`, `:332-345`).
- Cada guardado espera 50 ms para que el almacenamiento seguro termine de escribir (`:96-98`).
- Mientras carga: `CmpWaitingShimmer` (`:137-139`).

### 3.12 Permisos (`CmpPermission`, dentro de Configuraciones)

Interruptores que muestran el estado y, al encenderlos, piden el permiso. Al apagarlos o si quedó denegado para
siempre, abren los ajustes del sistema (`cmp_permission.dart:113-339`).

| Permiso (es) | Plataforma | Fuente |
|---|---|---|
| `notifications` «Notificaciones» | Ambas | `:122-146` |
| `alarmsAndReminders` «Alarmas y Recordatorios» | Android 12 o superior; siempre abre los ajustes | `:148-170` |
| `camera` «Cámara» | Ambas | `:172-200` |
| `microphone` «Micrófono» | Ambas | `:203-231` |
| `location` «Ubicación» (con Geolocator) | Ambas | `:234-265` |
| `storage` «Almacenamiento» | Solo Android menor a 13 | `:269-299` |
| «Foto / Video» | Solo iOS (`Permission.photos`) | `:302-339` |

El estado **no se relee al volver de los ajustes del sistema**: no hay observador del ciclo de vida, solo `initState` (búsqueda en `cmp_permission.dart`).

### 3.13 Novedades (`FeaturesPage`, `/feature`)

**Cómo se llega:** solo tocando el logo de la barra superior (`cmp_appbarmain.dart:753-765`).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Título `newFeatures` «¡Novedades!» | Barra secundaria con botón de volver | `features_page.dart:115-118` |
| Interruptor con campana | `wa_shownewfeature`; la campana va en azul si está encendido | `:135-166` |
| 2 videos de red `{featureEndPoint}/{0,1}_newfeature_{idioma}.mp4` | El primero arranca solo; al terminar uno, pasa al siguiente en 800 ms | `features_provider.dart:62-66`, `:124-151` |
| Puntos indicadores | Si hay más de 1 video; tocar = ir a ese video | `:337-351` |
| Tarjeta `whatsNew` + `whatsNewMessage` | Más `whatsNewMessageNotifyNewFeatures` o `…DisbaledNewFeatures` según el interruptor | `:353-418` |
| Cargando | Shimmer + «Loading feature content, please wait...» (inglés escrito a mano) | `:211-227` |
| Video que falla | Solo se anota en el log: **no hay reemplazo ni aviso** | `:311-313` |
| Horizontal | Puntos e info lado a lado | `:195-209` |

### 3.14 Ayuda (`HelpPage`)

**Cómo se llega:** botones de ayuda y FAB, con `currentHelp` = número de la pantalla (sección 2.1).

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Contenido | `GET /api/help/fetchallhelp`, ordenado por `position`, filtrado por `isValidHelp`; abre en el elemento cuyo `id` o `position` coincide con `currentHelp` | `help_provider.dart:69-108`, `api_database_service.dart:2029-2041` |
| Título | El título del elemento actual en el idioma de la app, o `help` | `help_page.dart:186-196` |
| Contador «n/total» | Si hay contenido | `:209-229` |
| Video `{helpEndPoint}/{archivo}` | Pasa solo al siguiente cuando termina | `:348-400`, `:153-163` |
| Video que falla | Aviso `videoFailedToLoad n` y tarjeta con ícono de categoría, título, descripción, `retryVideo` y `skip` | `:165-175`, `:402-474` |
| `previous` / `next` | Botones abajo | `:511-566` |
| Puntos | Si hay más de 1 | `:495-509` |
| Cargando | Shimmer + `loadingHelpContent` | `:288-305` |
| Vacío o sin red | `noData` + `noHelpVideosAvailable` + botón `retry` | `:307-319` |
| Error | `failedToLoadHelpContent` | `:105-122` |

El `PageController` arranca en `initialPage = currentHelp` (el **número de ayuda**), mientras el provider usa el
índice encontrado. Si los números no coinciden con las posiciones, la página inicial no cuadra (`help_page.dart:84-88`
frente a `help_provider.dart:84-92`; inferido).

### 3.15 Galería de Arte (`ArtGalleryPage`)

**Cómo se llega:** Configuraciones → «Galería de Arte». Son las **mismas 58 fotos de fondo** del login (`assets/backgrounds/{0..57}.jpg`).

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Carga | Lista de 58 con 0 votos + `POST /api/user/fetchartgalleryrating {idUser}` (total global + `hasVoted`). **Exige red** | `artgallery_provider.dart:135-189` |
| Botón de refrescar | Recarga; éxito → `galleryRefreshedSuccessfully` | `artgallery_page.dart:276-292`, `:140-147` |
| Buscador `searchArtworkByNumber` | Teclado numérico; espera 300 ms; botón para limpiar | `:159-165`, `:316-339` |
| «N of M artworks» + `avgRating` | Mezcla inglés escrito a mano con l10n | `:361-376` |
| Orden: `sortByIndex`, `sortByRating`, `sortByRecent` | Menú emergente; «Reciente» en realidad ordena por votos (con los de 0 al final) | `:167-236`, `artgallery_provider.dart:76-96` |
| Filtro estrella | Solo las de 4 votos o más; el filtro **se ignora si hay búsqueda** | `:446-464`, `artgallery_provider.dart:65-73` |
| Cuadrícula de 2 columnas | Shimmer al cargar | `:478-535` |
| Tarjeta | `artwork N`, insignia `voted` «VOTADO» si `hasVoted`, estrellas (`FlutterRating`) e indicador si está votando | `artgallery_page.dart:589-700` (por búsqueda) |
| **Toque en una obra** | **Vota primero (1 voto) y luego abre el visor** `CmpPhotoView` con zoom, estrellas y descarga; al volver recarga todo | `:548-574` |
| Ya votada | Error con la clave **cruda `alreadyVoted`** (no está traducida) | `artgallery_provider.dart:219-222`, `artgallery_page.dart:106-125` |
| Fin de lista | `allArtworksLoaded` | `:703-712` |
| Vacío | `noArtworksFound` o `noArtworksAvailable` | `:497-510` |

### 3.16 Notificaciones (`NotificationsPage`)

**Cómo se llega:** campana de la barra superior o Configuraciones → «Notificaciones».

| Elemento | Qué hace / cuándo se ve (condición) | Fuente |
|---|---|---|
| Sin sesión | `userNotAuthenticated` «Usuario no autenticado» | `notifications_page.dart:43-47` |
| Lista | **Lee de SQLite** (`notification_local` por `idUser`), `registerDate DESC`, páginas de 20; carga más cuando faltan menos de 300 px | `notifications_provider.dart:74-178`, `notification_repository.dart:40-80`, `notifications_page.dart:120-129` |
| Buscador `searchNotificacion` | Busca en el título o el cuerpo (`LIKE`) | `notification_repository.dart:55-57`, `notifications_page.dart:529-541` |
| Contador «n of N notificaciones» y no leídas | — | `:559-590` |
| Indicador «P{página}+» | Solo si hay búsqueda (de depuración) | `:597-606` |
| `markAllRead` «Marcar Todos como Leídos» | Si hay no leídas; local + cola | `:615-626`, `notification_repository.dart:178-215` |
| Tarjeta | Color e ícono por tipo (nuevo verde, en vivo naranja, agendado azul, actualizar app morado, general gris); fondo distinto si no está leída; insignia `newLabel` «NUEVO»; `noTitle` / `noContent` | `:697-830`, `:884-910` |
| Toque o «View Details» (escrito a mano) | Espera `loadingPage` → marca como leída (local + cola) → navega por tipo | `:186-259`, `:854-860` |
| Navegación por tipo | `newWorkout` y **`streamWorkout` → carrusel** (aquí no se comprueba si sigue en vivo, a diferencia de `main.dart`); `scheduleWorkout` → carrusel o cronómetro; `upgradeApp` y `general` → nada | `:299-405` |
| Sin datos | «This notification has no additional details to show» y «This is an older notification format…» (inglés escrito a mano) | `:271-296` |
| Borrar (papelera roja) | **Sin confirmación**; local + cola `DELETE` | `:871-878`, `notification_repository.dart:218-252` |
| Vacío | `noNotificationsFound` o `noNotificationsYet` | `:661-662` |
| Fin | `allNotificationsLoaded` | `:481-490` |
| Mensajes del provider | En inglés escrito a mano: «All notifications marked as read», «Notification deleted successfully» | `notifications_provider.dart:267`, `:300` |

No hay gesto de deslizar para borrar ni de tirar para refrescar (no aparecen `Dismissible` ni `RefreshIndicator`).

### 3.17 Soporte y sugerencias (`CmpSupportAndSuggestions`)

**Cómo se llega:** menú lateral y FAB.

| Elemento | Qué hace / cuándo se ve | Fuente |
|---|---|---|
| Cabecera `supportSuggestions` + `helpUsImprove` | Siempre | `cmp_supportandsuggestions.dart:184-206` |
| Aviso `supportSuggestionsMessage` | Siempre | `:217-229` |
| Campo `message` «Mensaje» | De 8 a 15 líneas; «Please enter your message» y «Message must be at least 10 characters long» (inglés escrito a mano) | `:232-256` |
| `cancel` | Cierra | `:152-155`, `:280-293` |
| `send` / `sending` | `POST /api/user/sendemailsuggestions {idUser, message}` → éxito y se cierra en 500 ms; error → texto del servidor o «Failed to send message…» | `:77-150`, `user_provider.dart:1213-1229` |

**Exige red**: no queda en cola.

### 3.18 Banner de red (`CmpNetworkStatusBanner`, encima de toda la app)

- Al perder la red: banner rojo «No connection: Offline mode activated» durante 4 s (inglés escrito a mano).
- Al recuperarla: banner verde «Connection restored: Online mode activated» durante 3 s.
- No aparece hasta 1 s después del arranque (`cmp_networkstatusbanner.dart:38-47`, `:79-120`, `:147-150`).

### 3.19 Cerrar sesión (`UserProvider.logout`, `user_provider.dart:470-491`)

- Borra `wa_idUser`, `wa_token` y `wa_refreshToken`.
- **Escribe `wa_isonboarding = 'true'`**: la introducción vuelve en el siguiente arranque en frío.
- **No borra:** SQLite, `sync_queue`, las credenciales biométricas, las preferencias ni el token de FCM en el servidor.
- Se llega desde Configuraciones (con confirmación) y desde el gate (sin confirmación).

### 3.20 Borrar cuenta (`UserProvider.deleteAccount`, `user_provider.dart:1101-1129`)

1. `DELETE /api/user/me {password}` (`api_database_service.dart:721-731`).
2. `_clearAllLocalData()` borra **registros** de 10 tablas, de hijos a padres:
   `sync_queue` (completa), `notification_local` (`idUser`), `art_gallery_votes` (`userId`), `workoutstream_local`,
   `workouttime_local` (solo de los entrenamientos con `createdBy` = el usuario), `userhorseworkout_local`,
   `workout_local` (`createdBy`), `userhorse_local`, `horse_local` (`createdBy`) y `user_local` (`user_provider.dart:497-593`).
3. `logout()`.

Si el paso 1 falla, devuelve `false` y deja el error en `errorMessage`. **No lanza la excepción** (`:1122-1128`).

---

## 4. Reglas de negocio en el código

| # | Regla | Fuente |
|---|---|---|
| R1 | Hay sesión si existen `wa_idUser` y `wa_token`, el usuario está en `user_local` **y** `GET /api/user/me` responde con `user.id` | `user_provider.dart:272-393` |
| R2 | Cualquier fallo de esa validación (también sin red) borra `wa_token` y `wa_refreshToken`, pero conserva `wa_idUser` | `:352-362` |
| R3 | El JWT nunca se renueva: `refreshToken()` y `verifyToken()` existen, pero nadie los llama | `api_database_service.dart:637-673`; búsqueda sin llamadas |
| R4 | Correo válido: `^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$`; contraseña de 6 o más (login, registro y cambio) | `user_provider.dart:48-54`, `:116`, `profile_provider.dart:281` |
| R5 | Registro: nombre, apellido, correo y contraseña obligatorios; términos obligatorios; teléfono opcional; UUID generado en el cliente | `user_provider.dart:137-142`, `:723` |
| R6 | Login: `needsInitialSync = true` si no hay `userhorse_local` de ese usuario; registro: siempre `true` | `api_database_service.dart:482`, `:579` |
| R7 | Sync silencioso de permisos al entrar si el último tiene 15 minutos o más; borra y reinserta `userhorse_local` | `api_database_service.dart:471-475`, `:736-806` |
| R8 | El sync inicial solo baja datos si no existe `user_local`; al terminar marca `initialSyncCompleted = 1` | `initial_sync_service.dart:88-99`, `:154` |
| R9 | Gate del correo: bloquea solo si no está verificado y `emailGraceUntil` ya pasó; si es nulo, no bloquea; si falla la lectura, deja pasar | `mdl_user.dart:286-291`, `main.dart:402-414` |
| R10 | Cambiar el correo desde el gate exige la contraseña actual y conserva las fechas de gracia | `user_provider.dart:1303-1348` |
| R11 | Biometría: el botón aparece si el aparato la tiene. Se guardan correo y contraseña solo si «Recordarme» está encendido y hay biometría; «Recordarme» apagado los borra. El login biométrico es `signIn(correo, contraseña)` con lo guardado | `user_provider.dart:636-648`, `api_database_service.dart:613-634` |
| R12 | iOS: si `canCheckBiometrics` es verdadero y la lista viene vacía, se da por disponible | `local_auth_service.dart:116-127` |
| R13 | Cerrar sesión: no toca los datos locales y vuelve a activar la introducción | `user_provider.dart:470-491` |
| R14 | Borrar cuenta: el servidor valida la contraseña; en el teléfono se borran registros, no tablas | `user_provider.dart:1101-1129`, `:497-593` |
| R15 | Perfil: guardar = SQLite + `sync_queue` (`entityType 'user'`, `UPDATE`), y la contraseña solo si se cambia | `user_provider.dart:857-935` |
| R16 | Foto de perfil: subida directa; se guarda como `Media` con `visibility public` y `syncStatus 1` | `profile_provider.dart:438-547` |
| R17 | Votos de la Galería: directo al API y uno por usuario y obra; tocar una obra = votar | `artgallery_provider.dart:201-247`, `artgallery_page.dart:548-574` |
| R18 | Notificaciones: lectura local; marcar como leída o borrar = local + cola (`isNew: 0` = leída, al revés que el `status` local) | `notification_repository.dart:129-252` |
| R19 | Introducción: se ve si `wa_isonboarding` es nulo o `'true'` | `general_provider.dart:53-54` |
| R20 | Novedades: `wa_shownewfeature == 'true'` solo enciende la insignia «NUEVO» del logo | `cmp_appbarmain.dart:280-300` |
| R21 | Enlace profundo sin sesión: se guarda una vez y se procesa 1,5 s después del login | `main.dart:826-847`, `signin_page.dart:163-185` |
| R22 | Idioma de la app: `wa_language` (`en` por defecto), con solo `es` y `en`; independiente de `user.language` | `general_provider.dart:49`, `cmp_customlanguagedropdown.dart:25` |
| R23 | Insignia del ícono de la app: se pone a 0 al arrancar y cuando hay 0 no leídas | `main.dart:148-159`, `cmp_appbarmain.dart:225-228` |

---

## 5. Comportamiento sin red y con la cola de sincronización

| Situación | Qué pasa en la 2.3.1 | Fuente |
|---|---|---|
| Arranque en frío sin red con sesión | La validación falla → se borra el token → login, que exige red. **No se puede entrar** (inferido) | `user_provider.dart:350-362`, `api_database_service.dart:504-514` |
| Arranque en frío con red y token vencido (401) | `_handleResponse` lanza una excepción → se borra el token → login | `api_database_service.dart:306-309`, `user_provider.dart:352-362` |
| 401 o 403 con la app abierta | El interceptor **no se dispara**: las opciones base aceptan cualquier status menor que 500 como respuesta válida, así que Dio no llama a `onError` (inferido; certificar) | `api_database_service.dart:100`, `:169-211` |
| Login, registro, restablecer contraseña, gate (reenviar, cambiar, «Ya verifiqué») | Exigen red; muestran un error | — |
| Sync inicial sin red | Error y «Reintentar»; desde el login no hay forma de salir | `initialsync_page.dart:175-192` |
| Editar perfil sin red | Se guarda en local y en la cola; se sube al volver la red | `user_provider.dart:857-935` |
| Cambiar contraseña sin red | Queda en la cola **en claro**; el servidor la cambia cuando sincroniza | `user_provider.dart:914-916` |
| Foto de perfil sin red | Falla; no hay cola | `profile_provider.dart:466-546` |
| Borrar cuenta sin red | Falla en silencio y **muestra «Cuenta eliminada exitosamente»** (D-1) | `settings_page.dart:138-150` |
| «Sincronizar Ahora» sin red | Muestra éxito si `syncNow()` no lanza (NO VERIFICADO si lanza sin red) | `settings_page.dart:284-308` |
| Soporte, Galería, Ayuda, Introducción, Novedades | Exigen red: error, vacío o videos que fallan | secciones 3.2, 3.13-3.17 |
| Notificaciones | Se leen offline; marcar y borrar van a la cola | `notification_repository.dart` |
| Cerrar sesión con la cola pendiente | La cola se queda. El sync se detiene porque no hay token. **Si entra otro usuario, la cola del anterior se manda con el token del nuevo** (inferido) | `user_provider.dart:470-491`, lote 01 (`_performSync` sale si no hay token) |
| Banner | Rojo 4 s al perder la red, verde 3 s al recuperarla | `cmp_networkstatusbanner.dart:79-120` |

---

## 6. Deuda y defectos visibles en el código

| # | Defecto | Efecto | Fuente |
|---|---|---|---|
| D-1 | Configuraciones ignora el `false` de `deleteAccount` | Con contraseña incorrecta o sin red muestra «Cuenta eliminada exitosamente» y manda al login, **con la sesión viva y la cuenta sin borrar** | `settings_page.dart:138-150`, `user_provider.dart:1122-1128` |
| D-2 | Un arranque sin red cierra la sesión | La app no abre sin señal (contradice «local primero») | `user_provider.dart:350-362` |
| D-3 | `cancelAll()` de las notificaciones locales en **cada** arranque | Cancela todos los recordatorios agendados del calendario. El comentario de `calendar_addevent.dart:436` dice que «se reprograman al abrir», pero no hay código que lo haga (inferido; confirmar con el área del calendario) | `main.dart:148-159`; búsqueda de `reschedule` sin resultados |
| D-4 | `main.dart` lee claves que nadie escribe: `wa_userId` y `userId` | Los `stream_start` **nunca** se guardan en local (ni en primer plano ni en segundo plano), y el reinicio de la insignia al arrancar nunca corre | `main.dart:45`, `:82`, `:753`; la clave real es `wa_idUser` |
| D-5 | Interceptor 401/403 sin efecto | Un token revocado no cierra la sesión hasta el siguiente arranque en frío (inferido) | `api_database_service.dart:100`, `:169-211` |
| D-6 | Biometría incoherente | El interruptor del perfil (`wa_biometrics`) no lo lee nadie; `wa_biometric_enabled` se escribe y no se lee; el interruptor del registro no hace nada; el botón aparece sin credenciales; la contraseña se guarda en claro | `user_provider.dart:640`, `:1050-1067`; `api_database_service.dart:557`, `:616-617`; `signin_page.dart:385` |
| D-7 | Cambio de contraseña sin comprobar la actual | Cualquiera con el teléfono abierto cambia la contraseña; además viaja en claro en `sync_queue.data` | `profile_provider.dart:270-276`, `user_provider.dart:914-916` |
| D-8 | El correo se edita en Perfil sin contraseña ni verificación | Salta la regla del gate (`change-email` exige contraseña). Que el servidor lo acepte por `PUT` es NO VERIFICADO | `profile_page.dart:430-437`, `profile_provider.dart:340-358` |
| D-9 | Rama `needsInitialSync` de `ModuleController` → `SignInPage` | Es un callejón: el login no navega solo | `modulecontroller.dart:216-219` |
| D-10 | Cerrar sesión no limpia nada local | Dos cuentas en el mismo teléfono mezclan datos; la cola del anterior sale con el token del nuevo | `user_provider.dart:470-491` |
| D-11 | El gate no procesa el enlace pendiente al salir | El enlace compartido se pierde hasta el siguiente login | `email_verification_page.dart:108-121` |
| D-12 | `/initialsync` sin `onSyncFailed` | Sin red, el usuario queda atrapado en «Reintentar» | `routes.dart:167-176` |
| D-13 | Interruptores de introducción vivos | Encender la introducción en Configuraciones cambia el `home:` por debajo de la pila (inferido); apagar «Mostrar Nuevamente» la cierra en seco | `general_provider.dart:95-99`, `settings_provider.dart:62-72` |
| D-14 | `/onboarding` sin `OnboardingProvider` | Fallaría con `ProviderNotFound` si alguien lo usa (hoy nadie) | `routes.dart:52-53`, `onboarding_page.dart:87` |
| D-15 | Perfil con `listen: false` | El botón «Guardar» y los indicadores no reflejan el estado al momento (inferido) | `profile_page.dart:189`, `:193` |
| D-16 | Textos en inglés escritos a mano | Al menos 30 (login, perfil, logout, banner, Galería, notificaciones, enlaces profundos, mensajes del sync inicial, Soporte) | secciones 3.x |
| D-17 | Versión escrita a mano `'2.3.1'` en «Acerca de» | Se desfasa con cada versión | `cmp_drawer.dart:284` |
| D-18 | `alreadyVoted` sin traducir; tocar = votar | Voto involuntario; mensaje crudo | `artgallery_provider.dart:219-222`, `artgallery_page.dart:548-574` |
| D-19 | Borrar notificaciones sin confirmación | Pérdida accidental | `notifications_page.dart:871` |
| D-20 | Navegación con `pushNamedAndRemoveUntil(false)` por todas partes | «Atrás» cierra la app; el `home:` se pierde; los guardas del gate hubo que duplicarlos en 3 sitios | sección 2.2 |
| D-21 | Código muerto | `InitialSyncProvider`, `LIVE` del AppBar, `onSplashComplete`, `refreshToken()`, `verifyToken()`, `hasPendingSync()`, `_buildSyncStatus` | secciones anteriores |
| D-22 | Mezcla de UI de diseño | Combos (idioma, superficie, orden), `CircularProgressIndicator` y shimmer, botones sin ícono («Restablecer», enlaces), ícono de la ayuda de 31 × 31 | — |
| D-23 | `PageController(initialPage: currentHelp)` | La ayuda puede abrir en la página equivocada (inferido) | `help_page.dart:84-88` |
| D-24 | Permisos y ubicación pedidos al arrancar, antes de mostrar nada | El usuario mayor ve dos diálogos del sistema sobre la splash, sin contexto | `push_notification_service.dart:51`, `weather_service.dart:43-48` |
| D-25 | Las preferencias del cronómetro solo viven en el teléfono | Se pierden al cambiar de teléfono | `cmp_preferences.dart:48-102` |

---

## 7. Discrepancias doc vs código

| Doc dice | Código dice | Fuente |
|---|---|---|
| `checkAuthStatus()` «no vuelve a validar el token con el servidor» (`lote_05`) | Sí lo valida con `GET /api/user/me` y borra el token ante cualquier fallo | `user_provider.dart:348-362` |
| `setToken()` escribe en `ea_token` (`lote_05`) | Escribe en `wa_token` (`_tokenKey`) | `api_database_service.dart:68`, `:258` |
| El interceptor 401/403 cierra la sesión (`lote_01`, `lote_09`) | Existe, pero las opciones base aceptan los 4xx como respuesta, así que no se dispara (inferido) | `api_database_service.dart:100` |
| «Solo dos lugares borran las tres claves» (`lote_09`) | `checkAuthStatus` también borra `wa_token` y `wa_refreshToken` | `user_provider.dart:358-359` |
| Orden de `ModuleController`: Splash → Onboarding → SignIn → InitialSync → Chronometer (`lote_05`, `lote_08`) | Hay un 4.º paso (gate del correo) antes del sync, y el paso «InitialSync» devuelve `SignInPage` | `modulecontroller.dart:188-219` |
| `ModuleController:227-232` lee `wa_isonboarding` (`lote_06`) | Lee `generalProvider.isOnboarding` en `:171-176`; los números de línea son viejos | `modulecontroller.dart:171-176` |
| Borrar cuenta limpia 9 tablas (`lote_06`) | Limpia 10 (incluye `workouttime_local`) | `user_provider.dart:511-586` |
| Signup: «El `id` viaja vacío y lo genera el servidor» (`lote_10`) | El cliente genera `Uuid().v4()` | `user_provider.dart:723` |
| Ajustes: FirstCall, Paddock, Horse Running y Save On Stop; permisos Notifications, Camera, Microphone, Storage, Photos y Videos (`lote_05`) | Además: superficie, color del caballo sin asignar, 5 colores y volumen. Permisos: también Ubicación y Alarmas; Storage solo en Android menor a 13; Foto / Video solo en iOS | `cmp_preferences.dart`, `cmp_permission.dart` |
| Los `stream_start` se guardan en SQLite para unirse después (`lote_11`, `lote_03`) | El código lo intenta, pero lee `wa_userId`, que no existe: no se guarda nunca | `main.dart:45`, `:753` |
| «Un usuario sin caballos siempre vuelve a la sincronización inicial» (`lote_05`) | Pasa por la pantalla, pero `performMigration` responde «Already synced» al instante si ya existe `user_local` | `initial_sync_service.dart:88-99` |
| Claves `wa_biometrics` y `wa_biometric_enabled` como parte de la biometría (`lote_05`, `lote_01`) | Ninguna de las dos se lee en el login | `user_provider.dart:640`, `:1050-1067` |
| El comentario de `MorePage` promete «redirect to sign in if logged out» | No está implementado | `more_page.dart:27` |
| El comentario de `calendar_addevent.dart:436` dice que las notificaciones se reprograman al abrir la app | No hay reprogramación, y `main.dart` cancela todas al arrancar | `main.dart:155` |

---

## 8. Propuesta para la 2.5 por elemento (decide Luis)

**C** = Conservar · **M** = Mejorar (cómo) · **R** = Proponer retirar (por qué)

### Arranque y sesión
- **M — Arranque local primero:** con `wa_idUser` y un usuario local, entrar **sin esperar al servidor**. Validar el token en segundo plano y, ante un 401, renovar el token; sin red, no hacer nada. Nunca borrar el token por falta de red. Así funciona eAuction 2.0 (local primero de la 2.5).
- **M — Renovación del token** (refresh real) y un interceptor que funcione (sin el `validateStatus < 500` global o con su revisión).
- **M — Un solo controlador de navegación** (router declarativo con guardas: sesión → gate → descarga inicial → inicio), sin `pushNamedAndRemoveUntil(false)` repartidos. Un guarda en un solo sitio en vez de los 3 parches del gate.
- **R — Migraciones de una sola vez de la 2.x** (`FixWorkoutTypes`, `FixSyncQueueLapFormat`, `DeleteBadLaps`, limpieza de notificaciones de la v1): la 2.5 parte de un esquema drift nuevo. Si se migra SQLite → drift, se hace en un paso propio.
- **M — Permisos en contexto:** no pedir notificaciones ni ubicación al arrancar; pedirlas en la introducción o la primera vez que hagan falta (D-24).
- **R — `cancelAll()` en el arranque** (D-3).
- **C — Splash con foto al azar** de las 58. **M:** una sola splash (nativa + Flutter), sin la escala de 0,8.

### Login, registro y contraseña
- **C:** correo + contraseña, «Recordarme», selector de idioma en las pantallas de acceso, ayuda contextual, términos obligatorios, UUID del cliente, mensajes que no revelan si un correo existe.
- **M — Biometría:** desbloquear un token guardado, **no guardar la contraseña**. Un solo interruptor (en Perfil) que de verdad mande. Mostrar el botón solo si hay credencial (D-6).
- **R — Interruptor de biometría del registro**, que no hace nada (o se conecta al interruptor único).
- **M — Restablecer contraseña:** quitar la consulta local inútil. Pedir al API un enlace de restablecimiento en vez de una contraseña en claro por correo (backend).
- **M — Enlaces entre pantallas de acceso** con reemplazo, no apilando logins.
- **C — Gate de verificación de correo** (Ya verifiqué, Reenviar, Cambiar correo, Cerrar sesión) y su política (`emailGraceUntil`, dejar pasar ante un error). **M:** guarda único; procesar el enlace pendiente al salir (D-11).

### Descarga inicial
- **C — Pantalla de progreso por etapas.** **M:** paginar todo; poder reanudar; textos en l10n; salida «Cerrar sesión» o «Omitir» siempre (D-12). Decidir por `initialSyncCompleted` y no por la existencia de `user_local`.
- **R — `InitialSyncProvider`** (código muerto).

### Navegación
- **C — Barra inferior de 5** (Entrenamientos, Caballos, Tendencias, Calendario, Más) **+ menú lateral + FAB**. **M:** que la barra esté en todas las secciones raíz (hoy falta en el carrusel); decidir si el cronómetro entra en la barra; «atrás» coherente; insignias si se acuerdan; botones de 38 × 38.
- **C — Barra superior** con campana e insignia de no leídas, botón de perfil y logo → Novedades con la insignia «NUEVO».
- **M — «Acerca de»** con la versión leída de `package_info`, no escrita a mano (D-17).
- **C — Enlaces profundos** (caballo y entrenamiento) con el pendiente guardado hasta tener sesión. **M:** textos en l10n; la 2.5 local primero guarda primero y sincroniza.
- **C — Destinos por tipo de notificación.** **M:** un solo manejador para push y para la lista (hoy la lista manda `stream_start` al carrusel sin comprobar si sigue en vivo).

### Más, Perfil y Configuraciones
- **C — Perfil:** foto (cámara o galería), nombre, apellido, teléfono y cambio de contraseña. **M:** foto en cola con `syncStatus` 0/1/2; contraseña **validada contra el servidor** y nunca en claro en la cola (D-7); **correo solo por el flujo de `change-email`** (D-8); textos en l10n; un estado reactivo.
- **C — Configuraciones:** idioma, preferencias del cronómetro, permisos, política de privacidad, Sincronizar ahora, Notificaciones, Galería de Arte, Cerrar sesión, Eliminar cuenta.
  - **M:** guardar las preferencias en `user.preferences` (nube) para que viajen al cambiar de teléfono (D-25).
  - **M:** hojas modales en vez de combos.
  - **M:** releer los permisos al volver de los ajustes del sistema.
  - **M:** «Sincronizar ahora» con el estado real de la cola (pendientes y atascados).
- **M — Cerrar sesión:** con «una cuenta, un teléfono», definir qué se hace con lo local: avisar de pendientes y no perder nada sin subir. Al entrar otra cuenta, limpiar o aislar (D-10). Decisión de Luis.
- **M — Eliminar cuenta:** comprobar el resultado (D-1); confirmación en rojo y Cancelar con contorno; sin red → mensaje claro.
- **M — Introducción / Novedades:** decidir si «volver a mostrar la introducción» se queda. Que la introducción no reaparezca tras cada logout salvo decisión. Que el interruptor no expulse en seco (D-13).

### Contenido y comunidad
- **C — Ayuda contextual por pantalla** (`currentHelp`), con contenido del API. **M:** caché local del índice; `AppViewerScaffold`; corregir la página inicial (D-23).
- **C — Introducción (7 videos) y Novedades (2 videos).** **M:** reemplazo en l10n; spinner en vez de shimmer.
- **C — Galería de Arte** (58 obras, voto global, una vez por usuario; excepción documentada a «local primero»). **M:** separar «ver» de «votar» (D-18); traducir `alreadyVoted`; visor `AppViewerScaffold` con compartir.
- **C — Notificaciones** (lista local, búsqueda, marcar todas, borrar). **M:** confirmación al borrar (D-19); tirar para refrescar; textos en l10n.
- **C — Soporte y sugerencias.** **M:** cola para enviar sin red; textos en l10n.
- **C — Banner de red.** **M:** l10n y alineación con el indicador de sync.

---

## 9. Preguntas abiertas para Luis

1. **Arranque sin red:** ¿confirmas que la 2.5 debe abrir con la sesión local aunque no haya red, y que el token solo se invalida tras un 401 real y un intento fallido de renovación?
2. **Cerrar sesión con «una cuenta, un teléfono»:** ¿se borran los datos locales al cerrar sesión (después de subir los pendientes), o se conservan para la misma cuenta? ¿Y si entra otra cuenta en el mismo teléfono?
3. **Biometría:** ¿se conserva? Si se conserva, ¿te parece bien desbloquear un token guardado en vez de guardar la contraseña?
4. **Introducción:** ¿debe volver a salir después de cada cierre de sesión, como hoy? ¿Se mantiene el interruptor «volver a mostrarla» en Configuraciones?
5. **Novedades:** hoy el interruptor solo pone la insignia «NUEVO» en el logo. ¿Se conserva así, se abre sola al estrenar versión, o se retira?
6. **Galería de Arte:** ¿tocar una obra debe seguir votando, o se separa en un botón «Votar»?
7. **Correo en Perfil:** ¿se permite editar el correo ahí, o solo por «Cambiar correo» con contraseña y verificación?
8. **Preferencias del cronómetro** (colores, sonidos, volumen, superficie): ¿viajan en la nube con la cuenta o se quedan en el teléfono?
9. **Barra inferior:** ¿el cronómetro entra como pestaña? ¿La barra aparece también en el carrusel y el cronómetro, o se mantiene el menú lateral ahí?
10. **D-3 (recordatorios cancelados al arrancar):** ¿lo has visto en la práctica? Afecta al inventario del calendario.
11. **Eliminar cuenta sin red:** ¿se bloquea con un mensaje, o se encola la baja para cuando vuelva la red?
12. **Restablecer contraseña:** ¿se cambia el backend a un enlace de restablecimiento, o se mantiene la contraseña nueva por correo?
