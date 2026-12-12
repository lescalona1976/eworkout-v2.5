import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/router.dart';
import '../../core/api/api_client.dart';
import '../../core/session/session_controller.dart';
import '../../core/sync/sync_controller.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import '../chronometer/chrono_request.dart';
import '../chronometer/chronometer_controller.dart';
import '../live/live_now.dart';
import '../live/live_widgets.dart';
import 'app_icon_badge.dart';
import 'notifications_providers.dart';
import 'open_notification.dart';
import 'push_service.dart';

/// Vuelve a mirar el permiso y registrar el teléfono: lo pide la hoja «¿Te avisamos?» cuando el usuario dice que sí.
final pushRecheckProvider = NotifierProvider<PushRecheck, int>(PushRecheck.new);

class PushRecheck extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

// El anfitrión del push (fase 6, tramo 3b; maqueta del 11-Dic), sobre toda la app como `PushHost` de eAuction 2.0:
// - **El FID,** al entrar con el permiso dado y cada vez que Firebase lo cambia, con `PUT /me/push-token`. Al salir, el API lo
//   borra (logout). El permiso lo pide la hoja única de los recordatorios (`askReminders`, decisión 2).
// - **El token de la 2.3.1** de este teléfono lo borra el API al guardar el FID (hallazgo 3): `deleteToken` no sirve con el FID.
// - **Con la app abierta** (cuadro 5): sincroniza ya y muestra el aviso corto en el idioma de la app, con «Abrir»; arriba con el
//   cronómetro corriendo.
// - **Al tocar** (cuadros 3 y 4): sincroniza y abre el agendado en el cronómetro, o el trabajo en el carrusel. Antes de entrar,
//   el toque espera. El «en vivo» (fase 7) abre el visor. Abre con `openWorkoutNotice`, lo mismo que la bandeja, y marca leída su fila (tramo 3c).
class PushHost extends ConsumerStatefulWidget {
  const PushHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<PushHost> createState() => _PushHostState();
}

class _PushHostState extends ConsumerState<PushHost> {
  static const _outside = {
    AppRoutes.splash,
    AppRoutes.welcome,
    AppRoutes.login,
    AppRoutes.register,
    AppRoutes.forgotPassword,
    AppRoutes.verifyEmail,
  };

  late final GoRouter _router = ref.read(routerProvider);
  final _subscriptions = <StreamSubscription<Object>>[];
  // El registro de esta sesión ya se hizo: se repite al volver a entrar o al dar el permiso.
  bool _ready = false;
  bool _busy = false;
  PushMessage? _pendingOpen;

