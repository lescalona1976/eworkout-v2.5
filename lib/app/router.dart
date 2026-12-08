import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/chronometer/chronometer_screen.dart';
import '../l10n/app_localizations.dart';
import 'shell/home_shell.dart';
import 'shell/placeholder_screen.dart';

// Todas las rutas de la app, en un solo lugar. Provisional: la navegación final (acceso, qué abre la primera pestaña, dónde
// vive el cronómetro) sigue abierta y se fija con su maqueta.
abstract final class AppRoutes {
  // Las cinco pestañas de la barra de abajo.
  static const home = '/home';
  static const horses = '/horses';
  static const trends = '/trends';
  static const calendar = '/calendar';
  static const more = '/more';
  // El cronómetro a pantalla completa, fuera de la barra.
  static const chronometer = '/chronometer';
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
GoRouter buildRouter({String initialLocation = AppRoutes.home, GlobalKey<NavigatorState>? navigatorKey}) => GoRouter(
  navigatorKey: navigatorKey ?? rootNavigatorKey,
  initialLocation: initialLocation,
  routes: [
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
