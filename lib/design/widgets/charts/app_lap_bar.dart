import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../tokens.dart';
import '../../track_tokens.dart';

// Los lapsos de un trabajo en una barra (la ficha del caballo, Tendencias, 12-Dic): cada bloque mide lo que duró y lleva su tiempo
// escrito. Hasta la raya, en dorado; después, en arena; entre los dos, la línea roja del poste de la raya. [fraction] es el largo
// frente al trabajo más largo de la lista, para que las filas se comparen. El lapso resaltado va en rojo. Ningún bloque baja del ancho en
// que su tiempo se lee: con lapsos muy cortos la barra crece lo que haga falta. Dibujo propio, sin librería, como los de eAuction 2.0.
class AppLapBar extends StatelessWidget {
  const AppLapBar({
    super.key,
    required this.laps,
    required this.wireLaps,
    required this.fraction,
    required this.semanticLabel,
  });

  /// La duración en milisegundos, el texto y si se resalta.
  final List<({int ms, String label, bool flagged})> laps;

  /// Cuántos son hasta la raya.
  final int wireLaps;
  final double fraction;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget block(int index, double width) {
      final (color, ink) = laps[index].flagged
          ? (colors.error, colors.onError)
          : index >= wireLaps
          ? (colors.secondaryContainer, colors.onSecondaryContainer)
          : (AppPalette.gold, AppPalette.onGold);
      return SizedBox(
        width: width,
        child: Container(
          height: AppSize.lapBar,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
          decoration: BoxDecoration(
            color: color,
            borderRadius: index == laps.length - 1
                ? const BorderRadius.horizontal(right: Radius.circular(AppRadius.xs))
                : null,
          ),
          // Se encoge antes de cortarse.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(laps[index].label, maxLines: 1, style: AppText.counter.copyWith(color: ink)),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widths = _widths(constraints.maxWidth);
          return SizedBox(
            height: AppSize.lapWireHeight,
            child: Row(
              spacing: AppSpace.xxs,
              children: [
                for (var i = 0; i < laps.length; i++) ...[
                  if (i == wireLaps)
                    Container(
                      width: AppSize.lapWire,
                      decoration: BoxDecoration(
                        color: TrackColors.poleWire,
                        borderRadius: BorderRadius.circular(AppRadius.xs),
                      ),
                    ),
                  block(i, widths[i]),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  // El ancho de cada bloque: lo que duró, con un mínimo. Los que no llegan al mínimo lo toman y el resto se reparte entre los demás. Si
  // ni los mínimos caben, se encogen todos por igual.
  List<double> _widths(double available) {
    if (laps.isEmpty) return const [];
    final wire = laps.length > wireLaps;
    final fixed = AppSpace.xxs * (laps.length - (wire ? 0 : 1)) + (wire ? AppSize.lapWire : 0);
    final minimum = [for (final lap in laps) lap.flagged ? AppSize.lapFlaggedMin : AppSize.lapMin];
    final least = minimum.fold(0.0, (total, width) => total + width);
    final room = math.max(0.0, available - fixed);
    if (least >= room) return [for (final width in minimum) width * room / least];
    final target = math.max(least, available * fraction.clamp(0.0, 1.0) - fixed);
    final widths = List<double?>.filled(laps.length, null);
    while (true) {
      var left = target;
      var ms = 0;
      for (var i = 0; i < laps.length; i++) {
        widths[i] == null ? ms += laps[i].ms : left -= widths[i]!;
      }
      final short = [
        for (var i = 0; i < laps.length; i++)
          if (widths[i] == null && (ms == 0 || left * laps[i].ms / ms < minimum[i])) i,
      ];
      if (short.isEmpty) {
        return [for (var i = 0; i < laps.length; i++) widths[i] ?? left * laps[i].ms / ms];
      }
      for (final i in short) {
        widths[i] = minimum[i];
      }
    }
  }
}

// La leyenda: qué es cada color.
class AppLapLegend extends StatelessWidget {
  const AppLapLegend({super.key, required this.toWire, required this.after, this.flagged});

  final String toWire;
  final String after;

  /// Qué es el lapso resaltado; null si no hay ninguno.
  final String? flagged;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget entry(Color color, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.sm,
      children: [
        Container(
          width: AppSize.legendMark,
          height: AppSize.legendMark,
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppRadius.xs)),
        ),
        Flexible(
          child: Text(label, style: AppText.small.copyWith(color: colors.muted)),
        ),
      ],
    );
    return Wrap(
      spacing: AppSpace.ml,
      runSpacing: AppSpace.xxs,
      children: [
        entry(AppPalette.gold, toWire),
        entry(colors.secondaryContainer, after),
        if (flagged != null) entry(colors.error, flagged!),
      ],
    );
  }
}
