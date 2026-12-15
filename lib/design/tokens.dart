import 'package:flutter/material.dart';

// Los únicos colores, letras y medidas de la app. Ninguna pantalla escribe los suyos (regla 2 del doc 03 de eAuction):
// lo vigila test/design/design_rules_test.dart.

// Los colores fijos: iguales en claro y oscuro.
abstract final class AppPalette {
  // El dorado de la marca de la 2.3.1, la semilla del esquema (doc 01, 7-Dic). Solo en rellenos y trazos, nunca como letra:
  // su contraste sobre blanco es 2,2.
  static const gold = Color(0xFFDAA520);

  // La letra sobre un relleno dorado (las barras de Tendencias), igual en claro y oscuro: contraste de más de 7.
  static const onGold = Color(0xFF1F1B13);

  static const white = Color(0xFFFFFFFF);
  // La portada de la ficha del caballo (maqueta entrega 3): la sombra de abajo, donde va el nombre, y el fondo de la estrella.
  static const coverShade = Color(0xB8000000);
  static const coverGlass = Color(0x61000000);
  // El borde claro de los botones sobre la foto (la cámara de la portada).
  static const coverGlassLine = Color(0x8CFFFFFF);
  // La silueta del caballo de Karelis sobre la portada sin foto.
  static const coverSilhouette = Color(0x38FFFFFF);
  static const black = Color(0xFF000000);

  // La sombra detrás de una hoja abierta.
  static const scrim = Color(0x8C0F0C07);
  // La sombra suave sobre la barra de abajo (maqueta de la entrega 2).
  static const barShadow = Color(0x0F000000);

  // La franja de conectividad, igual en claro y oscuro, con letra blanca (contraste AA). Los de eAuction y de la maqueta.
  static const networkOffline = Color(0xFFB3261E);
  static const networkServerDown = Color(0xFF8A5300);
  static const networkBack = Color(0xFF2E7D32);

  // La placa clara detrás de los íconos de Karelis en oscuro: su azul no se ve sobre el café casi negro (maqueta, entrega 2).
  static const karelisPlate = Color(0xFFF4EFE6);

  // El fondo de la bienvenida y detrás del login: el café casi negro del oscuro de la 2.5 (maqueta 5). En eAuction, `night`.
  static const night = Color(0xFF17130B);
  // El texto y las líneas sobre fondo oscuro o sobre una foto con velo, como eAuction.
  static const onDarkSoft = Color(0xE0FFFFFF);
  static const onDarkFaint = Color(0x59FFFFFF);
  static const onDarkLine = Color(0x73FFFFFF);
  // La etiqueta «1 / 7» sobre el video.
  static const counterBackground = Color(0x8C000000);
  // El velo del login sobre la foto (maqueta 4): el degradado de eAuction en el oscuro cálido del dorado.
  static const veilTop = Color(0x595C4300);
  static const veilMiddle = Color(0x8C17130B);
  // «EN VIVO» (fase 7, maqueta del 12-Dic): el rojo de eAuction 2.0 (`AppPalette.live`) y su tono claro para el contorno en oscuro.
  static const live = Color(0xFFC8102E);
  static const liveSoft = Color(0xFFFFB3B5);
  // Grabar una nota de voz (eAuction 2.0, `voice_widgets.dart`): el rojo del botón que late y su halo.
  static const record = Color(0xFFD92D20);
  static const recordGlow = Color(0x73D92D20);
  static const veilBottom = Color(0xEB17130B);
  // La sombra del logo grande.
  static const shadow = Color(0x73000000);
  // El azul del logo de la 2.3.1 (#283583): el marco fino del logo de cabecera (eAuction, `AppHeaderLogo`).
  static const logoBlue = Color(0xFF283583);
  // El arranque es blanco en claro y en oscuro, como el nativo (maqueta 5, Luis 7-Dic).
  static const launch = Color(0xFFFFFFFF);
}

// Los colores del cronómetro que elige el usuario en Más (las preferencias de la 2.3.1, `cmp_preferences.dart`). Se guardan como
// entero ARGB, el formato que ya usa la 2.3.1 y que guarda el API (02-MAS, 3.5).
abstract final class AppChronometerPalette {
  // El negro opaco: el valor por defecto de la 2.3.1 para el recorrido y las cuatro cifras.
  static const defaultInk = Color(0xFF000000);

