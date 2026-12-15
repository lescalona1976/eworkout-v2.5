import 'dart:async';
import 'dart:io';

import 'package:eworkout/app/app.dart';
import 'package:eworkout/app/router.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:eworkout/core/api/api_client.dart';
import 'package:eworkout/core/db/app_database.dart';
import 'package:eworkout/core/files/file_uploads.dart';
import 'package:eworkout/core/files/photo_library.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/core/session/biometrics.dart';
import 'package:eworkout/core/session/device_identity.dart';
import 'package:eworkout/core/storage/preferences.dart';
import 'package:eworkout/core/storage/secure_store.dart';
import 'package:eworkout/features/calendar/reminders/reminder_scheduler.dart';
import 'package:eworkout/features/chronometer/camera/chrono_camera.dart';
import 'package:eworkout/features/chronometer/camera/screen_recorder.dart';
import 'package:eworkout/features/chronometer/chrono_services.dart';
import 'package:eworkout/features/chronometer/chrono_weather.dart';
import 'package:eworkout/features/legacy/legacy_database.dart';
import 'package:eworkout/features/links/pending_link.dart';
import 'package:eworkout/features/notifications/push_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volume_keys/volume_keys.dart';

import 'fakes.dart';

// El teléfono de las pruebas, como `TestPhone` de eAuction: lo que una prueba puede preparar y luego revisar.
class TestPhone {
  TestPhone({Map<String, String>? secure, BiometricKind biometric = BiometricKind.none})
    : store = FakeSecureStore(secure),
      biometrics = FakeBiometrics(available: biometric) {
    // Al entrar, la app baja las preferencias del cronómetro (Más, local primero): la cuenta de prueba no tiene ninguna.
    api.on('GET /me/preferences', [
      const FakeReply(200, {'chronometer': <String, Object>{}, 'updatedAt': null}),
    ]);
    // El clima del cronómetro (fase 2): por defecto responde.
    api.on('GET /weather', [FakeReply(200, weatherJson())]);
    // El FID del push (tramo 3b): el API lo guarda.
    api.on('PUT /me/push-token', [
      const FakeReply(200, {'saved': true}),
    ]);
    // El número de notificaciones sin leer de Más (tramo 3c): por defecto, ninguna.
    api.on('GET /notifications/unread-count', [
      const FakeReply(200, {'unread': 0}),
    ]);
    // «En vivo ahora» (fase 7): por defecto, nadie transmite.
    api.on('GET /live', [
      const FakeReply(200, {'data': <Object>[]}),
    ]);
    // Y baja sus caballos (`/sync/changes`): por defecto, ninguno.
    api.on('GET /sync/changes', [
      const FakeReply(200, {'changes': <Object>[], 'nextCursor': '', 'hasMore': false, 'serverTime': null}),
    ]);
    // Y lo recibido por enlace (4.7b): por defecto, nada.
    api.on('GET /workouts/received', [
      const FakeReply(200, {'received': <Object>[]}),
    ]);
  }

  // La base local en memoria (drift). Las consultas que se miran se cierran al instante: sin relojes pendientes al terminar. No
  // se cierra al final: si la prueba falla, cerrarla esperaría al reloj falso y la corrida se colgaría.
  final AppDatabase database = AppDatabase.forTesting(
    DatabaseConnection(NativeDatabase.memory(), closeStreamsSynchronously: true),
  );

  final FakeSecureStore store;
  final FakeBiometrics biometrics;
  final FakeApi api = FakeApi();
  final FakeNetworkProbe network = FakeNetworkProbe();
  final FakeChronoSounds sounds = FakeChronoSounds();
  final FakeScreenAwake awake = FakeScreenAwake();
  final FakeChronoLocation location = FakeChronoLocation();
  final FakeChronoCamera camera = FakeChronoCamera();
  final FakeScreenRecorder recorder = FakeScreenRecorder();
  final FakePhotoLibrary photos = FakePhotoLibrary();
  final FakeReminderScheduler reminders = FakeReminderScheduler();
  final FakePushService push = FakePushService();
  // Los botones de volumen (fase 3): la prueba pulsa con `volume.add`; `volume.hasListener` dice si el cronómetro escucha.
  final StreamController<VolumeKey> volume = StreamController<VolumeKey>.broadcast();
  final Directory documents = Directory.systemTemp.createTempSync('eworkout_docs_');
  LegacySource legacy = const NoLegacySource();
  // Los enlaces que «toca» el usuario fuera de la app (360_ENLACE_CABALLO_20261214): en las pruebas no hay `app_links` nativo.
  final StreamController<Uri> links = StreamController<Uri>.broadcast();
  late AppPreferences preferences;

  Future<List<Override>> overrides({
    Map<String, Object> preferenceValues = const {},
    String initialLocation = AppRoutes.splash,
  }) async {
    SharedPreferences.setMockInitialValues(preferenceValues);
    preferences = AppPreferences(await SharedPreferences.getInstance());
    return [
      preferencesProvider.overrideWithValue(preferences),
      secureStoreProvider.overrideWithValue(store),
      deviceIdentityProvider.overrideWithValue(FakeDeviceIdentity()),
      biometricsProvider.overrideWithValue(biometrics),
      dioProvider.overrideWithValue(api.dio()),
      networkProbeProvider.overrideWithValue(network),
      appDatabaseProvider.overrideWithValue(database),
      // El cronómetro no suena ni toca la pantalla del teléfono.
      chronoSoundsProvider.overrideWith((ref) => sounds),
      screenAwakeProvider.overrideWithValue(awake),
      chronoLocationProvider.overrideWithValue(location),
      // Ni cámara ni grabación de pantalla: los dobles.
      chronoCameraProvider.overrideWithValue(() => camera),
      screenRecorderProvider.overrideWithValue(recorder),
      photoLibraryProvider.overrideWithValue(photos),
      // Los recordatorios, sin el plugin del sistema.
      reminderSchedulerProvider.overrideWithValue(reminders),
      // Y el push, sin Firebase.
      pushServiceProvider.overrideWithValue(push),
      volumePressesProvider.overrideWithValue(() => volume.stream),
      // La cola de archivos guarda en una carpeta temporal, nunca en la del teléfono.
      documentsDirectoryProvider.overrideWithValue(() async => documents),
      // Un teléfono donde nunca estuvo la 2.3.1, salvo en las pruebas que la ponen.
      legacySourceProvider.overrideWithValue(legacy),
      appLinkSourceProvider.overrideWithValue(links.stream),
      routerProvider.overrideWith((ref) {
        final router = buildRouter(initialLocation: initialLocation, ref: ref);
        ref.onDispose(router.dispose);
        return router;
      }),
    ];
  }

  // Arma la app entera en el teléfono de prueba, en español salvo que se pida otro idioma.
  Future<void> pump(
    WidgetTester tester, {
    Map<String, Object> preferenceValues = const {},
    String initialLocation = AppRoutes.splash,
    Brightness brightness = Brightness.light,
    List<Override> extraOverrides = const [],
  }) async {
    tester.platformDispatcher.platformBrightnessTestValue = brightness;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    // Un teléfono de verdad (390 × 844 puntos), para que el login y sus formularios quepan como en la maqueta.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    // La hoja «¿Te avisamos?» sale al entrar (tramo 3b): ya respondida, salvo en las pruebas que la miran.
    final values = {'ew2_language': 'es', 'ew2_remindersAsked': true, ...preferenceValues};
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await overrides(preferenceValues: values, initialLocation: initialLocation),
          ...extraOverrides,
        ],
        child: const EworkoutApp(),
      ),
    );
  }
}
