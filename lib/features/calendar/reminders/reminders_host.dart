import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/session/session_controller.dart';
import '../../../core/storage/preferences.dart';
import '../../../design/tokens.dart';
import '../../../design/widgets/app_sheet.dart';
import '../../../design/widgets/app_toast.dart';
import '../../../l10n/app_localizations.dart';
import '../../chronometer/chrono_request.dart';
import '../../notifications/open_notification.dart';
import '../../notifications/push_host.dart';
import '../../chronometer/chronometer_controller.dart';
import '../../workouts/workout_models.dart';
import '../../workouts/workouts_providers.dart';
import 'reminder_plan.dart';
import 'reminder_scheduler.dart';
import 'reminders_controller.dart';

// El anfitrión de los recordatorios (fase 6; maqueta de los recordatorios, 10-Dic), sobre toda la app como `PushHost` de eAuction:
// - abre el aviso tocado: a quien agendó, el cronómetro; a los demás, el Calendario en su día (Luis, 12-Dic), o el visor si ya va en vivo; si ya se hizo, el
//   trabajo en el carrusel, y si se borró, el Calendario;
// - con la app abierta, el aviso corto con «Abrir»; con el cronómetro corriendo, arriba (cuadro 5);
// - la hoja del permiso, una sola para los recordatorios y el push (tramo 3b, decisión 2 del 11-Dic, como eAuction): una vez por
//   teléfono, en el primer momento tranquilo después de entrar (el cronómetro en reposo, el Calendario o Caballos).
class RemindersHost extends ConsumerStatefulWidget {
  const RemindersHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<RemindersHost> createState() => _RemindersHostState();
}

class _RemindersHostState extends ConsumerState<RemindersHost> {
  // Fuera de la sesión no se abre nada: el aviso espera a que se entre.
  static const _outside = {
    AppRoutes.splash,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
    AppRoutes.verifyEmail,
  };

  late final RemindersController _controller = ref.read(remindersControllerProvider);
  late final GoRouter _router = ref.read(routerProvider);
  final _subscriptions = <StreamSubscription<Object>>[];
  String? _pendingOpen;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _pendingOpen = _controller.takePendingTap();
    _subscriptions
      ..add(_controller.taps.listen(_onTap))
      ..add(_controller.foreground.listen(_onForeground));
    _controller.planned.addListener(_check);
    _router.routerDelegate.addListener(_later);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _controller.planned.removeListener(_check);
    _router.routerDelegate.removeListener(_later);
    super.dispose();
  }

  String get _path => _router.routerDelegate.currentConfiguration.uri.path;
  bool get _inside => ref.read(sessionProvider).isSignedIn && !_outside.contains(_path);

  // El router avisa antes de que el Navigator ponga las páginas nuevas: una hoja abierta en ese instante se cerraría con la página
  // que se va (eAuction, 16-Nov). Ahora que la hoja sale al entrar, se espera al fin del cuadro.
  void _later() => unawaited(WidgetsBinding.instance.endOfFrame.then((_) => _check()));

  void _onTap(String key) {
    _pendingOpen = key;
    _check();
  }

  // Lo pendiente, cuando se puede: primero abrir el aviso tocado; si no, ofrecer el permiso.
  void _check() {
    if (!mounted || !_inside) return;
    final key = _pendingOpen;
    if (key != null) {
      _pendingOpen = null;
      unawaited(_open(key));
      return;
    }
    unawaited(_maybeAsk());
  }

  Future<void> _open(String key) async {
    // Un cuadro más: la navegación del arranque ya terminó.
    await WidgetsBinding.instance.endOfFrame;
    List<WorkoutItem> items;
    try {
      items = await ref.read(calendarProvider.future);
    } on Object {
      items = const [];
    }
    if (!mounted) return;
    final entry = CalendarEntry.group(items).where((entry) => entry.key == key).firstOrNull;
    if (entry != null && entry.runsDirectly) {
      ref.read(chronoRequestProvider.notifier).send(ChronoRequest(scheduled: entry));
      _router.go(AppRoutes.home);
      return;
    }
    if (entry != null && await openScheduledLive(ref, _router, entry, stillHere: () => mounted && _inside)) return;
    final done = entry != null && !entry.scheduled ? entry.first : null;
    if (done != null) {
      // Sin esperar: el futuro de `push` termina al volver.
      unawaited(_router.push(AppRoutes.workoutsOf(idHorse: done.workout.idHorse, id: done.id)));
      return;
    }
    // Lo agendó otro, o se borró: el Calendario, en su día si se sabe.
    _router.go(AppRoutes.calendarDay(entry?.day));
  }

  void _onForeground(PlannedReminder reminder) {
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted || !_inside) return;
    final l10n = AppLocalizations.of(context);
    final running = ref.read(chronoPhaseProvider) == ChronometerPhase.running;
    showAppToast(
      context,
      '${reminder.title} · ${reminder.body}',
      icon: Icons.notifications_active_outlined,
      long: true,
      actionLabel: l10n.reminderOpen,
      onAction: () => _controller.open(reminder.key),
      top: running && _path == AppRoutes.home,
    );
  }

  Future<void> _maybeAsk() async {
    if (_asking || ref.read(preferencesProvider).remindersAsked) return;
    final calm = switch (_path) {
      AppRoutes.home => ref.read(chronoPhaseProvider) == ChronometerPhase.ready,
      AppRoutes.calendar || AppRoutes.horses => true,
      _ => false,
    };
    // Con otra hoja o pantalla encima, no.
    final covered = rootNavigatorKey.currentState?.canPop() ?? true;
    if (!calm || covered) return;
    final context = rootNavigatorKey.currentContext;
    if (context == null) return;
    _asking = true;
    try {
      await askReminders(context, ref);
    } finally {
      _asking = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Al entrar o salir de la cuenta, y al cambiar el cronómetro de fase, se mira de nuevo.
    ref.listen(sessionProvider.select((state) => state.isSignedIn), (_, _) => _later());
    ref.listen(chronoPhaseProvider, (_, _) => _check());
    return widget.child;
  }
}

