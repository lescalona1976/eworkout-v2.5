import 'dart:async';
import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/chronometer/chrono_request.dart';
import 'package:eworkout/features/chronometer/chrono_services.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_scheduled.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/features/more/chronometer_preferences.dart';
import 'package:eworkout/features/workouts/workouts_providers.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// El agendado en el cronómetro (fase 6; maquetas del programado, entrega 1 cuadro 5 y entrega 2 cuadro 5): «Agendados de hoy»,
// la franja con su ✕, guardar deja hecho el mismo trabajo, y el pedido de abrir con caballos.
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;

  Future<TestPhone> open(WidgetTester tester, {Map<String, Object> preferences = const {}}) async {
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
      // La hoja de los recordatorios ya salió: aquí se prueba el cronómetro.
      preferenceValues: {'ew2_onboarding': false, 'ew2_remindersAsked': true, ...preferences},
      extraOverrides: [chronoClockProvider.overrideWithValue((_) => clock)],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
    }
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChronometerHomeScreen)));

  // Agenda hoy al mediodía: la hora no importa, el de hoy se hace aunque ya pasó (punto 5).
  Future<List<String>> schedule(WidgetTester tester, List<String> horses) async {
    final now = DateTime.now();
    // Se lanza en la zona de la prueba y se deja correr con vueltas reales: drift escribe fuera del reloj falso.
    final pending = container(tester)
        .read(workoutsActionsProvider)
        .schedule(
          at: DateTime(now.year, now.month, now.day, 12),
          horses: horses,
          distance: '04 Furlongs',
          comment: 'Suave',
        );
    List<String>? ids;
    unawaited(pending.then((value) => ids = value));
    for (var i = 0; i < 100 && ids == null; i++) {
      await settle(tester, 1);
    }
    await settle(tester);
    return ids!;
  }

  Future<void> tapBody(WidgetTester tester) async {
    await tester.tap(find.byType(LapsTable), warnIfMissed: false);
    await tester.pump();
  }

  // Cuatro lapsos desde 4F llegan a la raya; luego detener y guardar deslizando.
  Future<void> runAndSave(WidgetTester tester) async {
    await tapBody(tester);
    for (var i = 0; i < 3; i++) {
      clock.advance(12000);
      await tapBody(tester);
    }
    clock.advance(12000);
    await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
    await tester.pump();
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
  }

  Future<List<Map<String, Object?>>> rows(WidgetTester tester, TestPhone phone) async => (await tester.runAsync(
    () async => [for (final row in await phone.database.select(phone.database.workoutTable).get()) row.toJson()],
  ))!;

  testWidgets('«Agendados de hoy»: tocar uno lo carga con la franja; guardar deja hecho el mismo trabajo', (
    tester,
  ) async {
    final phone = await open(tester);
    final ids = await schedule(tester, ['h1', 'h2']);
    expect(find.byType(ChronoTodayChip), findsOneWidget);
    await tester.tap(find.text(l10n.chronoTodayScheduledCount(1)));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoTodayScheduled), findsOneWidget);
    await tester.tap(find.text('Luna Tormenta, Rayo del Bajío'));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoScheduledChip), findsOneWidget);
    expect(find.byType(ChronoTodayChip), findsNothing);
    expect(find.text('Luna Tormenta +1'), findsOneWidget);
    expect(find.text(l10n.chronoScheduledBandHint), findsOneWidget, reason: 'el aviso corto');

    await runAndSave(tester);
    final saved = await rows(tester, phone);
    expect(saved, hasLength(2), reason: 'los mismos dos, sin copias');
    expect({for (final row in saved) row['id']}, ids.toSet());
    for (final row in saved) {
      expect(row['isCalendar'], isFalse);
      expect((jsonDecode(row['laps']! as String) as List), hasLength(4));
      expect(row['distance'], '04 Furlongs');
      expect(row['comments'], 'Suave');
    }
    expect(find.byType(ChronoScheduledChip), findsNothing);
    expect(find.byType(ChronoTodayChip), findsNothing, reason: 'ya no quedan agendados de hoy');
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
  });

  testWidgets('la ✕ suelta el agendado: se guarda un trabajo nuevo y el agendado sigue', (tester) async {
    final phone = await open(tester);
    final ids = await schedule(tester, ['h1']);
    container(tester)
        .read(chronoRequestProvider.notifier)
        .send(ChronoRequest(scheduled: container(tester).read(todayScheduledProvider).single));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoScheduledChip), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.chronoScheduledDrop));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoScheduledChip), findsNothing);
    expect(find.byType(ChronoTodayChip), findsOneWidget);

    await runAndSave(tester);
    final saved = await rows(tester, phone);
    expect(saved, hasLength(2));
    final scheduled = saved.singleWhere((row) => row['id'] == ids.single);
    expect(scheduled['isCalendar'], isTrue);
    expect(scheduled['laps'], '[]');
    final done = saved.singleWhere((row) => row['id'] != ids.single);
    expect(done['isCalendar'], isFalse);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
  });

  testWidgets('el pedido con caballos (la ficha) los pone; corriendo, no pisa nada y avisa', (tester) async {
    await open(tester);
    container(tester).read(chronoRequestProvider.notifier).send(const ChronoRequest(horses: ['h2']));
    await tester.pumpAndSettle();
    expect(find.text('Rayo del Bajío'), findsOneWidget);

    await tapBody(tester);
    container(tester).read(chronoRequestProvider.notifier).send(const ChronoRequest(horses: ['h1']));
    await tester.pump();
    await tester.pump();
    expect(find.text(l10n.chronoBusy), findsOneWidget);
    expect(find.text('Rayo del Bajío'), findsOneWidget);
    expect(container(tester).read(chronoRequestProvider), isNull);
  });

  testWidgets('deslizar un agendado de hoy en su hoja lo borra con la hoja roja; la hoja se cierra y avisa', (
    tester,
  ) async {
    await open(tester);
    await schedule(tester, ['h1']);
    await schedule(tester, ['h2']);
    await tester.tap(find.text(l10n.chronoTodayScheduledCount(2)));
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.chronoTodayDeleteHint), findsOneWidget);

    // Cancelar no borra y la hoja sigue.
    await tester.drag(find.text('Luna Tormenta'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoTodaySheet), findsOneWidget);

    await tester.drag(find.text('Luna Tormenta'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text(l10n.scheduledDeleteTitle), findsOneWidget);
    await tester.tap(find.text(l10n.delete).last);
    await tester.pumpAndSettle();
    expect(find.byType(ChronoTodaySheet), findsNothing);
    expect(find.text(l10n.scheduledDeleted), findsOneWidget);
    expect(find.text(l10n.chronoTodayScheduledCount(1)), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);

    // Al borrar el último, el botón se va.
    await tester.tap(find.byType(ChronoTodayChip));
    await tester.pumpAndSettle();
    await tester.drag(find.text('Rayo del Bajío'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.delete).last);
    await tester.pumpAndSettle();
    expect(find.byType(ChronoTodaySheet), findsNothing);
    expect(find.byType(ChronoTodayChip), findsNothing);
    expect(find.text(l10n.scheduledDeleted), findsOneWidget);
    expect(find.byType(ChronometerHomeScreen), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
  });

  test('el borrador guarda el agendado para retomarlo', () {
    const draft = ChronoDraft(
      horses: ['h1'],
      surface: WorkoutSurface.dirt,
      raceColor: 1,
      owner: 'u1',
      scheduled: {'h1': 'w1', '': 'w2'},
      scheduledAt: '2026-12-10T12:00:00',
    );
    final back = ChronoDraft.tryParse(draft.encode())!;
    expect(back.scheduled, {'h1': 'w1', '': 'w2'});
    expect(back.scheduledAt, '2026-12-10T12:00:00');
    final plain = ChronoDraft.tryParse(
      const ChronoDraft(horses: [], surface: WorkoutSurface.dirt, raceColor: 1, owner: 'u1').encode(),
    )!;
    expect(plain.scheduled, isEmpty);
    expect(plain.scheduledAt, isNull);
  });
}
