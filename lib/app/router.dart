import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/session/session_controller.dart';
import '../features/auth/auth_models.dart';
import '../features/auth/screens/forgot_password_screen.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/register_screen.dart';
import '../features/auth/screens/verify_email_screen.dart';
import '../features/chronometer/chronometer_screen.dart';
import '../features/more/screens/about_screen.dart';
import '../features/more/screens/chronometer_preferences_screen.dart';
import '../features/more/screens/devices_screen.dart';
import '../features/more/screens/more_screen.dart';
import '../features/more/screens/permissions_screen.dart';
import '../features/more/screens/profile_screen.dart';
import '../features/more/screens/support_screen.dart';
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
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';

  // Las cinco pestañas de la barra de abajo.
  static const home = '/home';
  static const horses = '/horses';
  static const trends = '/trends';
  static const calendar = '/calendar';
  static const more = '/more';
  // Las páginas de Más, dentro de su pestaña (como eAuction): la barra de abajo sigue a la vista.
  static const moreProfile = '/more/profile';
  static const moreDevices = '/more/devices';
  static const moreChronometer = '/more/chronometer';
  static const morePermissions = '/more/permissions';
  static const moreAbout = '/more/about';
  static const moreSupport = '/more/support';
  // El cronómetro a pantalla completa, fuera de la barra.
  static const chronometer = '/chronometer';

  // A dónde se va al salir de la bienvenida, o directo si está apagada (eAuction, `afterWelcome`): con sesión, adentro; sin ella
  // o bloqueada con Face ID, al login. En eWorkout no hay invitado.
  static String afterWelcome(SessionStatus status) => status == SessionStatus.signedIn ? home : login;

  // Las que se ven sin sesión.
  static const public = {splash, welcome, login, register, forgotPassword, verifyEmail};

  // La guardia: sin invitado, una ruta interna sin sesión (o bloqueada con Face ID) lleva al login. Mientras el arranque
  // restaura la sesión (`unknown`) no se mueve nada.
  static String? guard(SessionStatus status, String path) {
    final out = status == SessionStatus.signedOut || status == SessionStatus.locked;
    return out && !public.contains(path) ? login : null;
  }
}

// Avisa al router cuando cambia el estado de la sesión, para que la guardia vuelva a mirar (al cerrar sesión, al expulsar).
class _SessionListenable extends ChangeNotifier {
  _SessionListenable(this._ref) {
    _ref.listen<SessionStatus>(sessionProvider.select((state) => state.status), (_, _) => notifyListeners());
  }

  final Ref _ref;

  SessionStatus get status => _ref.read(sessionProvider).status;
}

// La llave del navegador raíz: las hojas y los avisos globales se muestran sobre ella.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = buildRouter(ref: ref);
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

// Las pruebas lo arman empezando en la pantalla que necesitan. Con `ref`, lleva la guardia de la sesión.
GoRouter buildRouter({String initialLocation = AppRoutes.splash, GlobalKey<NavigatorState>? navigatorKey, Ref? ref}) {
  final session = ref == null ? null : _SessionListenable(ref);
  if (session != null) ref!.onDispose(session.dispose);
  return GoRouter(
    navigatorKey: navigatorKey ?? rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: session,
    redirect: session == null ? null : (context, state) => AppRoutes.guard(session.status, state.uri.path),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashScreen()),
      GoRoute(path: AppRoutes.welcome, builder: (context, state) => const OnboardingScreen()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginScreen()),
      GoRoute(path: AppRoutes.register, builder: (context, state) => const RegisterScreen()),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) =>
            ForgotPasswordScreen(initialEmail: state.extra is String ? state.extra! as String : ''),
      ),
      // Llega con el correo por verificar. Sin él (por ejemplo, tras reiniciar en desarrollo) no hay qué verificar: al login.
      GoRoute(
        path: AppRoutes.verifyEmail,
        redirect: (context, state) => state.extra is PendingVerification ? null : AppRoutes.login,
        builder: (context, state) => VerifyEmailScreen(pending: state.extra! as PendingVerification),
      ),
      // Las cinco pestañas: cada rama guarda su pila y su estado.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          _branch(AppRoutes.home, (l10n) => l10n.navChronometer),
          _branch(AppRoutes.horses, (l10n) => l10n.navHorses),
          _branch(AppRoutes.trends, (l10n) => l10n.navTrends),
          _branch(AppRoutes.calendar, (l10n) => l10n.navCalendar),
          // Más (tramo 2, maqueta del 8-Dic), con sus páginas como en eAuction.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => const MoreScreen(),
                routes: [
                  GoRoute(path: 'profile', builder: (context, state) => const ProfileScreen()),
                  GoRoute(path: 'devices', builder: (context, state) => const DevicesScreen()),
                  GoRoute(path: 'chronometer', builder: (context, state) => const ChronometerPreferencesScreen()),
                  GoRoute(path: 'permissions', builder: (context, state) => const PermissionsScreen()),
                  GoRoute(path: 'about', builder: (context, state) => const AboutScreen()),
                  GoRoute(path: 'support', builder: (context, state) => const SupportScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(path: AppRoutes.chronometer, builder: (context, state) => const ChronometerScreen()),
    ],
  );
}
