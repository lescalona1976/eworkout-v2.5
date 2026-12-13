import 'package:flutter/material.dart';

import 'tokens.dart';

// Los tokens de la pista del cronómetro (fase 1, 13-Nov), tomados de la maqueta aprobada
// (`maqueta_cronometro_20261112.html`) y de la 1.0 (`clockpainter.dart`). Van aparte de AppColors porque solo los usa la
// pista (`features/chronometer/track/`).

abstract final class TrackColors {
  // Las superficies, las de la 1.0.
  static const dirt = Color(0xFF8C705C);
  static const turf = Color(0xFF7B9C58);
  static const artificial = Color(0xFFA69681);

  static const edge = Color(0xFF272726);
  static const turfRing = Color(0xFF7B9C58);
  static const rail = Color(0xFFFFFFFF);
  // La placa oscura bajo el tiempo total al centro de la pista, para leerlo sobre el lago y el pasto (opción A de Luis, 8-Dic).
  static const clockPlate = Color(0xB3000000);
  static const poleGreen = Color(0xFF2E7D32);
  static const poleWire = Color(0xFFD92D20);

  /// El color del trazado por defecto.
  static const race = Color(0xFFF5C518);

  // El infield decorado: el lago, el tote board con sus luces y los setos.
  static const lake = Color(0xFF4A8FC2);
  static const lakeEdge = Color(0xFFCFE6F5);
  static const toteBoard = Color(0xFF1E2A36);
  static const toteLight = Color(0xFFF5C518);
  static const hedge = Color(0xFF3E6A2E);

  /// Los colores que se ofrecen para el trazado de la ruta. El primero es el de entrada.
  static const raceOptions = [
    Color(0xFFF5C518),
    Color(0xFFE53935),
    Color(0xFF1E88E5),
    Color(0xFFFFFFFF),
    Color(0xFFFB8C00),
    Color(0xFFD81B60),
  ];

  // Las flores de los canteros.
  static const flowerA = Color(0xFFE85D8C);
  static const flowerB = Color(0xFFFFFFFF);
}

/// Lo que cambia con el modo oscuro: el infield se oscurece, y el nombre de los gates, que va sobre el fondo de la
/// pantalla, se aclara.
class TrackPalette {
  const TrackPalette({
    required this.infield,
    required this.sand,
    required this.lawn,
    required this.labelInk,
    required this.gateInk,
  });

  static const light = TrackPalette(
    infield: Color(0xFF80AA5E),
    sand: Color(0xFFD7C6A5),
    lawn: Color(0xFF80AA5E),
    labelInk: Color(0xFF14212E),
    gateInk: Color(0xFF14212E),
  );
  static const dark = TrackPalette(
    infield: Color(0xFF5E8446),
    sand: Color(0xFFA8977A),
    lawn: Color(0xFF5E8446),
    labelInk: Color(0xFF0B131C),
    gateInk: Color(0xFFE6EDF4),
  );

  final Color infield;

  /// El infield con la pista de turf: arena, para que la banda verde se distinga (Luis, 13-Nov).
  final Color sand;

  /// El prado que rodea el lago sobre la arena.
  final Color lawn;
  final Color labelInk;
  final Color gateInk;

  static TrackPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? TrackPalette.dark : TrackPalette.light;
}

abstract final class TrackText {
  /// Las etiquetas de la pista. Crecen con la pista ([scale] sobre la caja de diseño de 320 × 196), no con el tamaño de
  /// letra del sistema: la pista es un dibujo.
  static TextStyle label({required double scale, required Color color, bool wire = false}) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 10 * AppFonts.bodyScale * scale,
    fontWeight: wire ? FontWeight.w800 : FontWeight.w700,
    color: color,
  );

  /// El nombre de los gates, junto a cada chute.
  static TextStyle gate({required double scale, required Color color}) => TextStyle(
    fontFamily: AppFonts.body,
    fontSize: 9.5 * AppFonts.bodyScale * scale,
    fontWeight: FontWeight.w700,
    color: color,
  );
}

