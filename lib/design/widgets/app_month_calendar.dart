import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../l10n/app_localizations.dart';
import '../tokens.dart';

// Las marcas de un día: cuántos hechos (punto lleno) y cuántos agendados (aro dorado). Hasta tres marcas por día, como la 2.3.1.
typedef CalendarMarks = ({int done, int scheduled});

// El calendario propio (fase 6, maqueta del programado, entrega 2; Luis, 10-Dic: propio y no `table_calendar`). Un mes o una
// semana, con la semana desde el lunes como la 2.3.1. Compacto: filas de `AppSize.calendarRow` para que la lista del día se vea
// debajo. Las flechas y deslizar a los lados cambian de mes (o de semana); «Hoy» vuelve a hoy. Los días antes de [firstDay] se
// ven apagados y no se eligen (agendar: solo de hoy en adelante). Mantener presionado un día llama a [onLongPress].
class AppMonthCalendar extends StatefulWidget {
  const AppMonthCalendar({
    super.key,
    required this.selected,
    required this.onSelected,
    this.marksFor,
    this.firstDay,
    this.week = false,
    this.onWeekChanged,
    this.onLongPress,
    this.today,
  });

  final DateTime selected;
  final ValueChanged<DateTime> onSelected;
  final CalendarMarks Function(DateTime day)? marksFor;
  final DateTime? firstDay;
  final bool week;
  // Con él, se ve el botón «Mes / Semana».
  final ValueChanged<bool>? onWeekChanged;
  final ValueChanged<DateTime>? onLongPress;
  // Para las pruebas; en la app, hoy.
  final DateTime? today;

  @override
  State<AppMonthCalendar> createState() => _AppMonthCalendarState();
}

class _AppMonthCalendarState extends State<AppMonthCalendar> {
  // El mes (o la semana) a la vista: su primer día.
  late DateTime _anchor = _anchorOf(widget.selected);

  DateTime get _today => DateUtils.dateOnly(widget.today ?? DateTime.now());

  DateTime _anchorOf(DateTime day) => widget.week ? _monday(DateUtils.dateOnly(day)) : DateTime(day.year, day.month);

  static DateTime _monday(DateTime day) => DateTime(day.year, day.month, day.day - (day.weekday - DateTime.monday));

  @override
  void didUpdateWidget(AppMonthCalendar old) {
    super.didUpdateWidget(old);
    // Al cambiar el formato o elegir un día de otro mes, la vista lo sigue.
    if (old.week != widget.week || !DateUtils.isSameDay(old.selected, widget.selected)) {
      final anchor = _anchorOf(widget.selected);
      if (old.week != widget.week || !_shows(widget.selected)) _anchor = anchor;
    }
  }

  bool _shows(DateTime day) => widget.week
      ? !day.isBefore(_anchor) && day.isBefore(DateTime(_anchor.year, _anchor.month, _anchor.day + 7))
      : day.year == _anchor.year && day.month == _anchor.month;

  void _move(int step) => setState(
    () => _anchor = widget.week
        ? DateTime(_anchor.year, _anchor.month, _anchor.day + 7 * step)
        : DateTime(_anchor.year, _anchor.month + step),
  );

  void _goToday() {
    setState(() => _anchor = _anchorOf(_today));
    if (_enabled(_today)) widget.onSelected(_today);
  }

  bool _enabled(DateTime day) => widget.firstDay == null || !day.isBefore(DateUtils.dateOnly(widget.firstDay!));

