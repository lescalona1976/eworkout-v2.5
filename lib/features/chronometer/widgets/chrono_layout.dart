import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../track/track_geometry.dart';

// El reparto del alto del cronómetro (maqueta del reloj, 13-Dic). Todo se ve sin desplazar, así que cuando falta lugar alguien cede:
// primero la pista, hasta [ChronoLayout.trackLeast]; después la tabla de lapsos, que se encoge entera; el reloj, el último.

/// Las piezas del cronómetro, de arriba abajo.
enum ChronoSlot { top, track, line, clock, table, strip }

class ChronoLayout extends MultiChildLayoutDelegate {
  ChronoLayout({required this.tableHeight});

  /// El alto de la tabla con todos sus lapsos, a su tamaño normal; 0 antes de arrancar. Se reserva completo desde la salida: la
  /// pista no cambia de tamaño con cada lapso.
  final double tableHeight;

  /// La pista toma a lo sumo esta parte del alto (eAuction, 13-Nov), y cede hasta [trackLeast].
  static const trackMost = 0.30;
  static const trackLeast = 0.20;

  /// Lo que la pista le cede a la tabla: hasta que sus cifras lleguen a este tamaño.
  static const tableWanted = 0.62;

  @override
  void performLayout(Size size) {
    final wide = BoxConstraints.tightFor(width: size.width);
    final top = layoutChild(ChronoSlot.top, wide).height;
    final line = layoutChild(ChronoSlot.line, wide).height;
    final strip = layoutChild(ChronoSlot.strip, wide).height;
    const gaps = AppSpace.xs + AppSpace.xs + AppSpace.s + AppSpace.xs;
    final free = math.max(0.0, size.height - top - line - strip - gaps);

    final ratio = trackDesignSize.width / trackDesignSize.height;
    final most = math.min(size.height * trackMost, size.width / ratio);
    final least = math.min(most, size.height * trackLeast);

    final tableGap = tableHeight > 0 ? AppSpace.xs : 0.0;
    // Con lapsos, el reloj crece con la letra del teléfono solo con lo que le sobra a la tabla: nunca se la achica.
    final clockNormal = (ChronoText.clock.fontSize! * ChronoText.clock.height!).ceilToDouble();
    final clockRoom = math.max(0.0, free - least);
    final clockMost = tableHeight == 0
        ? clockRoom
        : math.min(clockRoom, math.max(clockNormal, clockRoom - tableGap - tableHeight));
    final clock = layoutChild(
      ChronoSlot.clock,
      BoxConstraints(minWidth: size.width, maxWidth: size.width, maxHeight: clockMost),
    ).height;
    final track = (free - clock - tableGap - tableHeight * tableWanted).clamp(least, most);
    layoutChild(ChronoSlot.track, BoxConstraints.tight(Size(track * ratio, track)));
    final table = math.max(0.0, free - track - clock - tableGap);
    layoutChild(ChronoSlot.table, BoxConstraints(minWidth: size.width, maxWidth: size.width, maxHeight: table));

    var y = 0.0;
    positionChild(ChronoSlot.top, Offset.zero);
    y += top + AppSpace.xs;
    positionChild(ChronoSlot.track, Offset((size.width - track * ratio) / 2, y));
    y += track + AppSpace.xs;
    positionChild(ChronoSlot.line, Offset(0, y));
    y += line + AppSpace.s;
    // Antes de arrancar no hay tabla: el reloj va al centro de lo que queda.
    if (tableHeight == 0) y += table / 2;
    positionChild(ChronoSlot.clock, Offset(0, y));
    positionChild(ChronoSlot.table, Offset(0, y + clock + tableGap));
    positionChild(ChronoSlot.strip, Offset(0, size.height - strip));
  }

  @override
  bool shouldRelayout(ChronoLayout oldDelegate) => oldDelegate.tableHeight != tableHeight;
}
