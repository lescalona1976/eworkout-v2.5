import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../design/tokens.dart';
import '../../../design/widgets/app_nav_bar.dart';
import '../../../design/widgets/app_pick_chip.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_swipe_delete.dart';
import '../../../design/widgets/app_text_fit.dart';
import '../../../l10n/app_localizations.dart';
import '../../calendar/scheduled_widgets.dart';
import '../../workouts/workout_labels.dart';
import '../../workouts/workouts_providers.dart';

// El agendado en el cronómetro (fase 6; maquetas del programado, entregas 1 y 2, cuadro 5). Desde la maqueta del reloj (13-Dic), en
// la pantalla van en botones de un renglón y la lista va en hoja: las tarjetas le quitaban el lugar al reloj.

/// El agendado cargado: «Agendado: hoy 6:30». La ✕ lo suelta y queda un trabajo normal.
class ChronoScheduledChip extends StatelessWidget {
  const ChronoScheduledChip({super.key, required this.date, required this.onDrop});

  final DateTime? date;
  // Null mientras corre: el agendado no se suelta a medio trabajo.
  final VoidCallback? onDrop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final date = this.date;
    final title = date != null && DateUtils.isSameDay(date, DateTime.now())
        ? l10n.chronoScheduledForToday(workoutTime(context, date))
        : l10n.chronoScheduledFor(workoutWhen(context, date));
    return AppNoticeChip(
      leading: const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconM),
      label: title,
      semanticsLabel: '$title, ${l10n.chronoScheduledBandHint}',
      fill: context.colors.primaryContainer,
      line: AppPalette.gold,
      onClose: onDrop,
      closeLabel: l10n.chronoScheduledDrop,
    );
  }
}

/// «Agendados de hoy: 3»: con el cronómetro en reposo, los de hoy que puedo cronometrar. Abre la hoja con la lista.
class ChronoTodayChip extends StatelessWidget {
  const ChronoTodayChip({super.key, required this.count, required this.onPick});

  final int count;
  final ValueChanged<CalendarEntry> onPick;

  Future<void> _open(BuildContext context) async {
    final entry = await showAppSheet<CalendarEntry>(context: context, builder: (_) => const ChronoTodaySheet());
    if (entry != null && context.mounted) onPick(entry);
  }

  @override
  Widget build(BuildContext context) => AppNoticeChip(
    leading: const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconM),
    label: AppLocalizations.of(context).chronoTodayScheduledCount(count),
    fill: context.colors.surfaceMid,
    line: AppPalette.gold,
    onTap: () => unawaited(_open(context)),
  );
}

/// La hoja de los agendados de hoy: tocar uno lo devuelve para cargarlo; deslizarlo a la izquierda lo borra, con la hoja roja de la
/// ficha y el Calendario (Luis, 10-Dic). Al borrar se cierra: el aviso corto y la cuenta nueva quedan a la vista.
class ChronoTodaySheet extends ConsumerStatefulWidget {
  const ChronoTodaySheet({super.key});

  @override
  ConsumerState<ChronoTodaySheet> createState() => _ChronoTodaySheetState();
}

class _ChronoTodaySheetState extends ConsumerState<ChronoTodaySheet> {
  bool _deleting = false;

  // Uno que agendó otro se confirma antes (la regla del agendador, 12-Dic).
  Future<void> _pick(CalendarEntry entry) async {
    if (await confirmRunScheduled(context, entry) && mounted) Navigator.of(context).pop(entry);
  }

  Future<bool> _delete(CalendarEntry entry) async {
    _deleting = true;
    final deleted = await confirmDeleteScheduled(context, ref, entry.items);
    _deleting = false;
    if (deleted && mounted) Navigator.of(context).pop();
    return deleted;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final entries = ref.watch(todayScheduledProvider);
    // Si la sincronización se los lleva todos, la hoja no tiene nada que mostrar.
    ref.listen(todayScheduledProvider, (_, next) {
      if (next.isEmpty && !_deleting && (ModalRoute.of(context)?.isCurrent ?? false)) Navigator.of(context).pop();
    });
    return AppSheetBody(
      title: l10n.chronoTodayScheduled,
      message: [
        l10n.chronoTodayPickHint,
        if (entries.any((entry) => entry.canDelete)) l10n.chronoTodayDeleteHint,
      ].join('\n'),
      leading: const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.control),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.s),
          decoration: BoxDecoration(
            color: colors.surfaceMid,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppPalette.gold, width: AppSize.borderWidth),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final entry in entries)
                entry.canDelete
                    ? AppSwipeDelete(
                        id: entry.key,
                        label: l10n.delete,
                        confirm: () => _delete(entry),
                        child: _TodayRow(entry: entry, onTap: () => unawaited(_pick(entry))),
                      )
                    : _TodayRow(entry: entry, onTap: () => unawaited(_pick(entry))),
            ],
          ),
        ),
      ],
    );
  }
}

class _TodayRow extends StatelessWidget {
  const _TodayRow({required this.entry, required this.onTap});

  final CalendarEntry entry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ScheduledClock(entry: entry, builder: _build);

  Widget _build(BuildContext context, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final first = entry.first;
    final time = scheduledTime(context, first);
    // Uno ajeno antes de su hora se ve, pero no se toca (la regla del agendador con la hora, 16-Dic).
    final waits = entry.waitsAt(now);
    final horses = scheduledHorseNames(l10n, entry.trainable);
    final details = [
      if (workoutStart(first).isNotEmpty) l10n.workoutDistanceValue(workoutStart(first)),
      if (!first.mine && first.workout.createdByName.isNotEmpty) l10n.scheduledBy(first.workout.createdByName),
    ].join(' · ');
    return Semantics(
      button: !waits,
      label: [time, horses, details, if (waits) scheduledWaitsText(context, entry)].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: waits ? null : onTap,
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
                    AppWordText(
                      horses,
                      style: AppText.body.copyWith(fontWeight: FontWeight.w700, color: colors.ink),
                    ),
                    if (details.isNotEmpty) Text(details, style: AppText.small.copyWith(color: colors.muted)),
                    if (waits)
                      Text(scheduledWaitsText(context, entry), style: AppText.small.copyWith(color: colors.muted)),
                  ],
                ),
              ),
              if (!waits) Icon(Icons.chevron_right_rounded, size: AppSize.iconM, color: colors.muted),
            ],
          ),
        ),
      ),
    );
  }
}
