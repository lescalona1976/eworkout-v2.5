import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// Guardar el trabajo (fase 1, paso 3; maqueta del cronómetro, entrega 2): los caballos del trabajo, un trabajo por caballo
// con la misma sesión, la distancia cuando faltan lapsos, el cronómetro limpio y el aviso con «Ver».
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;

  Future<TestPhone> open(WidgetTester tester) async {
    clock = FakeClock();
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(
        200,
        changesPage([
          horseChange(id: 'h1', name: 'Luna Tormenta'),
          horseChange(id: 'h2', name: 'Rayo del Bajío', accessType: 'Trainer'),
        ]),
      ),
    ]);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false},
      extraOverrides: [chronoClockProvider.overrideWithValue((_) => clock)],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  // La escritura en drift es real: necesita vueltas fuera del reloj falso.
  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  Future<void> tapBody(WidgetTester tester) async {
    // El toque cae en la pantalla entera, no en una celda: sin aviso de «no le atinó».
    await tester.tap(find.byType(LapsTable), warnIfMissed: false);
    await tester.pump();
  }

  Future<void> laps(WidgetTester tester, int count) async {
    await tapBody(tester);
    for (var i = 0; i < count; i++) {
      clock.advance(12000);
      await tapBody(tester);
    }
  }

  Future<void> swipe(WidgetTester tester, double dy) async {
    await tester.fling(find.byType(GestureStrip), Offset(0, dy), 1500);
    await tester.pump();
  }

  Future<List<Map<String, Object?>>> rows(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() async => [
        for (final row in await phone.database.select(phone.database.workoutTable).get()) row.toJson(),
      ]))!;

  testWidgets('dos caballos: un trabajo por caballo, con la misma sesión, y el cronómetro queda limpio', (tester) async {
    final phone = await open(tester);
    expect(find.text(l10n.workoutNoHorse), findsOneWidget);

    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoHorsesTitle), findsOneWidget);
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pump();
    await tester.tap(find.text('Rayo del Bajío'));
    await tester.pump();
    await tester.tap(find.text(l10n.chronoHorsesDone(2)));
    await tester.pumpAndSettle();
    expect(find.text('Luna Tormenta +1'), findsOneWidget);

    // Desde 5F, cinco lapsos llegan a la raya: no se pregunta la distancia.
    await laps(tester, 4);
    clock.advance(12000);
    await swipe(tester, -400);
    await swipe(tester, 400);
    await settle(tester);
    expect(find.text(l10n.chronoDistanceTitle), findsNothing);

    final saved = await rows(tester, phone);
    expect(saved, hasLength(2));
    expect({for (final row in saved) row['idHorse']}, {'h1', 'h2'});
    final session = saved.first['sessionId'];
    expect(session, isNotNull);
    expect(saved.last['sessionId'], session);
    final row = saved.first;
    expect(row['distance'], '05 Furlongs');
    expect(row['workoutType'], 'Breezing');
    expect(row['trackCondition'], 'good');
    expect(row['actualDistanceFurlongs'], isNull);
    expect((jsonDecode(row['laps']! as String) as List), hasLength(5));
    expect(RegExp(r'^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d$').hasMatch(row['date']! as String), isTrue);

    expect(find.text(l10n.chronoWorkoutSaved(2)), findsOneWidget);
    expect(find.text(l10n.chronoView), findsOneWidget);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(find.text('Luna Tormenta +1'), findsOneWidget, reason: 'los caballos se quedan para el siguiente');
    expect(tester.takeException(), isNull);
    // Que se vaya el aviso y termine la subida.
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
  });

  testWidgets('sin caballo y con menos lapsos: confirma la distancia y guarda uno sin sesión', (tester) async {
    final phone = await open(tester);
    await laps(tester, 1);
    clock.advance(12000);
    await swipe(tester, -400);
    await swipe(tester, 400);
    await tester.pumpAndSettle();

    expect(find.text(l10n.chronoDistanceTitle), findsOneWidget);
    expect(find.text(l10n.chronoDistanceHint(2, 5)), findsOneWidget);
    expect(find.text(l10n.chronoDistanceStart), findsOneWidget);
    expect(find.text(l10n.chronoDistancePerLap), findsOneWidget);
    await tester.tap(find.text(l10n.chronoDistanceOption(2)));
    await tester.pump();
    await tester.tap(find.widgetWithText(AppButton, l10n.chronoGestureSave));
    await tester.pumpAndSettle();
    await settle(tester);

    final saved = await rows(tester, phone);
    expect(saved, hasLength(1));
    expect(saved.single['idHorse'], isNull);
    expect(saved.single['sessionId'], isNull);
    expect(saved.single['actualDistanceFurlongs'], 2);
    expect(find.text(l10n.chronoWorkoutSaved(1)), findsOneWidget);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