/// Los textos del cronómetro: el reloj grande, el reloj en quintos y la tabla de lapsos, con cifras de ancho fijo para que
/// no bailen al correr.
abstract final class ChronoText {
  static const _tabular = [FontFeature.tabularFigures()];

  // El tiempo total al centro de la pista, en la ficha del trabajo (maqueta de Trabajos 2.1, cuadro 1).
  static const workoutTotal = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 30 * AppFonts.displayScale,
    height: 1.1,
    color: TrackColors.rail,
    fontFeatures: _tabular,
  );
  // Debajo, el mismo tiempo en quintos, como el reloj del cronómetro (Luis, 9-Dic: «debería estar expresado en los dos»).
  static const workoutTotalFifths = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 16 * AppFonts.bodyScale,
    height: 1.1,
    color: TrackColors.rail,
    fontFeatures: _tabular,
  );
  // Con la letra grande del teléfono, el reloj crece hasta aquí; con lapsos, menos, para que la tabla conserve sus columnas.
  static const clockMaxScale = 1.3;
  static const tableMaxScale = 1.15;

  static const clock = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 52 * AppFonts.bodyScale,
    height: 1.05,
    fontFeatures: _tabular,
  );

  static const fifths = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 16 * AppFonts.bodyScale,
    fontFeatures: _tabular,
  );

  /// Los quintos («2⁄5»), con la función `frac` de la fuente: solo la fracción, que si no achica también los segundos.
  static const fifthsFraction = TextStyle(fontFeatures: [FontFeature.fractions()]);

  static const tableHead = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 11.5 * AppFonts.bodyScale,
  );

  static const tableCell = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 14 * AppFonts.bodyScale,
    fontFeatures: _tabular,
  );

  static const tag = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w800,
    fontSize: 10.5 * AppFonts.bodyScale,
  );

  static const gesture = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 13.5 * AppFonts.bodyScale,
  );
  static const gestureHint = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w400,
    fontSize: 11.5 * AppFonts.bodyScale,
  );

  // Lo que va encima de la cámara (fase 4a, maqueta `maqueta_camara_20261113.html`): chico, para que se vea el trabajo.
  static const cameraClock = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 30 * AppFonts.bodyScale,
    height: 1,
    fontFeatures: _tabular,
  );
  static const cameraNote = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 10.5 * AppFonts.bodyScale,
  );
  static const cameraLogo = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w800,
    fontSize: 11 * AppFonts.bodyScale,
    letterSpacing: 1.5,
  );
  static const cameraGesture = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 9.5 * AppFonts.bodyScale,
  );
  static const cameraZoom = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w700,
    fontSize: 11 * AppFonts.bodyScale,
  );
  static const cameraLaps = TextStyle(
    fontFamily: AppFonts.body,
    fontWeight: FontWeight.w600,
    fontSize: 11 * AppFonts.bodyScale,
    height: 1.5,
    fontFeatures: _tabular,
  );
}

/// Los colores de lo que va encima de la cámara: blanco sobre un velo oscuro, iguales en claro y en oscuro, porque van
/// sobre la imagen (maqueta de la cámara, 13-Nov).
abstract final class CameraOverlayColors {
  static const background = Color(0xFF000000);
  static const scrim = Color(0x8C000000);
  static const ink = Color(0xFFFFFFFF);
  static const inkDim = Color(0x73FFFFFF);
  static const pill = Color(0xFFFFFFFF);
  static const pillInk = Color(0xFF111111);
  static const outline = Color(0xB3FFFFFF);
  static const record = Color(0xFFD92D20);
}

