import 'dart:convert';

import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/auth/screens/login_screen.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/chrono_sheets.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// El paso 5 del cronómetro: lo que cambia por perfil (Owner, Trainer, Guest, bloqueado, sin sesión) y por escenario (sin
// red, el botón atrás, la pantalla encendida al cambiar de pantalla, el tope de 6 caballos).
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;

  Future<TestPhone> open(
    WidgetTester tester, {
    List<Map<String, Object?>> horses = const [],
    Map<String, Object> preferences = const {},
    bool signedIn = true,
  }) async {
    clock = FakeClock();
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: signedIn
          ? {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)}
          : null,
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [FakeReply(200, changesPage(horses))]);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, ...preferences},
      extraOverrides: [chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset))],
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

  Future<void> stopAndSave(WidgetTester tester) async {
    clock.advance(12000);
    await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
    await tester.pump();
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  }

  Future<List<Map<String, Object?>>> saved(WidgetTester tester, TestPhone phone) async => (await tester.runAsync(
    () async => [for (final row in await phone.database.select(phone.database.workoutTable).get()) row.toJson()],
  ))!;

  String draft({required List<String> horses, required int laps}) => jsonEncode({
    'snapshot': {
      'start': '05 Furlongs',
      'startedAt': DateTime.now().subtract(const Duration(minutes: 30)).toUtc().toIso8601String(),
      'totalsMs': [for (var i = 1; i <= laps; i++) i * 12000],
      'stoppedMs': null,
    },
    'horses': horses,
    'surface': 'Dirt',
    'raceColor': 4278190080,
    'owner': 'user-1',
  });

  final profiles = [
    horseChange(id: 'h1', name: 'Luna Tormenta'),
    horseChange(id: 'h2', name: 'Rayo del Bajío', accessType: 'Trainer'),
    horseChange(id: 'h3', name: 'Cristal', accessType: 'Guest'),
    horseChange(id: 'h4', name: 'Sombra', accessType: 'Blocked'),
  ];

  testWidgets('la hoja de caballos: Owner y Trainer cronometran; Guest y bloqueado no salen', (tester) async {
    await open(tester, horses: profiles);
    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoHorsesTitle), findsOneWidget);
    expect(find.text('Luna Tormenta'), findsOneWidget);
    expect(find.text('Rayo del Bajío'), findsOneWidget);
    expect(find.text('Cristal'), findsNothing);
    expect(find.text('Sombra'), findsNothing);
  });

  testWidgets('el tope de 6 caballos: el séptimo no se marca', (tester) async {
    await open(
      tester,
      horses: [for (var i = 1; i <= 7; i++) horseChange(id: 'h$i', name: 'Caballo $i')],
    );
    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    for (var i = 1; i <= 7; i++) {
      await tester.ensureVisible(find.text('Caballo $i'));
      await tester.tap(find.text('Caballo $i'), warnIfMissed: false);
      await tester.pump();
    }
    expect(find.text(l10n.chronoHorsesMax(chronoMaxHorses)), findsOneWidget);
    await tester.tap(find.text(l10n.chronoHorsesDone(chronoMaxHorses)));
    await tester.pumpAndSettle();
    expect(find.text('Caballo 1 +5'), findsOneWidget);
  });

  testWidgets('si a un caballo le quitaron el acceso, se guarda sin él; lo marcado no se pierde', (tester) async {
    // El borrador traía a Luna (Owner) y a Cristal, que ahora es Guest: solo Luna lleva el trabajo, sin sesión compartida.
    final phone = await open(
      tester,
      horses: profiles,
      preferences: {
        'ew2_chronoDraft_user-1': draft(horses: ['h1', 'h3'], laps: 5),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResumeSave(5)));
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    final rows = await saved(tester, phone);
    expect(rows, hasLength(1));
    expect(rows.single['idHorse'], 'h1');
    expect(rows.single['sessionId'], isNull);
  });

  testWidgets('solo con caballos que ya no puede cronometrar: se guarda sin caballo', (tester) async {
    final phone = await open(
      tester,
      horses: profiles,
      preferences: {
        'ew2_chronoDraft_user-1': draft(horses: ['h3', 'h4'], laps: 5),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResumeSave(5)));
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    final rows = await saved(tester, phone);
    expect(rows, hasLength(1));
    expect(rows.single['idHorse'], isNull);
  });

  testWidgets('sin red: guarda en el teléfono y queda en la cola para subir', (tester) async {
    final phone = await open(tester, horses: profiles);
    phone.network
      ..interface = false
      ..server = false;
    await laps(tester, 4);
    await stopAndSave(tester);
    expect(await saved(tester, phone), hasLength(1));
    expect(find.text(l10n.chronoWorkoutSaved(1)), findsOneWidget);
    final queued = (await tester.runAsync(() => phone.database.select(phone.database.outboxTable).get()))!;
    expect(queued.where((row) => row.idUser == 'user-1'), isNotEmpty);
  });

  testWidgets('el botón atrás: listo sale sin preguntar; corriendo pregunta y, sin guardar, sale de la app', (
    tester,
  ) async {
    final exits = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemNavigator.pop') exits.add(call.method);
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
    await open(tester);

    // Listo, sin lapsos: sale de la app sin hoja.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(l10n.chronoExitTitle), findsNothing);
    expect(exits, ['SystemNavigator.pop']);
    exits.clear();

    await laps(tester, 2);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text(l10n.chronoExitTitle), findsOneWidget);
    expect(exits, isEmpty);
    await tester.tap(find.text(l10n.chronoExitDiscard));
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect(exits, ['SystemNavigator.pop']);
    expect(find.text('0:00.00'), findsOneWidget);
  });

  testWidgets('la pantalla se apaga al irse a Trabajos y se enciende al volver', (tester) async {
    final phone = await open(tester);
    expect(phone.awake.on, isTrue);
    await tester.tap(find.text(l10n.workoutsOpen));
    await tester.pumpAndSettle();
    expect(phone.awake.on, isFalse);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ChronometerHomeScreen), findsOneWidget);
    expect(phone.awake.on, isTrue);
  });

  testWidgets('sin sesión no hay cronómetro, ni se ofrece el borrador de nadie', (tester) async {
    final phone = await open(
      tester,
      signedIn: false,
      preferences: {'ew2_chronoDraft_user-1': draft(horses: const [], laps: 3)},
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(ChronometerHomeScreen), findsNothing);
    expect(find.text(l10n.chronoResumeTitle), findsNothing);
    expect(phone.awake.on, isFalse);
  });
}
