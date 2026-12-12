import 'dart:convert';
import 'dart:io';

import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/files_api.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/features/chronometer/camera/camera_view.dart';
import 'package:eworkout/features/chronometer/chrono_request.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/features/live/live_broadcast.dart';
import 'package:eworkout/features/live/live_widgets.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../chronometer/chronometer_controller_test.dart' show FakeClock;

// Quien transmite (fase 7; maqueta del 12-Dic, cuadros 4 a 8): el botón, la foto completa en cada cambio y cada 10 segundos, sin red,
// sin público, apagar, guardar, descartar y retomar.
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;
  // Lo que contesta el API: null es sin red.
  late FakeReply? Function() onPut;
  late FakeReply? Function() onEnd;

  const sent = FakeReply(200, {'accepted': true, 'notified': 1, 'audience': 1, 'viewers': 2});

  Future<TestPhone> open(
    WidgetTester tester, {
    Map<String, Object> preferences = const {},
    String accessType = 'Owner',
    FakeApi? bucket,
    void Function(TestPhone phone)? prepare,
  }) async {
    clock = FakeClock();
    onPut = () => sent;
    onEnd = () => const FakeReply(200, {'ended': true});
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: jsonEncode(authResultJson()['user']),
      },
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: accessType)])),
    ]);
    phone.api.fallback = (request) {
      if (request.method == 'PUT' && request.path.startsWith('/live/')) return onPut();
      if (request.method == 'POST' && request.path.startsWith('/live/')) return onEnd();
      return null;
    };
    prepare?.call(phone);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, 'ew2_cameraIntroShown': true, ...preferences},
      extraOverrides: [
        chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset)),
        if (bucket != null) storageDioProvider.overrideWithValue(bucket.dio()),
      ],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  Future<void> settle(WidgetTester tester, [int steps = 10]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 1));
    }
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(ChronometerHomeScreen)));

  Future<void> pickHorse(WidgetTester tester) async {
    container(tester).read(chronoRequestProvider.notifier).send(const ChronoRequest(horses: ['h1']));
    await tester.pumpAndSettle();
  }

  Future<void> tapLive(WidgetTester tester) async {
    await tester.tap(find.byType(LiveButton));
    await settle(tester, 3);
  }

  Future<void> tapBody(WidgetTester tester) async {
    await tester.tap(find.byType(LapsTable), warnIfMissed: false);
    await tester.pump();
    await settle(tester, 2);
  }

  Future<void> swipe(WidgetTester tester, double dy) async {
    await tester.fling(find.byType(GestureStrip), Offset(0, dy), 1500);
    await tester.pump();
    await settle(tester);
  }

  // Arranca y marca hasta la raya desde 5F; queda detenido.
  Future<void> run(WidgetTester tester) async {
    await tapBody(tester);
    for (var i = 0; i < 4; i++) {
      clock.advance(12000);
      await tapBody(tester);
    }
    clock.advance(12000);
    await swipe(tester, -400);
  }

  List<Map<String, Object?>> bodies(TestPhone phone, String pattern) => [
    for (final call in phone.api.matching(pattern)) (call.data as Map).cast<String, Object?>(),
  ];
  List<Map<String, Object?>> puts(TestPhone phone) => bodies(phone, r'^PUT /live/');
  List<Map<String, Object?>> ends(TestPhone phone) => bodies(phone, r'^POST /live/.+/end$');
  Set<String> ids(TestPhone phone) => {for (final call in phone.api.matching(r'/live/.')) call.path.split('/')[2]};
  bool on(WidgetTester tester) => container(tester).read(liveBroadcastProvider).on;
  Map<String, Object?>? stored(TestPhone phone) {
    final text = phone.preferences.liveJson('user-1');
    return text == null ? null : jsonDecode(text) as Map<String, Object?>;
  }

  Future<void> finishToasts(WidgetTester tester) async {
    await tester.pumpAndSettle(const Duration(seconds: 10));
    await settle(tester);
  }

  testWidgets('siempre empieza apagado; al encender sale la foto y dice a cuántos avisó y cuántos miran', (
    tester,
  ) async {
    final phone = await open(tester);
    await pickHorse(tester);
    expect(on(tester), isFalse);
    expect(puts(phone), isEmpty);

    await tapLive(tester);
    expect(on(tester), isTrue);
    final first = puts(phone).first;
    expect(first['seq'], 1);
    expect(first['phase'], 'ready');
    expect(first['distance'], '05 Furlongs');
    expect(first['laps'], isEmpty);
    expect(first['horses'], [
      {'idHorse': 'h1', 'idScheduled': null},
    ]);
    expect(find.text(l10n.liveStarted(1)), findsOneWidget);
    expect(find.descendant(of: find.byType(LiveButton), matching: find.text('2')), findsOneWidget);
  });

  testWidgets('arrancar y cada lapso salen al momento, en la misma transmisión y con un número que crece', (
    tester,
  ) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    await tapBody(tester);
    expect(puts(phone).last['phase'], 'running');
    clock.advance(12340);
    await tapBody(tester);
    expect(puts(phone).last['laps'], [12.34]);
    clock.advance(12000);
    await tapBody(tester);
    expect(puts(phone).last['laps'], [12.34, 24.34]);
    final seqs = [for (final body in puts(phone)) body['seq']! as int];
    expect(seqs, [...seqs]..sort());
    expect(seqs.toSet(), hasLength(seqs.length));
    expect(ids(phone), hasLength(1));
  });

  testWidgets('sin cambios, sale una foto cada 10 segundos', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    final before = puts(phone).length;
    await tester.pump(LiveBroadcast.beat);
    await settle(tester, 2);
    expect(puts(phone).length, before + 1);
  });

  testWidgets('sin caballo no transmite: lo explica y ofrece elegirlo', (tester) async {
    final phone = await open(tester);
    await tapLive(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.liveNoHorseTitle), findsOneWidget);
    expect(puts(phone), isEmpty);
    expect(on(tester), isFalse);
    await tester.tap(find.text(l10n.liveNoHorsePick));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoHorsesTitle), findsOneWidget);
  });

  testWidgets('nadie más ve el caballo: se apaga, lo explica y el dueño puede compartirlo', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    onPut = () => FakeReply.error(409, 'LIVE_NO_AUDIENCE');
    await tapLive(tester);
    await tester.pumpAndSettle();
    expect(on(tester), isFalse);
    expect(find.text(l10n.liveNoAudienceTitle), findsOneWidget);
    expect(find.text(l10n.liveNoAudienceShare), findsOneWidget);
    expect(ends(phone), isEmpty, reason: 'nunca existió: no hay nada que cerrar');
  });

  testWidgets('quien no es dueño no puede compartir: se le dice que lo pida', (tester) async {
    await open(tester, accessType: 'Trainer');
    await pickHorse(tester);
    onPut = () => FakeReply.error(409, 'LIVE_NO_AUDIENCE');
    await tapLive(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.liveNoAudienceShare), findsNothing);
    expect(find.text(l10n.liveNoAudienceAsk), findsOneWidget);
  });

  testWidgets('sin red: avisa una vez, el cronómetro sigue y al volver sale sola con todos los lapsos', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    onPut = () => null;
    await tapLive(tester);
    expect(find.text(l10n.liveOffline), findsOneWidget);
    expect(on(tester), isTrue);
    await tapBody(tester);
    clock.advance(12000);
    await tapBody(tester);
    expect(find.text('0:12.00'), findsWidgets);

    onPut = () => sent;
    await tester.pump(LiveBroadcast.retry);
    await settle(tester, 4);
    expect(puts(phone).last['laps'], [12.0]);
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(l10n.liveStarted(1)), findsOneWidget);
  });

  testWidgets('el servidor ya no la acepta: se apaga con aviso y el cronómetro sigue', (tester) async {
    await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    onPut = () => FakeReply.error(409, 'LIVE_ENDED');
    await tapBody(tester);
    await settle(tester, 3);
    expect(on(tester), isFalse);
    expect(find.text(l10n.liveLost), findsOneWidget);
    clock.advance(12000);
    await tapBody(tester);
    expect(find.text('0:12.00'), findsWidgets);
  });

  testWidgets('guardar la cierra con el trabajo de cada caballo y queda apagada', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    await run(tester);
    expect(puts(phone).last['phase'], 'stopped');
    await swipe(tester, 400);
    await settle(tester, 20);
    final row = (await tester.runAsync(() => phone.database.select(phone.database.workoutTable).get()))!.single;
    expect(ends(phone), [
      {
        'reason': 'saved',
        'workouts': [
          {'idHorse': 'h1', 'idWorkout': row.id},
        ],
      },
    ]);
    expect(on(tester), isFalse);
    expect(stored(phone), isNull);
    await finishToasts(tester);
  });

  testWidgets('apagar pregunta; si después se guarda, quienes miraban reciben el trabajo', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    await run(tester);
    await tapLive(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.liveStopWatching(2)), findsOneWidget);
    await tester.tap(find.text(l10n.liveStopKeep));
    await tester.pumpAndSettle();
    expect(on(tester), isTrue);

    await tapLive(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.liveStopConfirm));
    await tester.pumpAndSettle();
    await settle(tester, 3);
    expect(on(tester), isFalse);
    expect(ends(phone).single, {'reason': 'stopped'});

    await swipe(tester, 400);
    await settle(tester, 20);
    expect(ends(phone), hasLength(2));
    expect(ends(phone).last['reason'], 'saved');
    expect(ids(phone), hasLength(1));
    await finishToasts(tester);
  });

  testWidgets('salir sin guardar la cierra como descartada', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    await run(tester);
    // Que se vaya el aviso de abajo.
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 4));
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.workoutsOpen));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoExitDiscard));
    await settle(tester);
    expect(ends(phone).single, {'reason': 'discarded'});
    await finishToasts(tester);
    expect(stored(phone), isNull);
  });

  testWidgets('un cierre sin red queda en el teléfono y sale solo después', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    onEnd = () => null;
    await tapLive(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.liveStopConfirm));
    await tester.pumpAndSettle();
    await settle(tester, 3);
    expect(stored(phone)!['ends'], hasLength(1));

    onEnd = () => const FakeReply(200, {'ended': true});
    await tester.pump(LiveBroadcast.endRetry);
    await settle(tester, 4);
    expect(stored(phone)?['ends'], isNull);
  });

  String draft() => jsonEncode({
    'snapshot': {
      'start': '05 Furlongs',
      'startedAt': DateTime.now().subtract(const Duration(minutes: 1)).toUtc().toIso8601String(),
      'totalsMs': [12000],
      'stoppedMs': null,
    },
    'horses': ['h1'],
    'surface': 'Dirt',
    'raceColor': 4278190080,
    'owner': 'user-1',
  });

  testWidgets('el sistema cerró la app: al retomar sigue la misma transmisión, con el número siguiente', (
    tester,
  ) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronoDraft_user-1': draft(),
        'ew2_live_user-1': jsonEncode({'id': 'live-vieja', 'seq': 7}),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResume));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await settle(tester, 4);
    expect(on(tester), isTrue);
    expect(ids(phone), {'live-vieja'});
    expect(puts(phone).first['seq'], 8);
    expect(puts(phone).first['laps'], [12.0]);
    expect(find.text(l10n.liveStarted(1)), findsNothing, reason: 'no es una transmisión nueva');
  });

  testWidgets('quedó abierta y no hay nada que retomar: se cierra al abrir la app', (tester) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_live_user-1': jsonEncode({'id': 'live-vieja', 'seq': 7}),
      },
    );
    await settle(tester, 5);
    expect(ids(phone), {'live-vieja'});
    expect(ends(phone).single, {'reason': 'stopped'});
    expect(on(tester), isFalse);
    expect(stored(phone), isNull);
  });

  testWidgets('con la cámara: el mismo botón y la marca; la foto sube en vivo apenas se toma', (tester) async {
    final semantics = tester.ensureSemantics();
    final bucket = FakeApi();
    const url = 'https://bucket.test/app/k/live/foto.jpg';
    final phone = await open(tester, bucket: bucket);
    phone.api.on('POST /files/uploads', [
      const FakeReply(201, {
        'ticket': 't1',
        'key': 'app/k/live/foto.jpg',
        'upload': {'method': 'PUT', 'url': url, 'headers': <String, String>{}},
      }),
    ]);
    phone.api.on('POST /files/uploads/complete', [
      const FakeReply(200, {'key': 'app/k/live/foto.jpg'}),
    ]);
    bucket.on('PUT $url', [const FakeReply(200, {})]);
    await pickHorse(tester);
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text(l10n.chronometerToolCamera)));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(find.byType(ChronoCameraView), findsOneWidget);
    await tester.tap(find.bySemanticsLabel(l10n.liveButtonOff));
    await settle(tester, 3);
    expect(on(tester), isTrue);
    expect(find.byType(LiveCameraTag), findsOneWidget);

    await tester.tap(find.bySemanticsLabel(l10n.chronoCameraPhoto));
    await settle(tester, 20);
    final asked = bodies(phone, r'^POST /files/uploads$');
    expect(asked, isNotEmpty);
    expect(asked.first['purpose'], 'live');
    expect(asked.first['idLive'], ids(phone).single);
    semantics.dispose();
  });

  testWidgets('al guardar, la foto que ya subió en vivo queda en la cola con su referencia', (tester) async {
    final phone = await open(
      tester,
      prepare: (phone) {
        final held = File('${phone.documents.path}/cronometro/foto.jpg')..createSync(recursive: true);
        held.writeAsBytesSync([0xFF, 0xD8, 0xFF, 0xD9]);
      },
      preferences: {
        'ew2_chronoDraft_user-1': jsonEncode({
          ...jsonDecode(draft()) as Map<String, Object?>,
          'snapshot': {
            'start': '05 Furlongs',
            'startedAt': DateTime.now().subtract(const Duration(minutes: 1)).toUtc().toIso8601String(),
            'totalsMs': [12000, 24000, 36000, 48000, 60000],
            'stoppedMs': 60000,
          },
          'media': [
            {'path': 'cronometro/foto.jpg', 'contentType': 'image/jpeg', 'cellular': false},
          ],
        }),
        'ew2_live_user-1': jsonEncode({
          'id': 'live-vieja',
          'seq': 7,
          'files': {
            'cronometro/foto.jpg': {'idLive': 'live-vieja', 'key': 'app/k/live/foto.jpg'},
          },
        }),
      },
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoResumeSave(5)));
    await settle(tester, 30);
    final List<FileUploadRow> rows = (await tester.runAsync(
      () => phone.database.select(phone.database.fileUploadTable).get(),
    ))!;
    expect(jsonDecode(rows.single.ref!), {'idLive': 'live-vieja', 'key': 'app/k/live/foto.jpg'});
    expect(ends(phone).last['reason'], 'saved');
    await finishToasts(tester);
  });

  testWidgets('el aviso con botón se va solo: no se queda tapando la barra de abajo', (tester) async {
    await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    expect(find.text(l10n.liveStarted(1)), findsOneWidget);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 4));
    }
    expect(find.text(l10n.liveStarted(1)), findsNothing);
  });

  // Luis, 12-Dic: terminó con 5 lapsos y el visor se quedó en 4, porque guardó con el envío anterior en camino.
  testWidgets('guardar con un envío en camino: el último lapso sale antes del cierre', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    onPut = () =>
        const FakeReply(200, {'notified': 0, 'audience': 1, 'viewers': 1}, delay: Duration(milliseconds: 1500));
    await run(tester);
    await swipe(tester, 400);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
      await settle(tester, 2);
    }
    expect(puts(phone).last['laps'], hasLength(5));
    expect(puts(phone).last['phase'], 'stopped');
    final calls = phone.api.matching(r'^(PUT|POST) /live/');
    expect(calls.last.path, endsWith('/end'), reason: 'el cierre va después de la última foto');
    expect(ends(phone).single['reason'], 'saved');
    expect(stored(phone), isNull);
    await finishToasts(tester);
  });

  testWidgets('guardar sin red: la última foto queda en el teléfono con su cierre y salen juntas', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    await tapLive(tester);
    onPut = () => null;
    onEnd = () => null;
    await run(tester);
    await swipe(tester, 400);
    await settle(tester, 20);
    final waiting = (stored(phone)!['ends']! as List).single as Map;
    expect((waiting['last'] as Map)['laps'], hasLength(5));
    final before = ends(phone).length;

    onPut = () => sent;
    onEnd = () => const FakeReply(200, {'ended': true});
    await tester.pump(LiveBroadcast.endRetry);
    await settle(tester, 6);
    expect(puts(phone).last['laps'], hasLength(5));
    expect(ends(phone).length, before + 1);
    expect(stored(phone), isNull);
    await finishToasts(tester);
  });

  testWidgets('si nunca salió, guardar no crea una transmisión a destiempo', (tester) async {
    final phone = await open(tester);
    await pickHorse(tester);
    onPut = () => null;
    await tapLive(tester);
    await run(tester);
    await swipe(tester, 400);
    final before = puts(phone).length;
    onPut = () => sent;
    await settle(tester, 10);
    await tester.pump(LiveBroadcast.endRetry);
    await settle(tester, 4);
    expect(puts(phone), hasLength(before));
    await finishToasts(tester);
  });
}
