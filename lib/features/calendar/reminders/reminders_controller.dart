import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/session/session_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../../workouts/workout_labels.dart';
import '../../workouts/workout_models.dart';
import '../../workouts/workouts_providers.dart';
import '../../workouts/workouts_repository.dart';
import '../scheduled_widgets.dart';
import 'reminder_plan.dart';
import 'reminder_scheduler.dart';

// Los recordatorios del agendado viven con la app (fase 6, 360_RECORDATORIOS_20261210). Salen de los agendados del teléfono
// (drift), no del push: cada vez que cambian (agendar, borrar, ejecutar, la sincronización, un acceso), al cambiar de cuenta o de
// idioma y al volver a la app, se concilian con los que el sistema tiene pendientes. Nunca se cancelan todos al arrancar (el
// error de la 2.3.1): solo se cancela lo que sobra y se programa lo que falta, con ids estables.
//
// Con la app abierta, el aviso no sale como banner: un segundo antes se cancela el del sistema y la app muestra su aviso corto
// (eAuction). Al irse la app a segundo plano, lo cancelado que no pasó vuelve a programarse.

final reminderClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final remindersControllerProvider = Provider<RemindersController>((ref) {
  final controller = RemindersController(ref);
  ref.onDispose(controller.dispose);
  return controller;
});

class RemindersController {
  RemindersController(this._ref) {
    _ref.listen(calendarProvider, (_, _) => refresh());
    _ref.listen(sessionProvider.select((state) => state.isSignedIn ? state.user?.id : null), (_, _) => refresh());
    _ref.listen(localeProvider, (_, _) => refresh());
    _lifecycle = AppLifecycleListener(onResume: _onResume, onPause: _onPause, onHide: _onPause);
    unawaited(_start());
  }

  // Lo que se adelanta el aviso corto al del sistema, para cancelarlo antes de que suene.
  static const _foregroundLead = Duration(seconds: 1);

  final Ref _ref;
  late final AppLifecycleListener _lifecycle;
  final _taps = StreamController<String>.broadcast();
  final _foreground = StreamController<PlannedReminder>.broadcast();
  // Cuántos avisos tiene programados el teléfono ahora: la hoja del permiso se ofrece cuando hay alguno.
  final planned = ValueNotifier<int>(0);
  // Los avisos que ya se mostraron como aviso corto: no se vuelven a programar mientras la app siga abierta.
  final _handled = <int>{};
  List<PlannedReminder> _plan = const [];
  Timer? _timer;
  Future<void> _run = Future.value();
  bool _dirty = false;
  bool _disposed = false;
  // Un toque que llegó antes de que alguien escuchara (la app se abrió con el aviso).
  String? _pendingTap;
  // El idioma con el que se preparó el canal: se rehace al cambiarlo.
  String? _channelLocale;

  ReminderScheduler get _scheduler => _ref.read(reminderSchedulerProvider);
  DateTime _now() => _ref.read(reminderClockProvider)();

  /// La llave del agendado de cada aviso tocado (el del sistema o el «Abrir» del aviso corto).
  Stream<String> get taps => _taps.stream;

  /// Los avisos que llegan con la app a la vista.
  Stream<PlannedReminder> get foreground => _foreground.stream;

  /// El toque con el que se abrió la app, una sola vez.
  String? takePendingTap() {
    final key = _pendingTap;
    _pendingTap = null;
    return key;
  }

  void open(String key) => _taps.add(key);

  Future<void> _start() async {
    try {
      await _scheduler.init(_onTap);
      final key = PlannedReminder.keyOf(await _scheduler.launchPayload());
      if (key != null) {
        // Si el anfitrión ya escucha, se entrega; si no, lo toma al montarse.
        _taps.hasListener ? _taps.add(key) : _pendingTap = key;
      }
    } on Object catch (error) {
      debugPrint('Reminders => no se pudo iniciar: $error');
    }
    refresh();
  }

  void _onTap(String? payload) {
    final key = PlannedReminder.keyOf(payload);
    if (key != null) _taps.add(key);
  }

  /// Vuelve a conciliar; las llamadas seguidas se juntan en una.
  void refresh() {
    if (_disposed || _dirty) return;
    _dirty = true;
    _run = _run.then((_) async {
      _dirty = false;
      if (_disposed) return;
      try {
        await _reconcile();
      } on Object catch (error) {
        debugPrint('Reminders => no se pudo conciliar: $error');
      }
    });
  }

