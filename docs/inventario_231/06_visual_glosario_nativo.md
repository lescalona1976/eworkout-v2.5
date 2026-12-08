# Inventario 2.3.1 — Área 6: sistema visual, glosario, dependencias y nativo

Fecha: 2026-12-07 16:22 (hora de Costa Rica). Fuente: el repo de la 2.3.1 en `../../v2.0/eworkout`, que es de solo lectura (versión 2.3.1, build 152).

## Cómo leer este documento

- **El código manda.** Si un documento dice otra cosa que el código, vale el código y la diferencia queda en «Discrepancias».
- Las rutas son relativas al repo de la 2.3.1. `lectura_231/lote_NN.md` remite a las síntesis de `docs/lectura_231/`.
- **NO VERIFICADO** quiere decir que no pude comprobarlo leyendo: hace falta compilar, abrir un dispositivo o consultar una tienda.
- Los conteos salen de `grep -rE` sobre `lib/`, sin `lib/generated/`. Cuentan líneas, no apariciones dentro de una línea.
- **Sin credenciales.** La clave de OpenWeatherMap de `app_constants.dart:37`, la configuración de Firebase, la firma Android y el equipo de Apple aparecen como «[credencial omitida]». No se abrieron `google-services.json`, `GoogleService-Info.plist`, `key.properties`, `.jks`, `.p8` ni `.p12`.
- En esta área, la sección «Pantallas y flujos» se reemplaza por las secciones 1, 2 y 3.

---

## Archivos leídos completos

De 31 archivos del área, 27 se leyeron completos.

| Archivo | Líneas |
|---|---|
| `lib/src/core/constants/app_constants.dart` | 660 |
| `lib/src/core/utils/app_utilities.dart` | 1014 |
| `lib/src/app.dart` | 79 |
| `lib/src/components/cmp_horseicon.dart` | 37 |
| `lib/src/components/cmp_waitingshimmer.dart` | 39 |
| `lib/src/components/cmp_datanoavailable.dart` | 140 |
| `lib/src/components/cmp_dialog.dart` | 213 |
| `lib/src/components/cmp_scaffoldmessenger.dart` | 114 |
| `lib/src/features/workouts/stopwatch/horseicons.dart` | 19 |
| `pubspec.yaml` | 184 |
| `android/app/build.gradle` (la firma se leyó sin anotar valores) | 125 |
| `android/build.gradle` | 67 |
| `android/settings.gradle.kts` | 28 |
| `android/gradle.properties` | 14 |
| `android/app/src/main/AndroidManifest.xml` | 215 |
| `android/app/src/main/kotlin/com/stelliscorp/eworkout/MainActivity.kt` | 27 |
| `android/app/src/main/res/values/styles.xml`, `values-night/styles.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml` | 24 + 24 + 19 + 19 |
| `android/app/src/main/res/values/colors.xml`, `strings.xml`, `mipmap-anydpi-v26/ic_launcher.xml`, `drawable/launch_background.xml`, `xml/file_paths.xml`, `raw/keep.xml` | 4 + 3 + 9 + 9 + 9 + 2 |
| `ios/Runner/Info.plist` | 137 |
| `ios/Runner/Runner.entitlements` | 12 |
| `ios/Runner/AppDelegate.swift` | 56 |
| `ios/Podfile` | 97 |
| `packages/ed_screen_recorder/pubspec.yaml`, `android/build.gradle`, `android/src/main/AndroidManifest.xml` | 33 + 65 + 35 |

**Leídos en parte:**

- `lib/src/modulecontroller.dart:125-225`, el `MaterialApp` y su tema;
- `lib/main.dart:110-140`, el modo inmersivo;
- `lib/src/components/cmp_optionselector.dart:200-236`;
- `lib/src/components/cmp_appbarmain.dart:586-615`;
- `lib/src/components/cmp_drawer.dart:275-300`;
- `lib/src/features/workouts/stopwatch/timerclock.dart:70-112`;
- `lib/src/features/horses/horsedetails_page.dart:195-250`;
- `ios/Runner.xcodeproj/project.pbxproj`, solo grep de versión, bundle, target y equipo;
- `lib/firebase_options.dart`, solo su estructura, sin los valores.

**Analizados enteros con un script, sin leerlos línea por línea:**

- `lib/l10n/intl_es.arb` e `intl_en.arb` (993 líneas cada uno, 863 claves);
- `pubspec.lock`, para las versiones resueltas;
- `assets/`, con las referencias de cada archivo en `lib/`.

**Solo buscados:** los demás componentes de `lib/src/components/`, las páginas que usan colores o íconos sueltos, `ios/Podfile.lock` y `ios/Runner/Base.lproj/LaunchScreen.storyboard`.

---

## 1. Sistema visual actual

### 1.1 El tema

- El `MaterialApp` vive en `ModuleController`: `useMaterial3: true`, `fontFamily: 'Poppins'`, `visualDensity: adaptivePlatformDensity` y **`colorSchemeSeed: kPrimaryColor`**, el dorado `#DAA520` (`lib/src/modulecontroller.dart:143-152`).
- Todo el `ColorScheme` (primary, surface, outline, onSurface…) lo genera Material 3 desde esa semilla dorada. En el código hay 392 líneas con `colorScheme.` y 250 con `Theme.of(`, en 58 archivos.
- `themeMode: ThemeMode.system`, pero **no hay `darkTheme`** (0 apariciones). La app siempre se pinta clara (`modulecontroller.dart:144`).
- **No se bloquea la orientación.** No hay ningún `setPreferredOrientations` en `lib/`. El comentario de `main.dart:115-116` («app.dart locks portrait for phones») es falso: `app.dart:62-63` dice lo contrario.
- **Android, modo inmersivo:** `SystemUiMode.immersiveSticky`, con barras transparentes e íconos oscuros, desde `main.dart:119-133`. También se activa en `loading_page.dart:39` y `chronometer_page.dart:538, 3547, 3571`.
- `App` envuelve `ModuleController` y `CmpNetworkStatusBanner` en un `Stack` alineado abajo, con `Directionality` LTR fija (`lib/src/app.dart:65-73`).

### 1.2 La paleta: `AppColors` (`lib/src/core/constants/app_constants.dart:61-106`)

| Token | Valor | Uso declarado | Alias heredado (`:185-213`) |
|---|---|---|---|
| `primary` | `#DAA520` dorado | semilla del tema | `kPrimaryColor` |
| `secondary` | `#FFC300` | amarillo | `kSecondaryColor` |
| `inversePrimary` | `#FFD235` | — | `kInversePrimaryColor` |
| `error` | `#C62828` | rojo | `kRedColor` |
| `success` | `#2E7D32` | verde | `kGreenColor` |
| `warning` | `#FFD700` | amarillo | `kYellowColor` |
| `info` | `#751D85` | morado | `kPuppleColor` (sic) |
| `danger` | `#EC2C29` | — | `kFourColor` |
| `white` / `black` | `#FFFFFF` / `#272726` | — | `kWhiteColor` / `kBlackColor` |
| `textPrimary` / `textSecondary` / `textHint` | `#272726` / `#5B5B5B` / `#979797` | — | `kZambeziColor` = textSecondary, `kTextFieldColor` = textHint |
| `greyDark` / `greyMedium` / `greyLight` / `greyBackground` | `#A8A8A8` / `#C3C3C3` / `#E3E3E3` / `#E7E3E3` | — | `kDarkGreyColor`… `kButtonNavBackColor` |
| `teal` | `Colors.teal` | — | `kTealColor` |
| `yellowBorder` | `#FFD900` | — | `kYellowBorderColor` |
| `lastWorkoutBackground` | `#DAA520` | fondo del último trabajo | — |

En el mismo archivo hay más «tokens»:

- `AppTextStyles` (`:219-247`);
- `AppSpacing` (`:264-297`);
- `AppBorders` (`:326-346`);
- `AppSizes` (`:366-387`): botones de 36, 44 y 52, e íconos de 16 a 48;
- `AppAnimations` (`:393-401`).

**Casi no se usan:**

- `AppTextStyles.` aparece en 8 líneas de 3 archivos;
- `AppSizes` y `AppAnimations`, solo en `profile_page.dart` y `horsedetails_page.dart`;
- `AppColors.`, en 181 líneas de 23 archivos.

### 1.3 Colores de dominio

**Superficie** (`app_constants.dart:88-90`, mapeados en `app_utilities.dart:982-988`):

| Superficie | Color | Si el valor no se conoce |
|---|---|---|
| `Turf` | `#7B9C58` verde | — |
| `Dirt` | `#8C705C` café | **por defecto** |
| `Artificial` | `#A69681` arena | — |

**Pelaje del caballo** (`app_constants.dart:93-98`, mapeados en `app_utilities.dart:970-979`):

| Valor canónico | Alias aceptados | Color | Fecha del cambio |
|---|---|---|---|
| `Unassigned` | — | `#3A4DB0` («EquiTime Blue»), **por defecto** | 6-feb-2026 |
| `Black` | `BLK` | `#272726` | — |
| `Chestnut` | `CH` | `#DDAD6B` | 22-nov-2025 |
| `Brown / Dark Brown` | `B`, `DB/BR` | `#A55231` | 22-nov-2025 |
| `Grey / Roan` | `GR/RO` | `#8E8E8E` | 6-feb-2026 |
| `White` | `W` | `#F7F7F7` | 22-nov-2025 |

**El pelaje elige además el GIF del caballo que corre** en la pista: `assets/horse_running_<pelaje>_{left,right}.gif` (`stopwatch/timerclock.dart:87-108`). Si el valor no se conoce, cae en el GIF **negro**, no en el de Unassigned.

**Hay tres mapeos de pelaje a color, y cada uno cae en un color distinto:**

- `getHorseColor` cae en Unassigned (`app_utilities.dart:978`);
- `_getColorForHorse` cae en `kDarkGreyColor` (`horsedetails_page.dart:203-219`);
- `cmp_preferences.dart:117` tiene su propia copia.

**Color del trabajo (`customColor`):** el usuario lo elige con `CmpDialog.showColorPicker` (`MaterialPicker` de flutter_colorpicker, `cmp_dialog.dart:99-133`). Se guarda como texto y `getWorkoutColor` lo interpreta (`app_utilities.dart:924-949`). Acepta un entero o el formato `"Color(0x…)"`; si no puede, devuelve `kBlackColor`.

**Fondo según el clima:** `_getWeatherBackgroundColor` (`workout_carousel_page.dart:2716`), que es de otra área.

**Niveles de acceso**, solo con íconos y sin color propio (`horseusers_page.dart:70-76`):

| Acceso | Ícono |
|---|---|
| Owner | corona |
| Trainer | cronómetro |
| Guest | ojo |
| Blocked / Suspended | alerta |

**Género** (`horsedetails_page.dart:222-235`):

| Género | Ícono |
|---|---|
| Stallion, Colt, Gelding | símbolo masculino |
| Mare, Filly | símbolo femenino |
| Unassigned | círculo de ayuda |
| Si no se conoce | `strokeRoundedYenCircle`: el yen, un ícono equivocado |

### 1.4 Colores y medidas sueltos (grep)

