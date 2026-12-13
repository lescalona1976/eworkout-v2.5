import 'package:flutter/material.dart';

import '../../tokens.dart';

// Una barra: su nombre y su cantidad.
typedef AppBarRow = ({String label, int count});

// Barras horizontales, una por fila: el nombre, la barra y la cantidad (Tendencias, 12-Dic). Es el dibujo propio de eAuction 2.0
// (`charts/app_bar_rows.dart`), sin toque: aquí solo informan. Un solo color, porque la fila ya dice qué es.
class AppBarRows extends StatelessWidget {
  const AppBarRows({super.key, required this.rows});

  final List<AppBarRow> rows;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final most = rows.fold(1, (most, row) => row.count > most ? row.count : most);
    return Column(
      spacing: AppSpace.s,
      children: [
        for (final row in rows)
          MergeSemantics(
            child: Row(
              children: [
                SizedBox(
                  width: AppSize.countBarLabel,
                  // El nombre y la cantidad tienen su columna: con la letra grande del teléfono se achican lo justo.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpace.xs),
                      child: Text(row.label, maxLines: 1, style: AppText.label.copyWith(color: colors.ink)),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: row.count / most,
                      child: Container(
                        height: AppSize.countBar,
                        constraints: const BoxConstraints(minWidth: AppSpace.xxs),
                        decoration: const BoxDecoration(
                          color: AppPalette.gold,
                          borderRadius: BorderRadius.horizontal(right: Radius.circular(AppRadius.xs)),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: AppSize.countBarValue,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text('${row.count}', maxLines: 1, style: AppText.label.copyWith(color: colors.ink)),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
