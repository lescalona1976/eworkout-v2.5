import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_stat_tile.dart';
import '../../design/widgets/charts/app_bar_rows.dart';
import '../../l10n/app_localizations.dart';
import '../help/help_models.dart';
import '../help/help_viewer.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import 'trends_model.dart';
import 'trends_providers.dart';
import 'trends_widgets.dart';

// La pestaña Tendencias (360_TENDENCIAS_20261212; maqueta, cuadros 1 a 4): el resumen, el periodo, los mejores tiempos, el mejor por
// distancia y cuántos trabajos hay por superficie y por distancia. Todo se calcula en el teléfono: sin red se ve igual. Tocar un tiempo
// abre su trabajo; las barras solo informan (Luis, 12-Dic). De la 2.3.1 se retiró «Caballos por tipo de acceso».
class TrendsScreen extends ConsumerWidget {
  const TrendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(trendWorksProvider);
    final summary = ref.watch(trendSummaryProvider).value;
    return Scaffold(
      backgroundColor: context.colors.screen,
      drawer: const AppMenuDrawer(current: AppMenuDestination.trends),
      appBar: AppMenuBar(
        title: l10n.navTrends,
        menuLabel: l10n.menuOpen,
        helpLabel: l10n.help,
        onHelp: () => openHelp(context, HelpTopic.trends),
      ),
      body: !all.hasValue || summary == null
          ? const Center(child: AppSpinner())
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(AppSpace.l, 0, AppSpace.l, AppSpace.xl),
                  children: all.value!.isEmpty
                      ? [
                          TrendEmpty(
                            title: l10n.trendsNewTitle,
                            body: l10n.trendsNewBody,
                            action: AppButton(
                              label: l10n.trendsChronometer,
                              icon: Icons.timer_outlined,
                              expand: false,
                              onPressed: () => context.go(AppRoutes.home),
                            ),
                          ),
                        ]
                      : [
                          TrendTitle(l10n.trendsSummary),
                          const _Totals(),
                          const SizedBox(height: AppSpace.m),
                          const TrendPeriodBar(),
                          if (summary.works.isEmpty) const TrendEmptyPeriod() else ..._sections(context, summary),
                        ],
                ),
              ),
            ),
    );
  }

  List<Widget> _sections(BuildContext context, TrendSummary summary) {
    final l10n = AppLocalizations.of(context);
    return [
      TrendTitle(l10n.trendsBestTimes, note: l10n.trendsWorkoutCount(summary.works.length)),
      TrendBestTimesCard(best: summary.best, withHorse: true),
      TrendIgnored(count: summary.ignored),
      // Un gráfico sin datos no se dibuja.
      if (summary.byDistance.isNotEmpty) ...[
        TrendTitle(l10n.trendsByDistance, note: l10n.trendsToWire),
        _ByDistance(best: summary.byDistance),
      ],
      TrendTitle(l10n.trendsSurfaces),
      TrendCard(
        padding: const EdgeInsets.all(AppSpace.m),
        child: AppBarRows(
          rows: [for (final entry in summary.surfaces) (label: surfaceName(l10n, entry.value), count: entry.count)],
        ),
      ),
      TrendTitle(l10n.trendsDistances),
      TrendCard(
        padding: const EdgeInsets.all(AppSpace.m),
        child: AppBarRows(
          rows: [
            for (final entry in summary.distances) (label: trendDistanceName(l10n, entry.distance), count: entry.count),
          ],
        ),
      ),
    ];
  }
}

class _Totals extends ConsumerWidget {
  const _Totals();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final totals = ref.watch(trendTotalsProvider);
    return AppStatRow(
      children: [
        AppStatTile(value: '${totals.horses}', label: l10n.trendsHorses),
        AppStatTile(value: '${totals.works}', label: l10n.trendsWorkouts),
        AppStatTile(value: '${totals.scheduled}', label: l10n.trendsScheduled),
        AppStatTile(value: '${totals.active}', label: l10n.trendsActive),
      ],
    );
  }
}

// El mejor de cada distancia, hasta la raya.
class _ByDistance extends ConsumerWidget {
  const _ByDistance({required this.best});

  final List<TrendBest> best;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return TrendCard(
      child: Column(
        children: [
          for (final (index, entry) in best.indexed) ...[
            if (index > 0) Divider(height: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
            InkWell(
              onTap: () => openTrendWork(context, ref, entry.work),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
                child: Row(
                  children: [
                    SizedBox(
                      width: AppSize.trendDistance,
                      child: Text(entry.work.distance.label, style: AppText.barTitle.copyWith(color: colors.primary)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            trendHorseName(l10n, entry.work),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.label.copyWith(color: colors.ink),
                          ),
                          Text(trendDay(context, entry.work.date), style: AppText.small.copyWith(color: colors.muted)),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpace.s),
                    Text(formatLapTime(entry.ms), style: AppText.barTitle.copyWith(color: colors.ink)),
                    const SizedBox(width: AppSpace.xs),
                    Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.muted),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