| Patrón | Líneas | Archivos | Dónde se concentran |
|---|---|---|---|
| `Color(0x…)` literal | 93 | 11 | `horsetrends_page.dart` 31, `app_constants.dart` 28, `trends_page.dart` 21. 64 valores distintos: las paletas de gráficos de `trends_page.dart:72-89`, por ejemplo `#6B9BD2`, `#7DCFB6`, `#B794C7` y `#E8A598` |
| `Colors.` de Material (sin `AppColors.`) | 716 | 64 | `workout_carousel_page.dart` 70, `chronometer_page.dart` 57, `horselist_page.dart` 52, `workout_dialogshare.dart` 43, `horse_dialogshare.dart` 38, `clockpainter.dart` 35 |
| Los más frecuentes | `Colors.white` 290 · `Colors.black` 96 · `Colors.transparent` 68 · `Colors.red` 39 · `Colors.red.shade600` 23 · `Colors.white70` 20 · `Colors.grey` 20 · `Colors.blue` 19 | | |
| `withNewOpacity(` (extensión propia, `app_utilities.dart:79-84`) | 387 | 41 | |
| `withValues(` | 78 | 20 | |
| `fontSize:` literal | 143 | 46 | Valores: 16 (28), 14 (28), 12 (21), 11 (15), 10 (13), 13 (7), 20 (5), 18 (4), 24 (3), 9 (4), 15 (2), 40 (1), 32, 23, 19 y 17 (1 cada uno) |
| `fontWeight:` literal | 284 | 59 | |
| `EdgeInsets.` | 528 | 63 | |
| `BorderRadius.circular(` | 340 | 61 | |

**Conclusión:** casi todo color, letra y medida va suelto en las pantallas. Las clases `App*` existen, pero se ignoran.

### 1.5 Tipografía

- **Poppins, empaquetada:** pesos 300, 400, 500, 600 y 700, en `fonts/Poppins-*.ttf` (`pubspec.yaml:166-177`). Es la letra del tema (`modulecontroller.dart:150`).
- **`CustomIcons`** (`fonts/CustomIcons.ttf`, `pubspec.yaml:178-180`) es una fuente de íconos propia.
- **google_fonts no se usa en la práctica.** Su único import está en `app_utilities.dart:16`, dentro de `createTextTheme` (`:29-42`), una función que nadie llama. Tampoco se descarga ninguna fuente en tiempo de ejecución.
- Los estilos se sacan casi siempre de `theme.textTheme.*` (359 líneas) con `copyWith(fontSize:…)`. Los globales heredados (`superTitleText`, `titleText`, `normalText`… en `app_constants.dart:253-258`) **son mutables**: no llevan `const`.

### 1.6 Íconos

| Fuente | Uso | Detalle |
|---|---|---|
| **hugeicons 0.0.11** (`strokeRounded*`) | 350 líneas, 41 archivos, 137 íconos distintos | El ícono principal de la app. Los más usados: Cancel01 (18), StopWatch (15), Calendar03 (13), Delete02 (11), Share08 (10), InformationCircle (10) y CheckmarkCircle02 (10) |
| **Material `Icons.`** | 188 líneas, 42 archivos, 96 íconos distintos | Mezclados con los de hugeicons. Por ejemplo, el clima (`Icons.air`, `ac_unit`, `wb_sunny`, `umbrella`, `foggy`) y los snackbars (`error_outline`, `check_circle_outline`, `info_outline`) |
| **flutter_material_design_icons** (`MdiIcons`) | 6 líneas | `horseVariant`, `timerOutline` y `clockOutline`, solo en la sincronización inicial (`initialsync_page.dart:217-219`) y en el indicador de sincronización (`cmp_syncstatusindicator.dart:316-324`). **El único `horse-variant` de la app** |
| **`CustomIcons`** (fuente propia, `stopwatch/horseicons.dart:3-19`) | 10 glifos | `horsevariantleft/right`, `horsevariantfast*`, `horseleft/right`, `horse*vector`, `doubletap` y `gatehorse`. Se dibujan en la pista con `clockpainter.dart` (líneas 107, 303-311 y 450-589) |
| **Imagen PNG del caballo** | `CmpHorseIcon` → `assets/caballo_karelis.png` (`cmp_horseicon.dart:29-35`) | La cabeza de caballo azul. Reemplazó a los íconos de caballo de hugeicons (comentario `:3`). La usan 6 archivos, y además la barra inferior, el drawer, el FAB y la lista de caballos |
| **Íconos de navegación en PNG** | `cronometro_karelis.png`, `tendencia_karelis.png` y `caballo_karelis.png` | `cmp_bottomnavigationbart.dart:53-55`, `cmp_drawer.dart:213-216` y `cmp_floatingactionbutton.dart:163, 172` |
| `cupertino_icons` | 0 | Sin uso |

- `Icons.pets` **no aparece** (0).
- **Hay íconos de gimnasio que sobraron de una plantilla genérica:**
  - `Icons.fitness_center_rounded` es el respaldo si el logo no carga (`cmp_appbarmain.dart:606`, `cmp_drawer.dart:296`);
  - `HugeIcons.strokeRoundedDumbbell02` y `strokeRoundedBodyArmor` aparecen en los estados vacíos «workout» y «exercise» (`cmp_datanoavailable.dart:121-123`).

### 1.7 Logo y marca EQUITIME CRONÓMETRO

El nombre visible es **«Equitime Chronometer»** en Android (`AndroidManifest.xml:88`), en iOS (`Info.plist:15-16`) y en l10n (`appName`, igual en ambos idiomas).

**Medí el azul de la marca** decodificando el PNG: es **`#273382`** en `splash.png`, `appicon.png` y `logo_full.png`. Es **el mismo índigo `brandIndigo #273382` de eAuction 2.0** (`eauction/lib/design/tokens.dart:11`).

**Ese azul no está en el código.** El token llamado «EquiTime Blue - brand identity» es **`#3A4DB0`** (`app_constants.dart:98`), otro tono, y solo se usa como color de caballo `Unassigned`. El tema de la app es **dorado**.

| Asset | Tamaño | Uso | Fuente |
|---|---|---|---|
| `assets/appicon.png` | 125×125 RGBA | Ícono de la app: cronómetro azul con una «E» y un caballo (flutter_launcher_icons) | `pubspec.yaml:94-101` |
| `assets/splash.png` | 1080×1080 | Splash nativo: el ícono más «EQUITIME / CHRONOMETER» en azul sobre blanco | `pubspec.yaml:103-105` |
| `assets/logo_blue.png` | 125×125 | Logo en el AppBar (44 px, con la insignia de novedades), en el «Acerca de», en la marca de agua de la cámara y en las hojas de compartir | `cmp_appbarmain.dart:603`, `cmp_drawer.dart:291`, `chronometer_page.dart:1618`, `chronometer_camera_preview.dart:359`, `workout_dialogshare.dart:574`, `horse_dialogshare.dart:503` |
| `assets/logo_full.png` | 415×512 | Logo completo en las pantallas de acceso | `features/auth/widgets/auth_widgets.dart:101` |
| `assets/caballo_karelis.png` | 1080×1080 | Cabeza de caballo azul | §1.6 |
| `assets/cronometro_karelis.png`, `tendencia_karelis.png` | 1080×1080 | Íconos de navegación | §1.6 |
| `assets/backgrounds/0..57.jpg` | 58 fotos | Fondo al azar del splash (`splash_page.dart:37`) y de las pantallas de acceso (`auth_widgets.dart:21`); fijo el `0.jpg` en la verificación de correo (`email_verification_page.dart:40`); también la galería de arte (`artgallery_page.dart:560, 593`) | |
| **Sin uso en `lib/`** | | `logo_full_blue.png`, `android_splash.png`, `splash_android.png` (solo en un bloque comentado del pubspec), `calendario_karelis.png`, `calendario_karelis_bck.png`, `more_karelis.png`, `horserounded.svg`, `swipeup.svg`, `swipedown.svg`, `tapdouble.svg`, `10-seconds.mp3`, `20-seconds.mp3`, `30-seconds.mp3`, `eworkoutlocal.db` | grep de cada nombre |

`assets/eworkoutlocal.db` pesa 124 KB y es un SQLite **vacío**, con el esquema viejo de la v1 (13 tablas, 0 filas). Va dentro del paquete porque `assets/` se declara entero (`pubspec.yaml:162-164`).

**Sonidos:**

- `beep-3.wav`, `paddock.wav` y `horse_running.wav` suenan en el cronómetro (`chronometer_provider.dart:373, 378, 489, 527`) y en el stream (`chronometer_stream_provider.dart:348-407`);
- `first_call.wav` suena en el stream (`:188`) y es el sonido de las notificaciones: Android lo lee de `res/raw/first_call.mp3` y iOS de `ios/Runner/Resources/first_call.caf` (`local_notification_service.dart:54, 227, 239`).

**Postes de la pista:** `pole_green.png` y `pole_red.png` (`timerclock.dart:75-84`).

### 1.8 Modo oscuro

- **En Flutter no hay modo oscuro:** falta el `darkTheme` (§1.1).
- En Android sí hay `values-night/styles.xml` y `values-night-v31/styles.xml`, que ponen `Theme.Black.NoTitleBar` en `LaunchTheme` y en `NormalTheme`.
  - Con el teléfono en modo oscuro, la ventana de fondo es negra hasta que Flutter dibuja, y el splash sigue blanco (`launch_background.xml` con `background.png` + `splash.png`). Es un posible parpadeo negro y blanco, NO VERIFICADO.
- `forceDarkAllowed=false` en todos los temas de arranque.

### 1.9 Componentes que se reutilizan (`lib/src/components/`)

Uso = archivos que lo referencian (grep `Nombre[.(<]`).

| Componente | Líneas | Uso | Qué es |
|---|---|---|---|
| `CmpScaffoldMessenger` | 114 | 35 | Snackbars flotantes de error (`Colors.red.shade600`), éxito (`green.shade600`) y aviso (`orange.shade600`). 3 s, radio 12, ícono blanco más título l10n (`error` o `success`) y mensaje de hasta 3 líneas. Limpia los anteriores. Tiene una `GlobalKey` global (`cmp_scaffoldmessenger.dart:4-113`) |
| `CmpWaitingShimmer` | 39 | 21 | **Shimmer** de espera, con radio 12 y colores de `colorScheme.outline`/`surface` (`cmp_waitingshimmer.dart:6-38`) |
| `CmpAppBarMain` | 766 | 18 | AppBar con el logo, la insignia de novedades y el contador de notificaciones |
| `CmpTextFormField` | 274 | 14 | Campo de texto |
| `CmpDataNoAvailable` | 140 | 13 | Estado vacío animado (fade + escala elástica, 800 ms): ícono de hugeicons en un círculo, título, subtítulo y botón opcional de radio 25. Cuatro tipos (`noData`, `workout`, `exercise`, `timer`), cada uno con su color suelto: `#6366F1`, `#10B981`, `#F59E0B` y `amberAccent.shade700` (`cmp_datanoavailable.dart:118-140`) |
| `CmpCustomPageRoute` | 164 | 12 | Transiciones de página |
| `CmpDialog` | 213 | 9 | `AlertDialog` blanco de radio 16, con cabecera `colorScheme.primary`, título blanco y una X para cerrar. Botón primario relleno y secundario con contorno gris. Variantes: `showInfo`, `showConfirm` (No/Sí), `showImageSource` (Foto/Galería/Video) y `showColorPicker`. `barrierDismissible: false` en info y confirm (`cmp_dialog.dart:7-212`) |
| `CmpHorseIcon` | 37 | 6 | Cabeza de caballo PNG (§1.6) |
| `CmpBottomNavigationBar`, `CmpCustomLanguageDropdown`, `CmpFloatingActionButton`, `CmpVideoPlayer` | — | 5 cada uno | |
| `CmpDrawer`, `CmpShare`, `CmpShowAndHideBottomNavBar` | — | 4 | |
| `CmpAudioPlayer`, `CmpAudioRecorder`, `CmpPermission`, `CmpPhotoView`, `CmpPreferences`, `CmpSupportAndSuggestions` | — | 3 | |
| `CmpOptionSelector` | 236 | 2 + helpers | **Selector en hoja modal**, con búsqueda opcional e ícono o color por opción. Helpers: `horseColorSelector`, `genderSelector` y `custom` (`cmp_optionselector.dart:205-235`) |
| `CmpNetworkStatusBanner`, `CmpDownloadFile`, `CmpStackedBarChart` | — | 2 | |
| `SyncStatusIndicator` / `ManualSyncButton` | 338 | 1 | |
| **`CmpDropdownSearch`** | 546 | **0** | **Código muerto** |