  // Las semanas a la vista: una, o las del mes, de lunes a domingo.
  List<List<DateTime?>> _weeks() {
    if (widget.week) {
      return [
        [for (var i = 0; i < 7; i++) DateTime(_anchor.year, _anchor.month, _anchor.day + i)],
      ];
    }
    final first = DateTime(_anchor.year, _anchor.month);
    final count = DateUtils.getDaysInMonth(first.year, first.month);
    final lead = first.weekday - DateTime.monday;
    final cells = <DateTime?>[
      for (var i = 0; i < lead; i++) null,
      for (var d = 1; d <= count; d++) DateTime(first.year, first.month, d),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }
    return [for (var i = 0; i < cells.length; i += 7) cells.sublist(i, i + 7)];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final title = DateFormat.yMMMM(locale).format(_anchor);
    final narrow = DateFormat.EEEEE(locale);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.s, AppSpace.s, AppSpace.s, AppSpace.xs),
      decoration: BoxDecoration(
        color: colors.card,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: colors.line),
      ),
      child: GestureDetector(
        // Deslizar a los lados cambia de mes o de semana.
        onHorizontalDragEnd: (details) {
          final velocity = details.primaryVelocity ?? 0;
          if (velocity.abs() > 200) _move(velocity < 0 ? 1 : -1);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Con la letra grande del teléfono, con tope: el mes va entero junto a «Hoy» y «Mes».
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: AppSize.pagerTextMaxScale,
              child: Row(
                children: [
                  _Arrow(icon: Icons.chevron_left_rounded, label: l10n.calendarPrevious, onTap: () => _move(-1)),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        toBeginningOfSentenceCase(title),
                        maxLines: 1,
                        style: AppText.label.copyWith(color: colors.ink),
                      ),
                    ),
                  ),
                  _Arrow(icon: Icons.chevron_right_rounded, label: l10n.calendarNext, onTap: () => _move(1)),
                  const SizedBox(width: AppSpace.xs),
                  _Chip(label: l10n.calendarToday, onTap: _goToday, accent: true),
                  if (widget.onWeekChanged case final onWeek?) ...[
                    const SizedBox(width: AppSpace.xs),
                    _Chip(
                      label: widget.week ? l10n.calendarWeek : l10n.calendarMonth,
                      onTap: () => onWeek(!widget.week),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpace.xs),
            Row(
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: ExcludeSemantics(
                      child: Text(
                        narrow.format(DateTime(2026, 12, 7 + i)).toUpperCase(),
                        textAlign: TextAlign.center,
                        style: AppText.counter.copyWith(color: colors.muted),
                      ),
                    ),
                  ),
              ],
            ),
            for (final week in _weeks())
              Row(
                children: [
                  for (final day in week)
                    Expanded(
                      child: day == null || (!widget.week && day.month != _anchor.month)
                          ? const SizedBox(height: AppSize.calendarRow)
                          : _Day(
                              day: day,
                              today: DateUtils.isSameDay(day, _today),
                              selected: DateUtils.isSameDay(day, widget.selected),
                              enabled: _enabled(day),
                              marks: widget.marksFor?.call(day) ?? (done: 0, scheduled: 0),
                              locale: locale,
                              onTap: () => widget.onSelected(day),
                              onLongPress: widget.onLongPress == null ? null : () => widget.onLongPress!(day),
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.today,
    required this.selected,
    required this.enabled,
    required this.marks,
    required this.locale,
    required this.onTap,
    required this.onLongPress,
  });

  final DateTime day;
  final bool today;
  final bool selected;
  final bool enabled;
  final CalendarMarks marks;
  final String locale;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final ink = selected ? colors.onPrimary : (enabled ? colors.ink : colors.outline);
    final dotColor = selected ? colors.onPrimary : colors.primary;
    final ringColor = selected ? colors.onPrimary : AppPalette.gold;
    // Hasta tres marcas: primero los hechos, luego un aro si hay agendados.
    final done = marks.done.clamp(0, marks.scheduled > 0 ? 2 : 3);
    return Semantics(
      button: enabled,
      selected: selected,
      label: [
        DateFormat.MMMMEEEEd(locale).format(day),
        if (marks.done > 0) l10n.calendarDoneCount(marks.done),
        if (marks.scheduled > 0) l10n.calendarScheduledCount(marks.scheduled),
      ].join(', '),
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        onLongPress: enabled ? onLongPress : null,
        child: Container(
          height: AppSize.calendarRow,
          margin: const EdgeInsets.all(AppSpace.hair),
          decoration: BoxDecoration(
            color: selected ? colors.primary : null,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: today && !selected ? Border.all(color: colors.primary, width: AppSize.borderWidth) : null,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Text(
                '${day.day}',
                style: AppText.small.copyWith(color: ink, fontWeight: today || selected ? FontWeight.w700 : null),
              ),
              if (done > 0 || marks.scheduled > 0)
                Positioned(
                  bottom: AppSpace.xxs,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: AppSpace.xxs,
                    children: [
                      for (var i = 0; i < done; i++)
                        Container(
                          width: AppSize.calendarDot,
                          height: AppSize.calendarDot,
                          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                        ),
                      if (marks.scheduled > 0)
                        Container(
                          width: AppSize.calendarRing,
                          height: AppSize.calendarRing,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: ringColor, width: AppSize.borderWidth),
                          ),
                        ),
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

class _Arrow extends StatelessWidget {
  const _Arrow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: AppSize.calendarArrow,
          height: AppSize.calendarArrow,
          decoration: BoxDecoration(
            border: Border.all(color: colors.line),
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Icon(icon, color: colors.ink, size: AppSize.iconSmall),
        ),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.onTap, this.accent = false});

  final String label;
  final VoidCallback onTap;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: AppSize.calendarArrow,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: colors.line),
            borderRadius: BorderRadius.circular(AppRadius.button),
          ),
          child: Text(label, style: AppText.chip.copyWith(color: accent ? colors.primary : colors.muted)),
        ),
      ),
    );
  }
}
