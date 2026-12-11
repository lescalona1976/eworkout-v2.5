import 'package:flutter/material.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_button.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/scheduled_widgets.dart';
import '../../workouts/workout_labels.dart';
import '../../workouts/workouts_providers.dart';

// El agendado en el cronómetro (fase 6; maquetas del programado, entrega 1 cuadro 5 y entrega 2 cuadro 5).

/// La franja «Agendado para …»: dice cuál se cronometra; la ✕ lo suelta y queda un trabajo normal.
class ChronoScheduledBand extends StatelessWidget {
  const ChronoScheduledBand({super.key, required this.when, required this.onDrop});

  final String when;
  // Null mientras corre: el agendado no se suelta a medio trabajo.
  final VoidCallback? onDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final title = l10n.chronoScheduledBand(when);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.sm, AppSpace.s, AppSpace.s, AppSpace.s),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Row(
        children: [
          const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconXl),
          const SizedBox(width: AppSpace.s),
          Expanded(
            child: Semantics(
              label: '$title, ${l10n.chronoScheduledBandHint}',
              excludeSemantics: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppText.label.copyWith(color: colors.onPrimaryContainer)),
                  Text(l10n.chronoScheduledBandHint, style: AppText.small.copyWith(color: colors.onPrimaryContainer)),
                ],
              ),
            ),
          ),
          if (onDrop != null) ...[
            const SizedBox(width: AppSpace.s),
            AppIconButton(icon: Icons.close_rounded, semanticLabel: l10n.chronoScheduledDrop, onPressed: onDrop),
          ],
        ],
      ),
    );
  }
}

/// «Agendados de hoy»: con el cronómetro en reposo, los de hoy que puedo cronometrar. Tocar uno lo carga.
class ChronoTodayScheduled extends StatelessWidget {
  const ChronoTodayScheduled({super.key, required this.entries, required this.onPick});

  // Se muestran a lo sumo tres, para no quitarle el alto al reloj.
  static const maxRows = 3;

  final List<CalendarEntry> entries;
  final ValueChanged<CalendarEntry> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpace.s),
      decoration: BoxDecoration(
        color: colors.surfaceMid,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppPalette.gold, width: AppSize.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconM),
              const SizedBox(width: AppSpace.s),
              Text(l10n.chronoTodayScheduled, style: AppText.label.copyWith(color: colors.ink)),
            ],
          ),
          for (final entry in entries.take(maxRows)) _TodayRow(entry: entry, onTap: () => onPick(entry)),
        ],
      ),
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.entry, required this.onTap});

  final CalendarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final first = entry.first;
    final time = scheduledTime(context, first);
    final horses = scheduledHorseNames(l10n, entry.trainable);
    final details = [
      if (workoutStart(first).isNotEmpty) l10n.workoutDistanceValue(workoutStart(first)),
      if (!first.mine && first.workout.createdByName.isNotEmpty) l10n.scheduledBy(first.workout.createdByName),
    ].join(' · ');
    return Semantics(
      button: true,
      label: [time, horses, details].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSize.control),
          child: Row(
            children: [
              Text(time, style: AppText.label.copyWith(color: colors.primary)),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(horses, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body.copyWith(color: colors.ink)),
                    if (details.isNotEmpty) Text(details, style: AppText.small.copyWith(color: colors.muted)),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: AppSize.iconM, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
