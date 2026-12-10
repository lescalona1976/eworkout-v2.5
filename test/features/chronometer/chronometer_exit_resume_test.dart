import 'dart:convert';

import 'package:eworkout/app/shell/app_menu_drawer.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_menu_button.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// El paso 4 del cronómetro (maqueta, cuadros 7 y 8): los sonidos, la pantalla encendida, el borrador en el teléfono, la hoja
// de salir con lapsos sin guardar y la de retomar un trabajo que quedó a medias.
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
      FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta')])),
    ]);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, ...preferences},
      // El reloj retomado empieza donde iba: el falso arranca en lo que le pidan.
      extraOverrides: [chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset))],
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

  Future<void> swipeUp(WidgetTester tester) async {
    await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
    await tester.pump();
  }

  Future<int> savedCount(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.workoutTable).get()))!.length;

  Map<String, Object?>? draftOf(TestPhone phone) {
    final text = phone.preferences.chronoDraftJson('user-1');
    return text == null ? null : jsonDecode(text) as Map<String, Object?>;
  }

  String draft({required Duration ago, required List<int> totals, int? stoppedMs, String owner = 'user-1'}) =>
      jsonEncode({
        'snapshot': {
          'start': '05 Furlongs',
          'startedAt': DateTime.now().subtract(ago).toUtc().toIso8601String(),
          'totalsMs': totals,
          'stoppedMs': stoppedMs,
        },
        'horses': ['h1'],
        'surface': 'Turf',
        'raceColor': 4278190080,
        'owner': owner,
      });

  testWidgets('suena según las preferencias, la pantalla queda encendida y el borrador sigue cada lapso', (
    tester,
  ) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronometer': jsonEncode({'isPaddock': true, 'isHorseRunning': true}),
      },
    );
    expect(phone.awake.on, isTrue);

    await laps(tester, 2);
    expect(phone.sounds.calls, ['started+paddock+gallop', 'lap', 'lap']);
    final running = draftOf(phone)!;
    expect(running['owner'], 'user-1');
    expect((running['snapshot']! as Map)['totalsMs'], [12000, 24000]);
    expect((running['snapshot']! as Map)['stoppedMs'], isNull);

    clock.advance(12000);
    await swipeUp(tester);
    // El último lapso pita sin galope, y al detenerse se calla.
    expect(phone.sounds.calls.skip(3), ['lap(last)', 'silence']);
    expect((draftOf(phone)!['snapshot']! as Map)['stoppedMs'], 36000);
    expect(phone.awake.on, isTrue);
  });

  testWidgets('☰ con lapsos sin guardar pregunta: Cancelar se queda; Salir sin guardar limpia y abre el menú', (
    tester,
  ) async {
    final phone = await open(tester);
    await laps(tester, 2);
    clock.advance(12000);
    await swipeUp(tester);

    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoExitTitle), findsOneWidget);
    expect(find.text('Sin caballo · 3 lapsos · 0:36.00'), findsOneWidget);
    await tester.tap(find.text(l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoExitTitle), findsNothing);
    expect(find.byType(AppMenuDrawer), findsNothing);
    expect(find.text('0:36.00'), findsOneWidget);

    await tester.tap(find.byType(AppMenuButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoExitDiscard));
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(find.byType(AppMenuDrawer), findsOneWidget);
    expect(find.text('0:00.00'), findsOneWidget);
    expect(draftOf(phone), isNull);
    expect(await savedCount(tester, phone), 0);
  });

  testWidgets('«Guardar y salir» desde «Trabajos», corriendo: marca el último lapso, guarda y abre Trabajos', (
    tester,
  ) async {
    final phone = await open(tester);
    await laps(tester, 4);
    // Corriendo, «Trabajos» está apagado: se detiene antes.
    clock.advance(12000);
    await swipeUp(tester);

    await tester.tap(find.text(l10n.workoutsOpen));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoExitTitle), findsOneWidget);
    await tester.tap(find.text(l10n.chronoExitSave));
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(await savedCount(tester, phone), 1);
    expect(draftOf(phone), isNull);
    // Ya en Trabajos: el cronómetro quedó debajo, limpio.
    expect(find.byType(ChronometerHomeScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('retomar dentro de 10 minutos: sigue corriendo con sus lapsos y lo elegido', (tester) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronoDraft_user-1': draft(ago: const Duration(minutes: 1), totals: [12000, 24000]),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoResumeTitle), findsOneWidget);
    expect(find.textContaining('Luna Tormenta · arrancó a las'), findsOneWidget);
    expect(find.text(l10n.chronoResumeSave(2)), findsOneWidget);
    await tester.tap(find.text(l10n.chronoResume));
    // Ya corre: el repintado no se asienta; se avanzan cuadros fijos hasta que la hoja se va.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text(l10n.chronoResumeTitle), findsNothing);
    expect(find.text('Luna Tormenta'), findsOneWidget);
    expect(find.text(l10n.surfaceTurf), findsOneWidget);
    // El reloj sigue desde la hora del arranque: un minuto y lo que corra.
    expect(clock.elapsed.inSeconds, greaterThanOrEqualTo(60));
    await tapBody(tester);
    expect(phone.sounds.calls, ['lap']);
    expect(((draftOf(phone)!['snapshot']! as Map)['totalsMs']! as List), hasLength(3));
  });

  testWidgets('pasados 10 minutos: no se retoma; «Guardar los 5 lapsos» lo guarda y limpia el borrador', (
    tester,
  ) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronoDraft_user-1': draft(ago: const Duration(minutes: 30), totals: [12000, 24000, 36000, 48000, 60000]),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoResumeLate), findsOneWidget);
    expect(find.text(l10n.chronoResume), findsNothing);
    await tester.tap(find.text(l10n.chronoResumeSave(5)));
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(await savedCount(tester, phone), 1);
    expect(draftOf(phone), isNull);
    expect(find.text('0:00.00'), findsOneWidget);
  });

  testWidgets('«Descartar» borra el borrador', (tester) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronoDraft_user-1': draft(ago: const Duration(minutes: 2), totals: [12000]),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResumeDiscard));
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(draftOf(phone), isNull);
    expect(await savedCount(tester, phone), 0);
  });

  testWidgets('uno por cuenta: el de otra cuenta no se ofrece ni se reemplaza al cronometrar', (tester) async {
    final other = draft(ago: const Duration(minutes: 2), totals: [12000], owner: 'user-2');
    final phone = await open(tester, preferences: {'ew2_chronoDraft_user-2': other});
    await settle(tester, 5);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoResumeTitle), findsNothing);

    await laps(tester, 1);
    expect(draftOf(phone), isNotNull);
    expect(phone.preferences.chronoDraftJson('user-2'), other);
  });
}
