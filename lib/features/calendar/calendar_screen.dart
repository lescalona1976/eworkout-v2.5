import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../app/shell/app_menu_drawer.dart';
import '../../core/storage/preferences.dart';
import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_menu_bar.dart';
import '../../design/widgets/app_month_calendar.dart';
import '../../design/widgets/app_nav_bar.dart';
import '../../design/widgets/app_segmented.dart';
import '../../design/widgets/app_spinner.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../help/help_models.dart';
import '../help/help_viewer.dart';
import '../horses/horse_labels.dart';
import '../horses/horses_providers.dart';
import '../workouts/workout_labels.dart';
import '../workouts/workout_models.dart';
import '../workouts/workouts_providers.dart';
import '../workouts/workouts_repository.dart';
import 'reminders/reminders_host.dart';
import 'schedule_sheet.dart';
import 'scheduled_widgets.dart';

enum CalendarFilter { all, done, scheduled }

// La pestaña Calendario (fase 6; maqueta del programado, entrega 2, cuadros 1 a 4), mejorando la de la 2.3.1:
// - el mes con marcas (punto = hecho, aro dorado = agendado), la semana desde el lunes, «Hoy» y Mes / Semana, que se recuerda;
// - al subir la lista del día, el mes se pliega a semana para dejarle sitio; arriba del todo vuelve al formato elegido;
// - los filtros Todos, Hechos y Agendados con su número;
// - el día elegido: el agendado punteado (una tarjeta por sesión) y los hechos con su tiempo; tocar un hecho abre el carrusel;
// - «Agendar» en la cabecera, «Agendar este día» en un día vacío y mantener presionado un día, de hoy en adelante.
// Todo sale del teléfono (drift): sin red se ve igual, y lo agendado o borrado sube al volver la señal. Guest y Blocked ven el
// calendario de sus caballos, sin agendar, sin cronometrar y sin borrar.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key, this.today, this.day});

  // Para las pruebas: el «hoy» del calendario.
  final DateTime? today;
  // El día que se abre (el recordatorio de un agendado que ya se hizo); si no, hoy.
  final DateTime? day;

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  // Lo que hay que subir la lista para plegar el mes, y el margen para desplegarlo arriba del todo.
  static const _foldAt = AppSpace.xl;

  late final AppPreferences _store = ref.read(preferencesProvider);
  late DateTime _selected = widget.day == null ? _today : DateUtils.dateOnly(widget.day!);
  CalendarFilter _filter = CalendarFilter.all;
  late bool _week = _store.calendarWeek;
  // Plegado por la lista (no se recuerda): el formato elegido sigue siendo [_week].
  bool _folded = false;

  DateTime get _today => DateUtils.dateOnly(widget.today ?? DateTime.now());

  bool _shows(WorkoutItem item) => switch (_filter) {
    CalendarFilter.all => true,
    CalendarFilter.done => !WorkoutsRepository.scheduled(item.workout),
    CalendarFilter.scheduled => WorkoutsRepository.scheduled(item.workout),
  };

  bool _onScroll(ScrollNotification notification) {
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) return false;
    final offset = notification.metrics.pixels;
    if (!_folded && !_week && offset > _foldAt) setState(() => _folded = true);
    if (_folded && offset <= 0) setState(() => _folded = false);
    return false;
  }

  void _setWeek(bool week) {
    setState(() {
      _week = week;
      _folded = false;
    });
    _store.setCalendarWeek(week);
  }

  // La pestaña vive: al volver con otro día, se va a ese día.
  @override
  void didUpdateWidget(CalendarScreen old) {
    super.didUpdateWidget(old);
    final day = widget.day;
    if (day != null && !DateUtils.isSameDay(day, old.day)) _selected = DateUtils.dateOnly(day);
  }

  Future<void> _schedule({DateTime? day}) async {
    final l10n = AppLocalizations.of(context);
    final count = await showScheduleSheet(context, day: day);
    if (count == null || !mounted) return;
    showAppToast(context, l10n.scheduleDone(count));
    // La primera vez, la hoja de los recordatorios (maqueta de los recordatorios, cuadro 1).
    await askReminders(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final today = _today;
    // «Agendar» solo si hay algún caballo que puedo cronometrar (Guest y Blocked no agendan).
    final canSchedule = (ref.watch(horsesProvider).value ?? const []).any((horse) => horse.level.canTrain);
    final async = ref.watch(calendarProvider);
    final all = async.value ?? const <WorkoutItem>[];
    final done = all.where((item) => !WorkoutsRepository.scheduled(item.workout)).length;
    final shown = [
      for (final item in all)
        if (_shows(item)) item,
    ];
    // Las marcas del calendario, por día.
    final marks = <DateTime, ({int done, int scheduled})>{};
    for (final item in shown) {
      final date = item.date;
      if (date == null) continue;
      final day = DateUtils.dateOnly(date);
      final mark = marks[day] ?? (done: 0, scheduled: 0);
      marks[day] = WorkoutsRepository.scheduled(item.workout)
          ? (done: mark.done, scheduled: mark.scheduled + 1)
          : (done: mark.done + 1, scheduled: mark.scheduled);
    }
    final ofDay = [
      for (final item in shown)
        if (item.date != null && DateUtils.isSameDay(item.date, _selected)) item,
    ];
    final entries = CalendarEntry.group(ofDay)..sort((a, b) => (a.date ?? today).compareTo(b.date ?? today));
    return Scaffold(
      backgroundColor: colors.screen,
      drawer: const AppMenuDrawer(current: AppMenuDestination.calendar),
      appBar: AppMenuBar(
        title: l10n.navCalendar,
        menuLabel: l10n.menuOpen,
        helpLabel: l10n.help,
        onHelp: () => openHelp(context, HelpTopic.calendar),
        action: canSchedule
            ? AppButton(
                label: l10n.scheduleAction,
                icon: Icons.event_available_outlined,
                size: AppButtonSize.compact,
                expand: false,
                onPressed: () => _schedule(day: _selected.isBefore(today) ? null : _selected),
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSize.contentMaxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.l, AppSpace.s, AppSpace.l, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppSegmented<CalendarFilter>(
                  options: [
                    (CalendarFilter.all, Icons.event_note_outlined, l10n.calendarFilterAll(all.length)),
                    (CalendarFilter.done, Icons.check_circle_outline_rounded, l10n.calendarFilterDone(done)),
                    (CalendarFilter.scheduled, Icons.event_outlined, l10n.calendarFilterScheduled(all.length - done)),
                  ],
                  value: _filter,
                  onChanged: (filter) => setState(() => _filter = filter),
                ),
                const SizedBox(height: AppSpace.s),
                AppMonthCalendar(
                  selected: _selected,
                  today: today,
                  week: _week || _folded,
                  onWeekChanged: _setWeek,
                  onSelected: (day) => setState(() => _selected = DateUtils.dateOnly(day)),
                  marksFor: (day) => marks[DateUtils.dateOnly(day)] ?? (done: 0, scheduled: 0),
                  onLongPress: canSchedule
                      ? (day) {
                          if (!DateUtils.dateOnly(day).isBefore(today)) _schedule(day: DateUtils.dateOnly(day));
                        }
                      : null,
                ),
                const SizedBox(height: AppSpace.m),
                _DayHeader(day: _selected, today: today, count: ofDay.length),
                const SizedBox(height: AppSpace.s),
                Expanded(
                  child: !async.hasValue
                      ? const Center(child: AppSpinner())
                      : NotificationListener<ScrollNotification>(
                          onNotification: _onScroll,
                          child: entries.isEmpty
                              ? _EmptyDay(
                                  canSchedule: canSchedule && !_selected.isBefore(today),
                                  onSchedule: () => _schedule(day: _selected),
                                )
                              : ListView(
                                  padding: const EdgeInsets.only(bottom: AppSpace.l),
                                  children: [
                                    for (final entry in entries)
                                      entry.scheduled
                                          ? ScheduledCard(
                                              key: ValueKey('s${entry.key}'),
                                              entry: entry,
                                              title: scheduledTime(context, entry.first),
                                              today: today,
                                            )
                                          : _DoneRow(
                                              key: ValueKey('d${entry.key}'),
                                              item: entry.first,
                                              onTap: () => context.push(AppRoutes.workoutsOf(id: entry.first.id)),
                                            ),
                                  ],
                                ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// «Hoy, jueves 10 · 3 trabajos»: el día elegido y cuántos tiene.
class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.today, required this.count});

  final DateTime day;
  final DateTime today;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final weekday = DateFormat('EEEE d', locale).format(day);
    final label = switch (day.difference(today).inDays) {
      0 => '${l10n.workoutToday}, $weekday',
      1 => '${l10n.scheduleTomorrow}, $weekday',
      -1 => '${l10n.workoutYesterday}, $weekday',
      _ => toBeginningOfSentenceCase(DateFormat.MMMMEEEEd(locale).format(day)),
    };
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Flexible(
            child: Text(label, style: AppText.label.copyWith(color: colors.ink)),
          ),
          const SizedBox(width: AppSpace.s),
          Text(l10n.calendarDayCount(count), style: AppText.small.copyWith(color: colors.muted)),
        ],
      ),
    );
  }
}

// El día vacío (cuadro 4): el mensaje y, de hoy en adelante, «Agendar este día».
class _EmptyDay extends StatelessWidget {
  const _EmptyDay({required this.canSchedule, required this.onSchedule});

  final bool canSchedule;
  final VoidCallback onSchedule;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    // Desplazable para que el plegado funcione igual y nada se corte en un teléfono chico.
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.m),
      children: [
        Opacity(
          opacity: 0.6,
          child: const Center(child: AppKarelisIcon(AppNavIcons.calendar, size: AppSize.iconXl)),
        ),
        const SizedBox(height: AppSpace.s),
        Text(
          l10n.calendarEmpty,
          textAlign: TextAlign.center,
          style: AppText.body.copyWith(color: colors.muted),
        ),
        if (canSchedule) ...[
          const SizedBox(height: AppSpace.m),
          Center(
            child: AppButton(
              label: l10n.calendarScheduleDay,
              icon: Icons.event_available_outlined,
              expand: false,
              onPressed: onSchedule,
            ),
          ),
          const SizedBox(height: AppSpace.s),
          Text(
            l10n.calendarLongPressHint,
            textAlign: TextAlign.center,
            style: AppText.small.copyWith(color: colors.muted),
          ),
        ],
      ],
    );
  }
}