  PushService get _push => ref.read(pushServiceProvider);

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_later);
    final push = ref.read(pushServiceProvider);
    _subscriptions
      ..add(push.foreground.listen(_onForeground))
      ..add(push.opened.listen(_onOpened))
      ..add(push.registrations.listen(_saveToken));
    unawaited(
      push.initialMessage().then((message) => message == null ? null : _onOpened(message)).catchError((Object error) {
        debugPrint('PushHost.initialMessage => $error');
      }),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_later);
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    super.dispose();
  }

  String get _path => _router.routerDelegate.currentConfiguration.uri.path;
  bool get _inside => ref.read(sessionProvider).isSignedIn && !_outside.contains(_path);

  @override
  Widget build(BuildContext context) {
    ref.listen<bool>(sessionProvider.select((session) => session.isSignedIn), (_, signedIn) {
      if (!signedIn) {
        _ready = false;
        // El toque de otra cuenta no se abre en esta, ni queda su número en el ícono.
        _pendingOpen = null;
        unawaited(ref.read(appIconBadgeProvider).set(0));
      }
      _later();
    });
    // El número del ícono, el mismo de Más. Sin respuesta (null, sin red) no se toca: mejor el último que uno falso.
    ref.listen<AsyncValue<int?>>(unreadNotificationsProvider, (_, next) {
      final unread = next.value;
      if (next.isLoading || unread == null) return;
      unawaited(ref.read(appIconBadgeProvider).set(unread));
    });
    ref.listen<int>(pushRecheckProvider, (_, _) {
      _ready = false;
      _later();
    });
    return widget.child;
  }

  // El router avisa antes de que el Navigator ponga las páginas nuevas (eAuction, 16-Nov): se espera al fin del cuadro.
  void _later() => unawaited(WidgetsBinding.instance.endOfFrame.then((_) => _check()));

  Future<void> _check() async {
    if (!mounted || _busy || !_inside) return;
    final pending = _pendingOpen;
    if (pending != null) {
      _pendingOpen = null;
      unawaited(_open(pending));
    }
    if (_ready) return;
    _busy = true;
    try {
      if (await _push.permission() != PushPermission.granted) return;
      // El FID llega por `registrations` y se guarda allí.
      await _push.register();
      _ready = true;
    } on Object catch (error) {
      debugPrint('PushHost.check => $error');
    } finally {
      _busy = false;
    }
  }

  Future<void> _saveToken(String token) async {
    if (!ref.read(sessionProvider).isSignedIn) return;
    try {
      await ref.read(apiClientProvider).put('/me/push-token', body: {'fcmToken': token});
    } on Object catch (error) {
      // Se vuelve a intentar en la próxima entrada o renovación.
      debugPrint('PushHost.saveToken => $error');
    }
  }

  void _onForeground(PushMessage message) {
    if (!_inside) return;
    if (message.isLive) {
      unawaited(ref.read(liveNowProvider.notifier).refresh());
      // Ya la está mirando.
      if (topPath(_router) == AppRoutes.live(message.idLive)) return;
    }
    // Lo nuevo baja ya: el agendado aparece en el Calendario y sus recordatorios se programan.
    unawaited(ref.read(syncControllerProvider.notifier).sync());
    // Y su fila nueva en la bandeja: el número de Más se recuenta (tramo 3c).
    ref.invalidate(unreadNotificationsProvider);
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final running = ref.read(chronoPhaseProvider) == ChronometerPhase.running;
    showAppToast(
      context,
      _describe(l10n, Localizations.localeOf(context).toString(), message),
      icon: message.isLive ? liveIcon : Icons.notifications_active_outlined,
      long: true,
      actionLabel: message.known ? l10n.reminderOpen : null,
      onAction: message.known ? () => unawaited(_open(message)) : null,
      top: running && _path == AppRoutes.home,
    );
  }

  // «Karla Mora agendó un trabajo · Luna Tormenta · sáb 12, 6:30 a. m.», en el idioma de la app (decisión 1 de la maqueta: el
  // del sistema queda en inglés, como lo escribe el API). Lo desconocido va con el texto del API.
  static String _describe(AppLocalizations l10n, String locale, PushMessage message) {
    if (!message.known) return [?message.title, ?message.body].where((part) => part.isNotEmpty).join(' · ');
    final who = message.byName.isEmpty ? null : message.byName;
    // «Iván Solís está por cronometrar · Luna Tormenta».
    if (message.isLive) {
      final name = who ?? l10n.pushSomeone;
      return [
        message.timing ? l10n.livePushRunning(name) : l10n.livePushReady(name),
        if (message.horseName.isNotEmpty) message.horseName,
      ].join(' · ');
    }
    final date = message.date;
    return [
      message.type == PushType.scheduled
          ? l10n.pushScheduledBy(who ?? l10n.pushSomeone)
          : l10n.pushExecutedBy(who ?? l10n.pushSomeone),
      if (message.horseName.isNotEmpty) message.horseName,
      if (date != null) '${DateFormat.MMMEd(locale).format(date)}, ${DateFormat.jm(locale).format(date)}',
    ].join(' · ');
  }

  // Tocado en el sistema: se abre en cuanto la app esté adentro y con sesión.
  void _onOpened(PushMessage message) {
    if (!message.known) return;
    if (_inside) {
      unawaited(_open(message));
    } else {
      _pendingOpen = message;
    }
  }

  Future<void> _open(PushMessage message) async {
    // Un cuadro más: la navegación del arranque ya terminó.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    // Su fila de la bandeja queda leída (tramo 3c), y se abre lo mismo que desde la bandeja.
    unawaited(markNoticeRead(ref, message.idNotification));
    await openWorkoutNotice(ref, _router, message, stillHere: () => mounted && _inside);
  }
}