/// Las medidas de lo que va encima de la cámara (fase 5), las de eAuction 2.0 (`camera_view.dart`): chico, para que se vea
/// el trabajo.
abstract final class CameraOverlaySize {
  /// El ancho de la columna de botones redondos, y el botón (su ancho menos el aire).
  static const buttons = 52.0;
  static const button = 44.0;
  // Los botones en vertical: bajo el logo y el reloj.
  static const buttonsTop = 56.0;
  // La pista con sus lapsos: más ancha en horizontal.
  static const trackLandscape = 190.0;
  static const trackPortrait = 170.0;
  // En vertical, cuánto sube la pista desde abajo: la franja de gestos (40) y la fila del zoom (unos 46), más aire.
  static const portraitTrackLift = 96.0;
  // La fila del zoom en vertical, sobre la franja de gestos.
  static const zoomLift = 40.0;
  // «REC 0:42» en horizontal: a la izquierda de la pista.
  static const recLandscapeGap = 200.0;
  // Las columnas de los lapsos.
  static const lapColumn = 50.0;
  static const timeColumn = 44.0;
  static const totalColumn = 54.0;
  // Las pastillas del zoom.
  static const pillHeight = 30.0;
  static const pillWidth = 34.0;
  // El logo, los íconos chicos y el punto de «REC».
  static const logo = 18.0;
  static const statusIcon = 16.0;
  static const gestureIcon = 14.0;
  static const recDot = 10.0;
  // El aire chico entre un ícono y su texto, y bajo el reloj.
  static const tightGap = 3.0;
  // El velo de cada pieza.
  static const scrimPadding = EdgeInsets.symmetric(horizontal: 8, vertical: 6);
  // La ayuda «grabar antes de la salida»: en vertical, bajo el reloj; en horizontal, abajo a la derecha y de este ancho.
  static const tipTop = 120.0;
  static const tipWidth = 300.0;
  static const tipIcon = 30.0;
  static const tipBar = 3.0;
}

/// Un par de colores del clima: el fondo pastel del recuadro y el ícono, del mismo tono e intenso.
typedef WeatherTone = ({Color background, Color icon});

/// Los colores de los datos del clima en la ficha del workout (Luis, 13-Nov; maqueta de la ficha, B + 2). En oscuro se
/// invierte: el fondo va oscuro y el ícono pastel, para que siga contrastando.
class WeatherPalette {
  const WeatherPalette({
    required this.temperature,
    required this.humidity,
    required this.wind,
    required this.visibility,
    required this.pressure,
    required this.recorded,
  });

  static const light = WeatherPalette(
    temperature: (background: Color(0xFFFDE4D8), icon: Color(0xFFC2410C)),
    humidity: (background: Color(0xFFD6F1F4), icon: Color(0xFF0E7490)),
    wind: (background: Color(0xFFDCEBFB), icon: Color(0xFF1D63B8)),
    visibility: (background: Color(0xFFE9E3FA), icon: Color(0xFF6D3FC7)),
    pressure: (background: Color(0xFFFBEFCC), icon: Color(0xFFA16207)),
    recorded: (background: Color(0xFFDDF3E3), icon: Color(0xFF15803D)),
  );
  static const dark = WeatherPalette(
    temperature: (background: Color(0xFF4A2618), icon: Color(0xFFFDBA9A)),
    humidity: (background: Color(0xFF123B42), icon: Color(0xFF7EDCE8)),
    wind: (background: Color(0xFF17304D), icon: Color(0xFF93C2F5)),
    visibility: (background: Color(0xFF2E2450), icon: Color(0xFFC4B2F5)),
    pressure: (background: Color(0xFF43361A), icon: Color(0xFFF2D27A)),
    recorded: (background: Color(0xFF163A22), icon: Color(0xFF8EE0A8)),
  );

  final WeatherTone temperature;
  final WeatherTone humidity;
  final WeatherTone wind;
  final WeatherTone visibility;
  final WeatherTone pressure;
  final WeatherTone recorded;

  static WeatherPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? WeatherPalette.dark : WeatherPalette.light;
}
