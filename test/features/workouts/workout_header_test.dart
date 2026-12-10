import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/chronometer/track/track_view.dart';
import 'package:eworkout/features/horses/screens/horse_detail_screen.dart';
import 'package:eworkout/features/workouts/screens/workouts_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// La cabecera del carrusel (Luis, 9-Dic; la 2.3.1, `workout_carousel_page.dart:1957-2063`): tocar el caballo abre su ficha.
// Sin caballo no abre nada; si se llegó desde la ficha de ese caballo, vuelve a ella.
void main() {
  final l10n = AppLocalizationsEs();

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  GoRouter routerOf(WidgetTester tester) => GoRouter.of(tester.element(find.byType(Scaffold).last));

  Future<void> start(WidgetTester tester, {String access = 'Owner', String? idHorse = 'h1'}) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta', accessType: access),
          workoutChange(idHorse: idHorse, createdBy: 'user-1'),
        ]),
      ),
    ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
  }

  Finder chevron() => find.byIcon(Icons.chevron_right_rounded);

  testWidgets('el Owner toca el caballo y llega a su ficha, dentro de Caballos', (tester) async {
    await start(tester);
    routerOf(tester).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    expect(chevron(), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.workoutOpenHorse('Luna Tormenta')).last);
    await tester.pumpAndSettle();
    expect(find.byType(HorseDetailScreen), findsOneWidget);
    expect(find.byType(WorkoutsScreen), findsNothing);
    expect(routerOf(tester).routerDelegate.currentConfiguration.uri.path, '/horses/h1');
    expect(tester.takeException(), isNull);
  });

  testWidgets('el tiempo total al centro de la pista, en centésimas con minutos y en quintos (Luis, 9-Dic)', (
    tester,
  ) async {
    await start(tester);
    routerOf(tester).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    // 24,40 s: «0:24.40» y, debajo, «0:24 2⁄5», como el reloj del cronómetro.
    final plate = find.descendant(of: find.byType(TrackView), matching: find.byType(Column));
    expect(find.descendant(of: plate, matching: find.text('0:24.40')), findsOneWidget);
    expect(find.descendant(of: plate, matching: find.text('0:24 2⁄5', findRichText: true)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el Guest también abre la ficha', (tester) async {
    await start(tester, access: 'Guest');
    routerOf(tester).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel(l10n.workoutOpenHorse('Luna Tormenta')).last);
    await tester.pumpAndSettle();
    expect(find.byType(HorseDetailScreen), findsOneWidget);
  });

  testWidgets('sin caballo no hay chevrón ni nada que abrir: queda «Asignar»', (tester) async {
    await start(tester, idHorse: null);
    routerOf(tester).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    expect(find.text(l10n.workoutNoHorse), findsWidgets);
    expect(chevron(), findsNothing);
    expect(find.text(l10n.workoutAssign), findsOneWidget);
  });

  testWidgets('desde la ficha: tocar el caballo vuelve a ella, sin apilar otra', (tester) async {
    await start(tester);
    routerOf(tester).go(AppRoutes.horseDetail('h1'));
    await tester.pumpAndSettle();
    routerOf(tester).push(AppRoutes.workoutsOf(idHorse: 'h1', id: 'w1'));
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutsScreen), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.workoutOpenHorse('Luna Tormenta')).last);
    await tester.pumpAndSettle();
    expect(find.byType(WorkoutsScreen), findsNothing);
    expect(find.byType(HorseDetailScreen), findsOneWidget);
    expect(routerOf(tester).routerDelegate.currentConfiguration.uri.path, '/horses/h1');
  });
}