  // Las muestras de la hoja de color: el negro de la 2.3.1 y los tonos 500 de Material, los que ofrecía su `MaterialPicker`
  // en la primera fila. Doce, para que quepan en dos filas a la vista de un usuario mayor.
  static const options = [
    Color(0xFF000000),
    Color(0xFF9E9E9E),
    Color(0xFF795548),
    Color(0xFFF44336),
    Color(0xFFE91E63),
    Color(0xFF9C27B0),
    Color(0xFF3F51B5),
    Color(0xFF2196F3),
    Color(0xFF009688),
    Color(0xFF4CAF50),
    Color(0xFFFF9800),
    Color(0xFFFFEB3B),
  ];

  // Los pelajes del caballo sin asignar, con los colores de la 2.3.1 (`app_constants.dart:93-98`).
  static const coatUnassigned = Color(0xFF3A4DB0);
  static const coatBlack = Color(0xFF272726);
  static const coatChestnut = Color(0xFFDDAD6B);
  static const coatBrown = Color(0xFFA55231);
  static const coatGrey = Color(0xFF8E8E8E);
  static const coatWhite = Color(0xFFF7F7F7);

  // El sexo del caballo con su símbolo, los de eAuction 2.0 (`HipPalette`, Luis 17-Nov): macho azul, hembra rosada y castrado
  // gris. Tonos medios: se leen en los dos temas.
  static const sexMale = Color(0xFF2F7FD6);
  static const sexFemale = Color(0xFFD94E95);
  static const sexGelding = Color(0xFF7D8792);

  // El color guardado (entero ARGB) como color de pantalla: las pantallas no escriben colores, los piden aquí.
  static Color fromArgb(int value) => Color(value);
}