### 1.10 Los patrones de hoy (lo que la 2.5 debe saber)

| Patrón | Cómo se hace hoy | Fuente |
|---|---|---|
| Selección | Hay de todo: `CmpOptionSelector` en hoja (superficie, acceso, pelaje, género), `DropdownButton` combo (8 líneas en 3 archivos; por ejemplo, la superficie en `cmp_preferences.dart:310-327`) y `dropdown_search` para el caballo (4 archivos) | grep |
| Espera | **Shimmer** (64 líneas en 22 archivos) y `CircularProgressIndicator` (53 líneas en 32 archivos) | grep |
| Avisos | Snackbar flotante `CmpScaffoldMessenger` | §1.9 |
| Confirmación | `CmpDialog.showConfirm` (No/Sí). Hay 8 `AlertDialog` propios fuera de él, en 5 archivos | grep |
| Hojas | `showModalBottomSheet`: 11 líneas en 9 archivos | grep |
| Eliminar | No hay un estilo único. `Colors.red` aparece suelto | grep |
| Estado vacío | `CmpDataNoAvailable` | §1.9 |

### 1.11 Qué comparte con eAuction 2.0

Comparado con `eauction/v2.0/eauction/lib/design/tokens.dart` y `track_tokens.dart`, solo en lo que coincide:

- **Letra:** Poppins en las dos (`AppFonts.display/body = 'Poppins'`, `tokens.dart:167-180`).
- **Azul de marca:** el `#273382` de los logos de Equitime es `AppPalette.brandIndigo` (`tokens.dart:11`).
- **Colores de pista:** idénticos. `dirt #8C705C`, `turf #7B9C58` y `artificial #A69681` (`track_tokens.dart:11-13`) son los de `AppColors.surface*` de aquí. El borde `edge #272726` es el `black` de aquí, y `poleGreen #2E7D32` es el `success` de aquí.
- **Escala de espacios y radios:** eAuction 2.0 tiene `AppSpace`, `AppRadius` y `AppSize` con escala de íconos y objetivo táctil de 48 (`tokens.dart:272-330`). Aquí hay versiones parecidas (`AppSpacing`, `AppBorders` y `AppSizes`), pero no se usan.
- **No comparten:** la semilla dorada, el modo oscuro (eAuction 2.0 tiene `AppColors` como `ThemeExtension` con versión clara y oscura, `tokens.dart:60-113`) ni el paquete de íconos.

---

## 2. Glosario y reglas de producto

### 2.1 Valores canónicos (`AppDropdownOptions`, `app_constants.dart:488-524`)

| Dominio | Valores canónicos (Title Case, en inglés) | ¿Se traducen en la UI? | Fuente |
|---|---|---|---|
| Tipo de trabajo | `Gallop`, `Handily`, `Breezing`, `Work` | **No.** No hay claves l10n `gallop`, `handily`, `breezing` ni `work`: se muestran en inglés | `:491`; arb sin esas claves |
| Superficie | `Artificial`, `Dirt`, `Turf` | Las claves existen (`dirt` = «Tierra», `turf` = «Césped», `artificial` = «Artificial»), **pero los selectores muestran el valor crudo en inglés**: `CmpOptionSelector` pinta `Text(option)` (`cmp_optionselector.dart:180`) y `cmp_preferences.dart:316` pinta `Text(surface)`. `artificial` no se usa en ningún lado | `:494` |
| Condición de pista | `Fast`, `Good`, `Yielding`, `Soft`, `Heavy`, `Frozen` | No hay claves. **La lista no se usa en ninguna pantalla** (`trackConditionsList` sin referencias). El modelo la guarda como enum en minúsculas, `TrackCondition { fast, good, yielding, soft, heavy, frozen }` (`mdl_workout.dart:9`, `local_database.dart:1062, 1093`) | `:497` |
| Intervalos | `1D`, `7D`, `2W`, `5W`, `13W`, `26W` | **Sin uso** (`intervalDaysList` sin referencias) | `:500` |
| Acceso (selector) | `Owner`, `Trainer`, `Guest`, `Blocked` | No: el selector muestra el valor crudo (`horseusers_page.dart:566`). Sí hay textos descriptivos: `ownerAccess` «Acceso de Propietario», `trainerAccess` «Acceso de Entrenador», `guestAccess` «Acceso de Invitado», con descripciones (`*AccessDescription`) | `:504` |
| Acceso (todos los valores) | además `Suspended` | `Blocked` y `Suspended` **significan lo mismo**: `isBlockedAccess()` | `:508-514` |
| Género | `''`, `Unassigned`, `Stallion`, `Mare`, `Gelding`, `Colt`, `Filly` | Solo `stallion` = «Semental» y `unassigned` = «No Asignado». El resto, en inglés crudo | `:517` |
| Pelaje | `''`, `Unassigned`, `Black`, `Chestnut`, `Brown / Dark Brown`, `Grey / Roan`, `White` | No. El selector filtra el vacío (`cmp_optionselector.dart:210`) | `:520` |
| Distancia | `01 Furlongs` … `10 Furlongs`, `Gate A`, `Gate B` | No | `:523` |
| Filtro de caballos | `HorseFilterType.all` → `'All'`, `favorites` → `'Favorites'` | `displayName` fijo en inglés | `:596-608` |
| Caballo sin asignar | `idHorse = ''`. En las tendencias llega como `'UNASSIGNED'` y se traduce a `unassigned` | Sí | `trends_page.dart:699, 845` |

### 2.2 Normalizadores (`WorkoutFieldNormalizer`, `app_constants.dart:614-656`)

- **`normalizeWorkoutType`:** pasa el valor a minúsculas y lo mapea. `gallop` → `Gallop`; `handily`, `handling` y `handgallop` → `Handily`; `breezing` y `breeze` → `Breezing`; `work` → `Work`. Si viene **vacío o no se conoce, devuelve `Breezing`**.
- **`normalizeSurface`:** `dirt` → `Dirt`; `turf` → `Turf`; `artificial`, `synthetic`, `all_weather` y `sand` → `Artificial`. Si viene **vacío o no se conoce, devuelve `Dirt`**.
- **Dónde se aplica** (son los 5 puntos que dice la documentación, y se verificaron):
  - el PUSH y el PULL de `sync_service.dart:32, 38, 1517, 1521`;
  - la sincronización inicial, `initial_sync_service.dart:248, 252`;
  - el guardado local, `workout_repository.dart:35, 41`;
  - la migración, `database/migrations/fix_workout_types.dart:52-101`;
  - y además las tendencias, `trends_repository.dart:642`.
- **`toTitleCase()`** pone en mayúscula la primera letra de cada palabra y el resto en minúscula (`app_utilities.dart:164-167`). Con `TitleCaseTextFormatter` (`:171-188`) se aplica **mientras el usuario escribe**:
  - en el nombre y apellido del registro (`signup_page.dart:222, 233`) y del perfil (`profile_page.dart:420, 428`, `profile_provider.dart:178, 184`);
  - en los campos de caballo (`horsedetails_page.dart:519-721`);
  - en el hipódromo, el entrenador, el jinete **y los comentarios** del trabajo (`workout_carousel_page.dart:2255-2258, 2438-2497`);
  - en el nombre de un caballo nuevo (`:416`) y en los títulos del AppBar (`cmp_appbarmain.dart:437, 564`).

### 2.3 Distancias, lapsos y velocidad

- **Un lapso son 200 m** (`WorkoutConstants.lapDistanceMeters`, `app_constants.dart:116`), aunque un furlong mide 201,168 m (comentario `:114`). La milla son 1609,34 m.
  - `calculateSpeedMph(t)` = (200 / 1609,34) / (t / 3600) (`:128-132`).
  - Con distancia confirmada: velocidad × `actualDistanceFurlongs / recordedLaps` (`:136-140`).
- **Máximo 8 lapsos** por trabajo (`maxLapsPerWorkout`, `:123`).
- **Tiempos:** `HH:MM:SS.CC`, `MM:SS.CC` o `SS.CC`, en centésimas (`:146-178`). `getCurrentTimeFromWorkoutTime` acepta 2 o 3 partes (`app_utilities.dart:860-911`).
- **Fracción de quinto** (`getFractionTime`, `app_utilities.dart:841-849`): centésimas 1-20 → `1/5`, 21-40 → `2/5`, 41-60 → `3/5`, 61-80 → `4/5`, 81-99 → `5/5`, y si no, `0/0`.
- **Punto de salida y lapsos esperados:** `getStartIn(distance)` (`app_utilities.dart:953-967`) y su inversa `getWorkoutDistance(startIn)` (`:996-1010`).

| Distancia | startIn | Lapsos | Comentario del código |
|---|---|---|---|
| `05 Furlongs` (por defecto) | 0 | 5 | 1000 m antes de la meta |
| `04 Furlongs` | 1 | 4 | 800 m |
| `03 Furlongs` | 2 | 3 | 600 m |
| `02 Furlongs` | 3 | 2 | 400 m |
| `01 Furlongs` | 4 | 1 | 200 m |
| `02 Furlongs Plus` | 5 | 2 | sale de la meta |
| `06 Furlongs` | −1 | 6 | 1200 m |
| `Gate A` | −2 | 2 | |
| `Gate B` | −3 | 2 | |
| `07`…`10 Furlongs` | **no están en el mapa** | caen en `[0, 5]` | |

- **Tres listas de distancias que no coinciden:**
  - la de constantes va de `01` a `10` más Gate A/B, y **no tiene `02 Furlongs Plus`** (`app_constants.dart:523`);
  - la del calendario va de `01` a `08` más Gate A/B (`calendar_addevent.dart:76-86`);
  - el mapa de salida va de `01` a `06` más `02 Plus` y Gate A/B.
- **Agrupación por distancia en los filtros:** corta 1-3F, media 4-6F y larga 7-10F más Gate A/B (`workout_repository.dart:694-705`; l10n `distanceShort/Medium/Long`).

