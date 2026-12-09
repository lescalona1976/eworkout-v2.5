import 'dart:convert';
import 'dart:typed_data';

import 'package:eworkout/core/api/api_failure.dart';
import 'package:eworkout/core/api/failure_messages.dart';
import 'package:eworkout/core/network/connectivity_controller.dart';
import 'package:eworkout/core/session/session_controller.dart';
import 'package:eworkout/core/session/session_models.dart';
import 'package:eworkout/core/storage/legacy_v231.dart';
import 'package:eworkout/core/storage/preferences.dart';
import 'package:eworkout/features/more/chronometer_preferences.dart';
import 'package:eworkout/core/files/files_api.dart';
import 'package:eworkout/l10n/app_localizations_es.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

// Las preferencias del cronómetro, local primero (02-MAS, 3.5): el teléfono manda al instante, sube a la cuenta y gana la marca
// más reciente; las de una cuenta nunca suben a otra; lo de la 2.3.1 se importa sin ganarle a la cuenta.
void main() {
  Map<String, Object> stored(Map<String, Object> chronometer, String? updatedAt, {bool applied = true}) => {
    'chronometer': chronometer,
    'updatedAt': ?updatedAt,
    'applied': applied,
  };

  // La cuenta guarda lo que recibe y responde que se aplicó.
  FakeReply? echo(RequestOptions request) =>
      FakeReply(200, {...Map<String, Object>.from(request.data as Map), 'applied': true});

  // Una sesión abierta, con lo que ya haya en el teléfono y en la cuenta, y el controlador vivo. Espera la sincronía de entrar.
  Future<(TestPhone, ProviderContainer)> signedIn({
    Map<String, Object> preferences = const {},
    String idUser = 'user-1',
    FakeReply? remote,
    FakeReply? put,
  }) async {
    final phone = TestPhone();
    if (remote != null) phone.api.on('GET /me/preferences', [remote]);
    put == null ? phone.api.handle('PUT /me/preferences', echo) : phone.api.on('PUT /me/preferences', [put]);
    final container = ProviderContainer(overrides: await phone.overrides(preferenceValues: preferences));
    addTearDown(container.dispose);
    container.listen(chronometerPreferencesProvider, (_, _) {});
    final result = AuthResult.fromJson(authResultJson());
    await container.read(sessionProvider.notifier).establish(result.copyWith(user: result.user.copyWith(id: idUser)));
    await container.read(chronometerPreferencesProvider.notifier).sync();
    return (phone, container);
  }

  Future<void> settle(ProviderContainer container) => container.read(chronometerPreferencesProvider.notifier).sync();

  group('el modelo', () {
    test('los valores por defecto son los de la 2.3.1', () {
      const prefs = ChronometerPreferences();
      expect(prefs.toJson(), {
        'workoutSurface': 'Dirt',
        'unassignedHorseColor': 'Unassigned',
        'workoutColor': 4278190080,
        'lapFontColor': 4278190080,
        'partialFontColor': 4278190080,
        'totalFontColor': 4278190080,
        'speedFontColor': 4278190080,
        'isFirstCall': false,
        'isPaddock': false,
        'isHorseRunning': false,
        'isSaveOnStop': false,
        'useVolumeButtons': true,
      });
      expect(prefs.toJson().keys, ChronometerPreferences.keys);
      expect(LegacyV231.chronometerKeys, ChronometerPreferences.keys);
    });

    test('entiende el texto de la 2.3.1 y lo que no vale toma su valor por defecto', () {
      final prefs = ChronometerPreferences.fromJson({
        'workoutSurface': 'Turf',
        'unassignedHorseColor': 'Grey / Roan',
        'workoutColor': '4294198070',
        'lapFontColor': 'rojo',
        'isPaddock': 'true',
        'useVolumeButtons': 'false',
        'isFirstCall': 'quizá',
      });
      expect(prefs.workoutSurface, WorkoutSurface.turf);
      expect(prefs.unassignedHorseColor, UnassignedCoat.grey);
      expect(prefs.workoutColor, 4294198070);
      expect(prefs.lapFontColor, ChronometerPreferences.defaultInk);
      expect(prefs.isPaddock, isTrue);
      expect(prefs.useVolumeButtons, isFalse);
      expect(prefs.isFirstCall, isFalse);
      expect(ChronometerPreferences.fromJson({'workoutSurface': 'Barro'}).workoutSurface, WorkoutSurface.dirt);
    });
  });

  group('la sincronía', () {
    test('un cambio queda en el teléfono al instante y sube con la hora del teléfono', () async {
      final (phone, container) = await signedIn();
      final controller = container.read(chronometerPreferencesProvider.notifier);
      await controller.change(const ChronometerPreferences(isSaveOnStop: true));
      expect(jsonDecode(phone.preferences.chronometerJson!)['isSaveOnStop'], isTrue);
      await settle(container);
      final body = phone.api.calls('PUT /me/preferences').single.data as Map;
      expect((body['chronometer'] as Map)['isSaveOnStop'], isTrue);
      expect(DateTime.tryParse('${body['updatedAt']}'), isNotNull);
      expect(phone.preferences.chronometerPending, isFalse);
      expect(phone.preferences.chronometerOwner, 'user-1');
      expect(container.read(chronometerPendingProvider), isFalse);
    });

    test('si la cuenta tiene algo más nuevo (otro teléfono), se adopta', () async {
      final (phone, container) = await signedIn(
        preferences: {
          'ew2_chronometer': jsonEncode(const ChronometerPreferences(isPaddock: true).toJson()),
          'ew2_chronometerUpdatedAt': '2026-12-01T10:00:00.000Z',
          'ew2_chronometerOwner': 'user-1',
        },
        remote: FakeReply(200, stored({'workoutSurface': 'Turf'}, '2026-12-08T10:00:00.000Z')),
      );
      final prefs = container.read(chronometerPreferencesProvider);
      expect(prefs.workoutSurface, WorkoutSurface.turf);
      expect(prefs.isPaddock, isFalse);
      expect(phone.preferences.chronometerUpdatedAt, DateTime.parse('2026-12-08T10:00:00.000Z'));
    });

    test('si gana lo de la cuenta al subir (applied false), el teléfono adopta lo de la cuenta', () async {
      final (phone, container) = await signedIn(
        preferences: {
          'ew2_chronometer': jsonEncode(const ChronometerPreferences(isPaddock: true).toJson()),
          'ew2_chronometerUpdatedAt': '2026-12-01T10:00:00.000Z',
          'ew2_chronometerPending': true,
          'ew2_chronometerOwner': 'user-1',
        },
        put: FakeReply(200, stored({'isHorseRunning': true}, '2026-12-08T10:00:00.000Z', applied: false)),
      );
      expect(container.read(chronometerPreferencesProvider).isHorseRunning, isTrue);
      expect(container.read(chronometerPreferencesProvider).isPaddock, isFalse);
      expect(phone.preferences.chronometerPending, isFalse);
    });

    test('sin red queda por subir, y sube sola al volver la señal', () async {
      final (phone, container) = await signedIn();
      phone.api.handlers.remove('PUT /me/preferences');
      phone.network
        ..server = false
        ..setInterface(false);
      final controller = container.read(chronometerPreferencesProvider.notifier);
      await controller.change(const ChronometerPreferences(isFirstCall: true));
      await settle(container);
      expect(phone.preferences.chronometerPending, isTrue);
      expect(container.read(chronometerPendingProvider), isTrue);

      phone.api.handle('PUT /me/preferences', echo);
      phone.network
        ..server = true
        ..setInterface(true);
      expect(container.read(connectivityProvider).isDown, isTrue);
      // Vuelve la señal: la sincronía arranca sola.
      container.read(connectivityProvider.notifier).reportReachable();
      await Future<void>.delayed(Duration.zero);
      await settle(container);
      expect(phone.preferences.chronometerPending, isFalse);
      expect(phone.api.calls('PUT /me/preferences'), isNotEmpty);
    });

    test('las de otra cuenta no suben: manda lo de la cuenta que entró', () async {
      final (phone, container) = await signedIn(
        idUser: 'user-2',
        preferences: {
          'ew2_chronometer': jsonEncode(const ChronometerPreferences(isPaddock: true).toJson()),
          'ew2_chronometerUpdatedAt': '2026-12-08T10:00:00.000Z',
          'ew2_chronometerPending': true,
          'ew2_chronometerOwner': 'user-1',
        },
      );
      expect(phone.api.calls('PUT /me/preferences'), isEmpty);
      expect(container.read(chronometerPreferencesProvider), const ChronometerPreferences());
      expect(phone.preferences.chronometerOwner, 'user-2');
      expect(phone.preferences.chronometerPending, isFalse);
    });

    test('lo traído de la 2.3.1 sube si la cuenta no tiene nada', () async {
      final (phone, container) = await signedIn(
        preferences: {
          'ew2_chronometer': jsonEncode({'isPaddock': 'true', 'workoutSurface': 'Turf'}),
          'ew2_chronometerPending': true,
        },
      );
      final body = phone.api.calls('PUT /me/preferences').single.data as Map;
      expect((body['chronometer'] as Map)['isPaddock'], isTrue);
      expect((body['chronometer'] as Map)['workoutSurface'], 'Turf');
      expect(phone.preferences.chronometerPending, isFalse);
    });

    test('lo traído de la 2.3.1 no le gana a lo que la cuenta ya tiene', () async {
      final (phone, container) = await signedIn(
        preferences: {
          'ew2_chronometer': jsonEncode({'isPaddock': 'true'}),
          'ew2_chronometerPending': true,
        },
        remote: FakeReply(200, stored({'isHorseRunning': true}, '2026-12-08T10:00:00.000Z')),
      );
      expect(phone.api.calls('PUT /me/preferences'), isEmpty);
      expect(container.read(chronometerPreferencesProvider).isHorseRunning, isTrue);
      expect(container.read(chronometerPreferencesProvider).isPaddock, isFalse);
    });

    test('al borrar la cuenta vuelven las de fábrica, sin dueño', () async {
      final (phone, container) = await signedIn(
        preferences: {
          'ew2_chronometer': jsonEncode(const ChronometerPreferences(isPaddock: true).toJson()),
          'ew2_chronometerOwner': 'user-1',
        },
      );
      await container.read(chronometerPreferencesProvider.notifier).reset();
      expect(container.read(chronometerPreferencesProvider), const ChronometerPreferences());
      expect(phone.preferences.chronometerOwner, isNull);
      expect(phone.preferences.chronometerPending, isFalse);
    });
  });

  test('la 2.3.1: las 12 preferencias se traen una vez, por subir y sin hora ni dueño', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = AppPreferences(await SharedPreferences.getInstance());
    await LegacyV231.importOnce(
      preferences,
      FakeLegacyReader({'workoutSurface': 'Turf', 'isPaddock': 'true', 'lapFontColor': '4294198070'}),
    );
    final imported = ChronometerPreferences.fromJson(
      Map<String, dynamic>.from(jsonDecode(preferences.chronometerJson!) as Map),
    );
    expect(imported.workoutSurface, WorkoutSurface.turf);
    expect(imported.isPaddock, isTrue);
    expect(imported.lapFontColor, 4294198070);
    expect(preferences.chronometerPending, isTrue);
    expect(preferences.chronometerUpdatedAt, isNull);
    expect(preferences.chronometerOwner, isNull);
  });

  test('la foto sin almacenamiento en el API: 503 STORAGE_UNAVAILABLE, con su texto', () async {
    final phone = TestPhone();
    final container = ProviderContainer(overrides: await phone.overrides());
    addTearDown(container.dispose);
    phone.api.on('POST /files/uploads', [FakeReply.error(503, 'STORAGE_UNAVAILABLE')]);
    final failure = await container
        .read(filesApiProvider)
        .upload(
          body: {'purpose': 'avatar', 'contentType': 'image/jpeg', 'size': 3},
          size: 3,
          open: () => Stream.value(Uint8List.fromList([1, 2, 3])),
        )
        .then<ApiFailure?>((_) => null, onError: (Object error) => error as ApiFailure);
    expect(failure?.code, 'STORAGE_UNAVAILABLE');
    expect(phone.api.calls('POST /files/uploads').single.data, {
      'purpose': 'avatar',
      'contentType': 'image/jpeg',
      'size': 3,
    });
    final l10n = AppLocalizationsEs();
    expect(failureMessage(l10n, failure!), l10n.errorStorageUnavailable);
  });
}