// Los colores que cambian entre claro y oscuro. Son el esquema de Material 3 que genera la semilla #DAA520, tal cual los fija la
// maqueta de la entrega 2 (calculados con material_color_utilities, variante TonalSpot). Se leen con `context.colors`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.tertiaryContainer,
    required this.screen,
    required this.surfaceLow,
    required this.surfaceMid,
    required this.surfaceHigh,
    required this.card,
    required this.ink,
    required this.muted,
    required this.outline,
    required this.line,
    required this.error,
    required this.onError,
    required this.errorContainer,
    required this.sharedContainer,
    required this.onSharedContainer,
  });

  // La acción principal: café dorado en claro (#78590C, contraste 6,4 con blanco) y dorado claro en oscuro.
  final Color primary;
  final Color onPrimary;
  // La crema: lo elegido, la pestaña activa, el último lapso.
  final Color primaryContainer;
  final Color onPrimaryContainer;
  // El marrón y la arena.
  final Color secondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  // El verde.
  final Color tertiary;
  final Color tertiaryContainer;
  // El fondo de la pantalla (el marfil) y sus tres escalones de superficie.
  final Color screen;
  final Color surfaceLow;
  final Color surfaceMid;
  final Color surfaceHigh;
  final Color card;
  // El texto y el texto secundario.
  final Color ink;
  final Color muted;
  // El borde de un campo y la línea divisoria.
  final Color outline;
  final Color line;
  // Eliminar y los errores.
  final Color error;
  final Color onError;
  final Color errorContainer;
  // Lo que llegó por un enlace: la píldora azul «Compartido · nombre» (doc 01, 8-Dic; maqueta de recibir un trabajo, 14-Dic).
  final Color sharedContainer;
  final Color onSharedContainer;

  static const light = AppColors(
    primary: Color(0xFF78590C),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFFFDEA0),
    onPrimaryContainer: Color(0xFF261900),
    secondary: Color(0xFF6C5C3F),
    secondaryContainer: Color(0xFFF5E0BB),
    onSecondaryContainer: Color(0xFF241A04),
    tertiary: Color(0xFF4B6546),
    tertiaryContainer: Color(0xFFCCEBC3),
    screen: Color(0xFFFFF8F2),
    surfaceLow: Color(0xFFFDF2E5),
    surfaceMid: Color(0xFFF7ECDF),
    surfaceHigh: Color(0xFFF1E7D9),
    card: Color(0xFFFFFFFF),
    ink: Color(0xFF1F1B13),
    muted: Color(0xFF4D4639),
    outline: Color(0xFF7F7667),
    line: Color(0xFFD0C5B4),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    sharedContainer: Color(0xFFE3F0FF),
    onSharedContainer: Color(0xFF0B4A8B),
  );

  static const dark = AppColors(
    primary: Color(0xFFEAC16C),
    onPrimary: Color(0xFF402D00),
    primaryContainer: Color(0xFF5C4300),
    onPrimaryContainer: Color(0xFFFFDEA0),
    secondary: Color(0xFFD8C4A0),
    secondaryContainer: Color(0xFF53452A),
    onSecondaryContainer: Color(0xFFF5E0BB),
    tertiary: Color(0xFFB1CFA9),
    tertiaryContainer: Color(0xFF344D30),
    screen: Color(0xFF17130B),
    surfaceLow: Color(0xFF1F1B13),
    surfaceMid: Color(0xFF241F17),
    surfaceHigh: Color(0xFF2E2921),
    card: Color(0xFF241F17),
    ink: Color(0xFFEBE1D4),
    muted: Color(0xFFD0C5B4),
    outline: Color(0xFF998F80),
    line: Color(0xFF4D4639),
    error: Color(0xFFFFB4AB),
    // En oscuro el rojo es claro: la letra va oscura para que contraste (el de Material 3; eAuction hace lo mismo).
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    sharedContainer: Color(0xFF13314F),
    onSharedContainer: Color(0xFFB9DAFF),
  );

  @override
  AppColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? tertiaryContainer,
    Color? screen,
    Color? surfaceLow,
    Color? surfaceMid,
    Color? surfaceHigh,
    Color? card,
    Color? ink,
    Color? muted,
    Color? outline,
    Color? line,
    Color? error,
    Color? onError,
    Color? errorContainer,
    Color? sharedContainer,
    Color? onSharedContainer,
  }) => AppColors(
    primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary,
    primaryContainer: primaryContainer ?? this.primaryContainer,
    onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
    secondary: secondary ?? this.secondary,
    secondaryContainer: secondaryContainer ?? this.secondaryContainer,
    onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
    tertiary: tertiary ?? this.tertiary,
    tertiaryContainer: tertiaryContainer ?? this.tertiaryContainer,
    screen: screen ?? this.screen,
    surfaceLow: surfaceLow ?? this.surfaceLow,
    surfaceMid: surfaceMid ?? this.surfaceMid,
    surfaceHigh: surfaceHigh ?? this.surfaceHigh,
    card: card ?? this.card,
    ink: ink ?? this.ink,
    muted: muted ?? this.muted,
    outline: outline ?? this.outline,
    line: line ?? this.line,
    error: error ?? this.error,
    onError: onError ?? this.onError,
    errorContainer: errorContainer ?? this.errorContainer,
    sharedContainer: sharedContainer ?? this.sharedContainer,
    onSharedContainer: onSharedContainer ?? this.onSharedContainer,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return AppColors(
      primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary),
      primaryContainer: mix(primaryContainer, other.primaryContainer),
      onPrimaryContainer: mix(onPrimaryContainer, other.onPrimaryContainer),
      secondary: mix(secondary, other.secondary),
      secondaryContainer: mix(secondaryContainer, other.secondaryContainer),
      onSecondaryContainer: mix(onSecondaryContainer, other.onSecondaryContainer),
      tertiary: mix(tertiary, other.tertiary),
      tertiaryContainer: mix(tertiaryContainer, other.tertiaryContainer),
      screen: mix(screen, other.screen),
      surfaceLow: mix(surfaceLow, other.surfaceLow),
      surfaceMid: mix(surfaceMid, other.surfaceMid),
      surfaceHigh: mix(surfaceHigh, other.surfaceHigh),
      card: mix(card, other.card),
      ink: mix(ink, other.ink),
      muted: mix(muted, other.muted),
      outline: mix(outline, other.outline),
      line: mix(line, other.line),
      error: mix(error, other.error),
      onError: mix(onError, other.onError),
      errorContainer: mix(errorContainer, other.errorContainer),
      sharedContainer: mix(sharedContainer, other.sharedContainer),
      onSharedContainer: mix(onSharedContainer, other.onSharedContainer),
    );
  }
}

