import 'dart:convert';

import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/features/calendar/calendar_screen.dart';
import 'package:eworkout/features/chronometer/track/track_model.dart';
import 'package:eworkout/features/live/live_viewer_screen.dart';
import 'package:eworkout/features/live/live_widgets.dart';
import 'package:eworkout/features/notifications/push_service.dart';
import 'package:eworkout/features/workouts/screens/workouts_screen.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/live_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// Quien mira (fase 7; maqueta del 12-Dic, cuadros 9 a 14): por dónde se entra, lo que se ve en cada momento, los sonidos, sin señal y
// cómo termina.
void main() {
  final l10n = AppLocalizationsEs();
  final lapsMax = TrackStart.fromDistance('05 Furlongs').lapsMax;

  Future<TestPhone> open(
    WidgetTester tester, {
    Map<String, Object> preferences = const {},
    List<Map<String, Object?>> lives = const [],
    List<Map<String, Object?>> workouts = const [],
    FakeReply? watch,
  }) async {
    final phone = TestPhone(
      secure: {
        SecureStore.refreshTokenKey: 'refresh-token-0123456789',
        SecureStore.userKey: jsonEncode(authResultJson()['user']),
      },
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      // Guest: quien solo mira también entra.
      FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: 'Guest'), ...workouts])),
    ]);
    phone.api.on('GET /live', [
      FakeReply(200, {'data': lives}),
    ]);
    phone.api.on('GET /live/l1', [watch ?? FakeReply(200, liveWatchJson(liveJson()))]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false, ...preferences});
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  ProviderContainer container(WidgetTester tester) =>
      ProviderScope.containerOf(tester.element(find.byType(MaterialApp).first));

  // Corriendo, la pista se repinta siempre: cuadros fijos, no `pumpAndSettle`.
  Future<void> frames(WidgetTester tester, [int count = 10]) async {
    for (var i = 0; i < count; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> enter(WidgetTester tester) async {
    container(tester).read(routerProvider).push(AppRoutes.live('l1'));
    await frames(tester);
  }

  // La siguiente respuesta del API, con su espera de 2 segundos.
  Future<void> next(
    WidgetTester tester,
    TestPhone phone,
    Map<String, Object?> live, {
    List<Map<String, Object?>> files = const [],
    Duration wait = LiveViewerScreen.every,
  }) async {
    phone.api.on('GET /live/l1', [FakeReply(200, liveWatchJson(live, files: files))]);
    await tester.pump(wait);
    await frames(tester, 3);
  }

  String path(WidgetTester tester) => topPath(container(tester).read(routerProvider));

  testWidgets('«En vivo ahora» sale en el cronómetro con quién cronometra y abre el visor; las mías no salen', (
    tester,
  ) async {
    await open(
      tester,
      lives: [
        liveJson(),
        liveJson(id: 'l2', mine: true, horses: ['Caballo Mío']),
      ],
    );
    expect(find.text(l10n.liveNowCount(1)), findsOneWidget, reason: 'la mía no cuenta');
    await tester.tap(find.text(l10n.liveNowCount(1)));
    await frames(tester);
    expect(find.text(l10n.liveNowTitle), findsOneWidget);
    expect(find.text('Luna Tormenta'), findsOneWidget);
    expect(find.text('Caballo Mío'), findsNothing);
    await tester.tap(find.text('Luna Tormenta'));
    await frames(tester);
    expect(find.byType(LiveViewerScreen), findsOneWidget);
    expect(path(tester), AppRoutes.live('l1'));
  });

  testWidgets(
    'sin transmisiones, el botón no sale; la siguiente consulta lo muestra y, si terminan, la hoja se cierra',
    (tester) async {
      final phone = await open(tester);
      expect(find.byType(LiveNowChip), findsNothing);
      phone.api.on('GET /live', [
        FakeReply(200, {
          'data': [liveJson()],
        }),
      ]);
      await tester.pump(LiveNowPoller.every);
      await frames(tester, 3);
      expect(find.byType(LiveNowChip), findsOneWidget);

      // Con la hoja abierta, si el último termina, se cierra sola.
      await tester.tap(find.byType(LiveNowChip));
      await frames(tester);
      expect(find.byType(LiveNowSheet), findsOneWidget);
      phone.api.on('GET /live', [
        const FakeReply(200, {'data': <Object>[]}),
      ]);
      await tester.pump(LiveNowPoller.every);
      await frames(tester);
      expect(find.byType(LiveNowSheet), findsNothing);
      expect(find.byType(LiveNowChip), findsNothing);
    },
  );

  testWidgets('entra a la mitad: el reloj ya va donde va la pista y sigue solo, con sus lapsos', (tester) async {
    final phone = await open(
      tester,
      preferences: {
        'ew2_chronometer': jsonEncode({'isFirstCall': true}),
      },
    );
    await enter(tester);
    expect(find.text('Luna Tormenta'), findsOneWidget);
    expect(find.text(l10n.liveTimedBy('Iván Solís')), findsOneWidget);
    expect(find.byType(LiveBadge), findsWidgets);
    expect(find.textContaining('0:26.'), findsWidgets);
    expect(find.text(l10n.chronoLapOf(2, lapsMax)), findsOneWidget);
    expect(phone.sounds.calls, contains('firstCall'));
    expect(phone.awake.on, isTrue);
  });

  testWidgets('esperando, arranca, marca un lapso y se detiene: cada cosa con su sonido', (tester) async {
    final phone = await open(
      tester,
      watch: FakeReply(200, liveWatchJson(liveJson(phase: 'ready', elapsedMs: 0, totals: const []))),
    );
    await enter(tester);
    expect(find.text(l10n.liveWaitingStart), findsOneWidget);
    expect(find.text('0:00.00'), findsWidgets);

    await next(tester, phone, liveJson(elapsedMs: 1200, totals: const []));
    expect(phone.sounds.calls.last, startsWith('started'));
    expect(find.text(l10n.chronoLapOf(1, lapsMax)), findsOneWidget);

    await next(tester, phone, liveJson(elapsedMs: 13000, totals: const [12400]));
    expect(phone.sounds.calls.last, 'lap');

    await next(tester, phone, liveJson(phase: 'stopped', elapsedMs: 24800, totals: const [12400, 24800]));
    expect(phone.sounds.calls.last, 'lap(last)');
    expect(find.text('0:24.80'), findsWidgets);
  });

  testWidgets('el comentario se ve; una nota de voz nueva avisa y trae su marca', (tester) async {
    final phone = await open(tester, watch: FakeReply(200, liveWatchJson(liveJson(comments: 'Va suelta'))));
    await enter(tester);
    expect(find.text('Va suelta'), findsOneWidget);
    await next(
      tester,
      phone,
      liveJson(comments: 'Va suelta'),
      files: [liveFileJson('nota.m4a', type: 'audio/mp4')],
    );
    expect(find.text(l10n.liveNewNote('Iván Solís')), findsOneWidget);
    expect(find.text(l10n.liveNotes(1)), findsOneWidget);
    expect(find.text(l10n.liveNewTag), findsOneWidget);
  });

  testWidgets('una foto nueva avisa con «Ver»', (tester) async {
    final phone = await open(tester);
    await enter(tester);
    await next(tester, phone, liveJson(), files: [liveFileJson('foto.jpg')]);
    expect(find.text(l10n.liveNewPhoto('Iván Solís')), findsOneWidget);
    expect(find.text(l10n.liveSee), findsOneWidget);
    expect(find.text(l10n.livePhotos(1)), findsOneWidget);
  });

  testWidgets('un minuto sin señal de la pista: lo dice y se queda en el último lapso; al volver se pone al día', (
    tester,
  ) async {
    final phone = await open(tester);
    await enter(tester);
    await next(tester, phone, liveJson(elapsedMs: 90000, signalAgeMs: 65000));
    expect(find.textContaining('Sin señal en la pista'), findsOneWidget);
    expect(find.text(l10n.liveLastLap(1)), findsOneWidget);
    expect(find.text('0:12.40'), findsWidgets);

    await next(tester, phone, liveJson(elapsedMs: 92000, totals: const [12400, 24800]));
    expect(find.textContaining('Sin señal en la pista'), findsNothing);
    expect(find.textContaining('1:32.'), findsWidgets);
  });

  testWidgets('sin red en mi teléfono, sigue intentando y conserva lo que tenía', (tester) async {
    final phone = await open(tester);
    await enter(tester);
    phone.api.replies.remove('GET /live/l1');
    await tester.pump(LiveViewerScreen.every);
    await frames(tester, 3);
    expect(find.text('Luna Tormenta'), findsOneWidget);
    await next(tester, phone, liveJson(elapsedMs: 40000, totals: const [12400, 24800]));
    expect(find.text(l10n.chronoLapOf(3, lapsMax)), findsOneWidget);
  });

  testWidgets('se guarda: primero espera el trabajo y luego lo abre en el carrusel', (tester) async {
    final phone = await open(tester, workouts: [workoutChange(id: 'w5')]);
    await enter(tester);
    Map<String, Object?> ended({required bool saved}) => liveJson(
      ended: true,
      endReason: 'saved',
      phase: 'stopped',
      elapsedMs: 24800,
      totals: const [12400, 24800],
      idWorkout: 'w5',
      saved: saved,
    );
    await next(tester, phone, ended(saved: false));
    expect(find.text(l10n.liveEndedBadge), findsWidgets);
    expect(find.text(l10n.liveSavingWorkout('Iván Solís')), findsOneWidget);

    await next(tester, phone, ended(saved: true), wait: LiveViewerScreen.everyEnded);
    expect(find.text(l10n.liveVideoLater), findsOneWidget);
    await tester.ensureVisible(find.text(l10n.liveOpenWorkout));
    await tester.tap(find.text(l10n.liveOpenWorkout));
    await frames(tester, 20);
    expect(find.byType(WorkoutsScreen), findsOneWidget);
  });

  testWidgets('entra cuando ya estaba guardado: abre el trabajo de una vez', (tester) async {
    await open(
      tester,
      workouts: [workoutChange(id: 'w5')],
      watch: FakeReply(
        200,
        liveWatchJson(liveJson(ended: true, endReason: 'saved', phase: 'stopped', idWorkout: 'w5', saved: true)),
      ),
    );
    await enter(tester);
    await frames(tester, 20);
    expect(find.byType(WorkoutsScreen), findsOneWidget);
    expect(find.byType(LiveViewerScreen), findsNothing);
  });

  testWidgets('apagó, descartó o se perdió la señal: cada final con su texto', (tester) async {
    final phone = await open(tester);
    await enter(tester);
    await next(tester, phone, liveJson(ended: true, endReason: 'stopped', phase: 'stopped'));
    expect(find.text(l10n.liveStoppedBody('Iván Solís')), findsOneWidget);
    await next(
      tester,
      phone,
      liveJson(ended: true, endReason: 'timeout', phase: 'running'),
      wait: LiveViewerScreen.everyEnded,
    );
    expect(find.text(l10n.liveTimeoutBody), findsOneWidget);
    await next(
      tester,
      phone,
      liveJson(ended: true, endReason: 'discarded', phase: 'stopped'),
      wait: LiveViewerScreen.everyEnded,
    );
    expect(find.text(l10n.liveDiscardedBody('Iván Solís')), findsOneWidget);
    // Ya no hay nada que esperar.
    final asked = phone.api.calls('GET /live/l1').length;
    await tester.pump(const Duration(seconds: 20));
    await frames(tester, 3);
    expect(phone.api.calls('GET /live/l1'), hasLength(asked));
  });

  testWidgets('ya no tengo acceso, o no existe: lo dice y deja volver', (tester) async {
    await open(tester, watch: FakeReply.error(404, 'LIVE_NOT_FOUND'));
    await enter(tester);
    expect(find.text(l10n.liveGoneTitle), findsOneWidget);
  });

  testWidgets('al salir se apagan los sonidos y deja de preguntar', (tester) async {
    final phone = await open(tester);
    await enter(tester);
    container(tester).read(routerProvider).pop();
    await frames(tester);
    expect(find.byType(LiveViewerScreen), findsNothing);
    expect(phone.sounds.calls.last, 'silence');
    final asked = phone.api.calls('GET /live/l1').length;
    await tester.pump(const Duration(seconds: 10));
    await frames(tester, 3);
    expect(phone.api.calls('GET /live/l1'), hasLength(asked));
  });

  PushMessage push({String phase = 'running'}) => PushMessage.fromData({
    'typeElement': 'live',
    'idLive': 'l1',
    'idHorse': 'h1',
    'horseName': 'Luna Tormenta',
    'phase': phase,
    'startedBy': 'u9',
    'startedByName': 'Iván Solís',
  }, title: 'Live');

  testWidgets('el push: con la app abierta, el aviso corto con «Abrir»; tocado, abre el visor una sola vez', (
    tester,
  ) async {
    final phone = await open(tester);
    phone.push.foregroundMessages.add(push(phase: 'ready'));
    await frames(tester, 5);
    expect(find.text('${l10n.livePushReady('Iván Solís')} · Luna Tormenta'), findsOneWidget);
    expect(find.text(l10n.reminderOpen), findsOneWidget);

    phone.push.openedMessages.add(push());
    await frames(tester);
    expect(find.byType(LiveViewerScreen), findsOneWidget);
    phone.push.openedMessages.add(push());
    await frames(tester);
    expect(find.byType(LiveViewerScreen, skipOffstage: false), findsOneWidget);
  });

  testWidgets('el aviso de un agendado que otro ya transmite abre el visor, no el Calendario', (tester) async {
    final phone = await open(
      tester,
      lives: [liveJson(idScheduled: 'w3')],
      workouts: [workoutChange(id: 'w3', date: '2027-03-01T07:00:00', isCalendar: 1, laps: const [], createdBy: 'u9')],
    );
    phone.push.openedMessages.add(
      PushMessage.fromData(const {
        'typeElement': PushType.scheduled,
        'workoutId': 'w3',
        'idHorse': 'h1',
        'horseName': 'Luna Tormenta',
        'scheduledByName': 'Iván Solís',
        'scheduledDate': '2027-03-01 07:00:00',
      }, title: 'Workout Scheduled'),
    );
    await frames(tester, 20);
    expect(find.byType(LiveViewerScreen), findsOneWidget);
    expect(find.byType(CalendarScreen), findsNothing);
  });
}
