import 'dart:convert';
import 'dart:io';

import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/features/audio/voice_recorder.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/features/chronometer/widgets/laps_table.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// La fase 4 del cronómetro (maqueta 2, cuadros 2, 3, 6, 7 y 8): la nota de voz antes, durante y después de correr, el
// comentario, sus insignias, el borrador, guardar a cada trabajo de la sesión y descartar.
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;
  late List<FakeVoiceRecorder> recorders;

  Future<TestPhone> open(
    WidgetTester tester, {
    Map<String, Object> preferences = const {},
    List<Map<String, Object?>> horses = const [],
    bool microphone = true,
    void Function(TestPhone phone)? setUp,
  }) async {
    clock = FakeClock();
    recorders = [];
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [FakeReply(200, changesPage(horses))]);
    setUp?.call(phone);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, ...preferences},
      extraOverrides: [
        chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset)),
        voiceRecorderProvider.overrideWithValue(() {
          final recorder = FakeVoiceRecorder(permission: microphone);
          recorders.add(recorder);
          return recorder;
        }),
      ],
    );
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    return phone;
  }

  // Mover archivos y escribir en drift es real: necesita vueltas fuera del reloj falso.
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

  Future<void> stop(WidgetTester tester) async {
    clock.advance(12000);
    await tester.fling(find.byType(GestureStrip), const Offset(0, -400), 1500);
    await tester.pump();
    await settle(tester);
  }

  Future<void> save(WidgetTester tester) async {
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
  }

  Future<List<WorkoutRow>> saved(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.workoutTable).get()))!;

  Future<List<FileUploadRow>> queued(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.fileUploadTable).get()))!;

  Map<String, Object?>? draftOf(TestPhone phone) {
    final text = phone.preferences.chronoDraftJson('user-1');
    return text == null ? null : jsonDecode(text) as Map<String, Object?>;
  }

  // El aviso corto tapa la barra de abajo mientras dura.
  Future<void> hideToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pumpAndSettle();
  }

  // La nota con su hoja, sin el reloj corriendo (cuadro 7).
  Future<void> noteWithSheet(WidgetTester tester) async {
    await tester.tap(find.text(l10n.chronometerToolNote));
    await settle(tester, 5);
    // La hoja termina de entrar (el botón que late no deja asentar).
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(l10n.voiceRecording), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, l10n.voiceDone));
    await settle(tester);
    await tester.pumpAndSettle();
  }

  testWidgets('la nota antes de correr: queda con el trabajo, cuenta en la insignia y va al borrador', (tester) async {
    final phone = await open(tester);
    await noteWithSheet(tester);
    expect(find.text(l10n.chronoNoteKept), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    final notes = draftOf(phone)!['notes']! as List;
    expect(notes, hasLength(1));
    expect(draftOf(phone)!['snapshot'], isNull);
    expect(File('${phone.documents.path}/${notes.single}').existsSync(), isTrue);
    // Todavía no hay trabajo: nada en la cola.
    expect(await queued(tester, phone), isEmpty);
  });

  testWidgets('corriendo, la nota se graba sin hoja: «Detener nota», la franja roja, y se guarda al tocar', (
    tester,
  ) async {
    final phone = await open(tester);
    await laps(tester, 2);
    await tester.tap(find.text(l10n.chronometerToolNote));
    await settle(tester, 5);
    expect(find.text(l10n.voiceRecording), findsNothing);
    expect(find.text(l10n.chronoNoteStop), findsOneWidget);
    expect(find.text(l10n.chronoNoteRecording('0:00')), findsOneWidget);
    // El reloj sigue: un lapso con la nota grabando.
    clock.advance(12000);
    await tapBody(tester);
    await tester.tap(find.text(l10n.chronoNoteStop));
    await settle(tester);
    expect(recorders.single.stopped, isTrue);
    expect(find.text(l10n.chronoNoteStop), findsNothing);
    expect((draftOf(phone)!['notes']! as List), hasLength(1));
    expect((draftOf(phone)!['snapshot']! as Map)['totalsMs'], hasLength(3));
  });

  testWidgets('al detener el trabajo la nota termina sola y se guarda con él, como «durante»', (tester) async {
    final phone = await open(tester);
    await laps(tester, 2);
    await tester.tap(find.text(l10n.chronometerToolNote));
    await settle(tester, 5);
    clock.advance(12000);
    await tapBody(tester);
    clock.advance(12000);
    await tapBody(tester);
    await stop(tester);
    expect(recorders.single.stopped, isTrue);
    await save(tester);
    final workout = (await saved(tester, phone)).single;
    final row = (await queued(tester, phone)).single;
    expect(row.target, workout.id);
    expect(row.contentType, 'audio/mp4');
    expect(row.moment, 'during');
    expect(row.audience, 'team');
    expect(File('${phone.documents.path}/${row.path}').existsSync(), isTrue);
    // La espera del cronómetro queda vacía, y el borrador también.
    expect(Directory('${phone.documents.path}/cronometro').listSync(), isEmpty);
    expect(draftOf(phone), isNull);
  });

  testWidgets('el comentario: insignia, apagado corriendo, y va dentro de cada trabajo de la sesión', (tester) async {
    final phone = await open(
      tester,
      horses: [
        horseChange(id: 'h1', name: 'Luna Tormenta'),
        horseChange(id: 'h2', name: 'Rayo del Bajío'),
      ],
    );
    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pump();
    await tester.tap(find.text('Rayo del Bajío'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoHorsesDone(2)));
    await tester.pumpAndSettle();

    await tester.tap(find.text(l10n.chronometerToolComment));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Salió fuerte, se abrió en la curva.');
    await tester.tap(find.text(l10n.commentVisibleSwitch));
    await tester.tap(find.text(l10n.chronoCommentSave));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoCommentKept), findsOneWidget);
    expect((draftOf(phone)!['comment']! as Map)['visible'], isTrue);

    await laps(tester, 2);
    // Corriendo no se abre (el reloj repinta siempre: no se espera a que se asiente).
    await tester.tap(find.text(l10n.chronometerToolComment), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text(l10n.chronoCommentSave), findsNothing);
    clock.advance(12000);
    await tapBody(tester);
    clock.advance(12000);
    await tapBody(tester);
    await stop(tester);
    await save(tester);
    final rows = await saved(tester, phone);
    expect(rows, hasLength(2));
    for (final row in rows) {
      expect(row.comments, 'Salió fuerte, se abrió en la curva.');
      expect(row.isVisibleComments, isTrue);
    }
  });

  testWidgets('quitar el comentario antes de guardar', (tester) async {
    final phone = await open(tester);
    await tester.tap(find.text(l10n.chronometerToolComment));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Revisar herraje');
    await tester.tap(find.text(l10n.chronoCommentSave));
    await tester.pumpAndSettle();
    await hideToast(tester);
    await tester.tap(find.text(l10n.chronometerToolComment));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoCommentRemove));
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoCommentRemoved), findsOneWidget);
    expect(draftOf(phone), isNull);
  });

  testWidgets('las notas de dos caballos: una en la cola de cada trabajo', (tester) async {
    final phone = await open(
      tester,
      horses: [
        horseChange(id: 'h1', name: 'Luna Tormenta'),
        horseChange(id: 'h2', name: 'Rayo del Bajío'),
      ],
    );
    await tester.tap(find.text(l10n.workoutNoHorse));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Luna Tormenta'));
    await tester.pump();
    await tester.tap(find.text('Rayo del Bajío'));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.chronoHorsesDone(2)));
    await tester.pumpAndSettle();
    await noteWithSheet(tester);
    await laps(tester, 4);
    await stop(tester);
    await save(tester);
    final workouts = {for (final row in await saved(tester, phone)) row.id};
    final files = await queued(tester, phone);
    expect(files, hasLength(2));
    expect({for (final row in files) row.target}, workouts);
    expect(files.map((row) => row.path).toSet(), hasLength(2));
  });

  testWidgets('descartar el trabajo descarta sus notas y su comentario', (tester) async {
    final draft = jsonEncode({
      'snapshot': {
        'start': '05 Furlongs',
        'startedAt': DateTime.now().subtract(const Duration(minutes: 2)).toUtc().toIso8601String(),
        'totalsMs': [12000],
        'stoppedMs': null,
      },
      'horses': <String>[],
      'surface': 'Dirt',
      'raceColor': 4278190080,
      'owner': 'user-1',
      'notes': ['cronometro/a.m4a'],
      'comment': {'text': 'Nada', 'visible': false},
    });
    final phone = await open(
      tester,
      preferences: {'ew2_chronoDraft_user-1': draft},
      setUp: (phone) => (File(
        '${phone.documents.path}/cronometro/a.m4a',
      )..createSync(recursive: true)).writeAsBytesSync(List.filled(10, 1)),
    );
    await settle(tester, 5);
    await tester.pumpAndSettle();
    // La hoja de retomar dice que lleva una nota y comentario.
    expect(find.textContaining(l10n.chronoNotesN(1)), findsOneWidget);
    expect(find.textContaining(l10n.chronoWithComment), findsOneWidget);
    await tester.tap(find.text(l10n.chronoResumeDiscard));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(draftOf(phone), isNull);
    expect(File('${phone.documents.path}/cronometro/a.m4a').existsSync(), isFalse);
    expect(await saved(tester, phone), isEmpty);
    expect(await queued(tester, phone), isEmpty);
  });

  testWidgets('al abrir, las notas y el comentario sin reloj vuelven solos, sin hoja', (tester) async {
    final draft = jsonEncode({
      'snapshot': null,
      'horses': <String>[],
      'surface': 'Dirt',
      'raceColor': 4278190080,
      'owner': 'user-1',
      'notes': ['cronometro/a.m4a', 'cronometro/b.m4a'],
      'comment': {'text': 'Firme', 'visible': false},
    });
    final phone = await open(tester, preferences: {'ew2_chronoDraft_user-1': draft});
    await settle(tester, 5);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoResumeTitle), findsNothing);
    expect(find.text('2'), findsWidgets);
    expect(find.text('1'), findsWidgets);
    expect(draftOf(phone)!['notes'], hasLength(2));
  });

  testWidgets('sin permiso del micrófono, corriendo: lo dice sin tapar el reloj', (tester) async {
    await open(tester, microphone: false);
    await laps(tester, 1);
    await tester.tap(find.text(l10n.chronometerToolNote));
    await settle(tester, 5);
    expect(find.text(l10n.chronoNoteMicMissing), findsOneWidget);
    expect(find.text(l10n.voiceMicTitle), findsNothing);
    expect(find.text(l10n.chronoNoteStop), findsNothing);
  });
}