/// La hoja previa «¿Te avisamos?», para los recordatorios y el push (maqueta del push, cuadro 1) y, en Android 12 o más, la de la
/// hora exacta (maqueta de los recordatorios, cuadro 2). Cada una sale una sola vez por teléfono; si el permiso ya está dado, no
/// sale. Después de agendar y desde el anfitrión.
Future<void> askReminders(BuildContext context, WidgetRef ref) async {
  // Agendar y el anfitrión pueden llegar a la vez: una sola hoja.
  if (_askingReminders) return;
  _askingReminders = true;
  try {
    await _askReminders(context, ref);
  } finally {
    _askingReminders = false;
  }
}

bool _askingReminders = false;

Future<void> _askReminders(BuildContext context, WidgetRef ref) async {
  final store = ref.read(preferencesProvider);
  final scheduler = ref.read(reminderSchedulerProvider);
  final controller = ref.read(remindersControllerProvider);
  if (!store.remindersAsked) {
    final access = await scheduler.access();
    if (access == ReminderAccess.granted) {
      await store.setRemindersAsked();
    } else {
      // Se marca antes de mostrarla (eAuction): si la app se cierra con la hoja abierta, no vuelve a salir.
      await store.setRemindersAsked();
      if (!context.mounted) return;
      final allow = await _showAsk(context);
      if (allow != true) return;
      final granted = await scheduler.request();
      controller.refresh();
      if (!granted) return;
      // El mismo permiso del sistema sirve para el push: el teléfono se registra ya.
      ref.read(pushRecheckProvider.notifier).bump();
    }
  }
  if (!Platform.isAndroid || store.exactAlarmAsked) return;
  if (await scheduler.canExact() != false) return;
  await store.setExactAlarmAsked();
  if (!context.mounted) return;
  final open = await _showExact(context);
  if (open == true) await scheduler.requestExact();
  controller.refresh();
}

Future<bool?> _showAsk(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<bool>(
    context: context,
    builder: (sheet) => AppSheetBody(
      title: l10n.reminderAskTitle,
      message: l10n.reminderAskBody,
      leading: const AppSheetIcon(Icons.notifications_none_rounded),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpace.s),
          decoration: BoxDecoration(
            color: sheet.colors.surfaceLow,
            borderRadius: BorderRadius.circular(AppRadius.field),
          ),
          child: Row(
            children: [
              const AppSheetIcon(Icons.notifications_active_outlined),
              const SizedBox(width: AppSpace.s),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.reminderAskOption, style: AppText.label.copyWith(color: sheet.colors.ink)),
                    Text(l10n.reminderAskOptionHint, style: AppText.small.copyWith(color: sheet.colors.muted)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpace.m),
        AppSheetActions(
          cancelLabel: l10n.reminderAskLater,
          onCancel: () => Navigator.of(sheet).pop(false),
          confirmLabel: l10n.reminderAskAllow,
          confirmIcon: Icons.check_rounded,
          onConfirm: () => Navigator.of(sheet).pop(true),
        ),
      ],
    ),
  );
}

Future<bool?> _showExact(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showAppSheet<bool>(
    context: context,
    builder: (sheet) => AppSheetBody(
      title: l10n.reminderExactTitle,
      message: l10n.reminderExactBody,
      leading: const AppSheetIcon(Icons.alarm_rounded),
      children: [
        AppSheetActions(
          cancelLabel: l10n.reminderAskLater,
          onCancel: () => Navigator.of(sheet).pop(false),
          confirmLabel: l10n.reminderExactOpen,
          confirmIcon: Icons.settings_outlined,
          onConfirm: () => Navigator.of(sheet).pop(true),
        ),
      ],
    ),
  );
}