### 2.4 Términos del dominio en l10n (`lib/l10n/intl_en.arb` / `intl_es.arb`)

| Concepto | Clave | Inglés | Español |
|---|---|---|---|
| Trabajo | `workout` / `workouts` | Workout(s) | **Entrenamiento(s)** |
| Lapso | `lap` | Lap | **Parcial** |
| | `tapAddLap` | Tap → Add Lap | Tap → Agregar Parcial |
| | `lapTimes` | Lap Times | Tiempos de **Vuelta** |
| | `timeLaps` | Lap Times | Tiempos **Parciales** |
| | `moreLaps` | more laps | **vueltas** más |
| | `lastLapComparison` | … Lap comparison | … Comparación por **lapsos** |
| | `distanceConfirmMessage` | {recordedLaps} lap(s) … {expectedLaps} furlongs | {recordedLaps} **lapso(s)**, … el **trabajo** estaba configurado para {expectedLaps} furlongs |
| Furlong | `distanceConfirmQuestion` | How many furlongs… | ¿Cuántos furlongs…? (no se traduce) |
| Briseo | `breeze*` (9 claves) | Breeze … | Briseo …. **Sin uso**: son de eAuction |
| Cronómetro | `chronometer` | Chronometer | Cronómetro |
| | `startTimer` | Start Timer | Iniciar Cronómetro |
| Superficie | `surface` | Surface | Superficie |
| | `dirt`, `turf`, `artificial` | Dirt, Turf, Artificial | Tierra, Césped, Artificial |
| Pista | `track` | Track | **Hipódromo** (igual que `racecourse`) |
| Hipódromo | `racecourse` | Racecourse | Hipódromo |
| Condición de pista | `trackCondition` | Track Condition | Condición de Pista |
| Tipo de trabajo | `workoutType` | Workout Type | Tipo de Entrenamiento |
| Entrenador | `trainer` | Trainer | Entrenador |
| Jinete | `jockey` | Jockey | Jinete |
| Velocidad | `speed` | Speed | Velocidad (mph: la unidad va fija en el código, sin clave) |
| Metros | `firstNMts`, `lastNMts`, `plusNMts` | First / Last / Plus {distance}mts | Primeros / Últimos / Plus {distance}mts («mts» en ambos idiomas) |
| Acceso | `accessType` | Access Type | Tipo de Acceso |
| | `myAccessType` | My Access Type | Mi Tipo de Acceso |
| | `accessLevel` | Access Level | Nivel de Acceso |
| Suspendido | `userBlockedHorse` | User suspended for this horse | Usuario suspendido para este caballo |
| | `usersBlocked` | Suspended Users | Usuarios Suspendidos |
| | `usersBlockedCount` | Users blocked: {count} | Usuarios bloqueados: {count} |
| Sin asignar | `unassigned` | Unassigned | No Asignado |
| | `unassignedHorse` | Unassigned Horse | Caballo No Asignado |
| Sincronización | `synced` | Synced | Sincronizado |
| | `syncing` | Syncing... | Sincronizando... |
| | `pending` | Pending | Pendiente |
| | `syncFailed` | Sync Failed | Sincronización Fallida |
| | `syncNow` | Sync Now | Sincronizar Ahora |
| Clima | `weatherCondition*` (16 condiciones) | Clear, Cloudy, … | Despejado, Nublado, … |
| | `weatherNotCaptured` | Weather not captured | Clima no capturado |
| | `gpsDisabledWeatherUnavailable` | GPS disabled - Weather unavailable | GPS desactivado - Clima no disponible |
| Permiso para trabajar | `workoutPermission` | You must be the owner or trainer of the horse to register or perform… | Debe ser el propietario o entrenador del caballo para registrar o realizar… |
| Nombre de la app | `appName` | Equitime Chronometer | Equitime Chronometer |

### 2.5 El estado de los arb

- **863 claves**, con el mismo conjunto en inglés y en español. `messages_en.dart` y `l10n.dart` generan 863 cada uno. La plantilla es el inglés (`flutter_intl: main_locale: en`, `pubspec.yaml:182-185`), generado con `intl_utils`. Ningún arb declara `@@locale`.
- **331 claves parecen no usarse.** El regex `\.<clave>\b` no las encuentra en `lib/src` ni en `main.dart`. La cifra es aproximada: se escapa lo que se use de forma dinámica, por ejemplo `onboarding0..5`, que además son 6 claves vacías (`""`).
  - Muchas son de eAuction: `auctions`, `allAuctions`, `buyer`, `consignor`, `breeze*`, `damGrandPa*`, `stallion*`, `barn`, `areaFoaled`…
- **23 textos duplicados**, entre ellos:
  - `bestTimeByDistance` y `bestTimesByDistance`;
  - `horseByAccessType` y `horsesByAccessType`;
  - `distance` y `distanceLabel`;
  - `lapTimes` y `timeLaps`;
  - `workoutUpdateSuccessfully` y `workoutUpdatedSuccessfully`;
  - y tres subtítulos con «Track progress and identify trends».
- **14 claves con el mismo texto en los dos idiomas:** `appName`, `artificial`, `audio`, `color`, `error`, `hips`, `info`, `plus200mts`, `plus400mts`, `plusNMts`, `video`, `videos`, `videosCount` y `visible`.
- **El español mezcla «Entrenamiento», «trabajo», «Parcial», «lapso» y «vuelta».** Hay 106 apariciones de «entrenamiento» y una sola de «trabajo». El CLAUDE.md de la 2.5 dice «cronómetro de **trabajos**».

---

## 3. Dependencias y nativo

### 3.1 SDK y herramientas

- `environment: sdk: ^3.7.2` (`pubspec.yaml:8-9`). Lo que el lock exige de verdad es `dart >=3.10.0` y `flutter >=3.29.0` (`pubspec.lock:1845-1847`).
- **Android:**
  - AGP real **8.7.0** y Kotlin **2.1.0**, por los plugins de `settings.gradle.kts:21, 25`;
  - el `buildscript` dice AGP 8.5.1 y fuerza Kotlin **2.0.20** en todas las dependencias (`android/build.gradle:6, 13, 50-57`);
  - Gradle 8.10.2 (`gradle-wrapper.properties:5`);
  - `android.suppressUnsupportedCompileSdk=36` (`gradle.properties:12`).
- **iOS:** mínimo 15.0 en `Podfile:7`, en el `post_install` (`:56`), en `Info.plist:41-42`, en `AppFrameworkInfo.plist:23-24` y en el pbxproj (`:444, 579, 630`). Swift 5.0. **Impeller apagado** (`FLTEnableImpeller=false`, `Info.plist:33-34`).

### 3.2 Paquetes (`pubspec.yaml:18-83`; versión resuelta según `pubspec.lock`)

| Paquete | Pide → resuelve | Para qué | Dónde (archivos que lo importan) | Nota |
|---|---|---|---|---|
| cupertino_icons | ^1.0.8 → 1.0.8 | — | 0 | **Sin uso** |
| uuid | ^4.5.1 → 4.5.1 | IDs generados en el cliente | 12 (`user_provider`, `calendar_addevent`, `camera_provider`…) | |
| rxdart | ^0.28.0 → 0.28.0 | `BehaviorSubject` de las notificaciones locales | 1 (`local_notification_service.dart:7, 27`) | Lo que queda de la migración a Provider (`app.dart:9-14`) |
| image_picker | ^1.1.2 → 1.1.2 | Fotos de perfil, de caballo y de la galería del trabajo | 5 | |
| path_provider | ^2.1.5 → 2.1.5 | Rutas de archivos | 11 | |
| permission_handler | ^12.0.1 → 12.0.1 | Permisos | 2 (`app_utilities.dart`, `cmp_permission.dart`) | En iOS 17 reporta `denied` con el permiso concedido (`lectura_231/lote_01.md:296`) |
| geolocator | ^13.0.1 → 13.0.4 | Ubicación para el clima | 2 (`weather_service.dart`, `cmp_permission.dart`) | |
| flutter_image_compress | ^2.4.0 → 2.4.0 | — | 0 | **Sin uso** (sí se registra en Android) |
| flutter_secure_storage | ^9.2.4 → 9.2.4 | Sesión y preferencias | 12 | |
| http | ^1.4.0 → 1.4.0 | Clima, descargas, push, conectividad, stream | 6 | **Hay dos clientes HTTP** |
| dio | ^5.8.0+1 → 5.8.0+1 | API principal (`api_database_service.dart:2`), subidas multipart | 4 | |
| mime / mime_type / http_parser | 2.0.0 / 1.0.1 / 4.1.2 | Tipos MIME al subir | 1 / 1 / 4 | Dos paquetes para lo mismo, además del mapa propio de `app_utilities.dart:573-627` |
| firebase_core / firebase_messaging | ^3.15.1 / ^15.2.9 | Push FCM | 2 / 2 | §3.7 |
| flutter_local_notifications | ^19.4.2 → 19.4.2 | Notificaciones locales y recordatorios | 3 | |
| timezone | ^0.10.1 | Notificaciones programadas | 1 | |
| intl | ^0.20.2 | Fechas y números | 4 | |
| device_info_plus | ^11.5.0 | Versión de Android (`sdkInt`) | 2 | |
| provider | ^6.1.5 | Estado | 32 | |
| camera | ^0.11.1 → 0.11.2+1 | Cámara del cronómetro | 3 | `ResolutionPreset.high` (`lectura_231/lote_11_CLAUDE.md:86`) |
| badges | ^3.1.2 | — | 0 | **Sin uso** |
| animated_toggle_switch | ^0.8.2 → 0.8.5 | Control de zoom | 1 (`chronometer_zoom_control.dart`) | |
| **ed_screen_recorder** | `path: packages/ed_screen_recorder` (0.0.13) | Grabación de pantalla con los lapsos encima del video | 1 (`camera_provider.dart`) | §3.4 |
| **image_gallery_saver** | git `marwan-alhomdy/image_gallery_saver` → 2.0.3 | Guardar el video en la galería (`camera_provider.dart:511`) | 1 | Fork de git, el mismo que usaba eAuction v1 (comentario `pubspec.yaml:45`) |
| flutter_native_splash | ^2.4.6 | Retener y soltar el splash | 1 (`main.dart`) | |
| connectivity_plus | ^6.1.4 | Estado de la red | 3 | |
| google_fonts | ^6.2.1 | — | 1 import, función sin uso | **Sin uso efectivo** (§1.5) |
| flutter_material_design_icons | ^1.1.7447 | `MdiIcons` | 2 | §1.6 |
| local_auth | ^2.3.0 | Biometría | 1 (`local_auth_service.dart`) | Obliga a usar `FlutterFragmentActivity` (`MainActivity.kt:7, 13`) |
| progress_dialog_null_safe | ^3.0.0 | — | 0 | **Sin uso** |
| hugeicons | ^0.0.11 | Íconos | 40 | §1.6 |
| flutter_colorpicker | ^1.1.0 | Color del trabajo | 1 (`cmp_dialog.dart`) | |
| dropdown_search | ^6.0.2 | Buscador de caballo | 4 (`calendar_addevent`, `chronometer_page`, `workout_horseselector`, `cmp_dropdownsearch`) | Combo |
| url_launcher | ^6.3.2 | Enlaces externos | 2 | |
| chewie / video_player | ^1.12.1 / ^2.10.0 | Reproductor de video | 1 / 5 | |
| smooth_page_indicator | ^1.2.1 | Puntos del onboarding, de novedades y de la ayuda | 3 | |
| cached_network_image | ^3.4.1 | Imágenes remotas | 6 | |
| shimmer | ^3.0.0 | Esperas | 2 | Contradice la regla «siempre `AppSpinner`» |
| collection | ^1.19.1 | — | 0 imports directos | Redundante: `app_utilities.dart:212-232` reimplementa `firstWhereOrNull` |
| photo_view | ^0.15.0 | Visor de fotos | 1 (`cmp_photoview.dart`) | |
| flutter_rating_native | ^0.0.2 | Estrellas de la galería de arte | 1 | |
| share_plus | ^11.0.0 | Compartir | 3 | |
| screenshot | ^3.0.0 | Captura de la pista | 2 | |
| audioplayers | ^6.5.0 | Sonidos del cronómetro, reproductor de audio | 2 | |
| flutter_sound + audio_session | ^9.2.13 → 9.28.0 / ^0.1.16 → 0.1.25 | Sonidos del stream | 1 / 1 (`chronometer_stream_provider.dart`) | **Hay dos motores de audio** |
| record | ^6.0.0 | Grabar notas de voz | 1 (`cmp_audiorecorder.dart`) | |
| fl_chart | ^1.0.0 | Barras apiladas | 1 (`cmp_stackedbarchart.dart`) | |
| photo_manager | ^3.7.1 | Buscar archivos en la galería (iOS y Android < 13) | 2 | |
| app_links | ^6.4.1 | Enlaces universales | 1 (`deep_link_service.dart`) | |
| flutter_isolate | ^2.1.0 | Trabajo pesado de la galería | 1 (`workout_galleryview.dart`) | |
| table_calendar | ^3.1.3 → 3.2.0 | Calendario | 2 | |
| app_version_update | ^6.1.0 | Aviso de versión nueva en tienda | 1 (`chronometer_page.dart:785`) | |
| volume_listener | ^0.1.0 | Botones de volumen | 1, más `MainActivity.kt:4, 19-26` | |
| flutter_volume_controller | ^1.3.4 | Leer y fijar el volumen (rodeo en iOS) | 1 | Chocaba con ReplayKit (`lectura_231/lote_05.md:74`) |
| app_badge_plus | ^1.2.3 | Poner a cero la insignia del ícono | 1 (`push_notification_service.dart:489`) | Reemplazó a flutter_app_badger (`pubspec.yaml:72`) |
| sqflite + path | ^2.3.3 → 2.4.2 / ^1.9.0 | Base local | 9 / 1 | La 2.5 usa drift (`01-DECISIONES.md:17`) |
| wakelock_plus | **1.3.2 fijo** | Pantalla encendida en el cronómetro | 1 | |
| saver_gallery | ^4.0.1 | — | **0** | **Sin uso**, aunque el manifiesto (`:50`) y `app_utilities.dart:766, 788` lo citan como si se usara |
| *(comentado)* workmanager | — | — | — | `pubspec.yaml:89`, pero su identificador sigue en `Info.plist:5-8` |

