import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_message.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_stat_tile.dart';
import '../../design/widgets/charts/app_lap_bar.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/chrono_request.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import 'trends_model.dart';
import 'trends_providers.dart';
import 'trends_widgets.dart';

// La pestaña Tendencias de la ficha del caballo (maqueta del 12-Dic, cuadros 5 y 6): el periodo, la distancia, el mejor y el promedio de
// esa distancia, cada cuánto trabaja, sus últimos 10 por lapso y sus mejores tiempos. Los que no cuentan salen en la lista con su razón
// (maqueta `maqueta_tendencias_entrega2_20261212.html`, aprobada por Luis el 12-Dic). El Guest ve solo lo de después de su fecha de
// acceso, y lo dice. La distancia elegida vive mientras la ficha está abierta.
class HorseTrendsTab extends ConsumerStatefulWidget {
  const HorseTrendsTab({super.key, required this.item});

  final HorseItem item;

  @override
  ConsumerState<HorseTrendsTab> createState() => _HorseTrendsTabState();
}

class _HorseTrendsTabState extends ConsumerState<HorseTrendsTab> {
  String? _distance;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final all = ref.watch(horseTrendWorksProvider(item.id)).value;
    if (all == null) return const Center(child: AppSpinner());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (item.level.limitedHistory && item.firstAccessAt != null) ...[
          AppMessage(text: l10n.horseGuestNotice(shortDate(context, item.firstAccessAt!))),
          const SizedBox(height: AppSpace.m),
        ],
        if (all.isEmpty)
          TrendEmpty(
            title: l10n.trendsHorseNewTitle,
            body: l10n.trendsHorseNewBody,
            action: item.level.canTrain
                ? AppButton(
                    label: l10n.trendsChronometer,
                    icon: Icons.timer_outlined,
                    expand: false,
                    onPressed: () => openChronometer(context, ref, ChronoRequest(horses: [item.id])),
                  )
                : null,
          )
        else ...[
          const TrendPeriodBar(),
          ..._period(l10n, worksIn(all, ref.watch(trendPeriodProvider), DateTime.now())),
        ],
      ],
    );
  }

  List<Widget> _period(AppLocalizations l10n, List<TrendWork> works) {
    if (works.isEmpty) return const [TrendEmptyPeriod()];
    final summary = HorseTrendSummary(works, chosen: _distance);
    final distance = summary.distance;
    final best = summary.best;
    return [
      if (distance != null) ...[
        const SizedBox(height: AppSpace.m),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final entry in summary.distances)
              AppChoiceChip(
                label: l10n.trendsDistanceChip(entry.label, entry.count),
                selected: entry.label == distance,
                onTap: () => setState(() => _distance = entry.label),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        if (best == null)
          TrendNotice(distance: distance, works: summary.ofDistance)
        else
          AppStatRow(
            children: [
              AppStatTile(
                value: formatLapTime(best.ms),
                label: l10n.trendsBestOfOn(distance, trendDay(context, best.work.date)),
                onTap: () => openTrendWork(context, ref, best.work),
              ),
              AppStatTile(value: formatLapTime(summary.averageMs!), label: l10n.trendsAverageOf(distance)),
              AppStatTile(
                value: summary.daysBetween == null ? l10n.horseStatNone : l10n.trendsDays(summary.daysBetween!),
                label: l10n.trendsBetween,
              ),
            ],
          ),
        TrendTitle(l10n.trendsLastOf(summary.last.length, distance), note: l10n.trendsLapSeconds),
        _LastWorks(works: summary.last, best: best?.work),
      ],
      // Si ninguno cuenta, serían seis rayas. El aviso de arriba ya lo explica; sin distancia que mirar, lo dice la línea.
      if (!summary.noneCounts) ...[
        TrendTitle(l10n.trendsBestTimes, note: l10n.trendsAllDistances),
        TrendBestTimesCard(best: summary.bestTimes, withHorse: false),
      ],
      if (!summary.noneCounts || distance == null) TrendIgnored(count: summary.ignored),
    ];
  }
}

// Los últimos trabajos de una distancia, uno por fila: el día, la superficie, el tiempo hasta la raya y sus lapsos. El que no da mejor
// tiempo lleva su marca y su razón, y el lapso culpable resaltado.
class _LastWorks extends ConsumerWidget {
  const _LastWorks({required this.works, required this.best});

  // Con más lapsos no caben los dos decimales con letra legible; el trabajo abierto muestra los dos.
  static const _lapsWithHundredths = 4;

  final List<TrendWork> works;
  final TrendWork? best;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final longest = works.map((work) => work.totalMs).reduce(math.max);
    final decimals = works.any((work) => work.laps.length > _lapsWithHundredths) ? 1 : 2;
    return TrendCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.m, AppSpace.s, AppSpace.m, 0),
            child: AppLapLegend(
              toWire: l10n.trendsLegendToWire,
              after: l10n.trendsAfter,
              flagged: works.any((work) => work.lowLaps.isNotEmpty) ? l10n.trendsLegendLow : null,
            ),
          ),
          for (final (index, work) in works.indexed) ...[
            if (index > 0) Divider(height: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
            InkWell(
              onTap: () => openTrendWork(context, ref, work),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpace.xxs,
                  children: [
                    Row(
                      spacing: AppSpace.sm,
                      children: [
                        // El día y la marca toman lo que sobra: los tiempos quedan en columna.
                        Expanded(
                          child: Wrap(
                            spacing: AppSpace.sm,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                [
                                  trendDay(context, work.date),
                                  if (work.item.workout.surface.isNotEmpty)
                                    surfaceName(l10n, work.item.workout.surface),
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.small.copyWith(color: colors.muted),
                              ),
                              if (works.length > 1 && identical(work, best))
                                _Tag(l10n.trendsBestTag, color: colors.tertiary, background: colors.tertiaryContainer),
                              if (work.issue == TrendIssue.notReached)
                                _Tag(
                                  l10n.trendsTagShort,
                                  color: colors.onSecondaryContainer,
                                  background: colors.secondaryContainer,
                                )
                              else if (work.issue != null)
                                _Tag(l10n.trendsTagIgnored, color: colors.error, background: colors.errorContainer),
                            ],
                          ),
                        ),
                        Text(
                          work.shownWireMs == null ? l10n.horseStatNone : formatLapTime(work.shownWireMs!),
                          style: work.issue == null
                              ? AppText.barTitle.copyWith(color: colors.ink)
                              : AppText.body.copyWith(color: colors.muted),
                        ),
                        Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
                      ],
                    ),
                    _bar(l10n, work, longest, decimals),
                    if (trendReason(l10n, work) case final reason?)
                      Text(reason, style: AppText.small.copyWith(color: colors.ink)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bar(AppLocalizations l10n, TrendWork work, int longest, int decimals) {
    final laps = [
      for (final lap in work.laps)
        if (lap.timeMs < trendMinLapMs)
          (ms: lap.timeMs, label: lowLapTime(lap.timeMs), flagged: true)
        else
          (
            ms: lap.timeMs,
            label: (lap.timeMs / Duration.millisecondsPerSecond).toStringAsFixed(decimals),
            flagged: false,
          ),
    ];
    return AppLapBar(
      laps: laps,
      wireLaps: work.distance.wireLaps!,
      fraction: longest == 0 ? 0 : work.totalMs / longest,
      semanticLabel: l10n.trendsLapsLabel(laps.map((lap) => lap.label).join(', ')),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag(this.label, {required this.color, required this.background});

  final String label;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(AppRadius.xs)),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
      child: Text(label, style: AppText.counter.copyWith(color: color)),
    ),
  );
}
