import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../chronometer/track/horse_coat.dart';
import '../../chronometer/track/track_view.dart';
import '../../horses/horse_models.dart';
import '../../more/chronometer_preferences.dart';
import '../workout_labels.dart';
import '../workout_models.dart';

// La pestaña Trabajo (maqueta 2.1, cuadro 1): la línea de la salida, la pista con su ruta y el tiempo al centro, y los lapsos del
// último al primero, como la 2.3.1. La pista es la de eAuction 2.0 (`TrackView`), la misma del cronómetro.
class WorkoutWorkTab extends ConsumerWidget {
  const WorkoutWorkTab({super.key, required this.item});

  final WorkoutItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final prefs = ref.watch(chronometerPreferencesProvider);
    final route = trackRoute(item);
    // El caballo en su pelaje; sin caballo, el de la preferencia (la 2.3.1, `workout_carousel_page.dart:2851`).
    final coat = HorseCoat.fromCoat(item.horse == null ? prefs.unassignedHorseColor : coatOf(item.horse!.color));
    final raceColor = workoutColor(item.workout.customColor) ?? AppChronometerPalette.fromArgb(prefs.workoutColor);
    final laps = item.laps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(workoutSummary(l10n, item), style: AppText.small.copyWith(color: colors.ink)),
        const SizedBox(height: AppSpace.s),
        TrackView(
          start: route.start,
          laps: route.laps,
          coat: coat,
          surface: trackSurface(item.workout.surface),
          raceColor: raceColor,
          // El tiempo total al centro de la pista (maqueta 2.1), sobre su placa oscura (opción A de Luis, 8-Dic). La
          // placa cubre el tote board y el lago, y crece si el tiempo es más ancho.
          center: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: TrackColors.clockPlate,
                borderRadius: BorderRadius.circular(AppRadius.field),
              ),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.xs),
                  child: Text(item.totalMs == 0 ? '—' : formatLapTime(item.totalMs), style: ChronoText.workoutTotal),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.m),
        if (laps.isEmpty)
          Text(l10n.workoutNoLaps, style: AppText.small.copyWith(color: colors.muted))
        else
          WorkoutLapsTable(item: item, prefs: prefs),
      ],
    );
  }
}

// La tabla de lapsos: Lapso, Parcial, Total y mph, del último al primero (Luis, 8-Dic). Bajo 5 s, la velocidad sale «—» (N8).
// Las cifras toman los colores de la preferencia (la 2.3.1 los aplica en el carrusel); el negro por defecto sigue el tema.
class WorkoutLapsTable extends StatelessWidget {
  const WorkoutLapsTable({super.key, required this.item, required this.prefs});

  final WorkoutItem item;
  final ChronometerPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Color tone(int argb) =>
        argb == ChronometerPreferences.defaultInk ? colors.ink : AppChronometerPalette.fromArgb(argb);
    final laps = item.laps.reversed.toList();
    final actual = item.workout.actualDistanceFurlongs;
    String speed(WorkoutLap lap) {
      if (lap.timeMs < 5000) return '—';
      final mph = lapSpeedMph(lap.timeMs, actualFurlongs: actual, recordedLaps: item.laps.length);
      return mph.toStringAsFixed(1);
    }

    TableRow row(List<(String, Color)> cells, {bool head = false}) => TableRow(
      decoration: head
          ? null
          : BoxDecoration(
              border: Border(top: BorderSide(color: colors.line)),
            ),
      children: [
        for (final (text, color) in cells)
          Padding(
            // Filas bajas, con la misma letra: los 8 lapsos caben con la pista sin desplazar (Luis, 8-Dic).
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.xs),
            child: Text(text, style: (head ? ChronoText.tableHead : ChronoText.tableCell).copyWith(color: color)),
          ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.field),
        border: Border.all(color: colors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Table(
        children: [
          row(head: true, [
            (l10n.lapsHeaderLap, colors.muted),
            (l10n.lapsHeaderPartial, colors.muted),
            (l10n.lapsHeaderTotal, colors.muted),
            (l10n.lapsHeaderMph, colors.muted),
          ]),
          for (final lap in laps)
            row([
              ('${lap.lap}', tone(prefs.lapFontColor)),
              (formatLapTime(lap.timeMs), tone(prefs.partialFontColor)),
              (formatLapTime(lap.totalMs), tone(prefs.totalFontColor)),
              (speed(lap), tone(prefs.speedFontColor)),
            ]),
        ],
      ),
    );
  }
}
