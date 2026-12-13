import 'package:flutter/material.dart';

import '../tokens.dart';
import 'app_text_fit.dart';

// Una cifra con su nombre debajo: las de la portada de la ficha del caballo (entrega 3) y las de Tendencias (12-Dic). Van en una fila
// de la misma altura ([AppStatRow]). Con [onTap], se toca.
class AppStatTile extends StatelessWidget {
  const AppStatTile({super.key, required this.value, required this.label, this.onTap, this.labelScaler});

  final String value;
  final String label;
  final VoidCallback? onTap;
  // La letra de las etiquetas de toda la fila ([AppStatRow]).
  final TextScaler? labelScaler;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        side: BorderSide(color: colors.line),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.field),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: AppSpace.s),
          child: Column(
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value, maxLines: 1, style: AppText.barTitle.copyWith(color: colors.ink)),
              ),
              Text(
                label,
                // Con la letra grande del teléfono, los renglones que pida.
                maxLines: hasLargeText(context) ? null : 2,
                textScaler: labelScaler,
                overflow: hasLargeText(context) ? null : TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppText.counter.copyWith(color: colors.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// La fila de cifras: todas del mismo ancho y alto, aunque una etiqueta ocupe dos líneas, y con una sola letra: la palabra más larga
// cabe entera («Agendados» se partía en un teléfono angosto, hasta con la letra normal).
class AppStatRow extends StatelessWidget {
  const AppStatRow({super.key, required this.children});

  final List<AppStatTile> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final gaps = AppSpace.s * (children.length - 1);
      final scaler = fitTextScaler(
        context,
        texts: [for (final tile in children) ...wordsOf(tile.label)],
        style: AppText.counter,
        room: (constraints.maxWidth - gaps) / children.length - AppSpace.s - AppSpace.hair,
        min: AppSize.rowTextMinScale,
      );
      return IntrinsicHeight(
        child: Row(
          spacing: AppSpace.s,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final tile in children)
              Expanded(
                child: AppStatTile(value: tile.value, label: tile.label, onTap: tile.onTap, labelScaler: scaler),
              ),
          ],
        ),
      );
    },
  );
}
