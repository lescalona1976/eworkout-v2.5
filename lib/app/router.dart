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
import '../features/workouts/screens/workout_receive_screen.dart';
import '../features/workouts/screens/workouts_screen.dart';
import '../features/live/live_viewer_screen.dart';
import '../features/horses/horses_api.dart';
import '../features/horses/screens/horse_detail_screen.dart';
import '../features/horses/screens/horse_form_screen.dart';
import '../features/horses/screens/horse_users_screen.dart';
import '../features/horses/screens/horses_screen.dart';
import '../features/horses/screens/pending_screen.dart';
import '../features/horses/screens/share_receive_screen.dart';
import '../features/more/screens/about_screen.dart';
import '../features/more/screens/chronometer_preferences_screen.dart';
import '../features/more/screens/devices_screen.dart';
import '../features/more/screens/more_screen.dart';
import '../features/more/screens/permissions_screen.dart';
import '../features/more/screens/profile_screen.dart';
import '../features/more/screens/support_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/notifications/notification_center_screen.dart';
import 'shell/home_shell.dart';
import '../features/calendar/calendar_screen.dart';
import '../features/trends/trends_screen.dart';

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
  static String calendarDay(DateTime? day) => day == null
      ? calendar
      : Uri(path: calendar, queryParameters: {'day': day.toIso8601String().substring(0, 10)}).toString();
  static const more = '/more';
  // Las páginas de Más, dentro de su pestaña (como eAuction): la barra de abajo sigue a la vista.
  static const moreProfile = '/more/profile';
  static const moreDevices = '/more/devices';
  static const moreChronometer = '/more/chronometer';
  static const morePermissions = '/more/permissions';
  static const moreAbout = '/more/about';
  static const moreSupport = '/more/support';
  // La bandeja (tramo 3c): Más → Avisos → Notificaciones.
  static const moreNotifications = '/more/notifications';
  // El cronómetro a pantalla completa, fuera de la barra.
  static const chronometer = '/chronometer';
  // Ajustes, la última herramienta del cronómetro: las mismas preferencias de Más, encima de todo (navegación v3).
  static const chronometerSettings = '/chronometer/settings';
  // El visor de una transmisión en vivo (fase 7), encima de todo.
  static String live(String id) => '/live/$id';
  // Trabajos, el carrusel (maqueta 2.1; navegación v3: sin barra de abajo). Filtrado por un caballo o abierto en un trabajo.
  static const workouts = '/workouts';
  static String workoutsOf({String? idHorse, String? id}) =>
      Uri(path: workouts, queryParameters: {'horse': ?idHorse, 'id': ?id}).toString();
  // Caballos (tramo 3), dentro de su pestaña: la lista, el alta, «Por subir», la ficha, editar y los usuarios.
  static const horseNew = '/horses/new';
  static const workoutsHorseNew = '/workouts/horse-new';
  static const horsesPending = '/horses/pending';
  static String horseDetail(String id, {String? tab}) => tab == null ? '/horses/$id' : '/horses/$id?tab=$tab';
  static String horseEdit(String id) => '/horses/$id/edit';
  static String horseUsers(String id) => '/horses/$id/users';
  // Recibir un enlace (03-CABALLOS, 4.11 y 4.12): el nuevo `/h/<código>` y el viejo de la 2.3.1 `/api/horse/share?ref=`.
  static const shareLinkPrefix = '/h/';
  static const legacyShareLink = '/api/horse/share';
  // Recibir un trabajo (04-TRABAJOS 4.7b): `/w/<código>`.
  static const workoutShareLinkPrefix = '/w/';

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

// La pantalla de encima. `currentConfiguration.uri` se queda en la de abajo cuando algo se abrió con `push` (el visor en vivo).
String topPath(GoRouter router) {
  final config = router.routerDelegate.currentConfiguration;
  final last = config.matches.lastOrNull;
  return (last is ImperativeRouteMatch ? last.matches.uri : config.uri).path;
}

// La llave del navegador raíz: las hojas y los avisos globales se muestran sobre ella.
final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  final router = buildRouter(ref: ref);
  ref.onDispose(router.dispose);
  return router;
});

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
          // El cronómetro (provisional hasta su tramo), con la entrada a Trabajos.
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.home, builder: (context, state) => const ChronometerHomeScreen())],
          ),
          // Caballos (tramo 3; 360_CABALLOS y su maqueta, entregas 1 y 2), con sus páginas dentro de la pestaña.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.horses,
                builder: (context, state) => const HorsesScreen(),
                routes: [
                  GoRoute(path: 'new', builder: (context, state) => const HorseFormScreen()),
                  GoRoute(path: 'pending', builder: (context, state) => const PendingScreen()),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        HorseDetailScreen(id: state.pathParameters['id']!, tab: state.uri.queryParameters['tab']),
                    routes: [
                      GoRoute(
                        path: 'edit',
                        builder: (context, state) => HorseFormScreen(id: state.pathParameters['id']),
                      ),
                      GoRoute(
                        path: 'users',
                        builder: (context, state) => HorseUsersScreen(id: state.pathParameters['id']!),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Tendencias (360 y maqueta del 12-Dic).
          StatefulShellBranch(
            routes: [GoRoute(path: AppRoutes.trends, builder: (context, state) => const TrendsScreen())],
          ),
          // El Calendario (fase 6, maqueta del programado, entrega 2).
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                // `?day=AAAA-MM-DD`: el recordatorio de un agendado que ya se hizo o se borró abre su día.
                builder: (context, state) =>
                    CalendarScreen(day: DateTime.tryParse(state.uri.queryParameters['day'] ?? '')),
              ),
            ],
          ),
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
                  GoRoute(path: 'notifications', builder: (context, state) => const NotificationCenterScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.chronometer,
        builder: (context, state) => const ChronometerScreen(),
        routes: [GoRoute(path: 'settings', builder: (context, state) => const ChronometerPreferencesScreen())],
      ),
      GoRoute(
        path: AppRoutes.workouts,
        builder: (context, state) =>
            WorkoutsScreen(idHorse: state.uri.queryParameters['horse'], initialId: state.uri.queryParameters['id']),
        // «Crear caballo» desde Asignar: el mismo formulario, encima del carrusel y fuera de las pestañas.
        routes: [GoRoute(path: 'horse-new', builder: (context, state) => const HorseFormScreen())],
      ),
      GoRoute(
        path: '/live/:id',
        // Otro aviso con el visor abierto es otra transmisión: pantalla nueva.
        builder: (context, state) =>
            LiveViewerScreen(key: ValueKey(state.pathParameters['id']), idLive: state.pathParameters['id']!),
      ),
      // Recibir un caballo: vista previa y «Aceptar», nunca al abrir (360, 4.6).
      GoRoute(
        path: '${AppRoutes.shareLinkPrefix}:token',
        builder: (context, state) => ShareReceiveScreen(token: ShareToken(state.pathParameters['token']!)),
      ),
      // Recibir un trabajo: si ya lo veo se abre directo; si no, «Agregar», nunca al abrir (maqueta del 14-Dic).
      GoRoute(
        path: '${AppRoutes.workoutShareLinkPrefix}:code',
        builder: (context, state) => WorkoutReceiveScreen(code: state.pathParameters['code']!),
      ),
      GoRoute(
        path: AppRoutes.legacyShareLink,
        builder: (context, state) =>
            ShareReceiveScreen(token: ShareToken(state.uri.queryParameters['ref'] ?? '', legacy: true)),
      ),
    ],
  );
}