extension AppColorsContext on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

abstract final class AppFonts {
  // Poppins en toda la app, como la 2.3.1 y eAuction 2.0.
  static const body = 'Poppins';
  // Las mismas escalas de eAuction (Luis e Iván, 20 y 21-Nov): los títulos al 90 % y el texto normal un 4 % más grande.
  static const displayScale = 0.9;
  static const bodyScale = 1.04;
}

// Los estilos de letra. Una pantalla los usa tal cual, o con `copyWith(color:)`.
abstract final class AppText {
  static const headline = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 26 * AppFonts.displayScale,
    height: 1.1,
  );
  static const title = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 22 * AppFonts.displayScale,
    height: 1.15,
  );
  static const barTitle = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 17 * AppFonts.displayScale,
    letterSpacing: 0.7,
  );
  static const body = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w400,
    fontSize: 15 * AppFonts.bodyScale,
    height: 1.45,
  );
  static const small = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w400,
    fontSize: 13.5 * AppFonts.bodyScale,
    height: 1.4,
  );
  static const label = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 12.5 * AppFonts.bodyScale,
  );
  // El botón de 48 y el compacto de 38 (maqueta: 15 y 13,5).
  static const button = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 15.5 * AppFonts.bodyScale,
  );
  static const buttonCompact = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 13.5 * AppFonts.bodyScale,
  );
  // El «1 / 7» de la bienvenida y el ES · EN del selector de idioma.
  static const counter = TextStyle(fontFamily: AppFonts.body, fontWeight: FontWeight.w700, fontSize: 11.5);
  static const chip = TextStyle(fontFamily: AppFonts.body, fontWeight: FontWeight.w700, fontSize: 12.5);
  // Los enlaces de texto: «¿Olvidaste tu clave?», «Crear cuenta», «Inicia sesión».
  static const link = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 13.5 * AppFonts.bodyScale,
  );
  // Cada cifra del código de verificación (maqueta 4, pantalla 6: 24).
  static const codeDigit = TextStyle(fontFamily: AppFonts.body, fontWeight: FontWeight.w700, fontSize: 24);
  // La marca en la portada del menú lateral, en dos líneas: EQUITIME y CHRONOMETER (maqueta del menú, propuesta A).
  static const brandWord = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w800,
    fontSize: 19 * AppFonts.displayScale,
    letterSpacing: 0.6,
    height: 1.1,
  );
  static const brandLine = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 11 * AppFonts.bodyScale,
    letterSpacing: 2.4,
  );
  // El título de un grupo del menú lateral («CRONOMETRAR»).
  static const overline = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 11 * AppFonts.bodyScale,
    letterSpacing: 1,
  );
  // La etiqueta de cada botón de la barra de abajo.
  static const navLabel = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 11 * AppFonts.bodyScale,
  );
  // El nombre en la lupa de la barra, con la letra grande del teléfono (eAuction, 3-Dic).
  static const navMagnifier = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 24 * AppFonts.bodyScale,
  );
  // El número de la insignia de la barra (maqueta 2: 10 px, 800).
  static const navBadge = TextStyle(fontFamily: AppFonts.body, fontSize: 10, fontWeight: FontWeight.w800, height: 1.2);
}

