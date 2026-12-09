import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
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

// Cambiar el caballo de un trabajo (Luis, 9-Dic; maqueta «Cambiar caballo», cuadros 1 a 6; 04 §4.2b): la fila «Caballo» de
// Datos, la hoja con «Actual», la confirmación con nombres, con cuántos o en general, y quién no puede cambiarlo.
void main() {
  final l10n = AppLocalizationsEs();
  const from = 'Luna Tormenta';
  const to = 'Rayo del Bajío';

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Future<TestPhone> openData(WidgetTester tester, {String access = 'Owner', String createdBy = 'user-1'}) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: from, accessType: access),
          horseChange(id: 'h2', name: to, accessType: 'Trainer'),
          workoutChange(createdBy: createdBy),
        ]),
      ),
    ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).push(AppRoutes.workoutsOf(id: 'w1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.workoutTabData));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text(l10n.workoutFieldHorse));
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> pickHorse(WidgetTester tester) async {
    await tester.tap(find.text(l10n.workoutFieldHorse));
    await tester.pumpAndSettle();
    expect(find.text(l10n.changeHorseTitle), findsOneWidget);
    expect(find.text(l10n.assignCurrent), findsOneWidget);
    await tester.tap(find.text(to).last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.changeHorseConfirmTitle(to)), findsOneWidget);
  }

  // La escritura en drift es real: necesita vueltas fuera del reloj falso (como la galería).
  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  Future<String?> idHorseOf(WidgetTester tester, TestPhone phone) => tester.runAsync<String?>(
    () async => (await (phone.database.select(
      phone.database.workoutTable,
    )..where((row) => row.id.equals('w1'))).getSingle()).idHorse,
  );

  Map<String, Object?> losing(int count, [List<(String, String)>? users]) => {
    'losing': {
      'count': count,
      'users': users == null
          ? null
          : [
              for (final (first, last) in users) {'idUser': 'u-$first', 'firstName': first, 'lastName': last},
            ],
    },
  };

  testWidgets('el Owner cambia el caballo: «Actual», los nombres de quien deja de verlo, el aviso y la subida', (
    tester,
  ) async {
    final phone = await openData(tester);
    phone.api.on('GET /workouts/w1/horse-change', [
      FakeReply(200, losing(2, [('Ana', 'Rojas'), ('Pedro', 'Mora')])),
    ]);
    phone.api.on('PUT /workouts/w1', [FakeReply(200, workoutView(idHorse: 'h2', createdBy: 'user-1', version: 4))]);
    // La bajada que sigue a la subida trae lo nuevo, como el cursor del servidor.
    phone.api.on('GET /sync/changes', [
      FakeReply(200, changesPage([workoutChange(idHorse: 'h2', createdBy: 'user-1', version: 4)])),
    ]);
    await pickHorse(tester);
    expect(phone.api.calls('GET /workouts/w1/horse-change').single.queryParameters['idHorse'], 'h2');
    expect(find.text(l10n.changeHorseLosingNames('Ana Rojas y Pedro Mora', from, to)), findsOneWidget);
    expect(find.text(l10n.changeHorseTravels), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, l10n.changeHorseTitle));
    await tester.pump();
    expect(find.text(l10n.changeHorseDone(to)), findsOneWidget);
    await settle(tester);
    await tester.pumpAndSettle();
    expect(await idHorseOf(tester, phone), 'h2');
    final put = phone.api.calls('PUT /workouts/w1').single.data as Map;
    expect(put['idHorse'], 'h2');
    expect(put['baseVersion'], 3);
  });

  testWidgets('el Trainer, en el suyo: cuántos dejan de verlo, sin nombres', (tester) async {
    final phone = await openData(tester, access: 'Trainer');
    phone.api.on('GET /workouts/w1/horse-change', [FakeReply(200, losing(2))]);
    await pickHorse(tester);
    expect(find.text(l10n.changeHorseLosingCount(2, from, to)), findsOneWidget);
  });

  testWidgets('nadie lo pierde: lo dice', (tester) async {
    final phone = await openData(tester);
    phone.api.on('GET /workouts/w1/horse-change', [FakeReply(200, losing(0, const []))]);
    await pickHorse(tester);
    expect(find.text(l10n.changeHorseLosingNone(from, to)), findsOneWidget);
  });

  testWidgets('sin respuesta del API: el texto general; Cancelar no cambia nada', (tester) async {
    final phone = await openData(tester);
    await pickHorse(tester);
    expect(find.text(l10n.changeHorseLosingGeneral(from, to)), findsOneWidget);

    await tester.tap(find.widgetWithText(AppButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(await idHorseOf(tester, phone), 'h1');
    expect(phone.api.calls('PUT /workouts/w1'), isEmpty);
  });

  for (final (who, access, createdBy) in [
    ('el Trainer en uno ajeno', 'Trainer', 'u9'),
    ('el Guest', 'Guest', 'u9'),
  ]) {
    testWidgets('$who ve el caballo sin poder cambiarlo', (tester) async {
      await openData(tester, access: access, createdBy: createdBy);
      expect(find.text(from), findsWidgets);
      await tester.tap(find.text(l10n.workoutFieldHorse));
      await tester.pumpAndSettle();
      expect(find.text(l10n.changeHorseTitle), findsNothing);
    });
  }
}
