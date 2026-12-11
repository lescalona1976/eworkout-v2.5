import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../design/tokens.dart';
import '../../design/widgets/app_button.dart';
import '../../design/widgets/app_month_calendar.dart';
import '../../design/widgets/app_sheet.dart';
import '../../design/widgets/app_text_field.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/track/track_model.dart';
import '../chronometer/widgets/chrono_sheets.dart';
import '../horses/horse_labels.dart';
import '../horses/horse_models.dart';
import '../horses/horses_providers.dart';
import '../horses/widgets/horse_widgets.dart';
import '../workouts/workouts_providers.dart';

// Agendar un trabajo (fase 6, maqueta del programado, entrega 1, cuadros 2 y 3; Luis aprobó el 10-Dic): cuándo (día y hora a
// futuro), los caballos (hasta 6, los que puedo cronometrar), la distancia del cronómetro y un comentario opcional. Se guarda en
// el teléfono y sube solo. Devuelve cuántos trabajos se agendaron (uno por caballo), o null si se cerró.
Future<int?> showScheduleSheet(BuildContext context, {List<String> horses = const [], DateTime? day}) =>
    showAppSheet<int>(
      context: context,
      builder: (_) => _ScheduleSheet(horses: horses, day: day),
    );

// Las horas de la hoja (Luis, 10-Dic): de 5:00 a 11:45 a. m., cada 15 minutos, que es cuando se trabaja; «Otra hora» abre el reloj.
const _firstHour = 5;
const _lastHour = 11;
const _stepMinutes = 15;
// La hora de entrada para otro día: 6:30 a. m. (maqueta, cuadro 2).
const _defaultHour = 6;
const _defaultMinute = 30;

// Las salidas que se agendan: las del cronómetro, de 1F a 6F y los dos gates.
const scheduleStarts = [
  TrackStart.f1,
  TrackStart.f2,
  TrackStart.f3,
  TrackStart.f4,
  TrackStart.f5,
  TrackStart.f6,
  TrackStart.gateA,
  TrackStart.gateB,
];

String startShort(TrackStart start) => switch (start) {
  TrackStart.gateA => 'Gate A',
  TrackStart.gateB => 'Gate B',
  TrackStart.wire => '2F+',
  _ => '${start.wireLaps}F',
};

// La primera hora que se puede elegir de un día: la de entrada, o la próxima en cuartos de hora si es hoy.
DateTime defaultScheduleTime(DateTime day, DateTime now) {
  final base = DateTime(day.year, day.month, day.day, _defaultHour, _defaultMinute);
  if (base.isAfter(now)) return base;
  final next = DateTime(now.year, now.month, now.day, now.hour, now.minute - now.minute % _stepMinutes + _stepMinutes);
  return DateUtils.isSameDay(next, day) ? next : base;
}

class _ScheduleSheet extends ConsumerStatefulWidget {
  const _ScheduleSheet({required this.horses, required this.day});

  final List<String> horses;
  final DateTime? day;

  @override
  ConsumerState<_ScheduleSheet> createState() => _ScheduleSheetState();
}

