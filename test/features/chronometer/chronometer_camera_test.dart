import 'dart:convert';
import 'dart:io';

import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/design/tokens.dart';
import 'package:eworkout/design/widgets/app_button.dart';
import 'package:eworkout/design/widgets/app_nav_bar.dart';
import 'package:eworkout/features/chronometer/camera/camera_view.dart';
import 'package:eworkout/features/chronometer/camera/chrono_camera.dart';
import 'package:eworkout/features/chronometer/camera/screen_recorder.dart';
import 'package:eworkout/features/chronometer/chronometer_screen.dart';
import 'package:eworkout/features/chronometer/widgets/gesture_strip.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/app_harness.dart';
import '../../support/fakes.dart';
import 'chronometer_controller_test.dart' show FakeClock;

// La fase 5 del cronómetro (maqueta 2, cuadros 4 y 5): la cámara de eAuction 2.0, su hoja de la primera vez, la foto, grabar
// la pantalla al arrancar con la cámara abierta, el video con el trabajo (público, como la 2.3.1), sin permiso y atrás.
void main() {
  final l10n = AppLocalizationsEs();
  late FakeClock clock;

  Future<TestPhone> open(
    WidgetTester tester, {
    bool introShown = true,
    Map<String, Object> preferences = const {},
    void Function(TestPhone phone)? setUp,
  }) async {
    clock = FakeClock();
    final user = authResultJson()['user']!;
    final phone = TestPhone(
      secure: {SecureStore.refreshTokenKey: 'refresh-token-0123456789', SecureStore.userKey: jsonEncode(user)},
    );
    phone.api.on('POST /auth/refresh', [FakeReply(200, authResultJson())]);
    setUp?.call(phone);
    await phone.pump(
      tester,
      preferenceValues: {'ew2_onboarding': false, if (introShown) 'ew2_cameraIntroShown': true, ...preferences},
      extraOverrides: [chronoClockProvider.overrideWithValue((offset) => clock = FakeClock(offset))],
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

  Future<void> openCamera(WidgetTester tester) async {
    await tester.tap(find.descendant(of: find.byType(AppNavBar), matching: find.text(l10n.chronometerToolCamera)));
    await tester.pumpAndSettle();
    await settle(tester, 5);
  }

  Finder button(String label) => find.bySemanticsLabel(label);

  Future<void> tapPreview(WidgetTester tester) async {
    await tester.tap(find.byKey(FakeChronoCamera.previewKey), warnIfMissed: false);
    await tester.pump();
  }

  Map<String, Object?>? draftOf(TestPhone phone) {
    final text = phone.preferences.chronoDraftJson('user-1');
    return text == null ? null : jsonDecode(text) as Map<String, Object?>;
  }

  Future<List<FileUploadRow>> queued(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.fileUploadTable).get()))!;

  Future<List<WorkoutRow>> saved(WidgetTester tester, TestPhone phone) async =>
      (await tester.runAsync(() => phone.database.select(phone.database.workoutTable).get()))!;

  // El aviso corto se va solo.
  Future<void> hideToast(WidgetTester tester) async {
    await tester.pump(const Duration(seconds: 6));
    await tester.pump();
  }

  testWidgets('la primera vez, la hoja dice para qué es; después abre directo, sin la barra de abajo', (tester) async {
    final semantics = tester.ensureSemantics();
    final phone = await open(tester, introShown: false);
    await openCamera(tester);
    expect(find.text(l10n.chronoCameraIntroTitle), findsOneWidget);
    expect(phone.camera.opened, isFalse);
    await tester.tap(find.widgetWithText(AppButton, l10n.chronoCameraContinue));
    await tester.pumpAndSettle();
    await settle(tester, 5);
    expect(find.byType(ChronoCameraView), findsOneWidget);
    expect(phone.camera.opened, isTrue);
    expect(find.byType(AppNavBar), findsNothing);
    expect(phone.preferences.cameraIntroShown, isTrue);

    await tester.tap(button(l10n.chronoCameraClose).first);
    await tester.pumpAndSettle();
    expect(find.byType(ChronoCameraView), findsNothing);
    expect(find.byType(AppNavBar), findsOneWidget);
    expect(phone.camera.closed, isTrue);

    // La segunda vez, sin hoja.
    await openCamera(tester);
    expect(find.text(l10n.chronoCameraIntroTitle), findsNothing);
    expect(find.byType(ChronoCameraView), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('la foto queda con el trabajo: aviso, borrador e insignia en Cámara', (tester) async {
    final semantics = tester.ensureSemantics();
    final phone = await open(tester);
    await openCamera(tester);
    await tester.tap(button(l10n.chronoCameraPhoto));
    await tester.pump();
    await settle(tester);
    expect(find.text(l10n.chronoPhotoKept), findsOneWidget);
    final media = draftOf(phone)!['media']! as List;
    expect(media, hasLength(1));
    final item = media.single as Map<String, Object?>;
    expect(item['contentType'], 'image/jpeg');
    expect(File('${phone.documents.path}/${item['path']}').existsSync(), isTrue);
    // Todavía no hay trabajo: nada en la cola.
    expect(await queued(tester, phone), isEmpty);

    await hideToast(tester);
    await tester.tap(button(l10n.chronoCameraClose).first);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byType(AppNavBar), matching: find.text('1')), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('arrancar con la cámara abierta graba la pantalla; detener la detiene y el video va público al trabajo', (
    tester,
  ) async {
    final phone = await open(tester);
    await openCamera(tester);
    // Arranca: el reloj corre y la grabación empieza sola, en 1080p como mucho y en píxeles pares.
    await tapPreview(tester);
    await settle(tester, 5);
    expect(phone.recorder.starts, hasLength(1));
    final start = phone.recorder.starts.single;
    expect(start.audio, isFalse);
    expect(start.height, 1920);
    expect(start.width.isEven, isTrue);
    expect(start.folder, '${phone.documents.path}/cronometro');

    for (var i = 0; i < 4; i++) {
      clock.advance(12000);
      await tapPreview(tester);
    }
    // Detener (deslizar hacia arriba) detiene la grabación.
    clock.advance(12000);
    await tester.fling(find.byType(ChronoCameraView), const Offset(0, -400), 1500);
    await tester.pump();
    await settle(tester);
    expect(phone.recorder.recording, isFalse);
    expect(find.text(l10n.chronoVideoKept), findsOneWidget);
    // Terminado, la cámara se cierra sola y vuelve el cronómetro (Luis, 9-Dic).
    expect(find.byType(ChronoCameraView), findsNothing);
    expect(find.byType(AppNavBar), findsOneWidget);
    final media = draftOf(phone)!['media']! as List;
    expect((media.single as Map)['contentType'], 'video/mp4');

    // Guardar (deslizar hacia abajo, ya en el cronómetro): el video sale de la espera a la cola, público, a este trabajo.
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    final workout = (await saved(tester, phone)).single;
    final row = (await queued(tester, phone)).single;
    expect(row.target, workout.id);
    expect(row.contentType, 'video/mp4');
    expect(row.audience, 'public');
    expect(File('${phone.documents.path}/${row.path}').existsSync(), isTrue);
    expect(Directory('${phone.documents.path}/cronometro').listSync(), isEmpty);
    expect(draftOf(phone), isNull);
  });

  testWidgets('si no se acepta grabar la pantalla, el reloj sigue y se avisa', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.recorder.problem = ScreenRecordProblem.declined);
    await openCamera(tester);
    await tapPreview(tester);
    await settle(tester, 5);
    expect(find.text(l10n.chronoRecordDeclined), findsOneWidget);
    expect(phone.recorder.starts, isEmpty);
    // El cronómetro corre igual.
    expect(phone.sounds.calls, contains(startsWith('started')));
  });

  testWidgets('sin permiso de cámara, la hoja ofrece los ajustes y la cámara se cierra', (tester) async {
    await open(tester, setUp: (phone) => phone.camera.problem = ChronoCameraProblem.denied);
    await openCamera(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoCameraDeniedTitle), findsOneWidget);
    expect(find.widgetWithText(AppButton, l10n.chronoCameraOpenSettings), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, l10n.cancel));
    await tester.pumpAndSettle();
    expect(find.byType(ChronoCameraView), findsNothing);
    expect(find.byType(AppNavBar), findsOneWidget);
  });

  testWidgets('atrás cierra la cámara antes que nada', (tester) async {
    await open(tester);
    await openCamera(tester);
    expect(find.byType(ChronoCameraView), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(ChronoCameraView), findsNothing);
    expect(find.byType(ChronometerHomeScreen), findsOneWidget);
    // «En vivo ahora» vuelve a consultar al quedar a la vista: su respuesta termina de llegar.
    await tester.pump(const Duration(milliseconds: 100));
  });

  // La ayuda «Para no perder la salida» (maqueta de la cámara, entrega 2; doc 01, 9-Dic).
  testWidgets('arrancar sin grabar muestra la ayuda: no marca lapso, se va sola y cuenta sus veces', (tester) async {
    final phone = await open(tester);
    await openCamera(tester);
    await tapPreview(tester);
    await settle(tester, 5);
    expect(find.text(l10n.chronoRecordTipTitle), findsOneWidget);
    expect(find.text(l10n.chronoRecordTipCount(1, 3)), findsOneWidget);
    expect(phone.preferences.cameraRecordTipShown, 1);
    // Tocarla no marca lapso.
    clock.advance(12000);
    await tester.tap(find.text(l10n.chronoRecordTipBody));
    await tester.pump();
    expect(phone.sounds.calls.where((call) => call.startsWith('lap')), isEmpty);
    // Se va sola.
    await tester.pump(AppDuration.toastLong);
    await tester.pump();
    expect(find.text(l10n.chronoRecordTipTitle), findsNothing);
  });

  testWidgets('«Entendido» la quita y no vuelve a salir', (tester) async {
    final phone = await open(tester);
    await openCamera(tester);
    await tapPreview(tester);
    await settle(tester, 5);
    await tester.tap(find.text(l10n.chronoRecordTipOk));
    await tester.pump();
    await settle(tester, 3);
    expect(find.text(l10n.chronoRecordTipTitle), findsNothing);
    expect(phone.preferences.cameraRecordTipShown, 3);
    expect(phone.preferences.cameraRecordTipDue, isFalse);
  });

  testWidgets('después de 3 veces ya no sale', (tester) async {
    final phone = await open(tester, preferences: {'ew2_cameraRecordTip': 3});
    await openCamera(tester);
    await tapPreview(tester);
    await settle(tester, 5);
    expect(phone.recorder.starts, hasLength(1));
    expect(find.text(l10n.chronoRecordTipTitle), findsNothing);
  });

  testWidgets('si ya estaba grabando antes de arrancar, no sale', (tester) async {
    final semantics = tester.ensureSemantics();
    final phone = await open(tester);
    await openCamera(tester);
    await tester.tap(button(l10n.chronoRecord));
    await tester.pump();
    await settle(tester, 5);
    expect(phone.recorder.starts, hasLength(1));
    await tapPreview(tester);
    await settle(tester, 5);
    expect(find.text(l10n.chronoRecordTipTitle), findsNothing);
    expect(phone.preferences.cameraRecordTipShown, 0);
    semantics.dispose();
  });

  // Las fotos del teléfono y el archivo grande (maqueta del cronómetro, entrega 2; Luis, 9-Dic), como eAuction.
  Future<void> recordAndStop(WidgetTester tester, {bool open = true}) async {
    if (open) await openCamera(tester);
    await tapPreview(tester);
    await settle(tester, 5);
    for (var i = 0; i < 4; i++) {
      clock.advance(12000);
      await tapPreview(tester);
    }
    clock.advance(12000);
    await tester.fling(find.byType(ChronoCameraView), const Offset(0, -400), 1500);
    await tester.pump();
    await settle(tester);
  }

  testWidgets('la foto y el video se guardan una vez en las fotos del teléfono', (tester) async {
    final semantics = tester.ensureSemantics();
    final phone = await open(tester, preferences: {'ew2_cameraRecordTip': 3});
    await openCamera(tester);
    await tester.tap(button(l10n.chronoCameraPhoto));
    await tester.pump();
    await settle(tester);
    expect(phone.photos.saved.single.video, isFalse);
    await tester.pump(const Duration(seconds: 6));
    await recordAndStop(tester, open: false);
    expect(phone.photos.saved, hasLength(2));
    expect(phone.photos.saved.last.video, isTrue);
    semantics.dispose();
  });

  testWidgets('si no se pudo guardar en el teléfono, igual queda con el trabajo y lo dice', (tester) async {
    final phone = await open(tester, setUp: (phone) => phone.photos.works = false);
    await recordAndStop(tester);
    expect(find.text(l10n.chronoPhoneCopyFailed), findsOneWidget);
    expect(draftOf(phone)!['media']! as List, hasLength(1));
  });

  testWidgets('video grande con datos: «Subir ahora» lo deja subir con datos al guardar', (tester) async {
    final phone = await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3},
      setUp: (phone) {
        phone.recorder.videoBytes = 30 * 1024 * 1024;
        phone.network.wifi = false;
      },
    );
    await recordAndStop(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text(l10n.chronoBigFileTitle), findsOneWidget);
    expect(find.textContaining(l10n.chronoBigFileBody('30 MB')), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, l10n.chronoBigFileUpload));
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    await tester.pumpAndSettle();
    expect(((draftOf(phone)!['media']! as List).single as Map)['cellular'], isTrue);
    await tester.fling(find.byType(GestureStrip), const Offset(0, 400), 1500);
    await tester.pump();
    await settle(tester);
    await tester.pumpAndSettle(const Duration(seconds: 10));
    expect((await queued(tester, phone)).single.allowCellular, isTrue);
  });

  testWidgets('video grande: «Dejar sin subir» espera al Wi-Fi', (tester) async {
    final phone = await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3},
      setUp: (phone) {
        phone.recorder.videoBytes = 30 * 1024 * 1024;
        phone.network.wifi = false;
      },
    );
    await recordAndStop(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.tap(find.widgetWithText(AppButton, l10n.chronoBigFileLater));
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(((draftOf(phone)!['media']! as List).single as Map)['cellular'], isNull);
  });

  testWidgets('video grande con Wi-Fi: no pregunta', (tester) async {
    await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3},
      setUp: (phone) => phone.recorder.videoBytes = 30 * 1024 * 1024,
    );
    await recordAndStop(tester);
    await tester.pumpAndSettle();
    expect(find.text(l10n.chronoBigFileTitle), findsNothing);
  });

  testWidgets('con «Subir siempre» no pregunta y sube con datos', (tester) async {
    final phone = await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3, 'ew2_bigVideoUpload': 'always'},
      setUp: (phone) {
        phone.recorder.videoBytes = 30 * 1024 * 1024;
        phone.network.wifi = false;
      },
    );
    await recordAndStop(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(find.text(l10n.chronoBigFileTitle), findsNothing);
    expect(((draftOf(phone)!['media']! as List).single as Map)['cellular'], isTrue);
  });

  testWidgets('con «Solo con Wi-Fi» no pregunta y el video espera al Wi-Fi', (tester) async {
    final phone = await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3, 'ew2_bigVideoUpload': 'wifiOnly'},
      setUp: (phone) {
        phone.recorder.videoBytes = 30 * 1024 * 1024;
        phone.network.wifi = false;
      },
    );
    await recordAndStop(tester);
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(find.text(l10n.chronoBigFileTitle), findsNothing);
    expect(((draftOf(phone)!['media']! as List).single as Map)['cellular'], isNull);
  });

  testWidgets('la hoja «Archivo grande» dice dónde cambiarlo', (tester) async {
    await open(
      tester,
      preferences: {'ew2_cameraRecordTip': 3},
      setUp: (phone) {
        phone.recorder.videoBytes = 30 * 1024 * 1024;
        phone.network.wifi = false;
      },
    );
    await recordAndStop(tester);
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining(l10n.chronoBigFileHint), findsOneWidget);
  });

  testWidgets('grabando, el zoom sigue a la vista (Luis, 9-Dic)', (tester) async {
    final phone = await open(tester, preferences: {'ew2_cameraRecordTip': 3});
    await openCamera(tester);
    expect(find.text(l10n.chronoZoomPowerful), findsOneWidget);
    await tapPreview(tester);
    await settle(tester, 5);
    expect(phone.recorder.recording, isTrue);
    expect(find.text(l10n.chronoZoomPowerful), findsOneWidget);
  });
}