  /// Espera a que termine lo pendiente (pruebas).
  @visibleForTesting
  Future<void> get settled async {
    while (true) {
      final run = _run;
      await run;
      if (identical(run, _run) && !_dirty) return;
    }
  }

  Future<void> _reconcile() async {
    final session = _ref.read(sessionProvider);
    final calendar = _ref.read(calendarProvider);
    // Mientras el calendario carga, no se toca nada: cancelar ahora borraría avisos buenos.
    if (session.isSignedIn && !calendar.hasValue) return;
    final items = session.isSignedIn ? calendar.value! : const <WorkoutItem>[];
    final l10n = lookupAppLocalizations(_ref.read(localeProvider));
    final locale = _ref.read(localeProvider).toString();
    // El canal, antes de todo aviso y también sin sesión: el push lo necesita aunque no haya recordatorios.
    if (_channelLocale != locale) {
      try {
        await _scheduler.prepareChannel(name: l10n.reminderChannel, hint: l10n.reminderChannelHint);
        _channelLocale = locale;
      } on Object catch (error) {
        // Sin el canal, el aviso se crea al programarse: los recordatorios siguen.
        debugPrint('Reminders => no se pudo preparar el canal: $error');
      }
    }
    final exact = await _scheduler.canExact() ?? false;
    final plan = [
      for (final reminder in planReminders(
        entries: CalendarEntry.group(items.where((item) => WorkoutsRepository.scheduled(item.workout))),
        now: _now(),
        soonTitle: l10n.reminderSoonTitle,
        nowTitle: l10n.reminderNowTitle,
        describe: (entry) => _describe(l10n, locale, entry),
        exact: exact,
      ))
        if (!_handled.contains(reminder.id)) reminder,
    ];
    final wanted = {for (final reminder in plan) reminder.id: reminder};
    final kept = <int>{};
    for (final (:id, :payload) in await _scheduler.pending()) {
      if (PlannedReminder.keyOf(payload) == null) continue;
      if (wanted[id]?.payload == payload) {
        kept.add(id);
      } else {
        await _scheduler.cancel(id);
      }
    }
    for (final reminder in plan) {
      if (kept.contains(reminder.id)) continue;
      await _scheduler.schedule(reminder, channelName: l10n.reminderChannel, channelHint: l10n.reminderChannelHint);
    }
    if (_disposed) return;
    _plan = plan;
    planned.value = plan.length;
    _arm();
  }

  // «Luna Tormenta, Bravo Real · 4 furlongs · 6:30 a. m.»: los caballos a los que tengo acceso, la distancia y la hora del lugar.
  static String _describe(AppLocalizations l10n, String locale, CalendarEntry entry) {
    final first = entry.first;
    return [
      scheduledHorseNames(l10n, entry.followed),
      if (workoutStart(first).isNotEmpty) l10n.workoutDistanceValue(workoutStart(first)),
      if (first.date != null) DateFormat.jm(locale).format(first.date!),
    ].join(' · ');
  }

  bool get _resumed => WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  // Con la app a la vista, el reloj del próximo aviso.
  void _arm() {
    _timer?.cancel();
    if (_disposed || !_resumed) return;
    final now = _now();
    final next = _plan.where((reminder) => !_handled.contains(reminder.id)).firstOrNull;
    if (next == null) return;
    final wait = next.at.difference(now) - _foregroundLead;
    _timer = Timer(wait.isNegative ? Duration.zero : wait, () => unawaited(_fire(next)));
  }

  Future<void> _fire(PlannedReminder reminder) async {
    if (_disposed) return;
    if (!_resumed) return;
    _handled.add(reminder.id);
    await _scheduler.cancel(reminder.id);
    _foreground.add(reminder);
    _arm();
  }

  void _onResume() {
    _handled.clear();
    refresh();
  }

  // A segundo plano: lo que se canceló por el aviso corto y aún no pasó vuelve al sistema.
  void _onPause() {
    _timer?.cancel();
    _handled.removeWhere((id) => _plan.any((reminder) => reminder.id == id && reminder.at.isAfter(_now())));
    refresh();
  }

  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _lifecycle.dispose();
    unawaited(_taps.close());
    unawaited(_foreground.close());
    planned.dispose();
  }
}