class _ScheduleSheetState extends ConsumerState<_ScheduleSheet> {
  late List<String> _horses = [...widget.horses];
  late DateTime _at = () {
    final now = DateTime.now();
    final day = widget.day ?? DateTime(now.year, now.month, now.day + 1);
    return defaultScheduleTime(day, now);
  }();
  TrackStart _start = TrackStart.initial;
  final _comment = TextEditingController();
  String? _error;
  bool _saving = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _pickWhen() async {
    final picked = await showAppSheet<DateTime>(
      context: context,
      builder: (_) => _WhenSheet(initial: _at),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _at = picked;
      _error = null;
    });
  }

  Future<void> _addHorses() async {
    final picked = await showChronoHorsesSheet(context, selected: _horses);
    if (picked == null || !mounted) return;
    setState(() {
      _horses = picked;
      _error = null;
    });
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    if (_horses.isEmpty) return setState(() => _error = l10n.scheduleNeedHorse);
    if (!_at.isAfter(DateTime.now())) return setState(() => _error = l10n.schedulePast);
    setState(() => _saving = true);
    final ids = await ref
        .read(workoutsActionsProvider)
        .schedule(at: _at, horses: _horses, distance: _start.distance, comment: _comment.text);
    if (mounted) Navigator.of(context).pop(ids.length);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final byId = {for (final horse in ref.watch(horsesProvider).value ?? const <HorseItem>[]) horse.id: horse};
    final horses = [
      for (final id in _horses)
        if (byId[id] case final horse? when horse.level.canTrain) horse,
    ];
    return AppSheetBody(
      title: l10n.scheduleTitle,
      leading: const AppSheetIcon(Icons.event_outlined),
      footer: AppSheetActions(
        cancelLabel: l10n.cancel,
        onCancel: () => Navigator.of(context).pop(),
        confirmLabel: l10n.scheduleAction,
        confirmIcon: Icons.event_available_outlined,
        loading: _saving,
        onConfirm: _save,
      ),
      children: [
        _Label(l10n.scheduleWhen),
        Row(
          children: [
            Expanded(
              child: _Tile(
                icon: Icons.event_outlined,
                title: scheduleDayLabel(l10n, locale, _at),
                subtitle: DateFormat.MMMEd(locale).format(_at),
                onTap: _pickWhen,
              ),
            ),
            const SizedBox(width: AppSpace.s),
            Expanded(
              child: _Tile(
                icon: Icons.schedule_rounded,
                title: DateFormat.jm(locale).format(_at),
                subtitle: l10n.scheduleHour,
                onTap: _pickWhen,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        _Label(l10n.scheduleHorses, trailing: l10n.scheduleHorsesCount(horses.length, chronoMaxHorses)),
        Wrap(
          spacing: AppSpace.sm,
          runSpacing: AppSpace.sm,
          children: [
            for (final horse in horses)
              _HorseChip(horse: horse, onRemove: () => setState(() => _horses = [..._horses]..remove(horse.id))),
            if (horses.length < chronoMaxHorses) _AddChip(label: l10n.scheduleAddHorse, onTap: _addHorses),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        _Label(l10n.scheduleDistance),
        _Grid(
          children: [
            for (final start in scheduleStarts)
              _Choice(label: startShort(start), selected: start == _start, onTap: () => setState(() => _start = start)),
          ],
        ),
        const SizedBox(height: AppSpace.m),
        AppTextField(label: l10n.scheduleComment, controller: _comment, kind: AppFieldKind.multiline),
        Text(l10n.scheduleCommentHint, style: AppText.small.copyWith(color: colors.muted)),
        if (_error case final error?) ...[
          const SizedBox(height: AppSpace.m),
          Semantics(
            liveRegion: true,
            child: Text(error, style: AppText.small.copyWith(color: colors.error)),
          ),
        ],
      ],
    );
  }
}

// «Hoy», «Mañana» o el día de la semana con la fecha.
String scheduleDayLabel(AppLocalizations l10n, String locale, DateTime at, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  return switch (DateUtils.dateOnly(at).difference(today).inDays) {
    0 => l10n.workoutToday,
    1 => l10n.scheduleTomorrow,
    _ => toBeginningOfSentenceCase(DateFormat.EEEE(locale).format(at)),
  };
}

// «¿Cuándo?» (cuadro 3): el mes, de hoy en adelante, y las horas de la mañana; las que ya pasaron hoy no se eligen.
class _WhenSheet extends StatefulWidget {
  const _WhenSheet({required this.initial});

  final DateTime initial;

  @override
  State<_WhenSheet> createState() => _WhenSheetState();
}

class _WhenSheetState extends State<_WhenSheet> {
  late DateTime _day = DateUtils.dateOnly(widget.initial);
  late TimeOfDay _time = TimeOfDay.fromDateTime(widget.initial);

  DateTime _on(DateTime day, TimeOfDay time) => DateTime(day.year, day.month, day.day, time.hour, time.minute);

  Future<void> _otherTime() async {
    final picked = await showTimePicker(context: context, initialTime: _time);
    if (picked != null && mounted) setState(() => _time = picked);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final hours = [
      for (var hour = _firstHour; hour <= _lastHour; hour++)
        for (var minute = 0; minute < 60; minute += _stepMinutes) TimeOfDay(hour: hour, minute: minute),
    ];
    final chosen = _on(_day, _time);
    final inList = hours.contains(_time);
    return AppSheetBody(
      title: l10n.schedulePickTitle,
      leading: const AppSheetIcon(Icons.event_outlined),
      footer: Row(
        children: [
          Expanded(
            child: AppButton(
              label: l10n.scheduleOtherHour,
              icon: Icons.schedule_rounded,
              variant: AppButtonVariant.outline,
              onPressed: _otherTime,
            ),
          ),
          const SizedBox(width: AppSpace.m),
          Expanded(
            child: AppButton(
              label: l10n.scheduleReady,
              icon: Icons.check_rounded,
              onPressed: chosen.isAfter(now) ? () => Navigator.of(context).pop(chosen) : null,
            ),
          ),
        ],
      ),
      children: [
        AppMonthCalendar(selected: _day, firstDay: now, onSelected: (day) => setState(() => _day = day)),
        const SizedBox(height: AppSpace.m),
        _Label(
          l10n.scheduleHoursFor(scheduleDayLabel(l10n, locale, _day)),
          trailing: inList ? null : DateFormat.jm(locale).format(chosen),
        ),
        _Grid(
          children: [
            for (final time in hours)
              _Choice(
                label: DateFormat.jm(locale).format(_on(_day, time)),
                selected: time == _time,
                onTap: _on(_day, time).isAfter(now) ? () => setState(() => _time = time) : null,
              ),
          ],
        ),
        if (!chosen.isAfter(now)) ...[
          const SizedBox(height: AppSpace.s),
          Text(l10n.schedulePast, style: AppText.small.copyWith(color: colors.error)),
        ],
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.trailing});

  final String text;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final style = AppText.label.copyWith(color: colors.muted);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.sm),
      child: Row(
        children: [
          Expanded(child: Text(text, style: style)),
          if (trailing != null) Text(trailing!, style: style),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: '$title, $subtitle',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.s),
          decoration: BoxDecoration(
            color: colors.screen,
            borderRadius: BorderRadius.circular(AppRadius.field),
            border: Border.all(color: colors.line),
          ),
          child: Row(
            children: [
              Icon(icon, color: colors.primary, size: AppSize.iconSmall),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.label.copyWith(color: colors.ink),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.small.copyWith(color: colors.muted),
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

class _HorseChip extends StatelessWidget {
  const _HorseChip({required this.horse, required this.onRemove});

  final HorseItem horse;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.colors;
    final name = horseName(l10n, horse.name);
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpace.xs, AppSpace.xs, AppSpace.xxs, AppSpace.xs),
      decoration: BoxDecoration(
        color: colors.screen,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: colors.line),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          HorseAvatar(item: horse, size: AppSize.iconXl),
          const SizedBox(width: AppSpace.sm),
          Text(name, style: AppText.chip.copyWith(color: colors.ink)),
          Semantics(
            button: true,
            label: l10n.scheduleRemoveHorse(name),
            excludeSemantics: true,
            child: GestureDetector(
              onTap: onRemove,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
                child: Icon(Icons.close_rounded, size: AppSize.iconM, color: colors.muted),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddChip extends StatelessWidget {
  const _AddChip({required this.label, required this.onTap});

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
          height: AppSize.control,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.m),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: colors.primary),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: AppSize.iconM, color: colors.primary),
              const SizedBox(width: AppSpace.xs),
              Text(label, style: AppText.chip.copyWith(color: colors.primary)),
            ],
          ),
        ),
      ),
    );
  }
}

// Una cuadrícula de 4 columnas: las distancias y las horas.
class _Grid extends StatelessWidget {
  const _Grid({required this.children});

  final List<Widget> children;

  static const _columns = 4;

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppSpace.sm,
    children: [
      for (var i = 0; i < children.length; i += _columns)
        Row(
          spacing: AppSpace.sm,
          children: [
            for (var j = i; j < i + _columns; j++)
              Expanded(child: j < children.length ? children[j] : const SizedBox()),
          ],
        ),
    ],
  );
}

class _Choice extends StatelessWidget {
  const _Choice({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onTap != null;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: AppSize.control,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? colors.primary : colors.screen,
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(color: selected ? colors.primary : colors.line),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: AppText.chip.copyWith(
                color: selected ? colors.onPrimary : (enabled ? colors.ink : colors.outline),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