- **`dependency_overrides`:** `archive: ^3.6.1`, resuelto en 3.6.1 (`pubspec.yaml:91-93`). El override de `camera_android_camerax` se quitó (comentario `:93`); camerax llega transitivo en 0.6.19+1.
- **`dev_dependencies`:** flutter_lints 5.0.0, flutter_launcher_icons 0.14.4 e intl_utils 2.8.14.

### 3.3 El paquete local `packages/ed_screen_recorder`

- Es la copia de `ed_screen_recorder` 0.0.13 (upstream `endmr11/ed_screen_recorder`; `pubspec.yaml:1-4` del paquete). El SDK es `>=2.12.0 <3.0.0`.
- **Lo que se cambió, según su código y sus comentarios:**
  - **Android:**
    - `namespace` declarado;
    - `compileSdk` y `targetSdk` en **36**, `minSdk` 21;
    - Java 11 con desugaring;
    - `useLegacyPackaging = false` para las páginas de 16 KB;
    - AGP 8.5.1;
    - **HBRecorder de 3.0.1 a 3.0.9** (`android/build.gradle:26-61`) y commons-lang3 3.12.0.
  - Los comentarios fechan los cambios el 10-ago-2026 (migración a API 36). Dicen que la prueba de grabación quedó «PENDIENTE en Fase 3» (`:56-60`).
  - **iOS:** el podspec es la plantilla genérica (`s.platform = :ios, '8.0'`). Según `lectura_231/lote_11_CLAUDE.md:15`, el ObjC nativo se revirtió al original. NO VERIFICADO contra el upstream.
- **Su manifiesto declara:**
  - `WRITE_EXTERNAL_STORAGE`, `WRITE_INTERNAL_STORAGE` (no existe en Android), `RECORD_AUDIO`, `FOREGROUND_SERVICE` y `FOREGROUND_SERVICE_MEDIA_PROJECTION`;
  - **`READ_MEDIA_IMAGES/VIDEO/AUDIO`**, que la app quita con `tools:node="remove"` (§3.4);
  - el servicio `.ScreenRecordService` y el receptor `.NotificationReceiver` (`android/src/main/AndroidManifest.xml:4-33`).
- **Duplicado:** la app vuelve a declarar `com.github.HBiSoft:HBRecorder:3.0.1` en `android/app/build.gradle:121`. Gradle se queda con la más alta, la 3.0.9.
- **No se compara con el upstream** archivo por archivo: no hay copia del original en el repo. Los cambios del Java de `android/src/main/java/...` (7 archivos) son NO VERIFICADOS.

### 3.4 Android

**`android/app/build.gradle`:**

- `namespace` y `applicationId`: **`com.stelliscorp.eworkout`** (`:42, 68`).
- `compileSdk 36`, `targetSdk 36` y **`minSdk 24`** (`:48, 69, 73`). `ndkVersion 28.0.12674087`.
- Java y JVM 11, `coreLibraryDesugaring` (desugar_jdk_libs 2.1.4) y `multiDexEnabled` (dos veces, `:76, 81`).
- **Release:** `minifyEnabled true`, `shrinkResources true`, `proguard-rules.pro` y `debugSymbolLevel 'FULL'` (`:93-105`).
- **Firma:** `signingConfigs.release` lee `android/key.properties` (`:35-39, 84-91`) → [credencial omitida].
- `packagingOptions.jniLibs.useLegacyPackaging = false`, para las páginas de 16 KB (`:108-112`).
- **Versión:** `versionCode` y `versionName` salen de `local.properties`, o del respaldo `'152'` / `'2.3.1'` (`:25-33`). El detalle está en §3.10.
- **Dependencias nativas:** kotlin-stdlib-jdk7, HBRecorder 3.0.1 y appcompat 1.4.1 (`:119-125`).
- `android/build.gradle:27-48` fuerza `compileSdk 36` y Java 11 en **todas las librerías** (`subprojects.afterEvaluate`).

**`AndroidManifest.xml`:**

| Elemento | Valor | Línea |
|---|---|---|
| `<queries>` | VIEW https, DIAL tel, SEND `*/*`, PROCESS_TEXT | 4-17, 209-214 |
| Permisos de red | `INTERNET`, `ACCESS_NETWORK_STATE` | 18-19 |
| Biometría | `USE_BIOMETRIC`, `USE_FINGERPRINT` (obsoleto) | 22-23 |
| Notificaciones y alarmas | `VIBRATE`, `RECEIVE_BOOT_COMPLETED`, `USE_FULL_SCREEN_INTENT`, `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM`, `POST_NOTIFICATIONS`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` (para Samsung) | 21, 25-31 |
| Ubicación | `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION` (para el clima) | 34-35 |
| Almacenamiento | `READ_EXTERNAL_STORAGE` hasta el SDK 32; `WRITE_EXTERNAL_STORAGE` sin tope; `READ_INTERNAL_STORAGE`, `WRITE_INTERNAL_STORAGE` y `MANAGE_INTERNAL_STORAGE` (**no existen en Android**); `MANAGE_EXTERNAL_STORAGE` comentado | 38-42, 72-73 |
| **Quitados** con `tools:node="remove"` | `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO`, `READ_MEDIA_AUDIO`. Google Play los rechazó el 28-may-2026, build 148 | 44-57 |
| Cámara y micrófono | `CAMERA`, `RECORD_AUDIO` | 60, 63 |
| Otros | `ACCESS_MEDIA_LOCATION`, `ACTIVITY_RECOGNITION` (sin uso en `lib/`), `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_MEDIA_PROJECTION`, **`com.google.android.gms.permission.AD_ID`** (la app no tiene anuncios), `READ_MEDIA_VISUAL_USER_SELECTED` | 66-85 |
| `<application>` | `label="Equitime Chronometer"`, `icon=@mipmap/ic_launcher`, `requestLegacyExternalStorage`, `enableOnBackInvokedCallback`, **`usesCleartextTraffic="true"`** | 87-93 |
| `MainActivity` | `exported`, **`showWhenLocked`**, **`turnScreenOn`**, **`launchMode="singleInstance"`**, `theme=@style/LaunchTheme`, `configChanges` amplio, `hardwareAccelerated`, `adjustResize` | 94-103 |
| meta-data | `flutter_deeplinking_enabled=false` (para app_links); `asset_statements`; `SplashScreenUntilFirstFrame`; `SplashScreenDrawable`; canal FCM por defecto **`eworkout_id`**; `NormalTheme` | 111-123 |
| intent-filters | MAIN/LAUNCHER; `FLUTTER_NOTIFICATION_CLICK`; `com.google.firebase.MESSAGING_EVENT` (puesto en la actividad); **App Links con `autoVerify`** para `https://api.echronometer.gelfensteinfarm.com/api/workout/share` y `/api/horse/share` | 125-159 |
| Receptores | `ScheduledNotificationReceiver` y `ScheduledNotificationBootReceiver` (BOOT_COMPLETED, MY_PACKAGE_REPLACED, QUICKBOOT_POWERON ×2) de flutter_local_notifications | 165-173 |
| Ícono de notificación | `@drawable/ic_stat_horseleft` | 175-177 |
| FileProvider | `${applicationId}.fileprovider`, con todas las rutas (`.`) de `xml/file_paths.xml` | 179-187 |
| Servicio | `com.foregroundservice.ForegroundService`, `foregroundServiceType=mediaProjection`. **Esa clase no existe** en el repo, en `packages/` ni en `GeneratedPluginRegistrant` | 190-195 |

**Recursos:**

- `strings.xml:2`: `asset_statements` → `https://api.echronometer.gelfensteinfarm.com/.well-known/assetlinks.json`.
- `colors.xml:3`: `ic_launcher_background` `#FFFFFF`.
- Ícono adaptativo: fondo blanco más `ic_launcher_foreground` con inset del 16 % (`mipmap-anydpi-v26/ic_launcher.xml`).
- Splash: `launch_background.xml` = `background.png` estirado más `splash.png` centrado.
- **`raw/keep.xml` conserva `@raw/first_call.wav`, pero en `raw/` solo está `first_call.mp3`**. Ese `tools:keep` no protege nada: con `shrinkResources`, el sonido se salva solo si se referencia por nombre. NO VERIFICADO en un APK.

