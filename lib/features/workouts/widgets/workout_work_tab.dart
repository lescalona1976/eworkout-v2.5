import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/tokens.dart';
import '../../../design/track_tokens.dart';
import '../../../l10n/app_localizations.dart';
import '../../chronometer/chrono_format.dart';
import '../../chronometer/chronometer_controller.dart';
import '../../chronometer/track/horse_coat.dart';
import '../../chronometer/track/track_view.dart';
import '../../chronometer/widgets/fifths_text.dart';
import '../../chronometer/widgets/laps_table.dart';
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
                  // En los dos, como el reloj del cronómetro: centésimas con minutos y, debajo, quintos (Luis, 9-Dic).
                  child: item.totalMs == 0
                      ? const Text('—', style: ChronoText.workoutTotal)
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(clockText(item.totalMs), style: ChronoText.workoutTotal),
                            FifthsText(item.totalMs, style: ChronoText.workoutTotalFifths),
                          ],
                        ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: AppSpace.m),
        if (laps.isEmpty)
          Text(l10n.workoutNoLaps, style: AppText.small.copyWith(color: colors.muted))
        else
          // La tabla B, la misma del cronómetro (doc 01, 9-Dic). Las marcas de la raya, +⅛ y +¼ siguen la salida de la ruta
          // que se dibuja: con la distancia confirmada, la del último furlong antes de la raya.
          LapsTable(
            rows: lapRowsOf(route.start, [for (final lap in laps) lap.totalMs]),
            prefs: prefs,
            actualFurlongs: item.workout.actualDistanceFurlongs,
          ),
      ],
    );
  }
}
