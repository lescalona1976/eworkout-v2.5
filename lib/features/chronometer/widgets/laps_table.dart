import 'package:flutter/material.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../design/widgets/app_text_fit.dart';
import '../../../l10n/app_localizations.dart';
import '../../more/chronometer_preferences.dart';
import '../../workouts/workout_models.dart';
import '../chronometer_controller.dart';
import '../track/track_model.dart';

// La tabla de lapsos B (doc 01, 9-Dic; maqueta del cronómetro, entrega 2): la misma en el cronómetro y en el carrusel.
// Lapso, Parcial, Total y mph, del más nuevo al más viejo; títulos chicos en mayúsculas y cifras a la derecha, para que los
// decimales queden en columna. La raya, +⅛ y +¼ llevan su etiqueta, como eAuction. Las cifras toman los cuatro colores de
// las preferencias, como la 2.3.1 (con el negro por defecto, la letra sigue el tema). Mientras corre, el lapso más nuevo
// se resalta. Bajo 5 s, la velocidad sale «—» (N8).
class LapsTable extends StatelessWidget {
  const LapsTable({
    super.key,
    required this.rows,
    required this.prefs,
    this.highlightNewest = false,
    this.actualFurlongs,
  });

  /// Los lapsos, del más nuevo al más viejo (`lapRowsOf`).
  final List<LapRow> rows;
  final ChronometerPreferences prefs;

  /// Resalta el lapso más nuevo: solo en el cronómetro, mientras corre.
  final bool highlightNewest;

  /// La distancia confirmada, que corrige la velocidad (`lapSpeedMph`).
  final int? actualFurlongs;

  /// Bajo este parcial la velocidad no se muestra (N8).
  static const minSpeedMs = 5000;

  // El reparto del ancho: el número del lapso, con su etiqueta, y las tres cifras.
  static const _lapFlex = 4;
  static const _figureFlex = 3;
  static const _totalFlex = _lapFlex + _figureFlex * 3;

  /// El alto de la tabla con [count] lapsos y la letra normal: el cronómetro le reserva su lugar desde que arranca, y así la pista
  /// no cambia de tamaño con cada lapso.
  static double heightOf(int count) {
    double line(TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: '0', style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final head = line(ChronoText.tableHead) + AppSpace.xs + AppSpace.xs;
    final row = line(ChronoText.tableCell) + AppSpace.xs + AppSpace.xs + AppSize.hairline;
    return head + row * count;
  }

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Color tone(int argb) =>
        argb == ChronometerPreferences.defaultInk ? colors.ink : AppChronometerPalette.fromArgb(argb);
    final head = ChronoText.tableHead.copyWith(color: colors.muted);
    final cell = ChronoText.tableCell;
    String speed(LapRow row) {
      if (row.splitMs < minSpeedMs) return '—';
      return lapSpeedMph(row.splitMs, actualFurlongs: actualFurlongs, recordedLaps: rows.length).toStringAsFixed(1);
    }

    Widget line(List<Widget> cells) => Row(
      children: [
        Expanded(flex: _lapFlex, child: cells.first),
        for (final child in cells.skip(1))
          Expanded(
            flex: _figureFlex,
            child: Align(alignment: Alignment.centerRight, child: child),
          ),
      ],
    );

    // Con la letra grande del teléfono, las cifras y los títulos crecen hasta donde cabe la más larga en su columna: ninguna se
    // parte. En el cronómetro el tamaño lo pone la pantalla (`ChronoText.tableMaxScale`).
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = (constraints.maxWidth - AppSpace.m - AppSpace.m) * _figureFlex / _totalFlex - AppSpace.s;
        final headScaler = fitTextScaler(
          context,
          texts: [
            for (final text in [l10n.lapsHeaderPartial, l10n.lapsHeaderTotal, l10n.lapsHeaderMph]) text.toUpperCase(),
          ],
          style: head,
          room: room,
        );
        final cellScaler = fitTextScaler(
          context,
          texts: [
            for (final row in rows) ...[formatLapTime(row.splitMs), formatLapTime(row.totalMs)],
          ],
          style: cell,
          room: room,
        );
        Text title(String text) => Text(text.toUpperCase(), style: head, textScaler: headScaler);
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: cellScaler),
          child: Container(
            decoration: BoxDecoration(color: colors.card, borderRadius: BorderRadius.circular(AppRadius.field)),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.xs),
                  child: line([
                    title(l10n.lapsHeaderLap),
                    title(l10n.lapsHeaderPartial),
                    title(l10n.lapsHeaderTotal),
                    title(l10n.lapsHeaderMph),
                  ]),
                ),
                for (final (index, row) in rows.indexed)
                  Container(
                    decoration: BoxDecoration(
                      color: highlightNewest && index == 0
                          ? colors.primaryContainer
                          : row.mark != null
                          ? colors.surfaceMid
                          : null,
                      border: Border(top: BorderSide(color: colors.line)),
                    ),
                    // Filas bajas: los 8 lapsos caben con la pista sin desplazar (Luis, 8-Dic).
                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.xs),
                    child: line([
                      Row(
                        children: [
                          Text('${row.number}', style: cell.copyWith(color: tone(prefs.lapFontColor))),
                          if (row.mark != null) ...[const SizedBox(width: AppSpace.xs), LapTag(mark: row.mark!)],
                        ],
                      ),
                      Text(formatLapTime(row.splitMs), style: cell.copyWith(color: tone(prefs.partialFontColor))),
                      Text(formatLapTime(row.totalMs), style: cell.copyWith(color: tone(prefs.totalFontColor))),
                      Text(speed(row), style: cell.copyWith(color: tone(prefs.speedFontColor))),
                    ]),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// La etiqueta de la raya (roja), +⅛ y +¼ (del color principal), junto al número del lapso. No pinta las cifras, así que
/// no choca con los colores de las preferencias.
class LapTag extends StatelessWidget {
  const LapTag({super.key, required this.mark});

  final TrackPoleLabel mark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final isWire = mark is TrackPoleWire;
    final text = switch (mark) {
      TrackPoleWire() => l10n.chronoTrackWire,
      TrackPoleAfterWire(:final eighths) => eighths == 1 ? '+⅛' : '+¼',
      TrackPoleToGo(:final furlongs) => '${furlongs}F',
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs, vertical: AppSpace.hair),
      decoration: BoxDecoration(
        color: isWire ? TrackColors.poleWire : colors.primary,
        borderRadius: BorderRadius.circular(AppRadius.xs),
      ),
      child: Text(text, style: ChronoText.tag.copyWith(color: isWire ? TrackColors.rail : colors.onPrimary)),
    );
  }
}
