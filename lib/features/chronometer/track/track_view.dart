import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../design/track_tokens.dart';
import '../../../l10n/app_localizations.dart';
import 'horse_coat.dart';
import 'track_geometry.dart';
import 'track_model.dart';

// La pista del cronómetro (fase 1, 13-Nov): el dibujo de la maqueta aprobada y el caballo en su pelaje. Es el mismo
// componente para el cronómetro y para la ficha del workout.
//
// El toque en la pista cambia la salida solo antes de arrancar (Luis, 13-Nov; doc 01, punto 12): quien la usa pasa
// [TrackView.onStartTap] mientras se puede, y null desde que arranca. Con null, el toque sigue de largo hasta el
// cronómetro, que lo toma como lapso.

/// La superficie de la pista, con los colores de la 1.0 (`clockpainter.dart`).
enum TrackSurface {
  dirt(TrackColors.dirt),
  turf(TrackColors.turf),
  artificial(TrackColors.artificial);

  const TrackSurface(this.color);
  final Color color;

  /// Como la guarda `workout.surface` en producción: «Dirt», «Turf» o «Artificial».
  String get apiName => '${name[0].toUpperCase()}${name.substring(1)}';
}

/// La pista con la ruta y el caballo.
class TrackView extends StatelessWidget {
  const TrackView({
    super.key,
    required this.start,
    this.laps = 0,
    this.progress = 0,
    this.coat = HorseCoat.brown,
    this.surface = TrackSurface.dirt,
    this.raceColor = TrackColors.race,
    this.running = false,
    this.onStartTap,
    this.center,
  });

  /// Lo que va encima del centro de la pista (el tiempo total del carrusel, sobre su placa): cubre al menos el tote board y
  /// el lago, y crece si su contenido es más ancho (prueba de Luis, 8-Dic: la placa centrada en el dibujo dejaba asomar el
  /// tote board).
  final Widget? center;

  /// El área del centro en la caja de diseño: del tote board (y 75,5) al fondo del lago (y 116), con margen.
  static const centerArea = Rect.fromLTRB(124, 72, 198, 119);

  /// La salida.
  final TrackStart start;

  /// Los lapsos marcados.
  final int laps;

  /// Cuánto del lapso siguiente lleva el caballo (0 a 1), para que avance suave entre postes.
  final double progress;

  final HorseCoat coat;
  final TrackSurface surface;

  /// El color del trazado de la ruta.
  final Color raceColor;

  /// Si el trabajo ya arrancó: el caballo corre (GIF). Antes, está quieto (Luis, 13-Nov).
  final bool running;

  /// Tocar la pista para cambiar la salida. Null desde que arranca el trabajo.
  final VoidCallback? onStartTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = TrackPalette.of(context);
    final view = AspectRatio(
      aspectRatio: trackDesignSize.width / trackDesignSize.height,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          final geometry = TrackGeometry(size);
          final horse = geometry.horse(start, laps, progress: progress);
          final horseSize = 30 * geometry.scale;
          // El GIF mira a la derecha. Se gira con el avance y, si va hacia la izquierda, se espeja para que no quede
          // patas arriba.
          final goingLeft = math.cos(horse.angle) < 0;
          final centerRect = Rect.fromPoints(
            geometry.toCanvas(centerArea.topLeft),
            geometry.toCanvas(centerArea.bottomRight),
          );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: TrackPainter(
                    geometry: geometry,
                    start: start,
                    laps: laps,
                    progress: progress,
                    surface: surface,
                    raceColor: raceColor,
                    palette: palette,
                    labelFor: (label) => _labelText(l10n, label),
                    gateA: l10n.chronoTrackGateA,
                    gateB: l10n.chronoTrackGateB,
                  ),
                ),
              ),
              Positioned(
                left: horse.position.dx - horseSize / 2,
                top: horse.position.dy - horseSize / 2,
                width: horseSize,
                height: horseSize,
                child: IgnorePointer(
                  child: Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.rotationZ(horse.angle)..scaleByDouble(1, goingLeft ? -1 : 1, 1, 1),
                    child: Image.asset(
                      running ? coat.asset : coat.stillAsset,
                      gaplessPlayback: true,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              if (center != null)
                Positioned.fromRect(
                  rect: centerRect,
                  child: OverflowBox(
                    minWidth: centerRect.width,
                    minHeight: centerRect.height,
                    maxWidth: double.infinity,
                    maxHeight: double.infinity,
                    child: center,
                  ),
                ),
            ],
          );
        },
      ),
    );
    final labelled = Semantics(
      label: '${l10n.chronoStartLabel}: ${_startText(l10n, start)}',
      hint: onStartTap == null ? null : l10n.chronoStartHint,
      button: onStartTap != null,
      child: view,
    );
    if (onStartTap == null) return labelled;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onStartTap, child: labelled);
  }
}

