import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_card_tabs.dart';
import 'package:eworkout/design/widgets/app_text_fit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';
import '../support/horses_fixtures.dart';
import '../support/live_fixtures.dart';
import '../support/workouts_fixtures.dart';

// La letra grande del teléfono (Luis, 13-Dic): en el teléfono más angosto, con la letra normal, al 130 % y al doble, ninguna pantalla
// se desborda, corta un texto con «…» ni parte una palabra. El cronómetro tiene su propia prueba.
void main() {
  // Lo que puede terminar en «…»: la pista del buscador y, con la letra normal, los dos renglones de una línea de la tarjeta del
  // caballo.
  bool allowed(String text, double scale) =>
      text.startsWith(RegExp('Nombre, registro|Name, registration')) ||
      (scale == 1 && text.startsWith(RegExp('Hijo de|By |Último trabajo:|Last workout:')));

  Set<String> problemsIn(WidgetTester tester, double scale) {
    final problems = <String>{};
    void visit(RenderObject object) {
      if (object is RenderOffstage && object.offstage) return;
      if (object is RenderParagraph && object.hasSize) {
        final text = object.text.toPlainText();
        if (object.didExceedMaxLines && !allowed(text, scale)) problems.add('cortado: $text');
        final longest = wordsOf(text).fold('', (longest, word) => word.length > longest.length ? word : longest);
        final painter = TextPainter(
          text: TextSpan(text: longest, style: object.text.style),
          textScaler: object.textScaler,
          textDirection: TextDirection.ltr,
        )..layout();
        if (painter.width > object.size.width + 0.6 && object.size.width > 0 && !allowed(text, scale)) {
          problems.add('partido: $longest');
        }
        painter.dispose();
      }
      object.visitChildren(visit);
    }

    visit(tester.renderObject(find.byType(MaterialApp).first));
    return problems;
  }

  const routes = [
    '/workouts',
    '/horses',
    '/horses/h1',
    '/horses/h1?tab=workouts',
    '/horses/h1?tab=trends',
    '/horses/h1/edit',
    '/horses/new',
    '/trends',
    '/calendar',
    '/more',
    '/more/profile',
    '/more/devices',
    '/more/chronometer',
    '/more/permissions',
    '/more/about',
    '/more/support',
    '/more/notifications',
    '/live/l1',
  ];

  for (final language in ['es', 'en']) {
    for (final scale in [1.0, 1.3, 2.0]) {
      testWidgets('ningún texto cortado, en $language, letra × $scale', (tester) async {
        final phone = TestPhone(
          secure: {
            SecureStore.refreshTokenKey: 'refresh-token-0123456789',
            SecureStore.userKey: jsonEncode(authResultJson()['user']),
          },
        );
        phone.api
          ..on('POST /auth/refresh', [FakeReply(200, authResultJson())])
          ..on('GET /live/l1', [FakeReply(200, liveWatchJson(liveJson()))])
          ..on('GET /sync/changes', [
            FakeReply(
              200,
              changesPage([
                horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Owner'),
                for (var i = 0; i < 12; i++) workoutChange(id: 'w$i', idHorse: 'h1'),
              ]),
            ),
          ]);
        await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, 'ew2_language': language});
        // Alto de sobra, para que las listas armen todo.
        tester.view.physicalSize = const Size(360, 1600);
        tester.view.devicePixelRatio = 1;
        await tester.pump(AppDuration.splashMinimum);
        await tester.pumpAndSettle();
        tester.platformDispatcher.textScaleFactorTestValue = scale;

        // La pista en vivo se repinta siempre: cuadros fijos, no `pumpAndSettle`.
        Future<void> check(String where) async {
          for (var i = 0; i < 12; i++) {
            await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
            await tester.pump(const Duration(milliseconds: 100));
          }
          expect(tester.takeException(), isNull, reason: where);
          expect(problemsIn(tester, scale), isEmpty, reason: where);
        }

        for (final route in routes) {
          GoRouter.of(tester.element(find.byType(Scaffold).last)).go(route);
          await check(route);
          if (route != '/workouts') continue;
          for (final (tab, name) in const [(1, 'galería'), (2, 'datos')]) {
            await tester.tap(find.descendant(of: find.byType(AppCardTabs), matching: find.byType(Tab)).at(tab));
            await check('$route, $name');
          }
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