**`windowOptOutEdgeToEdgeEnforcement`:**

- Está en `LaunchTheme` de `values/styles.xml:13` y de `values-night/styles.xml:13`.
- **No está en `values-v31/` ni en `values-night-v31/`**, que redefinen el `LaunchTheme` completo para API 31+. Tampoco está en ningún `NormalTheme`.
- Por la resolución de recursos, en Android 12 a 15 se usa el estilo `-v31`, y ese no trae la opción. **La exclusión de edge-to-edge no tendría efecto en Android 15**, justo donde la decisión D2 quería mantenerla (`lectura_231/lote_06.md:219`). NO VERIFICADO en un dispositivo.

**`MainActivity.kt`:**

- Es una `FlutterFragmentActivity`, que pide local_auth.
- Sobreescribe `onKeyDown` para mandar `"up"` y `"down"` del volumen al `eventSink` de volume_listener y después llama a `super` (`MainActivity.kt:7-26`). No consume la tecla, así que el volumen del sistema también cambia.

### 3.5 iOS

**`Info.plist`:**

| Clave | Valor | Línea |
|---|---|---|
| `CFBundleDisplayName` | Equitime Chronometer | 15-16 |
| **`CFBundleName`** | **`eauction`** (sobró de copiar eAuction) | 23-24 |
| `CFBundleShortVersionString` / `CFBundleVersion` | `$(FLUTTER_BUILD_NAME)` / `$(FLUTTER_BUILD_NUMBER)` | 27-32 |
| `FLTEnableImpeller` | false | 33-34 |
| `FlutterDeepLinkingEnabled` | false | 35-36 |
| `MinimumOSVersion` | 15.0 | 41-42 |
| `NSAppTransportSecurity` | **`NSAllowsArbitraryLoads` y `NSAllowsArbitraryLoadsForMedia` en true** | 43-49 |
| `NSBonjourServices` | `_dartVmService._tcp`, `_dartobservatory._tcp` (de desarrollo, va en release) | 52-56 |
| `UIBackgroundModes` | `fetch`, `remote-notification`, `processing` | 90-95 |
| `BGTaskSchedulerPermittedIdentifiers` | `workmanager.background.task` (workmanager está comentado) | 5-8 |
| `UIRequiredDeviceCapabilities` | `armv7` (obsoleto) | 100-103 |
| Orientaciones del iPhone | Portrait, LandscapeLeft, LandscapeRight | 108-113 |
| Orientaciones del iPad | las cuatro | 114-120 |
| `TARGETED_DEVICE_FAMILY` | `"1,2"` (iPhone y iPad) | pbxproj 448, 478 |
| `PHPhotoLibraryPreventAutomaticLimitedAccessAlert` | true | 79-80 |
| `UTExportedTypeDeclarations` | `public.image` | 123-135 |
| URL schemes (`CFBundleURLTypes`) | **no hay** | — |

**Textos de permisos** (en inglés, sin `InfoPlist.strings` en español):

| Clave | Texto | Línea |
|---|---|---|
| `NSCameraUsageDescription` | «Equitime Chronometer needs camera access to capture photos and videos of your horse's training sessions» | 57-58 |
| `NSMicrophoneUsageDescription` | «…needs microphone access to record audio commentary during your horse's training sessions» | 69-70 |
| `NSPhotoLibraryUsageDescription` | «…needs access to your photo library to attach existing photos and videos to workout records» | 73-74 |
| `NSPhotoLibraryAddUsageDescription` | «…needs permission to save photos and videos of your horse's workouts to your photo library» | 71-72 |
| `NSLocationWhenInUseUsageDescription` | «…needs your location to capture weather conditions (temperature, wind, humidity) during workouts…» | 67-68 |
| `NSLocationAlwaysAndWhenInUseUsageDescription` | «…to capture weather conditions… Location is only used while the app is in use» | 65-66 |
| `NSFaceIDUsageDescription` | «…uses Face ID to securely authenticate you when logging in» | 61-62 |
| `NSAppleMusicUsageDescription` | «…needs access to your music library to add audio commentary…» | 50-51 |
| `NSContactsUsageDescription` | «…needs contacts access to share workout results with your team members» | 59-60 |
| `NSLocalNetworkUsageDescription` | «…needs local network access for development and debugging purposes» | 63-64 |
| `NSRemoteNotificationUsageDescription` | «…needs notifications to keep you informed about scheduled workouts…» | 75-76 |
| `NSSpeechRecognitionUsageDescription` | «…may use speech recognition in future versions…» | 77-78 |

Las tres últimas filas y Contactos y Música declaran permisos que la app no pide. NO VERIFICADO del todo: grep sin `Permission.contacts`, `speech` ni `mediaLibrary` en `lib/`.

**`Runner.entitlements`:** `aps-environment = production` y **`com.apple.developer.associated-domains = applinks:api.echronometer.gelfensteinfarm.com`** (`Runner.entitlements:5-10`).

**`AppDelegate.swift`:**

- registra los plugins;
- pone `UNUserNotificationCenter.delegate = self`;
- pide permiso de alerta, insignia y sonido **al arrancar**, antes de cualquier pantalla de la app (`:15-25`);
- registra APNs y pasa el token a `Messaging` (`:32-36`);
- muestra las notificaciones en primer plano con banner, insignia y sonido (`:39-48`).

**pbxproj:**

- `PRODUCT_BUNDLE_IDENTIFIER = com.stelliscorp.eworkout` en el target Runner (`:470, 658, 689`), y `…RunnerTests` en los tests;
- `MARKETING_VERSION = 2.3.1` y `CURRENT_PROJECT_VERSION = 152` en los tres modos del target Runner;
- RunnerTests se queda en 1.0 / 1;
- `CODE_SIGN_ENTITLEMENTS = Runner/Runner.entitlements`;
- `DEVELOPMENT_TEAM` → [credencial omitida].

**Podfile:**

- `use_frameworks!` y `use_modular_headers!`;
- `pod 'FMDB', '2.7.5'`;
- en el `post_install`: iOS 15, sin bitcode y sin sandbox de scripts;
- **macros de permission_handler:** CAMERA, MICROPHONE, PHOTOS, NOTIFICATIONS, MEDIA_LIBRARY y `AUDIO_SESSION_MICROPHONE`. `PERMISSION_LOCAL_AUTHENTICATION` no es una macro conocida del plugin (NO VERIFICADO). **No hay `PERMISSION_LOCATION`**, pero la ubicación se pide con geolocator, no con permission_handler (`weather_service.dart:43-150`), así que no afecta (`Podfile:63-87`).

**Sonido de notificación:** `ios/Runner/Resources/first_call.caf`, en el pbxproj (`:13, 54, 122, 253`). Hay copias sueltas en `ios/first_call.caf` y en `ios/Runner/first_call.caf`.

### 3.6 Enlaces universales

- **Android:** App Links con `autoVerify` y dos rutas (`AndroidManifest.xml:139-159`).
- **iOS:** `applinks:` en los entitlements.
- **Lo que no hay:** URL scheme propio. En la raíz del repo hay un `assetlinks.json` sin abrir; la verificación de Android quedó pendiente (`lectura_231/lote_11_CLAUDE.md:146`).

### 3.7 Firebase

- **Solo se usan Core y Messaging.** En los Pods: FirebaseCore, FirebaseCoreInternal, FirebaseInstallations y FirebaseMessaging 11.15.0 (`ios/Podfile.lock`). No hay Analytics ni Crashlytics: 0 apariciones en los dos lock.
- `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` aparece dos veces: en el `main` y en el manejador de segundo plano (`main.dart:36, 171`).
- `onBackgroundMessage`, `onMessageOpenedApp`, `onMessage` y `getInitialMessage` están en `main.dart:225-276`.
- `firebase_options.dart` define solo Android e iOS; las demás plataformas lanzan `UnsupportedError` (`:20-46`). Valores → [credencial omitida].
- `firebase.json` solo trae la clave `flutter` (la configuración de FlutterFire).
- El plugin `com.google.gms.google-services` declara dos versiones: 4.3.15 en `settings.gradle.kts:23` y 4.4.0 en `android/build.gradle:16`.
- **Canal Android por defecto:** `eworkout_id`, con el ícono `ic_stat_horseleft` (`AndroidManifest.xml:119, 175-177`).

### 3.8 Assets, ícono y splash

- **Declarados:** `assets/` y `assets/backgrounds/` (`pubspec.yaml:162-164`). Todo lo que hay en `assets/` va al paquete, también lo que no se usa (§1.7).
- **Fuentes:** Poppins (5 pesos) y CustomIcons (§1.5).
- **`flutter_launcher_icons`** (`pubspec.yaml:94-101`):
  - `image_path: assets/appicon.png`, que mide **solo 125×125**;
  - `adaptive_icon_foreground` es la misma imagen y el fondo es `#FFFFFF`;
  - `remove_alpha_ios: true` y `min_sdk_android: 21`, aunque el minSdk real es 24;
  - generó `mipmap-*/ic_launcher.png`, `drawable-*/ic_launcher_foreground.png` y los 21 PNG de `AppIcon.appiconset`, entre ellos el `Icon-App-1024x1024@1x.png` que pide la App Store.
  - Ampliar 125 px a 1024 px se ve borroso. NO VERIFICADO visualmente.
- **`flutter_native_splash`** (`pubspec.yaml:103-127`): fondo `#FFFFFF`, imagen `assets/splash.png` centrada, `ios_content_mode: scaleAspectFit`, `fullscreen: false`.
  - El bloque `android_12` está comentado. **No hay configuración propia de Android 12+**: el sistema muestra el ícono de la app en su splash.
  - iOS: `LaunchScreen.storyboard` con `LaunchBackground` y `LaunchImage` en `scaleAspectFit` sobre blanco (`LaunchScreen.storyboard:19-22`).
  - En código: `FlutterNativeSplash.preserve` en `main.dart:136`. Después viene la `SplashPage` de Flutter, con un fondo al azar de `backgrounds/` (`splash_page.dart:37`).

### 3.9 Dónde vive el número de versión

Hoy la versión 2.3.1 y el build 152 se repiten **en 12 valores escritos a mano, en 6 archivos**, más 4 valores que se generan solos:

