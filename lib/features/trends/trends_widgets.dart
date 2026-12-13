import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_text_fit.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_sheet.dart';
import '../../l10n/app_localizations.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';
import 'trends_model.dart';
import 'trends_providers.dart';

// Las piezas que comparten la pestaña Tendencias y la de la ficha del caballo (maqueta `maqueta_tendencias_entrega1_20261212.html`,
// aprobada por Luis el 12-Dic).

// «2 dic»; con el año si no es el de hoy.
String trendDay(BuildContext context, DateTime? date) {
  if (date == null) return '';
  final locale = Localizations.localeOf(context).toString();
  return (date.year == DateTime.now().year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(date);
}

String trendDistanceName(AppLocalizations l10n, TrendDistance distance) {
  if (distance.atWire) return l10n.chronoStartAtWire;
  return distance.known ? distance.label : l10n.trendsUnknown;
}

// Tocar un tiempo abre su trabajo en el carrusel, filtrado por su caballo, como la bandeja y la ficha. Sin caballo se quita el filtro
// que hubiera: si lo escondiera, se abriría otro trabajo.
void openTrendWork(BuildContext context, WidgetRef ref, TrendWork work) {
  final idHorse = work.idHorse;
  if (idHorse == null) ref.read(workoutFilterProvider.notifier).clear();
  context.push(AppRoutes.workoutsOf(idHorse: idHorse, id: work.item.id));
}

class TrendPeriodBar extends ConsumerWidget {
  const TrendPeriodBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppSegmented<TrendPeriod>(
      options: [
        (TrendPeriod.days7, null, l10n.trendsPeriod7),
        (TrendPeriod.days30, null, l10n.trendsPeriod30),
        (TrendPeriod.days90, null, l10n.trendsPeriod90),
        (TrendPeriod.year, null, l10n.trendsPeriodYear),
        (TrendPeriod.all, null, l10n.trendsPeriodAll),
      ],
      value: ref.watch(trendPeriodProvider),
      onChanged: ref.read(trendPeriodProvider.notifier).select,
    );
  }
}

// El título de una sección, con su aclaración a la derecha.
class TrendTitle extends StatelessWidget {
  const TrendTitle(this.title, {super.key, this.note});

  final String title;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.l, bottom: AppSpace.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        spacing: AppSpace.s,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(title, style: AppText.barTitle.copyWith(color: colors.ink)),
            ),
          ),
          if (note != null) Text(note!, style: AppText.small.copyWith(color: colors.muted)),
        ],
      ),
    );
  }
}

// La tarjeta blanca de una sección. Recorta lo de adentro, para que el toque no se salga de las esquinas.
class TrendCard extends StatelessWidget {
  const TrendCard({super.key, required this.child, this.padding = EdgeInsets.zero});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Material(
      color: colors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        side: BorderSide(color: colors.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

// Los seis mejores tiempos. En la ficha, sin el nombre del caballo.
class TrendBestTimesCard extends ConsumerWidget {
  const TrendBestTimesCard({super.key, required this.best, required this.withHorse});

  final TrendBestTimes best;
  final bool withHorse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    Widget group(String title, TrendBest? short, TrendBest? long) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ColoredBox(
          color: colors.surfaceMid,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.sm),
            child: Text(title, style: AppText.label.copyWith(color: colors.ink)),
          ),
        ),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _BestCell(title: l10n.trends200, best: short, withHorse: withHorse),
              ),
              VerticalDivider(width: AppSize.hairline, thickness: AppSize.hairline, color: colors.line),
              Expanded(
                child: _BestCell(title: l10n.trends400, best: long, withHorse: withHorse),
              ),
            ],
          ),
        ),
      ],
    );
    return TrendCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          group(l10n.trendsFirst, best.first200, best.first400),
          group(l10n.trendsLast, best.last200, best.last400),
          group(l10n.trendsAfter, best.after200, best.after400),
        ],
      ),
    );
  }
}

class _BestCell extends ConsumerWidget {
  const _BestCell({required this.title, required this.best, required this.withHorse});

