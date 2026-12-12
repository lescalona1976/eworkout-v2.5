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
// esa distancia, cada cuánto trabaja, sus últimos 10 por lapso y sus mejores tiempos. El Guest ve solo lo de después de su fecha de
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
        AppStatRow(
          children: [
            AppStatTile(
              value: best == null ? l10n.horseStatNone : formatLapTime(best.ms),
              label: best == null
                  ? l10n.trendsBestOf(distance)
                  : l10n.trendsBestOfOn(distance, trendDay(context, best.work.date)),
              onTap: best == null ? null : () => openTrendWork(context, ref, best.work),
            ),
            AppStatTile(
              value: summary.averageMs == null ? l10n.horseStatNone : formatLapTime(summary.averageMs!),
              label: l10n.trendsAverageOf(distance),
            ),
            AppStatTile(
              value: summary.daysBetween == null ? l10n.horseStatNone : l10n.trendsDays(summary.daysBetween!),
              label: l10n.trendsBetween,
            ),
          ],
        ),
        if (summary.last.isEmpty) ...[
          const SizedBox(height: AppSpace.m),
          AppMessage(text: l10n.trendsNoneCounts(distance)),
        ] else ...[
          TrendTitle(l10n.trendsLastOf(summary.last.length, distance), note: l10n.trendsLapSeconds),
          _LastWorks(works: summary.last, best: best?.work),
        ],
      ],
      TrendTitle(l10n.trendsBestTimes, note: l10n.trendsAllDistances),
      TrendBestTimesCard(best: summary.bestTimes, withHorse: false),
      TrendIgnored(count: summary.ignored),
    ];
  }
}

// Los últimos trabajos de una distancia, uno por fila: el día, la superficie, el tiempo hasta la raya y sus lapsos.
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
            child: AppLapLegend(toWire: l10n.trendsLegendToWire, after: l10n.trendsAfter),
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
                          child: Row(
                            spacing: AppSpace.sm,
                            children: [
                              Flexible(
                                child: Text(
                                  [
                                    trendDay(context, work.date),
                                    if (work.item.workout.surface.isNotEmpty)
                                      surfaceName(l10n, work.item.workout.surface),
                                  ].join(' · '),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppText.small.copyWith(color: colors.muted),
                                ),
                              ),
                              if (works.length > 1 && identical(work, best))
                                DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: colors.tertiaryContainer,
                                    borderRadius: BorderRadius.circular(AppRadius.xs),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                                    child: Text(
                                      l10n.trendsBestTag,
                                      style: AppText.counter.copyWith(color: colors.tertiary),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(formatLapTime(work.wireMs!), style: AppText.barTitle.copyWith(color: colors.ink)),
                        Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
                      ],
                    ),
                    _bar(l10n, work, longest, decimals),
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
        (ms: lap.timeMs, label: (lap.timeMs / Duration.millisecondsPerSecond).toStringAsFixed(decimals)),
    ];
    return AppLapBar(
      laps: laps,
      wireLaps: work.distance.wireLaps!,
      fraction: work.totalMs / longest,
      semanticLabel: l10n.trendsLapsLabel(laps.map((lap) => lap.label).join(', ')),
    );
  }
}