// Un trabajo hecho (cuadro 1): la hora, el caballo con su estrella, el tipo, la distancia, la pista y los lapsos, y el total.
class _DoneRow extends StatelessWidget {
  const _DoneRow({super.key, required this.item, required this.onTap});

  final WorkoutItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final workout = item.workout;
    final name = item.horseless ? l10n.workoutNoHorse : horseName(l10n, item.horseName);
    final details = [
      if (workout.workoutType.isNotEmpty) workout.workoutType,
      if (workoutStart(item).isNotEmpty) l10n.workoutDistanceValue(workoutStart(item)),
      if (workout.surface.isNotEmpty) workout.surface,
      l10n.workoutLapsCount(item.laps.length),
    ].join(' · ');
    final time = scheduledTime(context, item);
    final total = item.totalMs > 0 ? formatLapTime(item.totalMs) : '—';
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s),
      child: Semantics(
        button: true,
        label: [time, name, details, '${l10n.horseWorkoutTotal} $total'].join(', '),
        excludeSemantics: true,
        child: Material(
          color: colors.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.field),
            side: BorderSide(color: colors.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.field),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.s),
              child: Row(
                children: [
                  Text(time, style: AppText.label.copyWith(color: colors.primary)),
                  const SizedBox(width: AppSpace.s),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.label.copyWith(color: colors.ink),
                              ),
                            ),
                            if (item.isFavorite) ...[
                              const SizedBox(width: AppSpace.xxs),
                              Icon(Icons.star_rounded, size: AppSize.iconS, color: colors.primary),
                            ],
                          ],
                        ),
                        Text(details, style: AppText.small.copyWith(color: colors.muted)),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.s),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        total,
                        style: AppText.barTitle.copyWith(
                          color: colors.ink,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                      Text(l10n.horseWorkoutTotal.toUpperCase(), style: AppText.counter.copyWith(color: colors.muted)),
                    ],
                  ),
                  Icon(Icons.chevron_right_rounded, color: colors.outline),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
