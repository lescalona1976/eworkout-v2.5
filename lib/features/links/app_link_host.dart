import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/router.dart';
import '../../core/session/session_controller.dart';
import '../../design/widgets/app_toast.dart';
import '../../l10n/app_localizations.dart';
import 'app_link.dart';
import 'pending_link.dart';

// Abre los enlaces que llegan de afuera (360_ENLACE_CABALLO_20261214), montado una sola vez sobre toda la app, como `AppLinkHost`
// de eAuction 2.0. Espera a que la app esté adentro y con sesión: un enlace del arranque, de la bienvenida o del inicio de sesión
// no se pierde. eWorkout no tiene invitado: sin sesión, avisa una vez que hay que entrar y lo abre después.
class AppLinkHost extends ConsumerStatefulWidget {
  const AppLinkHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLinkHost> createState() => _AppLinkHostState();
}

class _AppLinkHostState extends ConsumerState<AppLinkHost> {
  late final GoRouter _router = ref.read(routerProvider);
  bool _busy = false;
  // El enlace por el que ya se avisó que hay que entrar: no se repite en cada cambio de pantalla.
  Uri? _askedToSignIn;

  @override
  void initState() {
    super.initState();
    _router.routerDelegate.addListener(_later);
    WidgetsBinding.instance.addPostFrameCallback((_) => _open());
  }

  @override
  void dispose() {
    _router.routerDelegate.removeListener(_later);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Uri?>(pendingLinkProvider, (previous, next) {
      if (next != null) _later();
    });
    ref.listen<bool>(sessionProvider.select((session) => session.isSignedIn), (previous, next) => _later());
    return widget.child;
  }

  String get _path => _router.routerDelegate.currentConfiguration.uri.path;

  // El router avisa antes de que el Navigator ponga las páginas nuevas: se espera al fin del cuadro (eAuction, 16-Nov).
  void _later() => unawaited(WidgetsBinding.instance.endOfFrame.then((_) => _open()));

  Future<void> _open() async {
    if (_busy || !mounted) return;
    final uri = ref.read(pendingLinkProvider);
    if (uri == null) return;
    final context = rootNavigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final link = AppLink.parse(uri);
    final pending = ref.read(pendingLinkProvider.notifier);
    if (link == null) {
      pending.clear();
      return;
    }
    final signedIn = ref.read(sessionProvider).isSignedIn;
    final outside = AppRoutes.public.contains(_path);
    if (link is! WebLink && !signedIn) {
      // En el login o el registro: se avisa una vez y el enlace espera.
      if (outside && _path != AppRoutes.splash && _path != AppRoutes.welcome && _askedToSignIn != uri) {
        _askedToSignIn = uri;
        final l10n = AppLocalizations.of(context);
        final text = link is WorkoutShareLink ? l10n.linkSignInToReceiveWorkout : l10n.linkSignInToReceive;
        showAppToast(context, text, icon: Icons.lock_outline_rounded, long: true);
      }
      return;
    }
    if (outside) return;
    _busy = true;
    try {
      pending.clear();
      switch (link) {
        case HorseShareLink():
          unawaited(_router.push(link.route));
        case LegacyHorseShareLink():
          unawaited(_router.push(link.route));
        case WorkoutShareLink():
          unawaited(_router.push(link.route));
        case WebLink(:final uri):
          await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
      }
    } finally {
      _busy = false;
    }
  }
}
