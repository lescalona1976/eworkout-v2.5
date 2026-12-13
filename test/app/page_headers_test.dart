import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_bar_back_button.dart';
import 'package:eworkout/design/widgets/app_logo.dart';
import 'package:eworkout/design/widgets/app_page_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/horses_fixtures.dart';
import '../support/live_fixtures.dart';

// La cabecera de las páginas internas (maqueta de la cabecera, entrega 3, Luis 13-Dic), en el teléfono más angosto, con la letra
// normal y la grande: volver, logo y título a la izquierda; el título una sola vez y sin cortarse.
void main() {
  // Cada ruta con su página abierta y su título en español y en inglés.
  const internal = {
    '/horses/new': ('/horses/new', 'Nuevo caballo', 'New horse'),
    '/horses/pending': ('/horses/pending', 'Por subir', 'To upload'),
    '/horses/:id': ('/horses/h1', 'Caballo', 'Horse'),
    '/horses/:id/edit': ('/horses/h1/edit', 'Editar caballo', 'Edit horse'),
    '/horses/:id/users': ('/horses/h1/users', 'Usuarios', 'Users'),
    '/more/profile': ('/more/profile', 'Perfil', 'Profile'),
    '/more/devices': ('/more/devices', 'Mis aparatos y accesos', 'My devices and sign-ins'),
    '/more/chronometer': ('/more/chronometer', 'Preferencias del cronómetro', 'Chronometer preferences'),
    '/more/permissions': ('/more/permissions', 'Permisos del teléfono', 'Phone permissions'),
    '/more/about': ('/more/about', 'Acerca de', 'About'),
    '/more/support': ('/more/support', 'Soporte', 'Support'),
    '/more/notifications': ('/more/notifications', 'Notificaciones', 'Notifications'),
    '/chronometer/settings': ('/chronometer/settings', 'Preferencias del cronómetro', 'Chronometer preferences'),
    '/workouts/horse-new': ('/workouts/horse-new', 'Nuevo caballo', 'New horse'),
    '/live/:id': ('/live/l1', 'En vivo', 'Live'),
    '/h/:token': ('/h/tok123', 'Te compartieron un caballo', 'A horse was shared with you'),
    '/api/horse/share': ('/api/horse/share?ref=abc', 'Te compartieron un caballo', 'A horse was shared with you'),
  };
  // Las que llevan otra cabecera: las seis principales (`theme_smoke_test.dart`), el acceso, que no cambió, y `/chronometer`, la
  // pantalla provisional que nadie abre.
  const others = {
    '/home',
    '/workouts',
    '/horses',
    '/trends',
    '/calendar',
    '/more',
    '/',
    '/welcome',
    '/login',
    '/register',
    '/forgot-password',
    '/verify-email',
    '/chronometer',
  };

  test('ninguna ruta de la app queda sin cabecera revisada', () {
    final router = buildRouter();
    addTearDown(router.dispose);
    final paths = <String>{};
    void visit(List<RouteBase> routes, String parent) {
      for (final route in routes) {
        final path = route is GoRoute ? (route.path.startsWith('/') ? route.path : '$parent/${route.path}') : parent;
        if (route is GoRoute) paths.add(path);
        visit(route.routes, path);
      }
    }

    visit(router.configuration.routes, '');
    expect(paths, {...internal.keys, ...others});
  });

  for (final language in ['es', 'en']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('las páginas internas en $language, letra × $scale', (tester) async {
        final user = authResultJson()['user']!;
        final phone = TestPhone(
          secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
        );
        phone.api
          ..on('POST /auth/refresh', [FakeReply(200, authResultJson())])
          ..on('GET /sync/changes', [
            FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta del Bajío', accessType: 'Owner')])),
          ])
          ..on('GET /live/l1', [FakeReply(200, liveWatchJson(liveJson()))]);
        await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_language': language});
        tester.view.physicalSize = const Size(360, 780);
        tester.view.devicePixelRatio = 1;
        await tester.pump(AppDuration.splashMinimum);
        await tester.pumpAndSettle();
        // El teléfono con la letra grande, solo para medir la cabecera.
        tester.platformDispatcher.textScaleFactorTestValue = scale;

        for (final (location, es, en) in internal.values) {
          final title = language == 'es' ? es : en;
          GoRouter.of(tester.element(find.byType(Scaffold).last)).go(location);
          // La pista en vivo se repinta siempre: cuadros fijos, no `pumpAndSettle`.
          for (var i = 0; i < 12; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
          // Con la letra al doble se mide solo la cabecera.
          final problem = tester.takeException();
          if (scale == 1) expect(problem, isNull, reason: location);

          final bar = find.byType(AppPageBar);
          expect(bar, findsOneWidget, reason: location);
          Finder inBar(Finder finder) => find.descendant(of: bar, matching: finder);
          expect(inBar(find.text(title)), findsOneWidget, reason: location);
          // Una sola vez el título, y un solo logo en la cabecera.
          final page = find.ancestor(of: bar, matching: find.byType(Scaffold)).first;
          expect(
            find.descendant(
              of: page,
              matching: find.byWidgetPredicate(
                (widget) => widget is Text && widget.data == title && (widget.style?.fontSize ?? 0) >= 15,
              ),
            ),
            findsOneWidget,
            reason: location,
          );
          expect(tester.getTopLeft(inBar(find.byType(AppBarBackButton))).dx, 16, reason: location);
          expect(tester.getTopLeft(inBar(find.byType(AppHeaderLogo))).dx, 62, reason: location);
          // Entero y dentro de la barra: se achica, no se corta.
          final text = tester.renderObject<RenderBox>(inBar(find.text(title)));
          expect(
            text.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(text.size.width + 0.01),
            reason: location,
          );
          final barRect = tester.getRect(bar);
          final rect = tester.getRect(inBar(find.text(title)));
          expect(rect.right, lessThanOrEqualTo(344.01), reason: location);
          expect(rect.top, greaterThanOrEqualTo(barRect.top), reason: location);
          expect(rect.bottom, lessThanOrEqualTo(barRect.bottom), reason: location);
        }
        // Fuera de la transmisión, para que no queden relojes corriendo.
        GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.more);
        await tester.pump(const Duration(seconds: 1));
        tester.takeException();
      });
    }
  }
}
