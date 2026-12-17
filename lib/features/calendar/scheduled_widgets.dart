import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../design/tokens.dart';
import '../../design/widgets/app_dashed_box.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_swipe_delete.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/chrono_request.dart';
import '../horses/horse_labels.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';

// Lo agendado en la ficha y en el Calendario (fase 6, maquetas del programado, entregas 1 y 2): la tarjeta punteada en dorado,
// abrirla en el cronómetro y borrarla con su hoja.

// La sesión de un agendado (para abrir todos sus caballos en el cronómetro); si no está en la lista, él solo.
CalendarEntry scheduledEntryOf(WidgetRef ref, WorkoutItem item) {
  final list = ref.read(calendarProvider).value ?? const <WorkoutItem>[];
  final session = item.workout.sessionId;
  if (session == null || session.isEmpty) return CalendarEntry([item]);
  return CalendarEntry.group(list)
      .firstWhere((entry) => entry.items.any((other) => other.id == item.id), orElse: () => CalendarEntry([item]));
}

// Abrir en el cronómetro: con sus caballos (los que puedo cronometrar), distancia y comentario. Desde la ficha llega el de un
// caballo: se abre su sesión completa.
Future<void> runScheduled(BuildContext context, WidgetRef ref, CalendarEntry entry) async {
  final whole = entry.items.length == 1 ? scheduledEntryOf(ref, entry.first) : entry;
  if (!await confirmRunScheduled(context, whole) || !context.mounted) return;
  openChronometer(context, ref, ChronoRequest(scheduled: whole));
}

// La regla del agendador (Luis, 12-Dic; maqueta del en vivo, cuadro 3): si lo agendó otro, se pregunta antes de cronometrarlo. Si lo
// agendé yo, no.
Future<bool> confirmRunScheduled(BuildContext context, CalendarEntry entry) async {
  if (entry.runsDirectly) return true;
  final l10n = AppLocalizations.of(context);
  final first = entry.first;
  final names = {
    for (final item in entry.trainable)
      if (!item.mine && item.workout.createdByName.isNotEmpty) item.workout.createdByName,
  };
  final start = workoutStart(first);
  final details = [
    scheduledHorseNames(l10n, entry.trainable),
    if (start.isNotEmpty) l10n.workoutDistanceValue(start),
    workoutWhen(context, first.date, utcOffset: first.workout.utcOffset),
  ].join(' · ');
  return showAppConfirmSheet(
    context: context,
    title: l10n.scheduledRunTitle,
    message: [
      if (names.isNotEmpty) l10n.scheduledRunBy(names.join(', ')),
      // Solo se llega aquí desde la hora (16-Dic): quien lo agendó no lo ha cronometrado.
      l10n.scheduledLate(names.isEmpty ? l10n.scheduledSomeone : names.join(', ')),
      '$details.',
      l10n.scheduledRunYours,
    ].join('\n'),
    icon: Icons.timer_outlined,
    leading: const AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.iconTile),
    confirmLabel: l10n.scheduledRunConfirm,
    confirmIcon: Icons.check_rounded,
    cancelLabel: l10n.cancel,
  );
}

// Borrar (maqueta, entrega 1, cuadro 6): Borrar en rojo y Cancelar con contorno. Se borra para todos los que lo ven; sin red,
// se esconde ya y se borra al volver la señal. Devuelve true si se borró.
Future<bool> confirmDeleteScheduled(BuildContext context, WidgetRef ref, List<WorkoutItem> items) async {
  final l10n = AppLocalizations.of(context);
  final deletable = [
    for (final item in items)
      if (item.canDelete) item,
  ];
  if (deletable.isEmpty) return false;
  final first = deletable.first;
  final ok = await showAppConfirmSheet(
    context: context,
    title: l10n.scheduledDeleteTitle,
    message: l10n.scheduledDeleteBody(
      workoutWhen(context, first.date, utcOffset: first.workout.utcOffset),
      scheduledHorseNames(l10n, deletable),
    ),
    icon: Icons.event_busy_outlined,
    confirmLabel: l10n.delete,
    confirmIcon: Icons.delete_outline_rounded,
    cancelLabel: l10n.cancel,
    destructive: true,
  );
  if (!ok || !context.mounted) return false;
  final actions = ref.read(workoutsActionsProvider);
  for (final item in deletable) {
    await actions.delete(item.id);
  }
  if (context.mounted) showAppToast(context, l10n.scheduledDeleted);
  return true;
}

String scheduledHorseNames(AppLocalizations l10n, List<WorkoutItem> items) =>
    [for (final item in items) item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName)].join(', ');

// La tarjeta de un agendado: el calendario de Karelis, cuándo, sus caballos y la distancia; quién lo agendó si fue otro. A la
// derecha, el botón al cronómetro si lo puedo cronometrar. Uno de un día anterior que nunca se hizo va en gris con «No se hizo»
// y solo se borra (entrega 2, punto 2). Deslizar a la izquierda lo borra, si tengo permiso.
class ScheduledCard extends ConsumerWidget {
  const ScheduledCard({super.key, required this.entry, required this.title, this.today});

  final CalendarEntry entry;
  // «Agendado · Hoy · 7:15 p. m.» en la ficha; la hora sola en el Calendario.
  final String title;
  final DateTime? today;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ScheduledClock(entry: entry, builder: (context, now) => _build(context, ref, now));