| # | Archivo:línea | Valor | ¿A mano? | ¿Qué gobierna? |
|---|---|---|---|---|
| 1 | `pubspec.yaml:6` | `version: 2.3.1` **sin `+build`** | sí | `versionName` en Android; `FLUTTER_BUILD_NAME` y `FLUTTER_BUILD_NUMBER` en iOS |
| 2 | `android/local.properties:4` | `flutter.versionName=2.3.1` | lo genera Flutter | Manda sobre el respaldo de gradle. No hay `flutter.versionCode` |
| 3 | `android/app/build.gradle:27` | respaldo de `versionCode` `'152'` | sí | **La única fuente del versionCode** (comentario `:19-24`) |
| 4 | `android/app/build.gradle:32` | respaldo de `versionName` `'2.3.1'` | sí | Nunca se usa mientras exista `local.properties` |
| 5 | `lib/src/core/constants/app_constants.dart:572` | `AppConfig.appVersion = '2.3.1'` | sí | **Nadie lo lee** (grep `AppConfig.appVersion` = 0) |
| 6 | `lib/src/components/cmp_drawer.dart:284` | `applicationVersion: '2.3.1'` | sí | El «Acerca de» del drawer |
| 7-9 | `ios/Runner.xcodeproj/project.pbxproj:469, 657, 688` | `MARKETING_VERSION = 2.3.1` | sí | Xcode. `Info.plist` no lo lee: usa `$(FLUTTER_BUILD_NAME)` |
| 10-12 | `project.pbxproj:460, 648, 679` | `CURRENT_PROJECT_VERSION = 152` | sí | Xcode. `Info.plist` no lo lee: usa `$(FLUTTER_BUILD_NUMBER)` |
| gen | `ios/Flutter/Generated.xcconfig:7-8` | `FLUTTER_BUILD_NAME=2.3.1`, **`FLUTTER_BUILD_NUMBER=2.3.1`** | lo genera Flutter | Es lo que entra en `Info.plist:28, 32` |
| gen | `ios/Flutter/flutter_export_environment.sh:8-9` | lo mismo | lo genera Flutter | |

**Hallazgo:** como el pubspec no lleva `+152`, Flutter llena `FLUTTER_BUILD_NUMBER` con el nombre de la versión. Entonces el `CFBundleVersion` de iOS sería «2.3.1», no 152, y el `CURRENT_PROJECT_VERSION = 152` del pbxproj no llegaría al `Info.plist`. Falta confirmarlo en el `.ipa` o en App Store Connect: NO VERIFICADO.

---

## Reglas de negocio en el código (de esta área)

1. Los tipos de trabajo y las superficies se guardan en **Title Case y en inglés**. Por defecto: `Breezing` y `Dirt` (`app_constants.dart:617-655`).
2. `Blocked` y `Suspended` son el mismo acceso (`app_constants.dart:510-514`).
3. Un lapso son 200 m; la velocidad va en mph; hay como máximo 8 lapsos por trabajo (`app_constants.dart:116-140`).
4. La distancia elige el punto de salida y los lapsos esperados. Si no se conoce, vale 5F desde la posición 0 (`app_utilities.dart:953-967`).
5. El pelaje elige el color y el GIF del caballo en la pista. Sin pelaje, Unassigned es el azul `#3A4DB0` (`app_utilities.dart:970-979`, `timerclock.dart:86-108`).
6. La superficie elige el color de la pista (`app_utilities.dart:982-988`).
7. Los nombres propios y **los comentarios** se capitalizan palabra por palabra mientras se escriben (§2.2).
8. La fracción en quintos se calcula con las centésimas (`app_utilities.dart:841-849`).
9. **Permisos de Android, por versión** (`app_utilities.dart:265-334`):
   - fotos: `photos` desde la 13; `storage` más `manageExternalStorage` entre la 11 y la 12; `storage` antes;
   - descargas: desde la 13 no piden permiso;
   - un permiso **negado para siempre abre Ajustes** solo.
10. **Alarmas exactas** (Android 12+): si no están concedidas, se abre Ajustes y se devuelve `false` (`app_utilities.dart:355-395`). Para la batería se pide `ignoreBatteryOptimizations` (`:402-434`).
11. **Buscar un archivo en la galería:** en Android 13+ se busca primero en `Documents` de la app y después en `/storage/emulated/0/Pictures/`. En iOS y Android < 13, con PhotoManager, entre los 100 más recientes (`app_utilities.dart:770-826`).
12. El color del trabajo se guarda como texto y, si no se puede leer, se pinta negro (`app_utilities.dart:924-949`).

## Comportamiento sin red (de esta área)

- **Las fuentes y los íconos van dentro del paquete:** Poppins, CustomIcons, hugeicons y MDI. google_fonts no descarga nada. Sin red, la letra y los íconos no cambian.
- Los logos, los fondos, los GIF y los sonidos son locales. Las imágenes remotas usan `cached_network_image`, con caché.
- El aviso de red caída es `CmpNetworkStatusBanner`, que flota abajo de toda la app (`app.dart:71`). Su lógica es de otra área.
- Los videos de ayuda, novedades y onboarding se **sirven desde el API** (`app_constants.dart:19-21`). Sin red no cargan.
- iOS permite HTTP sin cifrar (`NSAllowsArbitraryLoads`), y Android también (`usesCleartextTraffic`). No influye en el modo sin red, pero sí en la seguridad.

---

## Deuda y defectos visibles en el código

1. **La marca no está en el código.** El azul real del logo, `#273382`, no aparece en ningún lado. El tema sale de una semilla **dorada** (`modulecontroller.dart:151`), y el «EquiTime Blue» declarado (`#3A4DB0`) es otro tono.
2. **Hay tokens, pero no se usan:** 716 `Colors.` sueltos, 93 `Color(0x…)`, 143 `fontSize:` literales y 340 `BorderRadius.circular(`. Los alias heredados duplican cada token (`kPuppleColor`, `kFourColor`…), y los estilos globales de texto son mutables (`app_constants.dart:253-258`).
3. **Tres mapeos de pelaje a color, cada uno con su propio valor por defecto**, más un cuarto para el GIF, que cae en negro (§1.3).
4. **Las listas de distancia no coinciden** (§2.3). `07`…`10 Furlongs` se pueden elegir en el carrusel, pero `getStartIn` las trata como 5F.
5. **Valores de dominio sin traducir:** el tipo de trabajo, la condición de pista, el acceso, el género y el pelaje se muestran en inglés crudo. Las claves `dirt`, `turf` y `artificial` existen y los selectores no las usan (§2.1).
6. **La condición de pista y los intervalos son listas muertas.** La condición de pista se guarda como enum en minúsculas, distinto del Title Case del resto (`mdl_workout.dart:9`).
7. **`toTitleCase` en los comentarios del trabajo:** cambia lo que el usuario escribe. «se cansó en la recta del MSW» queda «Se Cansó En La Recta Del Msw» (`workout_carousel_page.dart:2258, 2497`).
8. **l10n:** 331 claves probablemente sin uso (muchas de eAuction), 23 duplicadas, 6 vacías, la plantilla en inglés y el vocabulario del español mezclado: parcial, lapso y vuelta; entrenamiento y trabajo; `track` = «Hipódromo».
9. **Paquetes sin uso:** cupertino_icons, flutter_image_compress, badges, progress_dialog_null_safe, saver_gallery, collection (directo) y google_fonts (de hecho). Además hay dos clientes HTTP (http y dio), dos motores de audio (audioplayers y flutter_sound) y tres resolvedores de MIME.
10. **Código muerto:** `CmpDropdownSearch` (546 líneas), `createTextTheme`, `AppConfig.appVersion`, `usCurrencyFormat` (de subastas), `usNumberFormat` y `getInitials` (`app_utilities.dart:124-156`, sin ninguna llamada) y el servicio `com.foregroundservice.ForegroundService`, cuya clase no existe.
11. **Assets muertos dentro del paquete:** 14 archivos, entre ellos un SQLite vacío de 124 KB (§1.7). El ícono fuente mide 125 px.
12. **Manifiesto Android:**
    - permisos inexistentes (`*_INTERNAL_STORAGE`);
    - permisos sin uso (`AD_ID`, `ACTIVITY_RECOGNITION`);
    - `USE_FINGERPRINT` obsoleto;
    - `usesCleartextTraffic`, `requestLegacyExternalStorage`;
    - `showWhenLocked` y `turnScreenOn` en la actividad principal;
    - `singleInstance`;
    - `MESSAGING_EVENT` en la actividad;
    - `keep.xml` apunta a un `.wav` que no está.
13. **`checkPhotoPermission`** pide `manageExternalStorage` en Android 11 y 12 (`app_utilities.dart:275`), pero `MANAGE_EXTERNAL_STORAGE` está comentado en el manifiesto (`:72`). Lo más probable es que vuelva negado y mande a Ajustes. NO VERIFICADO; además, nadie llama a `checkPhotoPermission`.
14. **El edge-to-edge no queda excluido en Android 12-15**, por los estilos `-v31` (§3.4).
15. **iOS:**
    - `CFBundleName = eauction`;
    - ATS abierto;
    - servicios Bonjour de desarrollo en release;
    - `armv7`;
    - identificador de BGTask de un workmanager que no existe;
    - 6 textos de permisos para funciones que no hay (Contactos, Música, Voz, Red local, Ubicación «Always»);
    - los textos de permisos solo en inglés;
    - el permiso de notificaciones se pide en `AppDelegate` antes de cualquier explicación.
16. **La versión en 12 lugares**, más la posible confusión del build number de iOS (§3.9).
17. **HBRecorder declarado dos veces** (3.0.1 en la app y 3.0.9 en el paquete). AGP declarado dos veces (8.5.1 y 8.7.0), Kotlin dos veces (2.0.20 y 2.1.0) y google-services dos veces (4.3.15 y 4.4.0).
18. **Shimmer** como espera y **combos** (`DropdownButton`, dropdown_search) para elegir: contradicen las reglas de diseño de la 2.5.
19. **Íconos de gimnasio** y estados vacíos de «exercise», «routine» y «timer» que sobraron de una plantilla (`cmp_datanoavailable.dart:21-31, 121-125`). El ícono del género por defecto es un yen (`horsedetails_page.dart:234`; `cmp_optionselector.dart:231`).

## Discrepancias doc vs código

| Tema | Lo que dice el documento | Lo que dice el código |
|---|---|---|
| Número de claves l10n | 937 (el pedido de esta tarea) | **863** en cada arb y en el código generado |
| Lugares donde vive la versión | 7–11 (`lectura_231/lote_11_CLAUDE.md:16`) y 11 (`lote_05.md:77`) | 12 valores a mano en 6 archivos, más 4 generados (§3.9) |
| Build de iOS | «iOS y Android con el mismo build desde el 147» (`lote_11_CLAUDE.md:16`) | `Info.plist` usa `$(FLUTTER_BUILD_NUMBER)`, que hoy vale «2.3.1» en `Generated.xcconfig`. El 152 del pbxproj no llega al plist (NO VERIFICADO en el `.ipa`) |
| HBRecorder | 3.0.9 (`lote_06.md:175`) | 3.0.9 en el paquete y **3.0.1** en `android/app/build.gradle:121` |
| AGP | Las bitácoras se contradicen entre 8.5.1 y 8.7.0 (`lote_11_CLAUDE.md:177`) | Las dos están declaradas. El plugin de `settings.gradle.kts` (8.7.0) es el que aplica; el classpath 8.5.1 está en `android/build.gradle` y en el paquete |
| minSdk | 21 (`NOTIFICATION_PACKAGES_INFO`) | 24 (`build.gradle:69`). Ojo: `flutter_launcher_icons.min_sdk_android: 21` sigue en el pubspec |
| `windowOptOutEdgeToEdgeEnforcement` | «se mantiene para Android 15» (`lote_06.md:219`) | Solo está en los estilos base, que en API 31+ pisan los `-v31`. En Android 15 probablemente no se aplica |
| «EquiTime Blue» | `#3A4DB0` es el azul de la marca (`app_constants.dart:98`, `lote_11_CLAUDE.md:58`) | El logo mide `#273382` |
| SaverGallery | El manifiesto y `app_utilities` dicen que guarda en la galería | No se importa en ninguna parte. Guarda `ImageGallerySaver` (`camera_provider.dart:511`) |
| Orientación | «app.dart locks portrait for phones» (`main.dart:116`) | Nada bloquea la orientación |
| Distancias | Hasta `'08 Furlongs'` en el cronómetro (`lote_01.md:152`), y de `01` a `06` en el calendario (`lote_11_CLAUDE.md:94`) | Constantes de `01` a `10`, calendario de `01` a `08`, `getStartIn` de `01` a `06` más `02 Plus` |
| Canal de notificaciones de Android | Hay dos versiones en los documentos (`lote_03.md:248`) | En el manifiesto: `eworkout_id` con `ic_stat_horseleft` |