  final String title;
  final TrendBest? best;
  final bool withHorse;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final best = this.best;
    final work = best?.work;
    return InkWell(
      onTap: work == null ? null : () => openTrendWork(context, ref, work),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(title, style: AppText.small.copyWith(color: colors.muted)),
                ),
                if (work != null) Icon(Icons.chevron_right_rounded, size: AppSize.iconL, color: colors.primary),
              ],
            ),
            Text(
              best == null ? l10n.horseStatNone : formatLapTime(best.ms),
              style: AppText.headline.copyWith(color: colors.ink),
            ),
            if (work == null)
              Text(l10n.trendsNoTime, style: AppText.small.copyWith(color: colors.muted))
            else ...[
              if (withHorse)
                Text(
                  trendHorseName(l10n, work),
                  maxLines: hasLargeText(context) ? null : 1,
                  overflow: hasLargeText(context) ? null : TextOverflow.ellipsis,
                  style: AppText.label.copyWith(color: colors.ink),
                ),
              Text(
                [trendDay(context, work.date), trendDistanceName(l10n, work.distance)].join(' · '),
                style: AppText.small.copyWith(color: colors.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String trendHorseName(AppLocalizations l10n, TrendWork work) =>
    work.idHorse == null ? l10n.workoutNoHorse : work.item.horseName;

// Cuántos trabajos no cuentan; tocarlo explica por qué. Sin ninguno, no sale.
class TrendIgnored extends StatelessWidget {
  const TrendIgnored({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    if (count == 0) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.m),
      child: Material(
        color: colors.surfaceMid,
        borderRadius: BorderRadius.circular(AppRadius.field),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.field),
          onTap: () => showTrendWhy(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSize.touch),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.m, vertical: AppSpace.s),
              child: Row(
                spacing: AppSpace.s,
                children: [
                  Icon(Icons.info_outline_rounded, size: AppSize.iconSmall, color: colors.primary),
                  Expanded(
                    child: Text(l10n.trendsIgnored(count), style: AppText.small.copyWith(color: colors.ink)),
                  ),
                  Text(l10n.trendsWhy, style: AppText.label.copyWith(color: colors.primary)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Por qué un trabajo no da mejor tiempo; null si lo da. Los segundos del lapso se cortan, no se redondean: 8.996 no se lee «9.00».
String? trendReason(AppLocalizations l10n, TrendWork work) => switch (work.issue) {
  null => null,
  TrendIssue.lowLap when work.lowLaps.length == 1 => l10n.trendsReasonLap(
    work.lowLaps.single.lap,
    lowLapTime(work.lowLaps.single.timeMs),
  ),
  TrendIssue.lowLap => l10n.trendsReasonLaps(work.lowLaps.length),
  TrendIssue.unmeasured => l10n.trendsReasonUnmeasured,
  TrendIssue.notReached => l10n.trendsReasonShort(work.laps.length, work.distance.wireLaps!),
};

String lowLapTime(int ms) => formatLapTime(ms - ms % 10);

// Ningún trabajo de la distancia da mejor tiempo: el aviso en lugar de las cifras con rayas. Tocarlo explica qué trabajos cuentan.
class TrendNotice extends StatelessWidget {
  const TrendNotice({super.key, required this.distance, required this.works});

  final String distance;
  final List<TrendWork> works;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ink = colors.onPrimaryContainer;
    final only = works.length == 1 ? works.single : null;
    final body = only == null
        ? l10n.trendsNoticeMany(works.length, distance)
        : only.issue == TrendIssue.notReached
        ? l10n.trendsNoticeOneShort(trendDay(context, only.date), trendReason(l10n, only)!)
        : l10n.trendsNoticeOne(trendDay(context, only.date), trendReason(l10n, only) ?? '');
    return Material(
      color: colors.primaryContainer,
      borderRadius: BorderRadius.circular(AppRadius.tile),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.tile),
        onTap: () => showTrendWhy(context),
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.m),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.s,
            children: [
              Icon(Icons.info_outline_rounded, size: AppSize.iconL, color: ink),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.trendsNotice(distance), style: AppText.barTitle.copyWith(color: ink)),
                    const SizedBox(height: AppSpace.xxs),
                    Text(body, style: AppText.small.copyWith(color: ink)),
                    const SizedBox(height: AppSpace.m),
                    Text(l10n.trendsWhyTitle, style: AppText.label.copyWith(color: ink)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> showTrendWhy(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<void>(
    context: context,
    builder: (context) {
      final colors = context.colors;
      return AppSheetBody(
        title: l10n.trendsWhyTitle,
        leading: const AppSheetIcon(Icons.timer_outlined),
        footer: AppButton(
          label: l10n.trendsGotIt,
          icon: Icons.check_rounded,
          onPressed: () => Navigator.of(context).pop(),
        ),
        children: [
          for (final (title, body) in [
            (l10n.trendsWhyLapTitle, l10n.trendsWhyLapBody),
            (l10n.trendsWhyCompleteTitle, l10n.trendsWhyCompleteBody),
            (l10n.trendsWhyWireTitle, l10n.trendsWhyWireBody),
            (l10n.trendsWhyKeptTitle, l10n.trendsWhyKeptBody),
          ]) ...[
            Text(title, style: AppText.label.copyWith(color: colors.ink)),
            Text(body, style: AppText.small.copyWith(color: colors.muted)),
            const SizedBox(height: AppSpace.m),
          ],
        ],
      );
    },
  );
}

// Sin nada que mostrar: las tendencias de Karelis, la frase y, si hay qué hacer, su botón.
class TrendEmpty extends StatelessWidget {
  const TrendEmpty({super.key, required this.title, required this.body, this.action});

  final String title;
  final String body;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s, vertical: AppSpace.xxl),
      child: Column(
        children: [
          const AppKarelisIcon(AppNavIcons.trends, size: AppSize.trendsEmpty),
          const SizedBox(height: AppSpace.m),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppText.title.copyWith(color: colors.ink),
          ),
          const SizedBox(height: AppSpace.xs),
          Text(
            body,
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: colors.muted),
          ),
          if (action != null) ...[const SizedBox(height: AppSpace.l), action!],
        ],
      ),
    );
  }
}

// Hay trabajos, pero no en este periodo.
class TrendEmptyPeriod extends ConsumerWidget {
  const TrendEmptyPeriod({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final period = ref.watch(trendPeriodProvider);
    return TrendEmpty(
      title: period == TrendPeriod.year ? l10n.trendsEmptyYear : l10n.trendsEmptyDays(period.days ?? 0),
      body: l10n.trendsEmptyBody,
      action: AppButton(
        label: l10n.trendsSeeAll,
        icon: Icons.date_range_outlined,
        variant: AppButtonVariant.outline,
        expand: false,
        onPressed: () => ref.read(trendPeriodProvider.notifier).select(TrendPeriod.all),
      ),
    );
  }
}