  Widget _build(BuildContext context, WidgetRef ref, DateTime now) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final missed = entry.missed(today ?? now);
    // El botón, solo si lo puedo cronometrar ya (la regla del agendador con la hora, 16-Dic).
    final runnable = entry.canRunAt(now) && !missed;
    final waits = entry.waitsAt(now) && !missed;
    final first = entry.first;
    // Los caballos van en negrita, para distinguirlos de la distancia y de quién lo agendó (Luis, 10-Dic).
    final distance = workoutStart(first).isEmpty ? null : l10n.workoutDistanceValue(workoutStart(first));
    final horses = scheduledHorseNames(l10n, entry.items);
    final by = !first.mine && first.workout.createdByName.isNotEmpty
        ? l10n.scheduledBy(first.workout.createdByName)
        : null;
    final details = [?distance, horses, ?by].join(' · ');
    final comment = first.workout.comments.trim();
    final card = Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: AppDashedBox(
        color: missed ? colors.line : AppPalette.gold,
        background: missed ? colors.surfaceLow : colors.surfaceMid,
        child: Semantics(
          button: runnable,
          label: [
            title,
            details,
            if (missed) l10n.scheduledMissed,
            if (waits) scheduledWaitsText(context, entry),
          ].join(', '),
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: runnable ? () => runScheduled(context, ref, entry) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.s),
              child: Row(
                children: [
                  Opacity(
                    opacity: missed ? 0.5 : 1,
                    child: const AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconXl),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpace.s,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(title, style: AppText.label.copyWith(color: missed ? colors.muted : colors.ink)),
                            if (missed) _Tag(l10n.scheduledMissed),
                          ],
                        ),
                        Text.rich(
                          TextSpan(
                            style: AppText.small.copyWith(color: colors.muted),
                            children: [
                              if (distance != null) TextSpan(text: '$distance · '),
                              TextSpan(
                                text: horses,
                                style: AppText.small.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: missed ? colors.muted : colors.ink,
                                ),
                              ),
                              if (by != null) TextSpan(text: ' · $by'),
                            ],
                          ),
                        ),
                        if (comment.isNotEmpty)
                          Text(
                            '«$comment»',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.small.copyWith(color: colors.muted),
                          ),
                        if (waits)
                          Text(scheduledWaitsText(context, entry), style: AppText.small.copyWith(color: colors.muted)),
                      ],
                    ),
                  ),
                  if (runnable) ...[
                    const SizedBox(width: AppSpace.s),
                    Container(
                      width: AppSize.control,
                      height: AppSize.control,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        border: Border.all(color: colors.primary, width: AppSize.borderWidth),
                      ),
                      // El cronómetro de Karelis (CLAUDE.md, Diseño).
                      child: const AppKarelisIcon(AppNavIcons.chronometer, size: AppSize.iconXl),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
    if (!entry.canDelete) return card;
    return AppSwipeDelete(
      id: entry.key,
      label: l10n.delete,
      confirm: () => confirmDeleteScheduled(context, ref, entry.items),
      child: card,
    );
  }
}

// La hora de un agendado, como la muestra el Calendario: «7:15 p. m.».
String scheduledTime(BuildContext context, WorkoutItem item) =>
    item.date == null ? '' : DateFormat.jm(Localizations.localeOf(context).toString()).format(item.date!);

class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.xxs),
      decoration: BoxDecoration(color: colors.surfaceHigh, borderRadius: BorderRadius.circular(AppRadius.xs)),
      child: Text(text.toUpperCase(), style: AppText.counter.copyWith(color: colors.muted)),
    );
  }
}

// «Lo cronometra Ana. Desde las 6:30 podrás hacerlo tú.»: un agendado ajeno antes de su hora (16-Dic).
String scheduledWaitsText(BuildContext context, CalendarEntry entry) {
  final l10n = AppLocalizations.of(context);
  final name = entry.first.workout.createdByName.trim();
  return l10n.scheduledWaits(name.isEmpty ? l10n.scheduledSomeone : name, scheduledTime(context, entry.first));
}

// Vuelve a pintar cuando llega la hora de un agendado ajeno: con la pantalla abierta, el botón aparece solo, sin salir y volver
// (360_AGENDADOR_HORA, 16-Dic). Sin espera pendiente no lleva temporizador.
class ScheduledClock extends StatefulWidget {
  const ScheduledClock({super.key, required this.entry, required this.builder});

  final CalendarEntry entry;
  final Widget Function(BuildContext context, DateTime now) builder;

  @override
  State<ScheduledClock> createState() => _ScheduledClockState();
}

class _ScheduledClockState extends State<ScheduledClock> {
  Timer? _timer;

  void _arm() {
    _timer?.cancel();
    _timer = null;
    final now = DateTime.now();
    final at = widget.entry.opensAt;
    if (at == null || !widget.entry.waitsAt(now)) return;
    _timer = Timer(at.difference(now) + const Duration(milliseconds: 50), () {
      if (mounted) setState(_arm);
    });
  }

  @override
  void initState() {
    super.initState();
    _arm();
  }

  @override
  void didUpdateWidget(ScheduledClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _arm();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, DateTime.now());
}