---

## Propuesta para la 2.5 (decide Luis)

### Resuelto por precedente

- **Tokens, componentes `App*`, l10n y prohibido lo suelto:** así se hace en eAuction 2.0 (`lib/design/tokens.dart`) y lo pide el CLAUDE.md de la 2.5, en la sección Diseño.
- **Versión en el pubspec con `+build` (`2.5.0+250`), igual a `AppConfig.appVersion`, con una prueba que lo vigile:** `01-DECISIONES.md:29`, que sigue el doc 01 de eAuction. Así se quitan 10 de los 12 lugares y el `CFBundleVersion` queda en 250.
- **l10n con `gen_l10n` y el español como plantilla:** `01-DECISIONES.md:30`.
- **Base drift** (`01-DECISIONES.md:17`), así que se va sqflite.
- **Esperas con `AppSpinner`, selección en hoja y visores con `AppViewerScaffold`:** CLAUDE.md de la 2.5. Así se van shimmer y los combos.
- **Ícono del caballo `horse-variant`:** CLAUDE.md de la 2.5.

### Por elemento

| Elemento | Propuesta | Cómo y por qué |
|---|---|---|
| Azul de marca | **Mejorar** | Que la semilla o el primario sea el `#273382` del logo, el mismo `brandIndigo` de eAuction. ¿Y el dorado? Ver la pregunta 1 |
| Paleta de pista (dirt, turf, artificial) | **Conservar** | Tal cual. Ya coincide con `track_tokens.dart` de eAuction |
| Colores de pelaje y GIF por pelaje | **Conservar y unificar** | Un solo mapeo en los tokens, con el mismo valor por defecto para el color y el GIF |
| `customColor` del trabajo | **Conservar** | Guardarlo como entero ARGB, no como texto «Color(0x…)». El selector, en una hoja |
| Modo oscuro | **Proponer agregar** | eAuction 2.0 lo tiene (`AppColors` como `ThemeExtension`, clara y oscura). Lo decide Luis |
| Poppins | **Conservar** | Igual que eAuction. Quitar google_fonts |
| Íconos | **Mejorar** | Un solo paquete. eAuction 2.0 usa SVG de MDI con flutter_svg (`hip_mark_badge.dart`: `'horse-variant'`). Sacar hugeicons, Material y MdiIcons mezclados. Los glifos de `CustomIcons` de la pista se conservan, porque el dibujo de la pista los necesita |
| Cabeza de caballo PNG (`caballo_karelis.png`) | **Proponer retirar** | La regla pide `horse-variant`. Hay que preguntar si es identidad de la marca (pregunta 2) |
| Íconos PNG de navegación (`*_karelis.png`) | **Proponer retirar** | Pasarlos a íconos vectoriales con color de token. Mismo motivo |
| Logos `logo_blue.png` y `logo_full.png` | **Mejorar** | Vectorizar o volver a exportar en alta resolución. El ícono fuente debe medir 1024 px como mínimo |
| Fondos `backgrounds/0..57.jpg` en el splash y el acceso | **Conservar**, revisar el peso | 58 JPG van en el paquete. Ver la pregunta 3 |
| Sonidos (beep, paddock, horse_running, first_call) | **Conservar** | Son parte del cronómetro y del aviso |
| Assets muertos (14) y SQLite vacío | **Retirar** | No los usa nadie |
| `CmpScaffoldMessenger` (avisos) | **Mejorar** | Un `AppToast` o `AppSnack` con tokens. Mantener los tres tonos: error, éxito y aviso |
| `CmpDialog` | **Mejorar** | Confirmaciones en hoja; Eliminar en rojo y Cancelar con contorno (CLAUDE.md) |
| `CmpOptionSelector` (hoja) | **Conservar como patrón** | Es la selección en hoja que pide la regla. Hay que traducir las opciones |
| `CmpDataNoAvailable` | **Mejorar** | Sin íconos ni textos de gimnasio, con colores de token |
| `CmpWaitingShimmer` y shimmer | **Retirar** | Se reemplazan por `AppSpinner` |
| `CmpDropdownSearch` y dropdown_search | **Retirar** | Elegir el caballo en una hoja con búsqueda |
| Valores canónicos en inglés y Title Case | **Conservar** en la base y el API | La regla de idioma y el API los quieren así |
| Mostrarlos sin traducir | **Mejorar** | Traducir cada uno por código: tipo, superficie, condición, acceso, género y pelaje |
| `WorkoutFieldNormalizer` | **Conservar** | Un solo normalizador en la frontera del API y de la migración de la 2.3.1, con pruebas. Lo pide `lote_05.md:151` |
| Condición de pista | **Mejorar** | Hoy existe y no se ve en ninguna pantalla. ¿Se muestra y se edita? (pregunta 5). Unificar el formato |
| Intervalos `1D`…`26W` | **Proponer retirar** | La lista no se usa |
| Distancias | **Mejorar** | Un solo catálogo: furlongs como número más la salida (Gate A/B, Plus). Lo pide `lote_02.md:249`. Gate A/B ya está pendiente en `01-DECISIONES.md`, punto 7 |
| Lapso de 200 m, máximo 8 y mph | **Conservar** | Regla del producto. Que sean constantes con nombre |
| Fracción en quintos | **Conservar** | Es el modo de leer de la hípica |
| `toTitleCase` mientras se escribe | **Mejorar** | Mantenerlo en los nombres propios (caballo, entrenador, jinete, hipódromo, persona). **Quitarlo de los comentarios** |
| Vocabulario en español | **Mejorar** | Un glosario único: trabajo, lapso, parcial y pista frente a hipódromo. Lo fija Luis (pregunta 4) |
| Claves l10n de eAuction y duplicadas | **Retirar** | Al pasar a `gen_l10n` se migran solo las claves que se usan |
| Paquetes sin uso (§Deuda 9) | **Retirar** | |
| http y dio | **Mejorar** | Solo dio, dentro de un único `ApiClient` (precedente en `01-DECISIONES.md`) |
| audioplayers y flutter_sound | **Mejorar** | Uno solo. Se decide al rediseñar el cronómetro |
| `ed_screen_recorder` (fork local) | **Abierto** | Es la pieza más frágil: está sin mantenimiento y tiene una prueba de Android 16 pendiente. Antes de decidir hay que ver cómo graba eAuction 2.0 (allí está `video_frame` en `packages/`) |
| image_gallery_saver (fork git) | **Mejorar** | eAuction 2.0 usa `gal` |
| volume_listener más el `onKeyDown` de `MainActivity` | **Mejorar** | eAuction 2.0 tiene su `packages/volume_keys`. Seguir ese precedente |
| app_version_update | **Mejorar** | La política de versión del API 2.0 (426) la reemplaza (`01-DECISIONES.md:31`) |
| `applicationId` / bundle `com.stelliscorp.eworkout` | **Conservar** | Lo pide el CLAUDE.md de la 2.5 |
| App Links y `applinks:` sobre `api.echronometer.gelfensteinfarm.com`, `/api/workout/share` y `/api/horse/share` | **Conservar** | ¿Las rutas cambian con el API 2.0 (`/v2/`)? (pregunta 7) |
| minSdk 24, target 36, iOS 15, páginas de 16 KB | **Conservar** | El minSdk lo alinea Luis con eAuction 2.0 |
| Permisos Android inexistentes o sin uso; cleartext; ATS abierto; Bonjour; armv7; BGTask; `CFBundleName` | **Retirar o corregir** | Ninguno sirve a una función |
| Textos de permisos de iOS | **Mejorar** | Solo los que se usan, en inglés y en español (`InfoPlist.strings`) |
| Permiso de notificaciones al arrancar (`AppDelegate`) | **Mejorar** | Pedirlo en contexto, con explicación previa |
| Exclusión de edge-to-edge | **Mejorar** | Diseñar la 2.5 para edge-to-edge desde el principio y quitar la exclusión, que además no funciona en los `-v31` |
| `showWhenLocked` y `turnScreenOn` | **Abierto** | ¿Sirven a las alarmas de calendario a pantalla completa? (pregunta 8) |
| Firebase Core y Messaging; canal `eworkout_id`; ícono `ic_stat_horseleft` | **Conservar** | Un solo canal, el que mande el backend |
| Impeller apagado en iOS | **Abierto** | Se decide con la prueba de cámara y grabación |

## Preguntas abiertas para Luis

1. **Color de la marca.** El logo es índigo `#273382`, el mismo de eAuction. La app de hoy es dorada (`#DAA520`). ¿La 2.5 va en índigo, en dorado o en índigo con acentos dorados?
2. **La cabeza de caballo y los íconos `*_karelis.png`** (caballo, cronómetro y tendencias). ¿Son identidad de la marca que hay que conservar? La regla de diseño pide `horse-variant`.
3. **Los 58 fondos fotográficos** del splash y del acceso. ¿Se conservan todos, se reduce el número, o se dejan solo para la galería de arte? La galería ya está pendiente en `01-DECISIONES.md`, punto 2.
4. **El vocabulario en español.** ¿«Trabajo» o «entrenamiento»? ¿«Lapso» o «parcial»? ¿«Pista» o «hipódromo» para `track`? ¿«Furlong» se queda sin traducir? ¿Los tipos (Breezing, Handily, Gallop, Work) se traducen («Briseo»…) o se quedan en inglés, como en la jerga?
5. **La condición de pista** (Fast…Frozen). Hoy se guarda y no se ve. ¿La 2.5 la muestra y la deja editar?
6. **Las distancias del cronómetro.** ¿Se ofrece de 1 a 10 furlongs, más Gate A/B y `02 Plus`? Hoy 7-10F no tienen punto de salida y `02 Plus` no está en la lista.
7. **Los enlaces de compartir.** ¿Se quedan en `/api/workout/share` y `/api/horse/share` del API viejo, o se pasan a `/v2/`? Hay que mantener `assetlinks.json` y la asociación de iOS.
8. **`showWhenLocked` y `turnScreenOn`** en la actividad principal. ¿Son para las alarmas del calendario o sobraron?
9. **La grabación de pantalla** (`ed_screen_recorder`). ¿Se conserva el video con los lapsos encima? Su prueba en Android 16 sigue pendiente.
10. **El modo oscuro.** ¿Entra en la 2.5, como en eAuction 2.0?