/// El nombre de una salida, para la pantalla: «En la raya», «Gate A» o «5F».
String _startText(AppLocalizations l10n, TrackStart start) => switch (start) {
  TrackStart.wire => l10n.chronoStartAtWire,
  TrackStart.gateA => l10n.chronoTrackGateA,
  TrackStart.gateB => l10n.chronoTrackGateB,
  _ => '${start.wireLaps}F',
};

/// El nombre de una salida, para quien arma la pantalla del cronómetro.
String trackStartText(AppLocalizations l10n, TrackStart start) => _startText(l10n, start);

String _labelText(AppLocalizations l10n, TrackPoleLabel label) => switch (label) {
  TrackPoleWire() => l10n.chronoTrackWire.toUpperCase(),
  TrackPoleToGo(:final furlongs) => '${furlongs}F',
  TrackPoleAfterWire(:final eighths) => eighths == 1 ? '+⅛' : '+¼',
};

/// El dibujo de la pista, síncrono: las capas de la maqueta, los postes, las etiquetas y la ruta.
class TrackPainter extends CustomPainter {
  TrackPainter({
    required this.geometry,
    required this.start,
    required this.laps,
    required this.progress,
    required this.surface,
    required this.raceColor,
    required this.palette,
    required this.labelFor,
    required this.gateA,
    required this.gateB,
  });

  final TrackGeometry geometry;
  final TrackStart start;
  final int laps;
  final double progress;
  final TrackSurface surface;
  final Color raceColor;
  final TrackPalette palette;
  final String Function(TrackPoleLabel label) labelFor;
  final String gateA;
  final String gateB;

