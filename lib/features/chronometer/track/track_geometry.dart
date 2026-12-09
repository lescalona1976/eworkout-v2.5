import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'track_model.dart';

// La geometría de la pista (fase 1, 13-Nov): el trazado de la maqueta aprobada (`maqueta_cronometro_20261112.html`,
// `symbol#track`), en una caja de diseño de 320 × 196 que se escala al tamaño real. Sin números mágicos por poste: cada
// poste es una distancia sobre el `Path` del estadio, y `PathMetric` da los tramos, la posición y el ángulo.
//
// El estadio va por el centro de la banda: la recta de arriba en y = 35, la de abajo en y = 155, y dos semicírculos de
// radio 60 con centro en (95, 95) y (225, 95). Se recorre en sentido antihorario en la pantalla: de derecha a izquierda
// por arriba, hacia abajo por la izquierda, de izquierda a derecha por abajo y hacia arriba por la derecha. Arranca arriba
// a la derecha, en (225, 35), donde entra el chute de Gate A.

/// El tamaño de la caja de diseño.
const trackDesignSize = Size(320, 196);

class TrackGeometry {
  /// La geometría para un lienzo de [size], centrada y sin deformar.
  TrackGeometry(Size size)
    : scale = math.min(size.width / trackDesignSize.width, size.height / trackDesignSize.height),
      _origin = Offset(
        (size.width - trackDesignSize.width * _fit(size)) / 2,
        (size.height - trackDesignSize.height * _fit(size)) / 2,
      ) {
    loop = loopAt(0);
    _loopMetric = loop.computeMetrics().single;
    chuteA = _toCanvas(
      Path()
        ..moveTo(_chuteAEnd, _top)
        ..lineTo(_rightCenterX, _top),
    );
    chuteB = _toCanvas(
      Path()
        ..moveTo(_chuteBEnd, _bottom)
        ..lineTo(_leftCenterX, _bottom),
    );
    _chuteAMetric = chuteA.computeMetrics().single;
    _chuteBMetric = chuteB.computeMetrics().single;
  }

  static double _fit(Size size) => math.min(size.width / trackDesignSize.width, size.height / trackDesignSize.height);

  // La caja de diseño.
  static const _leftCenterX = 95.0;
  static const _rightCenterX = 225.0;
  static const _centerY = 95.0;
  static const _centerRadius = 60.0;
  static const _top = _centerY - _centerRadius;
  static const _bottom = _centerY + _centerRadius;
  static const _chuteAEnd = 310.0;
  static const _chuteBEnd = 10.0;
  static const _straight = _rightCenterX - _leftCenterX;
  static const _halfTurn = math.pi * _centerRadius;

  /// Ancho de la banda de la superficie, en unidades de diseño.
  static const bandWidth = 24.0;

  /// Distancia del centro de la banda a la baranda interior, donde van los postes.
  static const railInset = 13.5;

  /// Dónde cae cada poste sobre el estadio, en unidades de diseño desde el comienzo del trazado. Son los de la maqueta y
  /// la 1.0: dos por recta (x = 190 y 130) y dos por curva (a 45° de cada extremo).
  static const Map<TrackPole, double> poleDesignOffsets = {
    TrackPole.p1: _rightCenterX - 190,
    TrackPole.p2: _rightCenterX - 130,
    TrackPole.p3: _straight + _halfTurn / 4,
    TrackPole.p4: _straight + _halfTurn * 3 / 4,
    TrackPole.p5: _straight + _halfTurn + (130 - _leftCenterX),
    TrackPole.p6: _straight + _halfTurn + (190 - _leftCenterX),
    TrackPole.p7: 2 * _straight + _halfTurn + _halfTurn / 4,
    TrackPole.p8: 2 * _straight + _halfTurn + _halfTurn * 3 / 4,
  };

  /// El factor de escala sobre la caja de diseño.
  final double scale;
  final Offset _origin;

  /// El estadio, por el centro de la banda.
  late final Path loop;

  /// El chute de Gate A (arriba a la derecha) y el de Gate B (abajo a la izquierda), en el sentido de la carrera.
  late final Path chuteA;
  late final Path chuteB;

  late final PathMetric _loopMetric;
  late final PathMetric _chuteAMetric;
  late final PathMetric _chuteBMetric;

  /// El largo del estadio, en el lienzo.
  double get loopLength => _loopMetric.length;

  /// Un punto de la caja de diseño, en el lienzo.
  Offset toCanvas(Offset design) => _origin + design * scale;

  /// Un estadio paralelo al trazado, [inset] unidades de diseño más adentro (o más afuera, si es negativo): las capas
  /// del dibujo.
  Path loopAt(double inset) => _toCanvas(_designLoop(_centerRadius - inset));

  /// La distancia de un poste sobre el estadio, en el lienzo. `PathMetric` mide los arcos con una aproximación (un 0,1 %
  /// menos que la cuenta exacta): se lleva cada distancia a su medida, para que postes, ruta y caballo coincidan.
  double poleOffset(TrackPole pole) => poleDesignOffsets[pole]! * loopLength / _designLoopLength;

