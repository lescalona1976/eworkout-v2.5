import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:eworkout/app/router.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_record.dart';
import 'package:eworkout/features/audio/voice_recorder.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

import '../../support/app_harness.dart';
import '../../support/fake_video.dart';
import '../../support/fakes.dart';
import '../../support/horses_fixtures.dart';
import '../../support/workouts_fixtures.dart';

// La galería del trabajo (maqueta 2.1, cuadro 5; maqueta de fotos y archivos, cuadro 7): «Agregar» solo para quien edita, la
// hoja con sus tres caminos y «Público» o «Equipo» (sin «Privado», P12), y lo que espera subir se ve y se quita sin red.
void main() {
  final l10n = AppLocalizationsEs();

  setUp(() => VideoPlayerPlatform.instance = FakeVideoPlatform());

  Future<TestPhone> openGallery(
    WidgetTester tester, {
    String access = 'Owner',
    List<Override> extraOverrides = const [],
  }) async {
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    phone.api.on('GET /sync/changes', [
      FakeReply(200, changesPage([horseChange(id: 'h1', name: 'Luna Tormenta', accessType: access), workoutChange()])),
    ]);
    await phone.pump(tester, preferenceValues: {'ew2_onboarding': false}, extraOverrides: extraOverrides);
    await tester.pump(AppDuration.splashMinimum);
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(Scaffold).last)).go(AppRoutes.workoutsOf(idHorse: 'h1', id: 'w1'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Galería'));
    await tester.pumpAndSettle();
    return phone;
  }

  testWidgets(
    'el Owner ve «Agregar» y abre la hoja: tres caminos, y quién lo ve con «Equipo» marcado y sin «Privado»',
    (tester) async {
      await openGallery(tester);
      expect(find.widgetWithText(AppButton, l10n.galleryAdd), findsOneWidget);
      expect(find.text(l10n.galleryEmpty), findsOneWidget);

      await tester.tap(find.widgetWithText(AppButton, l10n.galleryAdd));
      await tester.pumpAndSettle();
      expect(find.text(l10n.galleryTakePhoto), findsOneWidget);
      expect(find.text(l10n.galleryRecordVideo), findsOneWidget);
      expect(find.text(l10n.galleryFromPhone), findsOneWidget);
      expect(find.text(l10n.audiencePublic), findsOneWidget);
      expect(find.text(l10n.audienceTeam), findsOneWidget);
      expect(find.text(l10n.audiencePrivate), findsNothing);
    },
  );

  testWidgets('el Guest ve la galería sin «Agregar»', (tester) async {
    await openGallery(tester, access: 'Guest');
    expect(find.widgetWithText(AppButton, l10n.galleryAdd), findsNothing);
    expect(find.text(l10n.galleryEmpty), findsOneWidget);
  });

  testWidgets('lo agregado sin red se ve con «Sin subir» y su cuenta arriba; quitarlo lo olvida sin llamar al API', (
    tester,
  ) async {
    final phone = await openGallery(tester);
    final file = File('${phone.documents.path}/pendientes/p1.mp4')..createSync(recursive: true);
    file.writeAsBytesSync(List.filled(300, 1));
    await tester.runAsync(
      () => phone.database
          .into(phone.database.fileUploadTable)
          .insert(
            FileUploadTableCompanion.insert(
              id: 'p1',
              idUser: 'user-1',
              purpose: FilePurpose.workout,
              target: 'w1',
              op: FileOp.upload,
              path: const Value('pendientes/p1.mp4'),
              contentType: const Value('video/mp4'),
              size: const Value(300),
              audience: const Value('team'),
              attempts: const Value(1),
              createdAt: DateTime.utc(2026, 12, 9),
            ),
          ),
    );
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryQueue(1)), findsOneWidget);
    expect(find.text(l10n.galleryNotUploaded), findsOneWidget);
    expect(find.text(l10n.galleryVideos(1)), findsOneWidget);

    final trash = find.byIcon(Icons.delete_outline_rounded);
    await tester.ensureVisible(trash);
    await tester.pumpAndSettle();
    await tester.tap(trash);
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryDeleteTitle), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, l10n.galleryDelete));
    await tester.pumpAndSettle();
    expect(find.text(l10n.galleryRemoved), findsOneWidget);
    expect(find.text(l10n.galleryNotUploaded), findsNothing);
    expect(await tester.runAsync(() => phone.database.select(phone.database.fileUploadTable).get()), isEmpty);
    expect(phone.api.calls('DELETE /workouts/w1/files'), isEmpty);
  });

  // ------------------------------------------------------------------------------------- La nota de voz (cuadro 6, como eAuction)

  // El botón late sin parar: el reloj se avanza a mano, dejando correr también lo que no es del reloj de la prueba.
  Future<void> settle(WidgetTester tester, [int steps = 20]) async {
    for (var i = 0; i < steps; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<(TestPhone, FakeVoiceRecorder)> recordVoice(
    WidgetTester tester, {
    bool permission = true,
    bool broken = false,
  }) async {
    final recorder = FakeVoiceRecorder(permission: permission, broken: broken);
    final phone = await openGallery(tester, extraOverrides: [voiceRecorderProvider.overrideWithValue(() => recorder)]);
    await tester.tap(find.widgetWithText(AppButton, l10n.galleryAdd));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.galleryRecordVoice));
    await settle(tester);
    return (phone, recorder);
  }

  Future<List<FileUploadRow>> queued(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.fileUploadTable).get()))!;

  testWidgets(
    'grabar: la hoja cambia a «Grabando» con el botón que late; «Listo» la deja en la cola como audio de después',
    (tester) async {
      final (phone, recorder) = await recordVoice(tester);
      expect(find.text(l10n.voiceRecording), findsOneWidget);
      expect(find.byType(AppRecordPulse), findsOneWidget);
      expect(find.byType(AppLevelMeter), findsOneWidget);
      expect(find.text(l10n.voiceRecordingHint), findsOneWidget);
      expect(recorder.path, contains('/grabando/'));

      await tester.tap(find.widgetWithText(AppButton, l10n.voiceDone));
      await settle(tester);
      expect(recorder.stopped, isTrue);
      expect(recorder.disposed, isTrue);
      expect(find.text(l10n.voiceSaved), findsOneWidget);
      expect(find.text(l10n.voiceRecording), findsNothing);
      final row = (await queued(tester, phone)).single;
      expect(row.contentType, 'audio/mp4');
      expect(row.moment, 'after');
      expect(row.audience, 'team');
      expect(row.size, 640);
      // Se movió, no se copió: lo grabado ya no está en la carpeta de grabar.
      expect(File(recorder.path!).existsSync(), isFalse);
      expect(File('${phone.documents.path}/${row.path}').existsSync(), isTrue);
    },
  );

  testWidgets('«Descartar» la borra y no deja nada en la cola', (tester) async {
    final (phone, recorder) = await recordVoice(tester);
    await tester.tap(find.widgetWithText(AppButton, l10n.voiceDiscard));
    await settle(tester);
    expect(recorder.cancelled, isTrue);
    expect(find.text(l10n.voiceDiscarded), findsOneWidget);
    expect(await queued(tester, phone), isEmpty);
  });

  testWidgets('una llamada a media grabación guarda lo grabado', (tester) async {
    final (phone, recorder) = await recordVoice(tester);
    recorder.interruptionsController.add(null);
    await settle(tester);
    expect(recorder.stopped, isTrue);
    expect(find.text(l10n.voiceRecording), findsNothing);
    expect(await queued(tester, phone), hasLength(1));
  });

  testWidgets('a los 10 minutos se guarda sola y lo dice', (tester) async {
    final (phone, recorder) = await recordVoice(tester);
    await tester.pump(AppDuration.voiceNoteMax);
    await settle(tester);
    expect(recorder.stopped, isTrue);
    expect(find.text(l10n.voiceLimitReached), findsOneWidget);
    expect(await queued(tester, phone), hasLength(1));
  });

  testWidgets('sin permiso del micrófono, la hoja lleva a los ajustes y no graba', (tester) async {
    final (phone, recorder) = await recordVoice(tester, permission: false);
    expect(find.text(l10n.voiceMicTitle), findsOneWidget);
    expect(find.text(l10n.voiceOpenSettings), findsOneWidget);
    expect(recorder.path, isNull);
    expect(await queued(tester, phone), isEmpty);
  });

  testWidgets('si el micrófono no arranca, la hoja lo dice y no queda ningún error suelto', (tester) async {
    final (phone, recorder) = await recordVoice(tester, broken: true);
    expect(find.text(l10n.voiceStartFailed), findsOneWidget);
    expect(find.text(l10n.galleryRecordVoice), findsOneWidget);
    expect(recorder.disposed, isTrue);
    expect(tester.takeException(), isNull);
    expect(await queued(tester, phone), isEmpty);
  });
}