  @override
  void paint(Canvas canvas, Size size) {
    final s = geometry.scale;
    Paint stroke(Color color, double width) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width * s
      ..color = color;

    // La banda: el borde y la superficie, con los chutes.
    for (final (color, width) in [(TrackColors.edge, 28.0), (surface.color, 24.0)]) {
      final paint = stroke(color, width);
      canvas
        ..drawPath(geometry.chuteA, paint)
        ..drawPath(geometry.chuteB, paint)
        ..drawPath(geometry.loop, paint);
    }

    // El infield con su anillo de turf, y la baranda.
    final infield = geometry.loopAt(14);
    canvas
      // Con turf, el infield es de arena, para que la banda verde se distinga (Luis, 13-Nov).
      ..drawPath(infield, Paint()..color = surface == TrackSurface.turf ? palette.sand : palette.infield)
      ..drawPath(infield, stroke(TrackColors.turfRing, 7))
      ..drawPath(geometry.loopAt(12.5), stroke(TrackColors.rail, 1.5));

    _decorate(canvas, s);

    // Los gates: tres líneas blancas al fondo de cada chute, y su nombre.
    final gatePaint = stroke(TrackColors.rail, 2);
    for (final y in [26.0, 35.0, 44.0]) {
      canvas.drawLine(geometry.toCanvas(Offset(300, y)), geometry.toCanvas(Offset(310, y)), gatePaint);
    }
    for (final y in [146.0, 155.0, 164.0]) {
      canvas.drawLine(geometry.toCanvas(Offset(10, y)), geometry.toCanvas(Offset(20, y)), gatePaint);
    }
    final gateStyle = TrackText.gate(scale: s, color: palette.gateInk);
    _text(canvas, gateA, geometry.toCanvas(const Offset(292, 11)), gateStyle);
    _text(canvas, gateB, geometry.toCanvas(const Offset(28, 186)), gateStyle);

    // La ruta, en el color del trazado.
    final route = geometry.route(start, laps, progress: progress);
    canvas.drawPath(
      route,
      stroke(raceColor, 4)
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    // Los postes: verdes, y el de la raya rojo y más grande.
    final wire = start.wirePole;
    final railPaint = stroke(TrackColors.rail, 1.5);
    for (final pole in TrackPole.values) {
      final center = geometry.polePosition(pole);
      final radius = (pole == wire ? 6.0 : 4.5) * s;
      canvas
        ..drawCircle(center, radius, Paint()..color = pole == wire ? TrackColors.poleWire : TrackColors.poleGreen)
        ..drawCircle(center, radius, railPaint);
    }

    // Las etiquetas: lo que falta para la raya, la raya y lo que va después.
    for (final MapEntry(key: pole, value: label) in start.labels.entries) {
      final isWire = label is TrackPoleWire;
      _text(
        canvas,
        labelFor(label),
        geometry.labelPosition(pole),
        TrackText.label(scale: s, color: isWire ? TrackColors.poleWire : palette.labelInk, wire: isWire),
      );
    }
  }

  // El infield de las pistas de EE. UU. (Saratoga, Keeneland; Luis, 13-Nov), en la caja de diseño: un lago con su islita
  // en el centro, el tote board con un seto a cada lado bajo la recta de arriba y un cantero de flores en el centro de
  // cada curva. Con turf, el lago va rodeado de un prado verde sobre la arena.
  void _decorate(Canvas canvas, double s) {
    Paint fill(Color color) => Paint()..color = color;
    Rect oval(double x, double y, double width, double height) =>
        Rect.fromCenter(center: geometry.toCanvas(Offset(x, y)), width: width * s, height: height * s);

    // El lago no es un óvalo: una forma libre, con entrantes y salientes, como una pieza de rompecabezas (Luis, 13-Nov).
    // Con turf, el prado sigue la misma forma, más grande.
    if (surface == TrackSurface.turf) canvas.drawPath(_lakePath(grow: 1.45), fill(palette.lawn));
    final lake = _lakePath();
    canvas
      ..drawPath(lake, fill(TrackColors.lake))
      ..drawPath(
        lake,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5 * s
          ..color = TrackColors.lakeEdge,
      )
      ..drawOval(oval(176, 102, 11, 6), fill(palette.lawn))
      ..drawCircle(geometry.toCanvas(const Offset(176, 100.5)), 2 * s, fill(TrackColors.hedge));

    final board = RRect.fromRectAndRadius(oval(160, 80, 30, 9), Radius.circular(1.5 * s));
    canvas.drawRRect(board, fill(TrackColors.toteBoard));
    final lights = Paint()
      ..color = TrackColors.toteLight
      ..strokeWidth = 1.2 * s;
    for (final x in [149.0, 155.0, 161.0, 167.0]) {
      canvas
        ..drawLine(geometry.toCanvas(Offset(x, 78)), geometry.toCanvas(Offset(x + 3.5, 78)), lights)
        ..drawLine(geometry.toCanvas(Offset(x, 82)), geometry.toCanvas(Offset(x + 3.5, 82)), lights);
    }
    for (final x in [139.0, 181.0]) {
      canvas.drawRRect(RRect.fromRectAndRadius(oval(x, 80, 8, 6), Radius.circular(3 * s)), fill(TrackColors.hedge));
    }

    // Los canteros: un círculo de seto con flores de dos colores.
    for (final x in [100.0, 220.0]) {
      canvas.drawCircle(geometry.toCanvas(Offset(x, 95)), 6 * s, fill(TrackColors.hedge));
      for (var i = 0; i < 6; i++) {
        final angle = i * math.pi / 3;
        final petal = Offset(x + math.cos(angle) * 3.4, 95 + math.sin(angle) * 3.4);
        canvas.drawCircle(
          geometry.toCanvas(petal),
          1.3 * s,
          fill(i.isEven ? TrackColors.flowerA : TrackColors.flowerB),
        );
      }
      canvas.drawCircle(geometry.toCanvas(Offset(x, 95)), 1.3 * s, fill(TrackColors.toteLight));
    }
  }

  // El contorno del lago en la caja de diseño: una curva suave (Catmull-Rom) por puntos de radio irregular alrededor de
  // (160, 104). [grow] lo agranda desde su centro, para el prado.
  static const _lakeCenter = Offset(160, 104);
  static const _lakeOutline = [
    Offset(126, 105),
    Offset(129, 97),
    Offset(139, 93),
    Offset(148, 97),
    Offset(156, 92),
    Offset(169, 91),
    Offset(181, 94),
    Offset(193, 98),
    Offset(196, 106),
    Offset(189, 112),
    Offset(177, 110),
    Offset(168, 115),
    Offset(154, 116),
    Offset(143, 112),
    Offset(133, 113),
  ];

  Path _lakePath({double grow = 1}) {
    final points = [for (final point in _lakeOutline) geometry.toCanvas(_lakeCenter + (point - _lakeCenter) * grow)];
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length; i++) {
      final p0 = points[(i - 1 + points.length) % points.length];
      final p1 = points[i];
      final p2 = points[(i + 1) % points.length];
      final p3 = points[(i + 2) % points.length];
      final c1 = p1 + (p2 - p0) / 6;
      final c2 = p2 - (p3 - p1) / 6;
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path..close();
  }

  void _text(Canvas canvas, String text, Offset center, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
      // La pista es un dibujo: el texto crece con la pista, no con el tamaño de letra del sistema.
      textScaler: TextScaler.noScaling,
    )..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(TrackPainter old) =>
      old.geometry.scale != geometry.scale ||
      old.start != start ||
      old.laps != laps ||
      old.progress != progress ||
      old.surface != surface ||
      old.raceColor != raceColor ||
      old.palette != palette ||
      old.gateA != gateA ||
      old.gateB != gateB;
}