  static const _designLoopLength = 2 * _straight + 2 * _halfTurn;

  /// Dónde se dibuja un poste: sobre la baranda interior.
  Offset polePosition(TrackPole pole) => _insideOf(poleOffset(pole), railInset);

  /// Dónde va la etiqueta de un poste: dentro del infield, frente a él.
  Offset labelPosition(TrackPole pole, {double inset = 30}) => _insideOf(poleOffset(pole), inset);

  /// La ruta de [laps] lapsos desde [start], más [progress] (0 a 1) del lapso siguiente: el trazo que se pinta.
  Path route(TrackStart start, int laps, {double progress = 0}) {
    final path = Path();
    var remaining = routeLength(start, laps, progress: progress);
    final chute = _chuteMetric(start);
    if (chute != null && remaining > 0) {
      final take = math.min(remaining, chute.length);
      path.addPath(chute.extractPath(0, take), Offset.zero);
      remaining -= take;
    }
    var from = _loopStart(start);
    while (remaining > 0.0001) {
      final take = math.min(remaining, loopLength - from);
      path.addPath(_loopMetric.extractPath(from, from + take), Offset.zero);
      remaining -= take;
      from = 0;
    }
    return path;
  }

  /// Dónde está el caballo y hacia dónde va: tras [laps] lapsos desde [start], más [progress] (0 a 1) del lapso
  /// siguiente. El ángulo es el del avance en la pantalla, en radianes (0 es hacia la derecha; positivo, hacia abajo).
  ({Offset position, double angle}) horse(TrackStart start, int laps, {double progress = 0}) {
    var along = routeLength(start, laps, progress: progress);
    final chute = _chuteMetric(start);
    if (chute != null) {
      if (along < chute.length) return _pose(chute.getTangentForOffset(along)!);
      along -= chute.length;
    }
    return _pose(_loopMetric.getTangentForOffset((_loopStart(start) + along) % loopLength)!);
  }

  /// El largo de la ruta: hasta el poste de [laps] lapsos, más [progress] del tramo al siguiente.
  double routeLength(TrackStart start, int laps, {double progress = 0}) {
    final lapsDone = laps.clamp(0, lapsMaximum);
    final done = _distanceAt(start, lapsDone);
    if (lapsDone >= lapsMaximum || progress <= 0) return done;
    return done + (_distanceAt(start, lapsDone + 1) - done) * progress.clamp(0.0, 1.0);
  }

  // La distancia recorrida al llegar al poste del lapso [lap], con el chute incluido.
  double _distanceAt(TrackStart start, int lap) {
    if (lap == 0) return 0;
    final chuteLength = _chuteMetric(start)?.length ?? 0;
    var along = poleOffset(start.poles[lap - 1]) - _loopStart(start);
    if (along <= 0) along += loopLength;
    return chuteLength + along;
  }

  PathMetric? _chuteMetric(TrackStart start) => switch (start) {
    TrackStart.gateA => _chuteAMetric,
    TrackStart.gateB => _chuteBMetric,
    _ => null,
  };

  // Dónde arranca, sobre el estadio, la parte de la ruta que va por él: el poste de la salida, o la boca del chute.
  double _loopStart(TrackStart start) => switch (start) {
    TrackStart.gateA => 0,
    TrackStart.gateB => (_straight + _halfTurn) * loopLength / _designLoopLength,
    _ => poleOffset(start.startPole!),
  };

  Offset _insideOf(double offset, double inset) {
    final tangent = _loopMetric.getTangentForOffset(offset)!;
    return tangent.position + _inward(tangent.vector) * inset * scale;
  }

  static ({Offset position, double angle}) _pose(Tangent tangent) =>
      (position: tangent.position, angle: math.atan2(tangent.vector.dy, tangent.vector.dx));

  Path _toCanvas(Path design) => design.transform(
    Float64List.fromList([scale, 0, 0, 0, 0, scale, 0, 0, 0, 0, 1, 0, _origin.dx, _origin.dy, 0, 1]),
  );

  // El estadio de la caja de diseño, a [radius] del centro de cada curva, desde arriba a la derecha.
  static Path _designLoop(double radius) {
    final top = _centerY - radius;
    final bottom = _centerY + radius;
    return Path()
      ..moveTo(_rightCenterX, top)
      ..lineTo(_leftCenterX, top)
      ..arcToPoint(Offset(_leftCenterX, bottom), radius: Radius.circular(radius), clockwise: false)
      ..lineTo(_rightCenterX, bottom)
      ..arcToPoint(Offset(_rightCenterX, top), radius: Radius.circular(radius), clockwise: false)
      ..close();
  }

  // Hacia el centro de la pista, perpendicular al avance. En la pantalla (y hacia abajo), recorriendo en sentido
  // antihorario, el centro queda a la izquierda del avance: arriba, yendo a la izquierda, el centro está abajo.
  static Offset _inward(Offset vector) {
    final length = vector.distance;
    if (length == 0) return Offset.zero;
    return Offset(vector.dy, -vector.dx) / length;
  }
}