// La escala única de espacios, la de eAuction (auditoría de la interfaz, 14-Nov). Fuera de lib/design no se escriben números
// ni cuentas con estos valores (`design_rules_test`).
abstract final class AppSpace {
  static const hair = 1.0;
  static const xxs = 2.0;
  static const xs = 4.0;
  static const sm = 6.0;
  static const s = 8.0;
  static const ms = 10.0;
  static const m = 12.0;
  static const ml = 14.0;
  static const l = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

abstract final class AppRadius {
  static const xs = 4.0;
  // El logo de cabecera (maqueta 4: 7).
  static const headerLogo = 7.0;
  static const s = 8.0;
  // La placa clara de un ícono de Karelis en oscuro (maqueta: 9).
  static const plate = 9.0;
  static const sm = 10.0;
  static const field = 12.0;
  // La pestaña activa dentro de la franja de `AppCardTabs`: el radio de la franja menos su margen.
  static const tabInner = 10.0;
  static const tile = 14.0;
  // El botón de 48 y el compacto de 38 (maqueta de la entrega 2: 12 y 10).
  static const button = 12.0;
  static const buttonCompact = 10.0;
  static const card = 18.0;
  // Las esquinas de arriba de la barra de abajo (maqueta: 20).
  static const navBar = 20.0;
  static const sheet = 24.0;
  static const pill = 999.0;
  // La portada de la ficha del caballo (maqueta entrega 3).
  static const cover = 18.0;
  // Las esquinas de abajo de la barra de arriba de una pestaña (eAuction, la 1.0: 12,5; maqueta de Más).
  static const bar = 12.5;
  // El borde derecho del menú lateral y la pastilla del destino actual (maqueta del menú, propuesta A: 24 y 16).
  static const drawer = 24.0;
  static const drawerRow = 16.0;
}

abstract final class AppSize {
  // Una casilla de la galería y su ícono (maqueta 2.1, cuadro 2).
  static const galleryTile = 104.0;
  static const weatherTile = 32.0;
  // El círculo del ícono en una fila de la galería.
  static const galleryIconRadius = 18.0;
  // La vista previa de cada fila de la galería en modo lista (Luis, 9-Dic).
  static const galleryRowThumb = 56.0;
  // Los visores de eAuction 2.0 (8-Dic): el botón grande de reproducir sobre el video, su ícono, el de cada audio y la
  // barra de avance del audio que suena.
  static const playButton = 64.0;
  static const iconXxl = 40.0;
  static const playSmall = 40.0;
  static const levelBar = 4.0;
  // La grabación (maqueta de archivos, cuadro 6): el botón que late, su halo, y el nivel de la voz con sus barras.
  static const recordPulse = 96.0;
  static const recordPulseSpread = 18.0;
  static const levelMeter = 34.0;
  static const levelGap = 1.5;
  static const iconJumbo = 44.0;
  // El ícono de una pantalla sin datos, sin red o con error (`AppStateMessage`), el de eAuction.
  static const emptyIcon = 40.0;
  // Tendencias (maqueta del 12-Dic): el ícono de Karelis sin trabajos, las barras y su nombre, los lapsos y la línea de la raya.
  static const trendsEmpty = 84.0;
  static const countBar = 16.0;
  static const countBarLabel = 80.0;
  static const countBarValue = 40.0;
  static const lapBar = 24.0;
  static const lapWire = 3.0;
  static const lapWireHeight = 30.0;
  // El ancho mínimo de un bloque, para que su tiempo se lea; el del lapso resaltado lleva dos decimales.
  static const lapMin = 22.0;
  static const lapFlaggedMin = 36.0;
  static const legendMark = 12.0;
  static const trendDistance = 48.0;
  // Objetivo táctil mínimo y alto del botón grande.
  static const touch = 48.0;
  // REGLA (eAuction, Luis 14-Nov; CLAUDE.md): todo botón mide 38 × 38; el botón compacto con texto también mide 38 de alto.
  static const control = 38.0;
  static const borderWidth = 1.5;
  static const grabWidth = 38.0;
  static const grabHeight = 4.0;
  // La escala de íconos.
  static const iconS = 14.0;
  static const iconM = 16.0;
  static const iconL = 18.0;
  static const iconSmall = 20.0;
  static const iconXl = 24.0;
  static const iconTileGlyph = 26.0;
  static const iconHero = 36.0;
  static const hairline = 1.0;
  // El recuadro del ícono de una hoja (`AppIconTile`).
  static const iconTile = 44.0;
  // La barra de abajo (maqueta de la entrega 2): su alto sin el borde seguro, la pastilla detrás del ícono activo y el ícono
  // de Karelis.
  static const navBar = 66.0;
  static const navPill = Size(44, 34);
  // La insignia con el número de una herramienta del cronómetro (maqueta 2: 18).
  static const navBadge = 18.0;
  // El aro de la insignia, del color de la tarjeta, para separarla del ícono (maqueta 2: 2).
  static const navBadgeRing = 2.0;
  // Con la letra grande del teléfono, lo que crecen los textos de una barra de un solo renglón: los de Anterior / Siguiente, y los
  // botones de la barra de arriba.
  static const pagerTextMaxScale = 1.15;
  // Desde aquí la letra del teléfono cuenta como grande (`hasLargeText`).
  static const largeTextFrom = 1.1;
  // Lo más que se achican juntos los textos de una fila (pestañas, opciones, cifras) para que quepa el más largo.
  static const rowTextMinScale = 0.8;
  static const barTextMaxScale = 1.3;
  static const navIcon = 28.0;
  static const navMagnifierIcon = 40.0;
  // Los PNG de Karelis miden 1080 × 1080: se decodifican a este ancho para no cargar la imagen entera en memoria.
  static const navIconCache = 96;
  // El relleno de la placa clara en oscuro.
  static const navPlatePadding = 2.0;
  static const progressStroke = 2.4;
  static const progress = 20.0;
  // El borde de un campo con el foco.
  static const focusBorderWidth = 2.0;
  // El ancho máximo del contenido en una tableta o un teléfono acostado (eAuction: 480).
  static const contentMaxWidth = 480.0;
  // El arranque: el logo al 84 % del lado corto, como mucho `contentMaxWidth` (eAuction, `splashLogoFactor`).
  static const splashLogoFactor = 0.84;
  // El logo grande del login: la placa blanca de 128 con 10 de margen (maqueta 4; el logo no se recorta).
  static const logoHero = 128.0;
  static const logoHeroPadding = 10.0;
  // El logo de cabecera: 38, como todo control de la barra (la regla de 38), con el dibujo de 32 dentro.
  static const headerLogo = 38.0;
  static const headerLogoGlyph = 32.0;
  // Cada opción del selector ES · EN: 38 menos el relleno (2 por lado) y el borde (1 por lado).
  static const languageOption = 32.0;
  static const languageOptionWidth = 40.0;
  // Los puntos de la bienvenida: el activo, alargado.
  static const dot = 7.0;
  static const dotActive = 22.0;
  // El punto de un aviso sin leer en la bandeja (maqueta del 11-Dic, `.dot`).
  static const unreadDot = 8.0;
  // El número de avisos en la fila de Más (maqueta, `.cnt`: 24 × 22).
  static const menuBadgeWidth = 24.0;
  static const menuBadgeHeight = 22.0;
  // Una lista pide la página siguiente cuando le quedan menos de estas pantallas por bajar (la bandeja; eAuction, igual).
  static const loadMoreViewports = 2.0;
  // El recuadro del ícono de un aparato en la hoja del límite.
  static const deviceIcon = 40.0;
  // Cada casilla del código de 6 cifras (maqueta 4: 54 de alto).
  static const codeBox = 54.0;
  // Más (maqueta del 8-Dic, de eAuction): el valor de una fila sin pisar el nombre, la foto en la tarjeta y en el perfil, el
  // botón de la cámara sobre la foto y las iniciales en proporción al círculo.
  static const menuValueMax = 150.0;
  static const avatarCard = 54.0;
  static const avatarProfile = 88.0;
  static const avatarBadge = 26.0;
  static const avatarInitialsFactor = 0.36;
  // Cada opción de la hoja de apariencia o de idioma (`AppSegmented`).
  static const segmented = 36.0;
  // La muestra de color de una preferencia del cronómetro (maqueta: 26) y la de la hoja de color, del alto de un toque.
  static const swatch = 26.0;
  static const swatchPick = 44.0;
  // El cuadro del mensaje de soporte: de 5 a 10 renglones.
  static const supportMinLines = 5;
  static const supportMaxLines = 10;
  // Caballos (tramo 3, de eAuction): las pestañas dentro de una tarjeta (`AppCardTabs`) con su barra debajo, la foto de la tarjeta y
  // de la ficha, y la insignia del acceso.
  static const tabHeight = 44.0;
  // El ícono de una pestaña (`AppCardTabs`).
  static const tabIcon = 18.0;
  // La pestaña dentro de la franja: la altura de siempre menos el margen de la franja (2 arriba y 2 abajo).
  static const tabInnerHeight = 40.0;
  static const accentBorder = 3.0;
  static const horseAvatar = 54.0;
  static const horseAvatarHero = 72.0;
  // La ficha del caballo, entrega 3 (Luis, 9-Dic): la portada, el ícono de cada dato y la marca del pedigrí.
  static const horseCover = 206.0;
  static const horseCoverSilhouette = 150.0;
  static const factIcon = 32.0;
  // El menú lateral (maqueta del menú, propuesta A, 9-Dic): su ancho, el logo de la portada, el alto de cada destino y su ícono
  // de Karelis, sin cajita.
  static const drawerWidth = 292.0;
  static const drawerLogo = 54.0;
  static const drawerLogoGlyph = 46.0;
  static const drawerRow = 54.0;
  static const drawerKarelis = 30.0;
  static const pedigreeMark = 44.0;
  // La fila compacta de un trabajo: el día a la izquierda y el punto de «nuevo».
  static const dayBadgeWidth = 44.0;
  static const dayBadgeHeight = 48.0;
  static const newDot = 9.0;
  // El calendario de la hoja de la fecha de nacimiento.
  static const datePickerHeight = 340.0;
  // El calendario propio (fase 6; Luis, 10-Dic: compacto, para que la lista del día se vea): la fila de cada semana, el punto de
  // lo hecho y el aro de lo agendado.
  static const calendarRow = 36.0;
  static const calendarDot = 5.0;
  static const calendarRing = 6.0;
  static const calendarArrow = 34.0;
  // El botón «EN VIVO» junto al clima (Luis, 12-Dic): 28 de alto, con el toque de 38 ([control]).
  static const liveButton = 28.0;
  // El aviso corto arriba (recordatorios con el cronómetro corriendo): el alto desde arriba en que cabe bajo la barra.
  static const toastTopReach = 168.0;
}

// Lo de abajo de la pantalla (Luis, 8-Dic): las barras de abajo llevan su color hasta el borde, y sus botones solo dejan libre
// la parte de la reserva del sistema que toca la raya de inicio del iPhone (34 en los que no tienen botón). Guardar la reserva
// entera, como eAuction, dejaba una franja vacía debajo de la barra.
abstract final class AppInsets {
  // Lo que se le quita a la reserva de abajo: queda 34 − 16 = 18, por encima de la raya de inicio.
  static const bottomTrim = 16.0;

