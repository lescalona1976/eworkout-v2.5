import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/session/session_controller.dart';
import '../features/chronometer/chronometer_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../l10n/app_localizations.dart';
import 'shell/home_shell.dart';
import 'shell/placeholder_screen.dart';

// Todas las rutas de la app, en un solo lugar. El arranque y el acceso, los de eAuction (maquetas 4 y 5); qué abre la primera
// pestaña y dónde vive el cronómetro siguen abiertos y se fijan con su maqueta.
abstract final class AppRoutes {
  static const splash = '/';
  static const welcome = '/welcome';
  static const login = '/login';

  // Las cinco pestañas de la barra de abajo.
  static const home = '/home';
  static const horses = '/horses';
  static const trends = '/trends';
  static const calendar = '/calendar';
  static const more = '/more';
  // El cronómetro a pantalla completa, fuera de la barra.
  static const chronometer = '/chronometer';

  // A dónde se va al salir de la bienvenida, o directo si está apagada (eAuction, `afterWelcome`): con sesión, adentro; sin ella
  // o bloqueada con Face ID, al login. En eWorkout no hay invitado.
  static String afterWelcome(SessionStatus status) => status == SessionStatus.signedIn ? home : login;
}

// La llave del navegador raíz: las hojas y los avisos globales se muestran sobre ella.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = buildRouter();
  ref.onDispose(router.dispose);
  return router;
});

// Una rama de la barra con su pantalla provisional, titulada desde l10n.
StatefulShellBranch _branch(String path, String Function(AppLocalizations l10n) title) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (context, state) => PlaceholderScreen(title: title(AppLocalizations.of(context))),
    ),
  ],
);

// Las pruebas lo arman empezando en la pantalla que necesitan.
GoRouter buildRouter({String initialLocation = AppRoutes.splash, GlobalKey<NavigatorState>? navigatorKey}) => GoRouter(
  navigatorKey: navigatorKey ?? rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
    GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
    GoRoute(path: AppRoutes.welcome, builder: (context, state) => const OnboardingScreen()),
    // Provisional en esta fase: el login llega con su pantalla en la fase 3.
    GoRoute(
      path: AppRoutes.login,
      builder: (context, state) => PlaceholderScreen(title: AppLocalizations.of(context).signInTitle),
    ),
    // Las cinco pestañas: cada rama guarda su pila y su estado.
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => HomeShell(shell: shell),
      branches: [
        _branch(AppRoutes.home, (l10n) => l10n.navChronometer),
        _branch(AppRoutes.horses, (l10n) => l10n.navHorses),
        _branch(AppRoutes.trends, (l10n) => l10n.navTrends),
        _branch(AppRoutes.calendar, (l10n) => l10n.navCalendar),
        _branch(AppRoutes.more, (l10n) => l10n.navMore),
      ],
    ),
    GoRoute(path: AppRoutes.chronometer, builder: (context, state) => const ChronometerScreen()),
  ],
);
