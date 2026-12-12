import 'package:flutter/material.dart';

import '../../tokens.dart';
import '../../track_tokens.dart';

// Los lapsos de un trabajo en una barra (la ficha del caballo, Tendencias, 12-Dic): cada bloque mide lo que duró y lleva su tiempo
// escrito. Hasta la raya, en dorado; después, en arena; entre los dos, la línea roja del poste de la raya. [fraction] es el largo
// frente al trabajo más largo de la lista, para que las filas se comparen. Dibujo propio, sin librería, como los de eAuction 2.0.
class AppLapBar extends StatelessWidget {
  const AppLapBar({
    super.key,
    required this.laps,
    required this.wireLaps,
    required this.fraction,
    required this.semanticLabel,
  });

  /// La duración en milisegundos y el texto de cada lapso.
  final List<({int ms, String label})> laps;

  /// Cuántos son hasta la raya.
  final int wireLaps;
  final double fraction;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Widget block(int index) {
      final after = index >= wireLaps;
      return Expanded(
        flex: laps[index].ms,
        child: Container(
          height: AppSize.lapBar,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xxs),
          decoration: BoxDecoration(
            color: after ? colors.secondaryContainer : AppPalette.gold,
            borderRadius: index == laps.length - 1
                ? const BorderRadius.horizontal(right: Radius.circular(AppRadius.xs))
                : null,
          ),
          // Se encoge antes de cortarse.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              laps[index].label,
              maxLines: 1,
              style: AppText.counter.copyWith(color: after ? colors.onSecondaryContainer : AppPalette.onGold),
            ),
          ),
        ),
      );
    }

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: fraction.clamp(0.0, 1.0),
        child: SizedBox(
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
                block(i),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// La leyenda: qué es cada color.
class AppLapLegend extends StatelessWidget {
  const AppLapLegend({super.key, required this.toWire, required this.after});

  final String toWire;
  final String after;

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
      children: [entry(AppPalette.gold, toWire), entry(colors.secondaryContainer, after)],
    );
  }
}