  static double bottomBar(BuildContext context) {
    final reserve = MediaQuery.viewPaddingOf(context).bottom;
    return reserve <= bottomTrim ? reserve : reserve - bottomTrim;
  }
}

abstract final class AppDuration {
  static const quick = Duration(milliseconds: 180);
  static const nav = Duration(milliseconds: 200);
  // «Conexión restablecida» se ve un momento y se va; los avisos de falla se quedan mientras dure.
  static const networkBackNotice = Duration(seconds: 3);
  // El arranque dura al menos 2 s (eAuction, Luis 10-Nov: con 1 el logo se veía cortado).
  static const splashMinimum = Duration(seconds: 2);
  // El latido del botón de grabar (eAuction).
  static const recordPulse = Duration(milliseconds: 1600);
  // El tope de una nota de voz (eAuction, 12-Nov): una grabación olvidada no llena el teléfono.
  static const voiceNoteMax = Duration(minutes: 10);
  // El paso de una página de la bienvenida a la siguiente.
  static const page = Duration(milliseconds: 300);
  // El aviso corto (`showAppToast`), el de eAuction: se va solo, o se queda más con «OK» si explica algo.
  static const toast = Duration(seconds: 2);
  static const toastLong = Duration(seconds: 8);
  // Una imagen del bucket aparece con un fundido al llegar (eAuction, `AppNetworkImage`).
  static const imageFade = Duration(milliseconds: 250);
  // «Más datos» del formulario del caballo se abre y se cierra plegándose (`AppCollapse`, el de eAuction).
  static const collapse = Duration(milliseconds: 200);
  // La miniatura de un video espera a lo sumo esto por el reproductor; después, el ícono (`AppVideoThumb`, eAuction).
  static const videoThumbTimeout = Duration(seconds: 12);
}
