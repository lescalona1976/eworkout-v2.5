// El modelo de la pista del cronómetro, copiado de eAuction 2.0 (su fase 1, 13-Nov), con el tope y la salida de la 2.3.1
// (doc 01, 9-Dic). Es Dart puro, sin dibujo ni Flutter, para probarlo sin pantalla.
//
// La pista es una milla: 8 postes, uno por furlong, en sentido antihorario (como en EE. UU.). Los postes van numerados
// como en la 1.0 (`clockpainter.dart`): P1 y P2 en la recta de arriba, P3 y P4 en la curva izquierda, P5 y P6 en la recta
// de abajo y P7 y P8 en la curva derecha. La raya es P6. Hay dos chutes con sus gates: Gate A arriba a la derecha y
// Gate B abajo a la izquierda.
//
// Cada salida tiene su secuencia de postes. Un lapso es pasar al poste siguiente de la secuencia, y la raya es el poste
// que queda a «lapsos hasta la raya» de la salida. Desde Gate B la raya cae en P2, como en la 1.0
// (`clockpainter.dart:288-336`): no hace falta ninguna rama especial para los gates.

/// Los postes, en el orden en que los recorre el caballo.
enum TrackPole { p1, p2, p3, p4, p5, p6, p7, p8 }

/// Lapsos máximos después de la raya, sin pasar de [lapsMaximum]. Es la regla de la 2.3.1 (`canAddLap`,
/// `chronometer_provider.dart:282-287`: `startIn + lapsos < 8`): desde 5F, 8; desde la raya, 3. eAuction usa 4.
const lapsAfterWire = 3;

/// Tope de lapsos de un trabajo: la milla completa.
const lapsMaximum = 8;

/// La salida del caballo. El orden es el del ciclo al tocar la pista, el mismo de la 1.0: raya, Gate B, Gate A y de 6F a
/// 1F, y de vuelta a la raya.
enum TrackStart {
  wire('02 Furlongs Plus', 0),
  gateB('Gate B', 6),
  gateA('Gate A', 6),
  f6('06 Furlongs', 6),
  f5('05 Furlongs', 5),
  f4('04 Furlongs', 4),
  f3('03 Furlongs', 3),
  f2('02 Furlongs', 2),
  f1('01 Furlongs', 1);

  const TrackStart(this.distance, this.wireLaps);

  /// El texto que guarda `workout.distance`, el mismo de la 1.0. La 1.0 abre los workouts de la 2.0 con él.
  final String distance;

  /// Lapsos de la salida a la raya.
  final int wireLaps;

  /// Tope de lapsos: hasta la raya y 3 más, sin pasar de 8 (la 2.3.1). El API 2.0 no lo revisa.
  int get lapsMax => (wireLaps + lapsAfterWire).clamp(0, lapsMaximum);

  /// La salida al abrir el cronómetro: 5F, como la 2.3.1 (`startIn = 0`).
  static const initial = f5;

  /// Los furlongs que pide la salida, para confirmar la distancia si se tomaron menos lapsos. Son los de la 2.3.1
  /// (`getStartIn`, `app_utilities.dart:953-967`): desde la raya y desde los gates, 2.
  int get expectedFurlongs => switch (this) {
    wire || gateA || gateB => 2,
    _ => wireLaps,
  };

  bool get isGate => this == gateA || this == gateB;

  /// La salida siguiente al tocar la pista.
  TrackStart get next => values[(index + 1) % values.length];

  /// La salida de un workout guardado. Lo que no se reconoce cuenta como la raya, igual que el API (`wireLaps`): las
  /// distancias raras de la 1.0 son pruebas de 2025.
  static TrackStart fromDistance(String? distance) =>
      values.firstWhere((start) => start.distance == distance, orElse: () => wire);

  /// Los postes por los que pasa el caballo, después de salir: el primero es el de la primera vuelta. Son [lapsMaximum]
  /// postes, aunque el tope de la salida sea menor.
  List<TrackPole> get poles {
    // El primer poste después de la salida. Desde un furlong, la salida misma es un poste: el que queda a N postes de la
    // raya (P6) hacia atrás.
    final first = switch (this) {
      wire => TrackPole.p7,
      gateA => TrackPole.p1,
      gateB => TrackPole.p5,
      _ => TrackPole.values[(TrackPole.p6.index - wireLaps + 1) % TrackPole.values.length],
    };
    return [
      for (var lap = 0; lap < lapsMaximum; lap++) TrackPole.values[(first.index + lap) % TrackPole.values.length],
    ];
  }

  /// El poste de la salida, o null si sale de un gate.
  TrackPole? get startPole => switch (this) {
    wire => TrackPole.p6,
    gateA || gateB => null,
    _ => TrackPole.values[(TrackPole.p6.index - wireLaps) % TrackPole.values.length],
  };

  /// El poste de la raya para esta salida: P6, salvo desde Gate B, que es P2.
  TrackPole get wirePole => wireLaps == 0 ? TrackPole.p6 : poles[wireLaps - 1];

  /// Lo que dice cada poste: los furlongs que faltan para la raya, la raya, y pasada la raya +⅛ y +¼. Los postes sin
  /// etiqueta no salen.
  Map<TrackPole, TrackPoleLabel> get labels {
    final result = <TrackPole, TrackPoleLabel>{};
    final pole = startPole;
    if (pole != null) result[pole] = wireLaps == 0 ? const TrackPoleLabel.wire() : TrackPoleLabel.toGo(wireLaps);
    final route = poles;
    for (var lap = 1; lap <= route.length; lap++) {
      final toGo = wireLaps - lap;
      final label = switch (toGo) {
        > 0 => TrackPoleLabel.toGo(toGo),
        0 => const TrackPoleLabel.wire(),
        -1 => const TrackPoleLabel.afterWire(1),
        -2 => const TrackPoleLabel.afterWire(2),
        _ => null,
      };
      // Una milla completa vuelve al poste de la salida: manda la etiqueta de la salida.
      if (label != null) result.putIfAbsent(route[lap - 1], () => label);
    }
    return result;
  }
}

/// La etiqueta de un poste.
sealed class TrackPoleLabel {
  const TrackPoleLabel();
  const factory TrackPoleLabel.toGo(int furlongs) = TrackPoleToGo;
  const factory TrackPoleLabel.wire() = TrackPoleWire;
  const factory TrackPoleLabel.afterWire(int eighths) = TrackPoleAfterWire;
}

/// Faltan [furlongs] para la raya («5F»).
final class TrackPoleToGo extends TrackPoleLabel {
  const TrackPoleToGo(this.furlongs);
  final int furlongs;
  @override
  bool operator ==(Object other) => other is TrackPoleToGo && other.furlongs == furlongs;
  @override
  int get hashCode => furlongs.hashCode;
  @override
  String toString() => '${furlongs}F';
}

/// La raya.
final class TrackPoleWire extends TrackPoleLabel {
  const TrackPoleWire();
  @override
  bool operator ==(Object other) => other is TrackPoleWire;
  @override
  int get hashCode => 0;
  @override
  String toString() => 'wire';
}

/// Pasada la raya: +⅛ ([eighths] = 1) o +¼ ([eighths] = 2).
final class TrackPoleAfterWire extends TrackPoleLabel {
  const TrackPoleAfterWire(this.eighths);
  final int eighths;
  @override
  bool operator ==(Object other) => other is TrackPoleAfterWire && other.eighths == eighths;
  @override
  int get hashCode => 10 + eighths;
  @override
  String toString() => eighths == 1 ? '+⅛' : '+¼';
}
